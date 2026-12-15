/// @description Configura el menú de pausa y su interfaz
enum PAUSE_STATE { RUNNING, REQUESTED, OPEN, CONFIRM }
enum PAUSE_ACTION { NONE, RESUME, RESTART, LEAVE }

State = PAUSE_STATE.RUNNING;
Queued = PAUSE_ACTION.NONE;
ConfirmAction = PAUSE_ACTION.NONE;
FrozenFrame = -1;
FrozenInstances = [];
Focus = 0;
ConfirmFocus = 1;
Drag = -1;
PreviousMouseX = 0;
PreviousMouseY = 0;
LastDirection = 0;
RepeatTime = 0;
AudioDirty = false;
AudioSaveDelay = 0;
AudioSaveError = false;

MakePauseRow = function(Label, L, T, R, B)
{
    return { Label: Label, Left: L, Top: T, Right: R, Bottom: B };
};
Rows = [
    MakePauseRow("Continuar", 190, 67, 450, 96),
    MakePauseRow("Reiniciar nivel", 190, 102, 450, 131),
    MakePauseRow("Salir del nivel", 190, 137, 450, 166),
    MakePauseRow("Efectos", 182, 207, 458, 233),
    MakePauseRow("Banda sonora", 182, 239, 458, 265),
    MakePauseRow("Restablecer audio", 190, 278, 450, 307)
];
ConfirmRows = [
    MakePauseRow("Aceptar", 160, 201, 309, 234),
    MakePauseRow("Cancelar", 331, 201, 480, 234)
];
TrackLeft = 282;
TrackRight = 415;

CanPause = function()
{
    var Player = instance_find(objPlayer, 0);
    var Level = instance_find(objLevelController, 0);
    return instance_exists(Player) && Player.ActionState != PLAYER_ACTION_STATE.DEAD
        && Player.Hp > 0 && instance_exists(Level) && !Level.LevelCompleted && !TransitionBusy();
};

//Sonido al pausar y al reanudar
PauseSound = function()
{
    audio_play_sound(sndPause, 10, false);
};

SetVolume = function(Index, Value)
{
    var Volume = round(clamp(Value, 0, 100));
    if (Index == 3)
    {
        if (global.AudioSettings.Effects == Volume) return;
        global.AudioSettings.Effects = Volume;
    }
    else
    {
        if (global.AudioSettings.Music == Volume) return;
        global.AudioSettings.Music = Volume;
    }
    SettingsAudioApply();
    AudioDirty = true;
    AudioSaveDelay = 0.5;
    AudioSaveError = false;
};

FlushAudio = function()
{
    if (!AudioDirty) return;
    AudioSaveError = !SettingsAudioSave();
    AudioDirty = AudioSaveError;
    AudioSaveDelay = -1;
};

ActivatePauseRow = function()
{
    if (Focus == 3 || Focus == 4) return;
    if (Focus == 0) PauseSound();
    else MenuSound();
    switch (Focus)
    {
        case 0:
            Queued = PAUSE_ACTION.RESUME;
            break;
        case 1:
        case 2:
            ConfirmAction = PAUSE_ACTION.RESTART;
            if (Focus == 2) ConfirmAction = PAUSE_ACTION.LEAVE;
            ConfirmFocus = 1;
            State = PAUSE_STATE.CONFIRM;
            Drag = -1;
            break;
        case 5:
            SetVolume(3, 100);
            SetVolume(4, 100);
            if (AudioSaveError) FlushAudio();
            break;
    }
};

PauseBox = function(Row, Selected)
{
    draw_set_color(#64718a);
    if (Selected) draw_set_color(#f6ce75);
    draw_rectangle(Row.Left, Row.Top, Row.Right, Row.Bottom, false);
    draw_set_color(#222f46);
    if (Selected) draw_set_color(#533f37);
    draw_rectangle(Row.Left + 2, Row.Top + 2, Row.Right - 2, Row.Bottom - 2, false);
};

PauseButton = function(Row, Selected)
{
    PauseBox(Row, Selected);
    draw_set_color(c_white);
    MenuText((Row.Left + Row.Right) * 0.5, (Row.Top + Row.Bottom) * 0.5,
        Row.Label, Row.Right - Row.Left - 14, Row.Bottom - Row.Top - 6);
};

PauseSlider = function(Row, Volume, Selected)
{
    PauseBox(Row, Selected);
    var CenterY = (Row.Top + Row.Bottom) * 0.5;
    var ThumbX = TrackLeft + (TrackRight - TrackLeft) * Volume / 100;
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    MenuText(Row.Left + 10, CenterY, Row.Label, TrackLeft - Row.Left - 18);
    draw_set_halign(fa_right);
    MenuText(Row.Right - 7, CenterY, string(Volume) + "%", Row.Right - TrackRight - 13);
    draw_set_halign(fa_center);
    draw_set_color(#0c1322);
    draw_rectangle(TrackLeft, CenterY - 3, TrackRight, CenterY + 3, false);
    draw_set_color(#8dc9a0);
    draw_rectangle(TrackLeft, CenterY - 3, ThumbX, CenterY + 3, false);
    draw_set_color(#f6ce75);
    draw_rectangle(ThumbX - 2, CenterY - 7, ThumbX + 2, CenterY + 7, false);
};
