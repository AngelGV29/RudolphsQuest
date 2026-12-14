/// @description Navega solo por los controles habilitados del panel activo
CursorMenuUpdate();
if (ExitDelay >= 0)
{
    ExitDelay -= delta_time / 1000000;
    if (ExitDelay <= 0) game_end();
    exit;
}
if (SettingsResizeSteps > 0)
{
    SettingsResizeSteps--;
    if (SettingsResizeSteps == 0) SettingsWindowSize();
}
if (SettingsSoundsDirty && SettingsAudioDrag < 0)
{
    SettingsSoundDelay -= delta_time / 1000000;
    if (SettingsSoundDelay <= 0) PersistSettings();
}
if (Panel == MENU_PANEL.SETTINGS && CaptureAction >= 0)
{
    UpdateBindingCapture();
    exit;
}

var NavLeft = keyboard_check(vk_left);
var NavRight = keyboard_check(vk_right);
var NavUp = keyboard_check(vk_up);
var NavDown = keyboard_check(vk_down);
var Accept = keyboard_check_pressed(vk_enter);
var Back = keyboard_check_pressed(vk_escape);
var Bumper = 0;

for (var Pad = 0; Pad < gamepad_get_device_count(); Pad++)
{
    if (!gamepad_is_connected(Pad)) continue;
    var AxisX = gamepad_axis_value(Pad, gp_axislh);
    var AxisY = gamepad_axis_value(Pad, gp_axislv);
    NavLeft = NavLeft || AxisX < -0.5 || gamepad_button_check(Pad, gp_padl);
    NavRight = NavRight || AxisX > 0.5 || gamepad_button_check(Pad, gp_padr);
    NavUp = NavUp || AxisY < -0.5 || gamepad_button_check(Pad, gp_padu);
    NavDown = NavDown || AxisY > 0.5 || gamepad_button_check(Pad, gp_padd);
    Accept = Accept || gamepad_button_check_pressed(Pad, gp_face1);
    Back = Back || gamepad_button_check_pressed(Pad, gp_face2);
    if (gamepad_button_check_pressed(Pad, gp_shoulderl)) Bumper -= 1;
    if (gamepad_button_check_pressed(Pad, gp_shoulderr)) Bumper += 1;
}
if (Bumper != 0 && BumperNavigate(sign(Bumper))) exit;

var Buttons = GetButtons();
var Count = array_length(Buttons);
var DX = NavRight - NavLeft;
var DY = 0;
if (DX == 0) DY = NavDown - NavUp;
var Direction = DX;
if (DX == 0) Direction = DY * 2;
if (Direction != 0)
{
    RepeatDelay -= delta_time / 1000000;
    if (Direction != LastDirection || RepeatDelay <= 0)
    {
        var IsSlider = Panel == MENU_PANEL.SETTINGS && SettingsTab == 0 && !SettingsPicker && Focus >= 7;
        if (IsSlider && DX != 0)
        {
            var Volume = global.AudioSettings.Effects;
            if (Focus == 8) Volume = global.AudioSettings.Music;
            ChangeSettingsVolume(Focus, Volume + DX * 5);
        }
        else if (Panel == MENU_PANEL.SETTINGS && !SettingsPicker && DY != 0)
        {
            Focus = SettingsVerticalFocus(Focus, DY, Count);
        }
        else
        {
            var Current = Buttons[Focus];
            var Best = Focus;
            var BestCost = 1000000;
            for (var Index = 0; Index < Count; Index++)
            {
                var Candidate = Buttons[Index];
                if (!Candidate.Enabled) continue;
                var GapX = (Candidate.Left + Candidate.Right - Current.Left - Current.Right) * 0.5;
                var GapY = (Candidate.Top + Candidate.Bottom - Current.Top - Current.Bottom) * 0.5;
                var Forward = GapX * DX + GapY * DY;
                var Across = abs(GapX);
                if (DX != 0) Across = abs(GapY);
                var Cost = Forward + Across * 3;
                if (Forward > 0 && Cost < BestCost)
                {
                    Best = Index;
                    BestCost = Cost;
                }
            }
            Focus = Best;
        }
        RepeatDelay = 0.14;
        if (Direction != LastDirection) RepeatDelay = 0.36;
    }
}
LastDirection = Direction;

var MouseX = device_mouse_x_to_gui(0);
var MouseY = device_mouse_y_to_gui(0);
var Moved = MouseX != PreviousMouseX || MouseY != PreviousMouseY;
PreviousMouseX = MouseX;
PreviousMouseY = MouseY;
var Click = mouse_check_button_pressed(mb_left);
if (SettingsAudioDrag >= 0)
{
    if (mouse_check_button(mb_left) && !Back)
    {
        ChangeSettingsVolume(SettingsAudioDrag, (MouseX - 289) * 100 / 148);
        exit;
    }
    SettingsAudioDrag = -1;
    if (SettingsSoundsDirty) PersistSettings();
}
var Hit = -1;
if (Moved || Click)
{
    for (var Index = 0; Index < Count; Index++)
    {
        var Button = Buttons[Index];
        if (Button.Enabled && point_in_rectangle(MouseX, MouseY, Button.Left, Button.Top, Button.Right, Button.Bottom))
        {
            Hit = Index;
            Focus = Index;
            break;
        }
    }
}

if (Back)
{
    if (Panel == MENU_PANEL.SETTINGS && SettingsPicker)
    {
        MenuSound(true);
        SettingsPicker = false;
        Focus = 5;
        exit;
    }
    if (Panel == MENU_PANEL.GAME_OVER) exit;
    if (Panel == MENU_PANEL.VICTORY)
    {
        Focus = 0;
        Activate(true);
    }
    else if (Panel != MENU_PANEL.BASE)
    {
        MenuSound(true);
        ClosePanel();
    }
    else if (OnMainMenu)
    {
        MenuSound(true);
        Ask("Salir del juego", "¿Quieres cerrar Rudolph's Quest?", ExitAfterSound);
    }
    else
    {
        Focus = 0;
        Activate(true);
    }
    exit;
}
if (Panel == MENU_PANEL.SETTINGS && SettingsTab == 0 && !SettingsPicker && Click && Hit >= 7)
{
    SettingsAudioDrag = Hit;
    ChangeSettingsVolume(Hit, (MouseX - 289) * 100 / 148);
    exit;
}
if ((Accept && Buttons[Focus].Enabled) || (Click && Hit != -1)) Activate();
