/// @description Sigue al jugador con zona muerta horizontal, aplica el zoom y limita la cámara

//Buscar nuevamente al jugador si fuera necesario
if (!instance_exists(Target))
{
    Target = instance_find(objPlayer, 0);
}

if (!instance_exists(Target))
{
    exit;
}

//Recuperar la cámara
if (CameraId == -1)
{
    CameraId = view_camera[0];
}

if (CameraId == -1)
{
    exit;
}

var PlayerDead = Target.ActionState == PLAYER_ACTION_STATE.DEAD;

//Zoom base: normal, o enfocado cuando Rudolph muere
var BaseTarget = 1;
var BaseSpeed = ZoomSpeed;

if (PlayerDead)
{
    BaseTarget = PlayerDeathZoom;
    BaseSpeed = PlayerDeathZoomSpeed;
}

ZoomCurrent = lerp(ZoomCurrent, BaseTarget, BaseSpeed);

if (abs(ZoomCurrent - BaseTarget) < 0.001)
{
    ZoomCurrent = BaseTarget;
}

//Pulso al recibir daño: se acerca y regresa suavemente
var PulseFactor = 1;

if (PulseTimer > 0)
{
    PulseTimer -= 1;

    var Progress = 1 - PulseTimer / PulseFrames;
    PulseFactor = 1 + PulseAmount * sin(Progress * pi);
}

//Tamaño actual de la vista, conservando la proporción
var Zoom = ZoomCurrent * PulseFactor;
var CurrentWidth = round(ViewWidth / Zoom);
var CurrentHeight = round(CurrentWidth * ViewHeight / ViewWidth);

camera_set_view_size(CameraId, CurrentWidth, CurrentHeight);

var HalfWidth = CurrentWidth * 0.5;
var HalfHeight = CurrentHeight * 0.5;

//Mantener el centro guardado dentro de los límites con el tamaño actual
CenterX = clamp(CenterX, HalfWidth, max(HalfWidth, room_width - HalfWidth));
CenterY = clamp(CenterY, HalfHeight, max(HalfHeight, room_height - HalfHeight));

//Vertical: sin cambios por ahora
var DesiredY = clamp(
    Target.y + TargetOffsetY,
    HalfHeight,
    max(HalfHeight, room_height - HalfHeight)
);

if (!Initialized)
{
    //Al iniciar, centrar a Rudolph de inmediato
    CenterX = clamp(Target.x, HalfWidth, max(HalfWidth, room_width - HalfWidth));
    CenterY = DesiredY;
    Initialized = true;
}
else
{
    //Al morir, la zona muerta desaparece y la cámara lo vuelve a centrar
    var ZoneX = DeadZoneX;

    if (PlayerDead)
    {
        ZoneX = 0;
    }

    //Mover el centro solo si Rudolph rebasa la zona muerta
    var Offset = Target.x - CenterX;
    var DesiredX = CenterX;

    if (Offset > ZoneX)
    {
        DesiredX = Target.x - ZoneX;
    }
    else if (Offset < -ZoneX)
    {
        DesiredX = Target.x + ZoneX;
    }

    DesiredX = clamp(
        DesiredX,
        HalfWidth,
        max(HalfWidth, room_width - HalfWidth)
    );

    CenterX = lerp(CenterX, DesiredX, FollowSpeedX);
    CenterY = lerp(CenterY, DesiredY, FollowSpeed);
}

//Esquina superior izquierda de la vista, sin salir de la habitación
var ViewX = clamp(CenterX - HalfWidth, 0, max(0, room_width - CurrentWidth));
var ViewY = clamp(CenterY - HalfHeight, 0, max(0, room_height - CurrentHeight));

//Conservar estas variables por compatibilidad
CameraX = ViewX;
CameraY = ViewY;

camera_set_view_pos(
    CameraId,
    round(ViewX),
    round(ViewY)
);

//Evaluar el límite inferior después de mover la cámara
var Level = instance_find(
    objLevelController,
    0
);

if (instance_exists(Level))
{
    Level.CheckVoid(CameraId);
}