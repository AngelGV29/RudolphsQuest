/// @description Inicializa el movimiento básico del jugador
//Límites de velocidad horizontal
MaxWalkSpeed = 1.75;
MaxRunSpeed = 3.5;

//Límite horizontal conservado durante el salto
AirMaxSpeed = MaxWalkSpeed;

//Aceleración, frenado y giro en el suelo
GroundAccel = 0.05;
GroundDecel = 0.2;
GroundTurnAccel = 0.2;

//Aceleración,frenado y gito en el aire
AirAccel = 0.05;
AirDecel = 0.01;
AirTurnAccel = 0.15;

//Impulso de salto, gravedad y límite de caida
JumpSpeed = 4.75;
Gravity = 0.16;
MaxFallSpeed = 5.9;

//Velocidad horizontal y vertical actuales
HSpeed = 0;
VSpeed = 0;

//Fracciones de movimiento pendientes de aplicar
HSubPixel = 0;
VSubPixel = 0;

Facing = 1; //Indica hacia donde está mirando el jugador: -1 izquierda y 1 derecha
HammerFacing = Facing; //Dirección conservada durante el martillazo
ThrowFacing = Facing;
OnGround = false; //Indica si el jugador está en el suelo

//Duración y contador del coyote tume
CoyoteFrames = 6;
CoyoteTimer = 0;

//Duración y contador del buffer de salto
JumpBufferFrames = 6;
JumpBufferTimer = 0;

//Proporción de impulso conservado al interrumpir el salto
JumpCutMultiplier = 0.4;

//Vida
MaxHp = 4;
Hp = MaxHp;
//Escudo temporal del nivel: no se recupera y solo duran un nivel
Shield = 0;
MaxShield = 4;

//Duración del daño
HurtFrames = 18;
HurtTimer = 0;

//Invulnerabilidad después de recibir daño
InvulnerabilityFrames = 90;
InvulnerabilityTimer = 0;

//Retroceso
KnockbackHSpeed = 2;
KnockbackVSpeed = 1.5;

//Vibración del mando al recibir daño (motor grave, motor agudo, milisegundos)
DamageRumbleLeft = 0.35;
DamageRumbleRight = 0.2;
DamageRumbleMs = 200;

//Muerte
DeathFrames = 45;
DeathTimer = 0;
//Evitar resolver una misma muerte más de una vez
DeathResolved = false;
//Control del sonido previo al reinicio
GameOverStarted = false;
PreviousJumpHeld = false;
BounceActive = false;
GameOverSound = -1;
//Animación completa de muerte
DeathSprite = sprPlayerDeadComplete;
DeathAnimationFinished = false;
//Orientación fijada al recibir el golpe letal
DeathFacing = Facing;

//Victoria
VictorySprite = sprPlayerVictoryComplete;
VictorySound = sndLevelGoal;
VictoryHoldFrames = 90; //Tiempo en el último frame (60 = 1 s)
VictoryPhase = PLAYER_VICTORY_PHASE.FALLING;
VictoryTimer = 0;
VictoryFinished = false;

//Duración de las fases del martillazo
HammerStartupFrames = 6;
HammerActiveFrames = 3;
HammerRecoveryFrames = 12;

//Control del martillazo actual
HammerTimer = 0;
HammerAttackId = 0;
HammerActive = false;
//Sonido adicional cuando el martillazo acierta a un enemigo
HammerHitSoundPlayed = false;

//Dimensiones de la hitbox
HammerRange = 24; //Longitud
HammerHeight = 20; //Altura
HammerOffsetY = 0; //Posición del borde inferior respecto a los pies

//Coordenadas actuales de la hitbox
HammerHitLeft = 0;
HammerHitTop = 0;
HammerHitRight = 0;
HammerHitBottom = 0;

//Lista temporal de enemigos alcanzados
HammerHitList = ds_list_create();

//Sprite y fotograma independientes del torso atacante
HammerUpperSprite = sprPlayerHammerUpper;
HammerUpperFrame = 0;

//Enemigo actualmente sujeto
CarriedEnemy = noone;

//Recogida del enemigo
PickupRange = 10;//Alcance para recoger desde los lados
PickupHeight = 8; //Diferencia vertical permitida entre los pies

//Posición visual del enemigo respecto a Rudolph
CarryOffsetX = 6;
CarryOffsetY = -8;

//Lanzamiento del enemigo
ThrowSpeed = 3; //Velocidad base horizontal del lanzamiento
ThrowMoveFactor = 1; //Proporción de movimiento horizontal transferida
ThrowArcSpeed = 5.5; //Impulso vertical del lanzamiento parabólico

//Recuperación después de lanzar un enemigo
ThrowRecoveryFrames = 15;
ThrowRecoveryTimer = 0;

//Volumen del golpe de cabeza contra sólidos comunes
HeadBumpGain = 1;
//Volumen cuando un bloque acepta el golpe y responde por su cuenta (el cero lo silencia)
HeadBumpBlockGain = 0;

//Parte superior correspondiente a la locomoción
MoveUpperSprite = sprPlayerIdleUpper; //Sprite superior que corresponde a la locomoción actual

//Reemplazo visual temporal de la parte superior
UpperOverrideSprite = -1; //Sprite que reemplaza temporalmente al superior; -1 significa que no hay reemplazo
UpperOverrideFrame = 0; //Fotograma del reemplazo superior

//Inicializar la locomoción visible
sprite_index = sprPlayerIdleLower; //Sprite inferior de locomoción
image_index = 0; //Fotograma de locomoción compartido por ambas partes
image_speed = 1;

//Estados lógicos y visual del jugador
ActionState = PLAYER_ACTION_STATE.NORMAL;
AnimationState = PLAYER_ANIMATION_STATE.IDLE;
//Indica que terminó una animación que se reproduce una sola vez
JumpAnimFinished = false;

//Soltar al enemigo sin lanzarlo
DropCarriedEnemy = function()
{
    var Enemy = CarriedEnemy;

    CarriedEnemy = noone;

    if (!instance_exists(Enemy))
    {
        return;
    }

    if (Enemy.Carrier != id)
    {
        return;
    }

    Enemy.ChangeState(ENEMY_STATE.FLATTENED);
};

//Entrar en muerte únicamente cuando ya no queda salud
EvaluateHealth = function()
{
    if (ActionState == PLAYER_ACTION_STATE.DEAD)
    {
        return false;
    }

    if (Hp > 0)
    {
        return false;
    }

    Hp = 0;
    Shield = 0

    ActionState = PLAYER_ACTION_STATE.DEAD;

    DropCarriedEnemy();

    ThrowRecoveryTimer = 0;

    CoyoteTimer = 0;
    JumpBufferTimer = 0;

    HurtTimer = 0;
    InvulnerabilityTimer = 0;

    HammerActive = false;
    HammerTimer = 0;

    UpperOverrideSprite = -1;
    UpperOverrideFrame = 0;

    DeathTimer = DeathFrames;
    DeathResolved = false;

    GameOverStarted = false;
    GameOverSound = -1;

    Facing = DeathFacing;
    image_xscale = DeathFacing;

    image_alpha = 1;

    sprite_index = DeathSprite;
    image_index = 0;
    image_speed = 1;

    DeathAnimationFinished = false;

    return true;
};

//Agotar la salud y detener el movimiento sin aplicar retroceso
DepleteHp = function()
{
    //No modificar una muerte o victoria que ya está en curso
    if (
        ActionState == PLAYER_ACTION_STATE.DEAD
        || ActionState == PLAYER_ACTION_STATE.VICTORY
    )
    {
        return false;
    }

    Hp = 0;

    //Cancelar las velocidades actuales
    HSpeed = 0;
    VSpeed = 0;

    //Descartar también los desplazamientos fraccionales pendientes
    HSubPixel = 0;
    VSubPixel = 0;

    //Conservar la orientación al no existir una dirección de impacto
    DeathFacing = Facing;

    return EvaluateHealth();
};

//Detener el control horizontal y esperar a tocar el suelo
StartVictory = function()
{
    if (
        ActionState == PLAYER_ACTION_STATE.DEAD
        || ActionState == PLAYER_ACTION_STATE.VICTORY
    )
    {
        return false;
    }

    DropCarriedEnemy();

    ActionState = PLAYER_ACTION_STATE.VICTORY;
    VictoryPhase = PLAYER_VICTORY_PHASE.FALLING;
    VictoryTimer = VictoryHoldFrames;
    VictoryFinished = false;

    //Se conserva VSpeed: el impulso y la gravedad siguen su curso
    HSpeed = 0;
    HSubPixel = 0;

    ThrowRecoveryTimer = 0;
    HurtTimer = 0;
    InvulnerabilityTimer = 0;
    image_alpha = 1;

    HammerActive = false;
    HammerTimer = 0;

    CoyoteTimer = 0;
    JumpBufferTimer = 0;

    return true;
};

UpdateVictory = function()
{
    switch (VictoryPhase)
    {
        case PLAYER_VICTORY_PHASE.FALLING:
            if (OnGround && VSpeed >= 0)
            {
                VictoryPhase = PLAYER_VICTORY_PHASE.ANIMATING;

                VSpeed = 0;
                VSubPixel = 0;

                sprite_index = VictorySprite;
                image_index = 0;
                image_speed = 1;
                image_xscale = Facing;

                UpperOverrideSprite = -1;
                UpperOverrideFrame = 0;

                if (VictorySound != -1)
                {
                    audio_play_sound(VictorySound, 1, false);
                }
            }
            break;

        case PLAYER_VICTORY_PHASE.HOLDING:
            VictoryTimer -= 1;

            if (VictoryTimer <= 0 && !VictoryFinished)
            {
                VictoryFinished = true;

                var Level = instance_find(objLevelController, 0);

                if (instance_exists(Level))
                {
                    Level.FinishLevelAfterVictory();
                }
            }
            break;
    }
};

//Aplicar daño de contacto o proyectil con su retroceso habitual
TakeDamage = function(DamageAmount, SourceX)
{
    if (GameplayLocked()) return false;
        
    //Lo ignora si el jugador ya está muerto o ganó el nivel
    if (
        ActionState == PLAYER_ACTION_STATE.DEAD
        || ActionState == PLAYER_ACTION_STATE.VICTORY
    )
    {
        return false;
    }

    if (InvulnerabilityTimer > 0)
    {
        return false;
    }

    DropCarriedEnemy();

    ThrowRecoveryTimer = 0;

    //El escudo absorbe primero; el sobrante daña el HP
    var RemainingDamage = DamageAmount;

    if (Shield > 0)
    {
        var Absorbed = min(Shield, RemainingDamage);

        Shield -= Absorbed;
        RemainingDamage -= Absorbed;
    }

    Hp = max(
        Hp - RemainingDamage,
        0
    );

    var KnockbackDirection = sign(
        x - SourceX
    );

    if (KnockbackDirection == 0)
    {
        KnockbackDirection = -Facing;
    }

    HSpeed =
        KnockbackHSpeed
        * KnockbackDirection;

    VSpeed = -KnockbackVSpeed;

    HSubPixel = 0;
    VSubPixel = 0;

    AirMaxSpeed = max(
        AirMaxSpeed,
        abs(HSpeed)
    );

    OnGround = false;

    CoyoteTimer = 0;
    JumpBufferTimer = 0;

    //Pulso de cámara y vibración suave del mando
    var CameraPulse = instance_find(objCameraController, 0);

    if (instance_exists(CameraPulse))
    {
        CameraPulse.StartPulse();
    }
    
    RumbleStart(DamageRumbleLeft, DamageRumbleRight, DamageRumbleMs);
    
    if (Hp <= 0)
    {
        DeathFacing = -KnockbackDirection;

        EvaluateHealth();
    }
    else
    {
        ActionState = PLAYER_ACTION_STATE.HURT;

        HurtTimer = HurtFrames;
        InvulnerabilityTimer = InvulnerabilityFrames;
    }

    return true;
};

//Recuperar salud y devolver la cantidad realmente recuperada
RecoverHp = function(Amount)
{
    if (ActionState == PLAYER_ACTION_STATE.DEAD)
    {
        return 0;
    }

    var Recovery = max(0, floor(Amount));
    var PreviousHp = Hp;

    Hp = min(
        Hp + Recovery,
        MaxHp
    );

    return Hp - PreviousHp;
};

//Conceder escudo hasta el máximo y devolver lo realmente ganado
AddShield = function(Amount)
{
    if (ActionState == PLAYER_ACTION_STATE.DEAD)
    {
        return 0;
    }

    var Gain = max(0, floor(Amount));
    var PreviousShield = Shield;

    Shield = min(Shield + Gain, MaxShield);

    return Shield - PreviousShield;
};

//Inicia un nuevo martillazo
StartHammerAttack = function()
{
    if (ActionState != PLAYER_ACTION_STATE.NORMAL)
    {
        return false;
    }
    
    //No utilizar el martillo mientras carga un enemigo
    if (instance_exists(CarriedEnemy))
    {
        return false;
    }
    
    audio_play_sound(sndAttackPlayer, 1, false);

    //Guardar la dirección del ataque
    HammerFacing = Facing;
    ActionState = PLAYER_ACTION_STATE.HAMMER;

    HammerTimer = 0;
    HammerActive = false;
    HammerHitSoundPlayed = false;
    HammerUpperFrame = 0;

    HammerAttackId += 1;

    return true;
};

//Calcula la zona de impacto del martillo
UpdateHammerHitbox = function()
{
    HammerHitBottom = bbox_bottom + HammerOffsetY;

    HammerHitTop =
        HammerHitBottom
        - max(1, HammerHeight);

    if (HammerFacing > 0)
    {
        HammerHitLeft = bbox_right - 2;
        HammerHitRight = bbox_right + HammerRange;
    }
    else
    {
        HammerHitLeft = bbox_left - HammerRange;
        HammerHitRight = bbox_left + 2;
    }
};

//Golpea todos los enemigos dentro de la hitbox
PerformHammerHit = function()
{
    ds_list_clear(HammerHitList);

    var HitCount = collision_rectangle_list(
        HammerHitLeft,
        HammerHitTop,
        HammerHitRight,
        HammerHitBottom,
        objEnemy,
        false,
        true,
        HammerHitList,
        false
    );

    for (var i = 0; i < HitCount; i += 1)
    {
        var Enemy = HammerHitList[| i];

        if (instance_exists(Enemy))
        {
            var Accepted = Enemy.ReceiveHammerHit(
                HammerAttackId,
                id
            );

            //Un solo sonido por martillazo, aunque alcance a varios enemigos
            if (Accepted && Enemy.EnemyState == ENEMY_STATE.FLATTENED && !HammerHitSoundPlayed)
            {
                HammerHitSoundPlayed = true;
                audio_play_sound(sndEnemyHitted, 1, false);
            }
        }
    }
    
    //Buscar también bloques alcanzados por el martillo
    ds_list_clear(HammerHitList);
    
    var BlockCount = collision_rectangle_list(
        HammerHitLeft,
        HammerHitTop,
        HammerHitRight,
        HammerHitBottom,
        objBlock,
        false,
        true,
        HammerHitList,
        false
    );
    
    for (
        var BlockIndex = 0;
        BlockIndex < BlockCount;
        BlockIndex += 1
    )
    {
        var Block = HammerHitList[| BlockIndex];
    
        if (instance_exists(Block))
        {
            Block.ReceiveBlockHit(
                id,
                BLOCK_HIT.HAMMER,
                HammerAttackId
            );
        }
    }
};

//Actualiza las fases del martillazo
UpdateHammerAttack = function()
{
    HammerActive = false;

    if (ActionState != PLAYER_ACTION_STATE.HAMMER)
    {
        return;
    }

    HammerTimer += 1;

    var ActiveStart =
        HammerStartupFrames;

    var ActiveEnd =
        HammerStartupFrames
        + HammerActiveFrames;

    var AttackEnd =
        HammerStartupFrames
        + HammerActiveFrames
        + HammerRecoveryFrames;
    
    //Sincronizar el torso con la duración del ataque
    var HammerFrameCount =
        sprite_get_number(HammerUpperSprite);
    
    HammerUpperFrame = min(
        floor(
            (max(HammerTimer - 1, 0) / AttackEnd)
            * HammerFrameCount
        ),
        HammerFrameCount - 1
    );

    //Activar la hitbox
    if (
        HammerTimer > ActiveStart
        && HammerTimer <= ActiveEnd
    )
    {
        HammerActive = true;

        UpdateHammerHitbox();
        PerformHammerHit();
    }

    //Terminar el ataque
    if (HammerTimer >= AttackEnd)
    {
        HammerTimer = 0;
        HammerActive = false;

        ActionState =
            PLAYER_ACTION_STATE.NORMAL;
    }
};

//Recoger el enemigo válido más cercano
TryPickupEnemy = function()
{
    if (ActionState != PLAYER_ACTION_STATE.NORMAL)
    {
        return false;
    }

    if (instance_exists(CarriedEnemy))
    {
        return false;
    }

    CarriedEnemy = noone;

    var BestEnemy = noone;
    var BestDistance = 1000000;

    var EnemyCount = instance_number(objEnemy);

    for (var Index = 0; Index < EnemyCount; Index += 1)
    {
        var Enemy = instance_find(objEnemy, Index);

        if (!instance_exists(Enemy))
        {
            continue;
        }

        if (!Enemy.CanBeCarried || Enemy.Carrier != noone)
        {
            continue;
        }

        var ValidState =
            Enemy.EnemyState == ENEMY_STATE.FLATTENED
            || Enemy.EnemyState == ENEMY_STATE.WAKING;

        if (!ValidState)
        {
            continue;
        }

        //Comprobar el suelo en este momento
        if (!Enemy.HasGround())
        {
            continue;
        }

        var GapX = max(
            0,
            max(
                Enemy.bbox_left - bbox_right,
                bbox_left - Enemy.bbox_right
            )
        );

        var GapY = abs(Enemy.bbox_bottom - bbox_bottom);

        if (GapX > PickupRange || GapY > PickupHeight)
        {
            continue;
        }

        var Distance = abs(Enemy.x - x);

        if (Distance < BestDistance)
        {
            BestDistance = Distance;
            BestEnemy = Enemy;
        }
    }

    if (!instance_exists(BestEnemy))
    {
        return false;
    }

    CarriedEnemy = BestEnemy;
    BestEnemy.Carrier = id;

    BestEnemy.ChangeState(ENEMY_STATE.CARRIED);

    return true;
};

//Lanzar el enemigo sujeto
TryThrowEnemy = function(UseArc)
{
    if (ActionState != PLAYER_ACTION_STATE.NORMAL)
    {
        return false;
    }

    var Enemy = CarriedEnemy;

    if (!instance_exists(Enemy))
    {
        CarriedEnemy = noone;
        return false;
    }

    if (Enemy.Carrier != id)
    {
        CarriedEnemy = noone;
        return false;
    }

    //Actualizar la posición de salida
    Enemy.x = round(
        x + CarryOffsetX * Facing
    );

    Enemy.y = round(
        y + CarryOffsetY
    );

    //Transferir solo el movimiento favorable
    var ForwardSpeed = max(
        HSpeed * Facing,
        0
    );

    var LaunchSpeed =
        ThrowSpeed
        + ForwardSpeed * ThrowMoveFactor;

    //Romper el vínculo sin utilizar DetachCarrier
    CarriedEnemy = noone;
    Enemy.Carrier = noone;

    Enemy.ThrowOwner = id;

    if (UseArc)
    {
        Enemy.ThrowMode = THROW_MODE.ARC;
    }
    else
    {
        Enemy.ThrowMode = THROW_MODE.HORIZONTAL;
    }

    Enemy.ChangeState(ENEMY_STATE.THROWN);

    Enemy.Facing = Facing;
    

    if (UseArc)
    {
        Enemy.HSpeed = (LaunchSpeed * 0.9) * Facing;
        Enemy.VSpeed = -ThrowArcSpeed;
    }
    else
    {
        Enemy.HSpeed = LaunchSpeed * Facing;
        Enemy.VSpeed = 0;
    }

    Enemy.HSubPixel = 0;
    Enemy.VSubPixel = 0;
    Enemy.OnGround = false;

    //Guardar la orientación del lanzamiento
    ThrowFacing = Facing;
    
    //Iniciar la recuperación del lanzamiento
    ThrowRecoveryTimer = ThrowRecoveryFrames;
    ActionState = PLAYER_ACTION_STATE.THROWING;
    
    return true;
};
