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

//Vertical: la cámara se coloca según la zona de control que Rudolph tiene debajo
var FeetY = Target.bbox_bottom;
var BodyLeft = Target.bbox_left;
var BodyRight = Target.bbox_right;

var BestZone = noone;
var BestGap = 100000000;

with (objCameraZone)
{
    var SameColumn = bbox_right > BodyLeft && bbox_left < BodyRight;
    var Gap = bbox_top - FeetY;

    //Solo cuentan las zonas completamente por debajo de los pies
    if (SameColumn && Gap >= 0 && Gap < BestGap)
    {
        BestGap = Gap;
        BestZone = id;
    }
}

//Por defecto, el borde inferior de la vista queda en el borde inferior de la room
var ViewBottomY = room_height;

if (instance_exists(BestZone))
{
    ViewBottomY = BestZone.bbox_bottom;
    LastZoneBottomY = ViewBottomY;
}
else if (HoldLastZone && !is_undefined(LastZoneBottomY))
{
    ViewBottomY = LastZoneBottomY;
}

var DesiredY = ViewBottomY - ViewHeight * 0.5;

//Desplazamiento vertical automático: la cámara sube sola hasta el borde superior de la room
if (AutoScrollEnabled && !PlayerDead)
{
    if (GameplayLocked())
    {
        //Esperar a que termine la transición de entrada
    }
    else if (AutoScrollDelayTimer > 0)
    {
        AutoScrollDelayTimer -= 1;
    }
    else if (AutoScrollTopY > 0)
    {
        AutoScrollSpeed = min(AutoScrollSpeed + AutoScrollAccel, AutoScrollMaxSpeed);
        AutoScrollTopY = max(0, AutoScrollTopY - AutoScrollSpeed);

        if (AutoScrollTopY <= 0)
        {
            AutoScrollSpeed = 0;
        }
    }

    DesiredY = AutoScrollTopY + ViewHeight * 0.5;
}

//Al morir con cámara automática, la vista no puede bajar más allá del punto donde se congeló
if (PlayerDead && AutoScrollEnabled)
{
    var FrozenBottomY = AutoScrollTopY + ViewHeight;

    DesiredY = min(DesiredY, FrozenBottomY - HalfHeight);
}

DesiredY = clamp(
    DesiredY,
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
    if (AutoScrollEnabled && !PlayerDead)
    {
        CenterY = DesiredY;
    }
    else
    {
        CenterY = lerp(CenterY, DesiredY, FollowSpeed);
    }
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
    Level.CheckVoid();
}