/// @description Inicializa el controlador de cámara

//Referencia de la cámara y su objetivo
CameraId = -1;
Target = noone;

//Tamaño lógico de la vista
ViewWidth = 320;
ViewHeight = 180;

//Seguimiento
FollowSpeed = 0.12;
TargetOffsetY = -16;

//Posición interna sin redondear
CameraX = 0;
CameraY = 0;

//Control de inicialización
Initialized = false;

//Centro actual de la cámara
CenterX = 0;
CenterY = 0;

//Zoom base: 1 es normal y un valor mayor acerca la cámara
ZoomCurrent = 1;
ZoomSpeed = 0.08;

//Pulso al recibir daño
PulseTimer = 0;
PulseFrames = 6; //Duracion total del pulso desde que inicia hasta que regresa a su tamaño original
PulseAmount = 0.08; //Porcentaje hasta donde se acerca la cámara

//Enfoque al morir
DeathZoom = 1.5;
DeathZoomSpeed = 0.08;

//Iniciar o reiniciar el pulso de daño
StartPulse = function()
{
    PulseTimer = PulseFrames;
};