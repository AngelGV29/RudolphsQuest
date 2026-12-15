/// @description Inicializa el controlador de cámara

//Referencia de la cámara y su objetivo
CameraId = -1;
Target = noone;

//Tamaño lógico de la vista
ViewWidth = 352;
ViewHeight = 198;

//Zona muerta horizontal alrededor del centro de la cámara (en píxeles)
DeadZoneX = 64;

//Suavizado horizontal (1 = sin retraso)
FollowSpeedX = 1;

//Seguimiento
FollowSpeed = 0.05;
TargetOffsetY = -16;

//Posición interna sin redondear
CameraX = 0;
CameraY = 0;

//Control de inicialización
Initialized = false;

//Centro actual de la cámara
CenterX = 0;
CenterY = 0;

//Última zona de control encontrada (para conservarla si no hay otra)
LastZoneBottomY = undefined;

//Si es true, sin zona debajo se conserva la última; si es false, se usa el borde inferior de la room
HoldLastZone = false;

//Zoom base: 1 es normal y un valor mayor acerca la cámara
ZoomCurrent = 1;
ZoomSpeed = 0.08;

//Pulso al recibir daño
PulseTimer = 0;
PulseFrames = 6; //Duracion total del pulso desde que inicia hasta que regresa a su tamaño original
PulseAmount = 0.08; //Porcentaje hasta donde se acerca la cámara

//Enfoque al morir
PlayerDeathZoom = 1.5;
PlayerDeathZoomSpeed = 0.08;

//Iniciar o reiniciar el pulso de daño
StartPulse = function()
{
    PulseTimer = PulseFrames;
};

//Desplazamiento vertical automático (nivel 3)
if (!variable_instance_exists(id, "AutoScrollEnabled")) AutoScrollEnabled = false;
if (!variable_instance_exists(id, "AutoScrollMaxSpeed")) AutoScrollMaxSpeed = 0.5; //px por paso
if (!variable_instance_exists(id, "AutoScrollAccel")) AutoScrollAccel = 0.005; //px por paso al cuadrado
if (!variable_instance_exists(id, "AutoScrollDelayFrames")) AutoScrollDelayFrames = 60; //pasos de espera antes de empezar
if (!variable_instance_exists(id, "ClampPlayerToView")) ClampPlayerToView = false; //Impide que el jugador salga de los bordes horizontales de la vista
AutoScrollSpeed = 0;
AutoScrollDelayTimer = AutoScrollDelayFrames;

//Borde superior de la vista base; empieza abajo y baja hasta 0
AutoScrollTopY = max(0, room_height - ViewHeight);