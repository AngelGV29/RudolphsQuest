/// @description Procesa entradas, movimiento y colisiones

//1. Comprobar entradas

//Caminar
var LeftHeld = GameActionActive(GAME_ACTION.LEFT);
var RightHeld = GameActionActive(GAME_ACTION.RIGHT);

//Correr
var RunHeld = GameActionActive(GAME_ACTION.RUN);

//Saltar
var JumpHeld = GameActionActive(GAME_ACTION.JUMP);
var JumpPressed = GameActionActive(GAME_ACTION.JUMP, true);
var JumpReleased = PreviousJumpHeld && !JumpHeld;
PreviousJumpHeld = JumpHeld;

//Ataque con el martillo
var HammerPressed = GameActionActive(GAME_ACTION.HAMMER, true);

//Recoger un enemigo
var PickupPressed = GameActionActive(GAME_ACTION.PICKUP, true);
//Elegir el lanzamiento parabólico
var ThrowUpHeld = GameActionActive(GAME_ACTION.THROW_UP);

//Cálculos de dirección
var MoveInput = RightHeld - LeftHeld;
var InputMaxSpeed = 0;

//Actualizar invulnerabilidad
if (InvulnerabilityTimer > 0)
{
    InvulnerabilityTimer -= 1;
}

//Actualizar la recuperación del lanzamiento
if (ActionState == PLAYER_ACTION_STATE.THROWING)
{
    ThrowRecoveryTimer = max(
        ThrowRecoveryTimer - 1,
        0
    );

    if (ThrowRecoveryTimer == 0)
    {
        ActionState = PLAYER_ACTION_STATE.NORMAL;
    }
}
else
{
    ThrowRecoveryTimer = 0;
}

//Actualizar estado de daño
if (ActionState == PLAYER_ACTION_STATE.HURT)
{
    HurtTimer -= 1;

    if (HurtTimer <= 0)
    {
        HurtTimer = 0;

        ActionState =
            PLAYER_ACTION_STATE.NORMAL;
    }
}

//Actualizar muerte
if (ActionState == PLAYER_ACTION_STATE.DEAD)
{
    if (DeathTimer > 0)
    {
        DeathTimer -= 1;
    }

    if (
        DeathTimer <= 0
        && DeathAnimationFinished
    )
    {
        if (!GameOverStarted)
        {
            //Reproducir el sonido una sola vez
            GameOverStarted = true;

            GameOverSound = audio_play_sound(
                sndGameOver,
                10,
                false
            );
        }
        else
        {
            //Reiniciar cuando termine esta reproducción
            var RestartReady = GameOverSound == -1;

            if (!RestartReady)
            {
                RestartReady = !audio_is_playing(
                    GameOverSound
                );
            }

            if (RestartReady)
            {
                if (!DeathResolved)
                {
                    DeathResolved = true;
            
                    var Game = instance_find(objGame, 0);
            
                    if (instance_exists(Game))
                    {
                        Game.CompletePlayerDeath();
                    }
                    else
                    {
                        show_debug_message(
                            "No existe objGame al resolver la muerte."
                        );
            
                        //Respaldo para habitaciones de prueba sin controlador
                        room_restart();
                    }
                }
            
                exit;
            }
        }
    }
}

//Determinar si el jugador puede controlar a Rudolph
var CanControl =
    ActionState != PLAYER_ACTION_STATE.HURT
    && ActionState != PLAYER_ACTION_STATE.DEAD
    && ActionState != PLAYER_ACTION_STATE.VICTORY
    && !GameplayLocked();


if (!CanControl)
{
    MoveInput = 0;

    RunHeld = false;

    JumpHeld = false;
    JumpPressed = false;
    JumpReleased = false;
    
    HammerPressed = false;
    
    PickupPressed = false;
}

//Limpiar una referencia que ya no exista
if (!instance_exists(CarriedEnemy))
{
    CarriedEnemy = noone;
}

//Iniciar el martillazo
if (
    CanControl
    && HammerPressed
    && ActionState == PLAYER_ACTION_STATE.NORMAL
)
{
    StartHammerAttack();
}

//Actualizar el martillazo
UpdateHammerAttack();

//Calcular el límite de velocidad en el aire
if (RunHeld)
{
    InputMaxSpeed = MaxRunSpeed;
}
else
{
    InputMaxSpeed = MaxWalkSpeed;
}

//2. Comprobar el suelo

var WasOnGround = OnGround;

OnGround = CheckGround();

//Guardar límite al salir de una plataforma
if (WasOnGround && !OnGround)
{
    AirMaxSpeed = max(
        abs(HSpeed),
        InputMaxSpeed
    );
}


//3. Actualizar coyote time

if (OnGround)
{
    CoyoteTimer = CoyoteFrames;
}
else
{
    CoyoteTimer = max(CoyoteTimer - 1, 0);
}


//4. Actualizar buffer de salto

if (JumpPressed)
{
    JumpBufferTimer = JumpBufferFrames;
}
else
{
    JumpBufferTimer = max(JumpBufferTimer - 1, 0);
}


//5. Calcular movimiento horizontal

var MaxSpeed;

if (OnGround)
{
    MaxSpeed = InputMaxSpeed;
}
else
{
    MaxSpeed = AirMaxSpeed;
}

var TargetSpeed = MoveInput * MaxSpeed;
//Calcular aceleración horizontal
var CurrentAccel;

if (MoveInput != 0)
{
    var IsTurning =
        HSpeed != 0
        && sign(HSpeed) != sign(MoveInput);

    if (OnGround)
    {
        if (IsTurning)
        {
            CurrentAccel = GroundTurnAccel;
        }
        else
        {
            CurrentAccel = GroundAccel;
        }
    }
    else
    {
        if (IsTurning)
        {
            CurrentAccel = AirTurnAccel;
        }
        else
        {
            CurrentAccel = AirAccel;
        }
    }
}
else
{
    if (OnGround)
    {
        CurrentAccel = GroundDecel;
    }
    else
    {
        CurrentAccel = AirDecel;
    }
}

HSpeed += clamp(
    TargetSpeed - HSpeed,
    -CurrentAccel,
    CurrentAccel
);

//Conservar la orientación durante los ataques
if (ActionState == PLAYER_ACTION_STATE.HAMMER)
{
    Facing = HammerFacing;
}
else if (ActionState == PLAYER_ACTION_STATE.THROWING)
{
    Facing = ThrowFacing;
}
else if (MoveInput != 0)
{
    Facing = sign(MoveInput);
}

//Recoger o lanzar con la misma tecla
if (
    CanControl
    && PickupPressed
    && ActionState == PLAYER_ACTION_STATE.NORMAL
)
{
    if (instance_exists(CarriedEnemy))
    {
        audio_play_sound(sndThrowEnemy, 1, false);
        TryThrowEnemy(ThrowUpHeld);
    }
    else
    {
        // Guardamos si realmente logró recoger a un enemigo
        var DidPickup = TryPickupEnemy();

        // Solo si la función devolvió true (es decir, sí agarró a alguien), suena el audio
        if (DidPickup)
        {
		    audio_play_sound(sndPickUpTheEnemy, 1, false);
        }
    }
}


//6. Iniciar salto

//Iniciar salto
if (JumpBufferTimer > 0 && CoyoteTimer > 0 && !BounceActive)
{
    audio_play_sound(sndJumpPlayer, 1, false);
    if (OnGround)
    {
        AirMaxSpeed = max(
            abs(HSpeed),
            InputMaxSpeed
        );
    }
    else
    {
        AirMaxSpeed = max(
            AirMaxSpeed,
            abs(HSpeed)
        );
    }
    

    VSpeed = -JumpSpeed;
    VSubPixel = 0;

    OnGround = false;

    CoyoteTimer = 0;
    JumpBufferTimer = 0;

    if (!JumpHeld)
    {
        VSpeed *= JumpCutMultiplier;
    }
	
	
}


//7. Interrumpir salto al soltar Z

if (JumpReleased && VSpeed < 0 && !BounceActive)
{
    VSpeed *= JumpCutMultiplier;
}


//8. Aplicar gravedad

if (!OnGround)
{
    VSpeed = min(
        VSpeed + Gravity,
        MaxFallSpeed
    );
}
else if (VSpeed > 0)
{
    VSpeed = 0;
}


//Detectar bloqueo horizontal
var WallBlocked = false;

if (HSpeed != 0)
{
    var CheckDir = sign(HSpeed);

    if (CheckSolid(x + CheckDir, y))
    {
        HSpeed = 0;
        HSubPixel = 0;
        WallBlocked = true;
    }
}

//Límites horizontales de la cámara (o de la room si no hay cámara)
var ClampActive = ActionState != PLAYER_ACTION_STATE.DEAD;
var ClampLeft = 0;
var ClampRight = room_width;

var ClampCamera = instance_find(objCameraController, 0);

if (instance_exists(ClampCamera) && ClampCamera.Initialized)
{
    //Vista base (sin zoom), contenida en la room
    ClampLeft = clamp(
        ClampCamera.CenterX - ClampCamera.ViewWidth * 0.5,
        0,
        max(0, room_width - ClampCamera.ViewWidth)
    );

    ClampRight = min(room_width, ClampLeft + ClampCamera.ViewWidth);
}

ClampLeft = ceil(ClampLeft);
ClampRight = floor(ClampRight);

//Tratar los bordes como una pared, evaluados en cada paso
if (ClampActive)
{
    if (HSpeed < 0 && bbox_left <= ClampLeft)
    {
        HSpeed = 0;
        HSubPixel = 0;
        WallBlocked = true;
    }
    else if (HSpeed > 0 && bbox_right + 1 >= ClampRight)
    {
        HSpeed = 0;
        HSubPixel = 0;
        WallBlocked = true;
    }
}

//9. Convertir movimiento horizontal a píxeles
HSubPixel += HSpeed;

var MoveX =
    floor(abs(HSubPixel))
    * sign(HSubPixel);

HSubPixel -= MoveX;

//10. Resolver movimiento horizontal
if (MoveX != 0)
{
    var StepX = sign(MoveX);

    repeat (abs(MoveX))
    {
        //Avanzar horizontalmente si no existe un obstáculo
        if (!CheckSolid(x + StepX, y))
        {
            x += StepX;
        }
        else
        {
            HSpeed = 0;
            HSubPixel = 0;
            WallBlocked = true;
            break;
        }
    }
}

//Corregir si el jugador quedó fuera de los límites tras moverse
if (ClampActive)
{
    if (bbox_left < ClampLeft)
    {
        x += ClampLeft - bbox_left;
        HSpeed = max(HSpeed, 0);
        HSubPixel = 0;
        WallBlocked = true;
    }
    else if (bbox_right + 1 > ClampRight)
    {
        x -= bbox_right + 1 - ClampRight;
        HSpeed = min(HSpeed, 0);
        HSubPixel = 0;
        WallBlocked = true;
    }
}


//11. Convertir velocidad vertical a píxeles

VSubPixel += VSpeed;

var MoveY =
    floor(abs(VSubPixel))
    * sign(VSubPixel);

VSubPixel -= MoveY;


//12. Resolver movimiento vertical

if (MoveY != 0)
{
    var StepY = sign(MoveY);

    repeat (abs(MoveY))
    {
        var VerticalBlocked = CheckSolid(
            x,
            y + StepY
        );

        //Los semisólidos solo bloquean al descender
        if (!VerticalBlocked && StepY > 0)
        {
            VerticalBlocked = CheckSemi(
                x,
                y + StepY
            );
        }

        if (!VerticalBlocked)
        {
            y += StepY;
        }
        else
        {
            //Activar bloques al golpearlos durante el ascenso
            if (StepY < 0)
            {
                var BlockAcceptedHit = false;
            
                var HitBlocks = ds_list_create();
            
                var BlockCount = collision_rectangle_list(
                    bbox_left,
                    bbox_top - 1,
                    bbox_right,
                    bbox_top,
                    objBlock,
                    false,
                    true,
                    HitBlocks,
                    false
                );
            
                for (
                    var BlockIndex = 0;
                    BlockIndex < BlockCount;
                    BlockIndex += 1
                )
                {
                    var Block = HitBlocks[| BlockIndex];
            
                    if (!instance_exists(Block))
                    {
                        continue;
                    }
            
                    //No activar bloques que no estén sobre la cabeza
                    if (bbox_top >= Block.bbox_bottom)
                    {
                        var Accepted = Block.ReceiveBlockHit(
                            id,
                            BLOCK_HIT.BELOW,
                            -1
                        );
            
                        if (Accepted)
                        {
                            BlockAcceptedHit = true;
                        }
                    }
                }
            
                ds_list_destroy(HitBlocks);
            
                //Elegir el volumen después de resolver las interacciones
                var BumpGain = HeadBumpGain;
            
                if (BlockAcceptedHit)
                {
                    BumpGain = HeadBumpBlockGain;
                }
            
                if (BumpGain > 0)
                {
                    audio_play_sound(
                        sndHeadBump,
                        1,
                        false,
                        BumpGain
                    );
                }
            }
        
            VSpeed = 0;
            VSubPixel = 0;
            break;
        }
    }
}


//13. Actualizar contacto con el suelo

OnGround = CheckGround();
if (VSpeed >= 0) BounceActive = false;
//Recoger ítems después de resolver el movimiento
CollectPickups(id, false);

//La muerte utiliza un sprite completo y no la locomoción por mitades
if (ActionState == PLAYER_ACTION_STATE.DEAD)
{
    Facing = DeathFacing;
    image_xscale = DeathFacing;

    image_alpha = 1;

    UpperOverrideSprite = -1;
    UpperOverrideFrame = 0;

    exit;
}

//La victoria espera a tocar el suelo y luego usa un sprite completo
if (ActionState == PLAYER_ACTION_STATE.VICTORY)
{
    UpdateVictory();

    if (VictoryPhase != PLAYER_VICTORY_PHASE.FALLING)
    {
        exit;
    }
}

//14. Determinar estado de animación
var NewAnimationState;

var IsMoving = abs(HSpeed) > 0.05;

var IsSkidding =
    OnGround
    && MoveInput != 0
    && HSpeed != 0
    && sign(HSpeed) != sign(MoveInput);

if (!OnGround)
{
    var Ascending = VSpeed < 0;

    switch (AnimationState)
    {
        case PLAYER_ANIMATION_STATE.JUMP_START:
            if (!Ascending) NewAnimationState = PLAYER_ANIMATION_STATE.JUMP_APEX;
            else if (JumpAnimFinished) NewAnimationState = PLAYER_ANIMATION_STATE.JUMP_RISE;
            else NewAnimationState = PLAYER_ANIMATION_STATE.JUMP_START;
            break;

        case PLAYER_ANIMATION_STATE.JUMP_RISE:
            if (Ascending) NewAnimationState = PLAYER_ANIMATION_STATE.JUMP_RISE;
            else NewAnimationState = PLAYER_ANIMATION_STATE.JUMP_APEX;
            break;

        case PLAYER_ANIMATION_STATE.JUMP_APEX:
            if (Ascending) NewAnimationState = PLAYER_ANIMATION_STATE.JUMP_RISE;
            else if (JumpAnimFinished) NewAnimationState = PLAYER_ANIMATION_STATE.FALL;
            else NewAnimationState = PLAYER_ANIMATION_STATE.JUMP_APEX;
            break;

        case PLAYER_ANIMATION_STATE.FALL:
            if (Ascending) NewAnimationState = PLAYER_ANIMATION_STATE.JUMP_RISE;
            else NewAnimationState = PLAYER_ANIMATION_STATE.FALL;
            break;

        default:
            //Venía de una animación de suelo: despegar o caer desde un borde
            if (Ascending) NewAnimationState = PLAYER_ANIMATION_STATE.JUMP_START;
            else NewAnimationState = PLAYER_ANIMATION_STATE.FALL;
            break;
    }
}
else if (WallBlocked || !IsMoving)
{
    NewAnimationState = PLAYER_ANIMATION_STATE.IDLE;
}
else if (IsSkidding)
{
    NewAnimationState = PLAYER_ANIMATION_STATE.SKID;
}
else if (abs(HSpeed) > MaxWalkSpeed)
{
    NewAnimationState = PLAYER_ANIMATION_STATE.RUN;
}
else
{
    NewAnimationState = PLAYER_ANIMATION_STATE.WALK;
}


//15. Cambiar animación (Ahora adaptado con la implementación de mitad superior e inferior)

//Cambiar la pareja de locomoción
if (AnimationState != NewAnimationState)
{
    AnimationState = NewAnimationState;
    JumpAnimFinished = false;

    switch (AnimationState)
    {
        case PLAYER_ANIMATION_STATE.IDLE:
            sprite_index = sprPlayerIdleLower;
            MoveUpperSprite = sprPlayerIdleUpper;
            break;

        case PLAYER_ANIMATION_STATE.WALK:
            sprite_index = sprPlayerWalkLower;
            MoveUpperSprite = sprPlayerWalkUpper;
            break;

        case PLAYER_ANIMATION_STATE.RUN:
            sprite_index = sprPlayerRunLower;
            MoveUpperSprite = sprPlayerRunUpper;
            break;

        case PLAYER_ANIMATION_STATE.JUMP_START:
            sprite_index = sprPlayerJumpStartLower;
            MoveUpperSprite = sprPlayerJumpStartUpper;
            break;

        case PLAYER_ANIMATION_STATE.JUMP_RISE:
            sprite_index = sprPlayerJumpRiseLower;
            MoveUpperSprite = sprPlayerJumpRiseUpper;
            break;

        case PLAYER_ANIMATION_STATE.JUMP_APEX:
            sprite_index = sprPlayerJumpApexLower;
            MoveUpperSprite = sprPlayerJumpApexUpper;
            break;

        case PLAYER_ANIMATION_STATE.FALL:
            sprite_index = sprPlayerFallLower;
            MoveUpperSprite = sprPlayerFallUpper;
            break;

        case PLAYER_ANIMATION_STATE.SKID:
            sprite_index = sprPlayerSkidLower;
            MoveUpperSprite = sprPlayerSkidUpper;
            break;
    }

    image_index = 0;
    image_speed = 1;
}

//Mostrar la invulnerabilidad
if (InvulnerabilityTimer > 0)
{
    if ((InvulnerabilityTimer div 4) mod 2 == 0)
    {
        image_alpha = 0.35;
    }
    else
    {
        image_alpha = 1;
    }
}
else
{
    image_alpha = 1;
}


//16. Orientar sprite


image_xscale = Facing;

//Usar el torso de locomoción salvo que una acción lo reemplace
UpperOverrideSprite = -1;
UpperOverrideFrame = 0;

//Mostrar el torso de carga
if (instance_exists(CarriedEnemy))
{
    UpperOverrideSprite = sprPlayerCarryUpper;
    UpperOverrideFrame = 0;
}

//Reemplazar únicamente el torso durante el martillazo
if (ActionState == PLAYER_ACTION_STATE.HAMMER)
{
    UpperOverrideSprite = HammerUpperSprite;
    UpperOverrideFrame = HammerUpperFrame;
}
