//El sonido arranca junto con la entrada
if (!SoundStarted)
{
    SoundStarted = true;

    if (LogoSound != -1)
    {
        SoundVoice = audio_play_sound(LogoSound, 1, false);
    }
}

//Esperar a que termine la transición de entrada
if (TransitionBusy() || Leaving) exit;

Timer += 1;

var SoundDone = SoundVoice == -1 || !audio_is_playing(SoundVoice);
var Skip = false;

if (Timer > SkipFrames)
{
    Skip = keyboard_check_pressed(vk_anykey) || mouse_check_button_pressed(mb_any);

    for (var Pad = 0; Pad < gamepad_get_device_count() && !Skip; Pad++)
    {
        if (gamepad_is_connected(Pad) && gamepad_button_check_pressed(Pad, gp_face1)) Skip = true;
    }
}

if ((Timer >= HoldFrames && SoundDone) || Skip)
{
    Leaving = true;
    TransitionGoto(rmMainMenu);
}