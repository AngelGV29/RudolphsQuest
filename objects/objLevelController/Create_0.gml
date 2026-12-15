/// @description Inicializa las reglas del intento actual

if (instance_number(objLevelController) > 1)
{
    instance_destroy();
    exit;
}

//Respaldos para propiedades del editor
if (!variable_instance_exists(id, "TimeLimitSeconds"))
{
    TimeLimitSeconds = 300;
}

if (!variable_instance_exists(id, "TimerEnabled"))
{
    TimerEnabled = true;
}

if (!variable_instance_exists(id, "VoidDeathEnabled"))
{
    VoidDeathEnabled = true;
}

if (!variable_instance_exists(id, "VoidMargin"))
{
    VoidMargin = 40;
}

//Coordenada Y a partir de la cual se muere (-1 = borde inferior de la habitación)
if (!variable_instance_exists(id, "VoidY"))
{
    VoidY = -1;
}

//Temporizador en segundos enteros
TimeSeconds = max(
    0,
    floor(TimeLimitSeconds)
);

TimerSteps = 0;
AttemptSteps = 0;
TimerRunning = TimerEnabled;

//Resultado del nivel
LevelCompleted = false;

TimeBonusPerSecond = 25;
TimeBonusSeconds = 0;
TimeBonusPoints = 0;

CompletedElapsedSeconds = 0;

//Limpieza al tocar la meta
LevelEndClearRadius = 352; //Distancia desde Rudolph
LevelEndClearPoints = 100;
LevelEndClearSprite = sprLevelEndVanish;
LevelEndClearFrames = 18;
LevelEndClearSound = sndEnemyImpact;
LevelEndClearSoundGain = 1;
LevelEndClearMaxSounds = 4; //Máximo de reproducciones por limpieza
LevelEndSoundsPlayed = 0;

//Comprobar el límite de vacío del nivel
CheckVoid = function()
{
    if (!VoidDeathEnabled || LevelCompleted)
    {
        return;
    }

    var Player = instance_find(objPlayer, 0);

    if (!instance_exists(Player))
    {
        return;
    }

    if (Player.ActionState == PLAYER_ACTION_STATE.DEAD)
    {
        TimerRunning = false;
        return;
    }

    //Coordenada propia del nivel o borde inferior de la habitación
    var VoidLimit = room_height;
    
    //Con cámara automática, el límite es el borde inferior de la vista
    var CameraRef = instance_find(objCameraController, 0);

    if (instance_exists(CameraRef) && CameraRef.AutoScrollEnabled)
    {
        VoidLimit = CameraRef.AutoScrollTopY + CameraRef.ViewHeight;
    }

    if (VoidY >= 0)
    {
        VoidLimit = VoidY;
    }

    //Debe quedar completamente por debajo del límite más el margen
    if (Player.bbox_top > VoidLimit + max(0, VoidMargin))
    {
        Player.DepleteHp();

        TimerRunning = false;
    }
};

//Efecto de desaparición y puntaje en una posición
SpawnLevelEndEffect = function(EffectX, EffectY)
{
    if (LevelEndClearSprite != -1)
    {
        var Vanish = instance_create_layer(EffectX, EffectY, "Effects", objEnemyDefeatEffect);

        Vanish.sprite_index = LevelEndClearSprite;
        Vanish.DurationFrames = LevelEndClearFrames;
        Vanish.image_index = 0;
        Vanish.image_speed = 0;
        Vanish.image_xscale = 1;
        Vanish.image_yscale = 1;
        Vanish.image_alpha = 1;
        Vanish.image_blend = c_white;
    }
    
    var Points = instance_create_layer(EffectX, EffectY - 8, "Effects", objPickupTextEffect);

    Points.EffectText = "+" + string(LevelEndClearPoints) + "pt";
    Points.EffectColor = c_white;
    
    //Un sonido por objeto, con un máximo por limpieza
    if (LevelEndSoundsPlayed < LevelEndClearMaxSounds)
    {
        audio_play_sound(LevelEndClearSound, 1, false, LevelEndClearSoundGain);
        LevelEndSoundsPlayed += 1;
    }
};

//Eliminar enemigos y recogibles con físicas cercanos a Rudolph
ClearObjectsAtLevelEnd = function(Player)
{
    LevelEndSoundsPlayed = 0;
    var Game = instance_find(objGame, 0);
    var Enemies = [];
    var Pickups = [];

    var EnemyCount = instance_number(objEnemy);

    for (var Index = 0; Index < EnemyCount; Index += 1)
    {
        var Enemy = instance_find(objEnemy, Index);

        if (!instance_exists(Enemy) || Enemy.RemovedFromLevel)
        {
            continue;
        }

        if (point_distance(Enemy.x, Enemy.y, Player.x, Player.y) <= LevelEndClearRadius)
        {
            array_push(Enemies, Enemy);
        }
    }

    var PickupCount = instance_number(objPickupPhysical);

    for (var Index = 0; Index < PickupCount; Index += 1)
    {
        var Pickup = instance_find(objPickupPhysical, Index);

        if (!instance_exists(Pickup) || Pickup.Collected)
        {
            continue;
        }

        if (point_distance(Pickup.x, Pickup.y, Player.x, Player.y) <= LevelEndClearRadius)
        {
            array_push(Pickups, Pickup);
        }
    }

    var Cleared = 0;

    for (var Index = 0; Index < array_length(Enemies); Index += 1)
    {
        var Target = Enemies[Index];

        if (!instance_exists(Target))
        {
            continue;
        }

        var TargetX = (Target.bbox_left + Target.bbox_right) * 0.5;
        var TargetY = (Target.bbox_top + Target.bbox_bottom) * 0.5;

        if (Target.RemoveByLevelEnd())
        {
            SpawnLevelEndEffect(TargetX, TargetY);
            Cleared += 1;
        }
    }

    for (var Index = 0; Index < array_length(Pickups); Index += 1)
    {
        var Target = Pickups[Index];

        if (!instance_exists(Target))
        {
            continue;
        }

        var TargetX = (Target.bbox_left + Target.bbox_right) * 0.5;
        var TargetY = (Target.bbox_top + Target.bbox_bottom) * 0.5;

        //Evitar que se recoja en el mismo cuadro
        Target.Collected = true;
        with (Target)
        {
            instance_destroy();
        }

        SpawnLevelEndEffect(TargetX, TargetY);
        Cleared += 1;
    }

    if (Cleared > 0 && instance_exists(Game))
    {
        Game.AddScore(Cleared * LevelEndClearPoints);
    }
};


//Registrar una victoria y conceder su bonificación una sola vez
CompleteLevel = function()
{
    if (LevelCompleted)
    {
        return false;
    }

    var Player = instance_find(objPlayer, 0);

    if (!instance_exists(Player))
    {
        return false;
    }

    if (
        Player.Hp <= 0
        || Player.ActionState == PLAYER_ACTION_STATE.DEAD
    )
    {
        return false;
    }

    if (TimerEnabled && TimeSeconds <= 0)
    {
        return false;
    }

    var Game = instance_find(objGame, 0);

    if (!instance_exists(Game))
    {
        return false;
    }

    LevelCompleted = true;
    TimerRunning = false;

    TimeBonusSeconds = 0;

    if (TimerEnabled)
    {
        TimeBonusSeconds = TimeSeconds;
    }

    TimeBonusPoints =
        TimeBonusSeconds
        * TimeBonusPerSecond;

     Game.AddScore(TimeBonusPoints);

    //Guardar el tiempo del intento: el cambio de room espera a la animación
    var StepsPerSecond = max(1, game_get_speed(gamespeed_fps));
    CompletedElapsedSeconds = ceil((AttemptSteps + 1) / StepsPerSecond);

    //La música del nivel se detiene al tocar la meta
    MusicStop(300);

    Player.StartVictory();
    ClearObjectsAtLevelEnd(Player);

    return true;
};

//Continuar el flujo normal una vez terminada la animación de victoria
FinishLevelAfterVictory = function()
{
    var Game = instance_find(objGame, 0);

    if (!instance_exists(Game))
    {
        return false;
    }

    //Rooms de prueba sin nivel gestionado: reiniciar en lugar de quedarse congelado
    if (!Game.ManagedLevel)
    {
        TransitionRestart();
        return true;
    }

    Game.FinishSavedLevel(CompletedElapsedSeconds);

    return true;
};