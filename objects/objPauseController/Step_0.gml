/// @description Lee entradas de pausa sin pasarlas al nivel congelado
if (State == PAUSE_STATE.RUNNING) CursorHide();
else CursorMenuUpdate();
var Toggle = GameActionActive(GAME_ACTION.PAUSE, true);
if (State == PAUSE_STATE.RUNNING)
{
    if (Toggle && CanPause())
    {
        State = PAUSE_STATE.REQUESTED;
        PauseSound();
    }
    exit;
}
if (State == PAUSE_STATE.REQUESTED || Queued != PAUSE_ACTION.NONE) exit;

if (AudioDirty && AudioSaveDelay >= 0)
{
    AudioSaveDelay -= delta_time / 1000000;
    if (AudioSaveDelay <= 0) FlushAudio();
}

var NavUp = keyboard_check(vk_up);
var NavDown = keyboard_check(vk_down);
var NavLeft = keyboard_check(vk_left);
var NavRight = keyboard_check(vk_right);
var Accept = keyboard_check_pressed(vk_enter);
var Back = keyboard_check_pressed(vk_escape);
var Bumper = 0;
for (var Pad = 0; Pad < gamepad_get_device_count(); Pad++)
{
    if (!gamepad_is_connected(Pad)) continue;
    var XAxis = gamepad_axis_value(Pad, gp_axislh);
    var YAxis = gamepad_axis_value(Pad, gp_axislv);
    NavUp = NavUp || YAxis < -0.5 || gamepad_button_check(Pad, gp_padu);
    NavDown = NavDown || YAxis > 0.5 || gamepad_button_check(Pad, gp_padd);
    NavLeft = NavLeft || XAxis < -0.5 || gamepad_button_check(Pad, gp_padl);
    NavRight = NavRight || XAxis > 0.5 || gamepad_button_check(Pad, gp_padr);
    Accept = Accept || gamepad_button_check_pressed(Pad, gp_face1);
    Back = Back || gamepad_button_check_pressed(Pad, gp_face2);
    if (gamepad_button_check_pressed(Pad, gp_shoulderl)) Bumper -= 1;
    if (gamepad_button_check_pressed(Pad, gp_shoulderr)) Bumper += 1;
}
if (State == PAUSE_STATE.CONFIRM && Bumper != 0)
{
    ConfirmFocus = (ConfirmFocus + sign(Bumper) + 2) mod 2;
    exit;
}

if (Toggle || Back)
{
    if (State == PAUSE_STATE.CONFIRM)
    {
        MenuSound(true);
        State = PAUSE_STATE.OPEN;
    }
    else
    {
        PauseSound();
        Queued = PAUSE_ACTION.RESUME;
    }
    exit;
}

var Horizontal = NavRight - NavLeft;
var Vertical = NavDown - NavUp;
var Direction = Horizontal;
if (State == PAUSE_STATE.OPEN && Vertical != 0) Direction = Vertical * 2;
if (Direction != 0)
{
    RepeatTime -= delta_time / 1000000;
    if (Direction != LastDirection || RepeatTime <= 0)
    {
        if (State == PAUSE_STATE.CONFIRM)
            ConfirmFocus = clamp(ConfirmFocus + Horizontal, 0, 1);
        else if (Vertical != 0)
            Focus = clamp(Focus + Vertical, 0, 5);
        else if (Focus == 3)
            SetVolume(3, global.AudioSettings.Effects + Horizontal * 5);
        else if (Focus == 4)
            SetVolume(4, global.AudioSettings.Music + Horizontal * 5);
        RepeatTime = 0.10;
        if (Direction != LastDirection) RepeatTime = 0.30;
    }
}
LastDirection = Direction;

var MouseX = device_mouse_x_to_gui(0) * 640 / max(1, display_get_gui_width());
var MouseY = device_mouse_y_to_gui(0) * 360 / max(1, display_get_gui_height());
var Moved = MouseX != PreviousMouseX || MouseY != PreviousMouseY;
PreviousMouseX = MouseX;
PreviousMouseY = MouseY;
var Click = mouse_check_button_pressed(mb_left);
var Hit = -1;
if (Drag != -1)
{
    if (mouse_check_button(mb_left))
    {
        SetVolume(Drag, (MouseX - TrackLeft) * 100 / (TrackRight - TrackLeft));
        exit;
    }
    Drag = -1;
}
if (Moved || Click)
{
    var VisibleRows = Rows;
    if (State == PAUSE_STATE.CONFIRM) VisibleRows = ConfirmRows;
    for (var Index = 0; Index < array_length(VisibleRows); Index++)
    {
        var Row = VisibleRows[Index];
        if (!point_in_rectangle(MouseX, MouseY, Row.Left, Row.Top, Row.Right, Row.Bottom)) continue;
        Hit = Index;
        if (State == PAUSE_STATE.CONFIRM) ConfirmFocus = Index;
        else Focus = Index;
        break;
    }
}

if (State == PAUSE_STATE.CONFIRM)
{
    if (Accept || (Click && Hit != -1))
    {
        MenuSound(ConfirmFocus == 1);
        if (ConfirmFocus == 0) Queued = ConfirmAction;
        else State = PAUSE_STATE.OPEN;
    }
    exit;
}

if (Click && (Hit == 3 || Hit == 4) && MouseX >= TrackLeft - 5 && MouseX <= TrackRight + 5)
{
    Drag = Hit;
    SetVolume(Drag, (MouseX - TrackLeft) * 100 / (TrackRight - TrackLeft));
    exit;
}
if (Accept || (Click && Hit != -1)) ActivatePauseRow();
