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
    var StepsPerSecond = max(1, game_get_speed(gamespeed_fps));
    Game.FinishSavedLevel(ceil((AttemptSteps + 1) / StepsPerSecond));

    return true;
};
