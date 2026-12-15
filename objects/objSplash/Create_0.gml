//Aplicar ya la resolución y el modo de ventana guardados
SettingsInputBoot();
SettingsWindowMode();
display_set_gui_size(640, 360);

LogoSprite = sprSplashLogo;
LogoSound = sndStartGame;

HoldFrames = 150;   //Tiempo visible tras abrirse la pantalla (60 = 1 s)
SkipFrames = 30;    //Tiempo mínimo antes de poder saltarlo
Timer = 0;
SoundVoice = -1;
SoundStarted = false;
Leaving = false;