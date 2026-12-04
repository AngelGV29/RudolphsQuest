/// @description Define video y entradas independientes de teclado/mouse y mando
enum GAME_ACTION { LEFT, RIGHT, RUN, JUMP, HAMMER, PICKUP, THROW_UP, PAUSE }

function SettingsKeyDefaults()
{
    return [ord("A"), ord("D"), vk_shift, vk_space, -mb_left, -mb_right, ord("W"), vk_escape];
}

function SettingsPadDefaults()
{
    //Correr Y, Saltar B, Martillazo X, Recoger/lanzar A, Pausa Menu
    return [gp_face4, gp_face2, gp_face3, gp_face1, gp_start];
}

//Posición de cada acción en la tabla del mando (-1 si no es configurable)
function SettingsPadIndex(Action)
{
    switch (Action)
    {
        case GAME_ACTION.RUN: return 0;
        case GAME_ACTION.JUMP: return 1;
        case GAME_ACTION.HAMMER: return 2;
        case GAME_ACTION.PICKUP: return 3;
        case GAME_ACTION.PAUSE: return 4;
    }

    return -1;
}
function SettingsKeys()
{
        var Keys = [vk_space, vk_shift, vk_control, vk_alt, vk_enter, vk_tab,
        vk_left, vk_right, vk_up, vk_down, vk_backspace, vk_escape,
        -mb_left, -mb_right, -mb_middle];
    for (var Code = 48; Code <= 57; Code++) array_push(Keys, Code);
    for (var Code = 65; Code <= 90; Code++) array_push(Keys, Code);
    return Keys;
}

function SettingsPadButtons()
{
    return [gp_face1, gp_face2, gp_face3, gp_face4, gp_shoulderl,
        gp_shoulderlb, gp_shoulderr, gp_shoulderrb, gp_start, gp_select, gp_stickl, gp_stickr];
}

function SettingsResolutions()
{
    return [[1280, 720], [1600, 900], [1920, 1080]];
}

function SettingsBindingIndex(Bindings, Code)
{
    for (var Index = 0; Index < array_length(Bindings); Index++)
        if (Bindings[Index] == Code) return Index;
    return -1;
}

function SettingsBindingsValid(Bindings, Choices, Count)
{
    if (!is_array(Bindings) || array_length(Bindings) != Count) return false;
    for (var Index = 0; Index < Count; Index++)
    {
        var Code = Bindings[Index];
        if (!is_real(Code) || SettingsBindingIndex(Choices, Code) < 0
            || SettingsBindingIndex(Bindings, Code) != Index) return false;
    }
    return true;
}

function SettingsInputBoot()
{
    if (variable_global_exists("GameSettings")) return;
    global.GameSettings = {
        Resolution: 2, Fullscreen: false,
        Keys: SettingsKeyDefaults(), Pad: SettingsPadDefaults()
    };
    var Data = SettingsReadFile("settings.json");
    if (!is_struct(Data)) return;
    var Video = Data[$ "Video"];
    if (is_struct(Video))
    {
        var Resolution = Video[$ "Resolution"];
        var Fullscreen = Video[$ "Fullscreen"];
        if (SaveSlotNumber(Resolution, 0) && Resolution < array_length(SettingsResolutions()))
            global.GameSettings.Resolution = Resolution;
        if (is_bool(Fullscreen)) global.GameSettings.Fullscreen = Fullscreen;
    }
    var Keys = Data[$ "Keys"];
    var Pad = Data[$ "Pad"];
    if (SettingsBindingsValid(Keys, SettingsKeys(), 8)) global.GameSettings.Keys = Keys;
    if (SettingsBindingsValid(Pad, SettingsPadButtons(), 5)) global.GameSettings.Pad = Pad;
}

function SettingsWindowSize()
{
    if (window_get_fullscreen()) return;
    var Sizes = SettingsResolutions();
    var Size = Sizes[global.GameSettings.Resolution];
    if (window_get_width() == Size[0] && window_get_height() == Size[1]) return;
    window_set_size(Size[0], Size[1]);
    window_center();
}

function SettingsWindowMode()
{
    if (window_get_fullscreen() != global.GameSettings.Fullscreen)
        window_set_fullscreen(global.GameSettings.Fullscreen);
    if (!global.GameSettings.Fullscreen) SettingsWindowSize();
}

function DebugKeyPressed(Code)
{
    SettingsInputBoot();
    return SettingsBindingIndex(global.GameSettings.Keys, Code) < 0 && keyboard_check_pressed(Code);
}

function SettingsKeyActive(Code, Pressed)
{
    if (Code < 0)
    {
        if (Pressed) return mouse_check_button_pressed(-Code);
        return mouse_check_button(-Code);
    }
    if (Pressed) return keyboard_check_pressed(Code);
    return keyboard_check(Code);
}

function SettingsPadActive(Pad, Code, Pressed)
{
    if (Pressed) return gamepad_button_check_pressed(Pad, Code);
    return gamepad_button_check(Pad, Code);
}

function GameActionActive(Action, Pressed = false)
{
    SettingsInputBoot();
    if (SettingsKeyActive(global.GameSettings.Keys[Action], Pressed)) return true;

    var PadIndex = SettingsPadIndex(Action);

    for (var Pad = 0; Pad < gamepad_get_device_count(); Pad++)
    {
        if (!gamepad_is_connected(Pad)) continue;
        if (Action == GAME_ACTION.LEFT)
        {
            if (gamepad_axis_value(Pad, gp_axislh) < -0.5 || gamepad_button_check(Pad, gp_padl))
                return true;
        }
        else if (Action == GAME_ACTION.RIGHT)
        {
            if (gamepad_axis_value(Pad, gp_axislh) > 0.5 || gamepad_button_check(Pad, gp_padr))
                return true;
        }
        else if (Action == GAME_ACTION.THROW_UP)
        {
            if (gamepad_axis_value(Pad, gp_axislv) < -0.5 || gamepad_button_check(Pad, gp_padu))
                return true;
        }
        else if (PadIndex >= 0 && SettingsPadActive(Pad, global.GameSettings.Pad[PadIndex], Pressed))
            return true;
    }
    return false;
}

function SettingsBindingLabel(Code, IsPad)
{
    if (IsPad)
    {
        var Names = ["A", "B", "X", "Y", "LB", "LT", "RB", "RT", "Menu", "Vista", "LS", "RS"];
        var Index = SettingsBindingIndex(SettingsPadButtons(), Code);
        if (Index >= 0) return Names[Index];
        return "-";
    }
    if (Code == -mb_left) return "Clic izq.";
    if (Code == -mb_right) return "Clic der.";
    if (Code == -mb_middle) return "Clic central";
    switch (Code)
    {
        case vk_space: return "Espacio";
        case vk_shift: return "Shift";
        case vk_control: return "Ctrl";
        case vk_alt: return "Alt";
        case vk_enter: return "Enter";
        case vk_tab: return "Tab";
        case vk_left: return "Flecha izq.";
        case vk_right: return "Flecha der.";
        case vk_up: return "Flecha arriba";
        case vk_down: return "Flecha abajo";
        case vk_backspace: return "Retroceso";
        case vk_escape: return "Esc";
    }
    return chr(Code);
}

/// @description Controla la visibilidad del cursor del mouse
function CursorBoot()
{
    if (variable_global_exists("CursorPadMode")) return;
    global.CursorPadMode = false;
    global.CursorCurrent = cr_default;
    global.CursorLastX = window_mouse_get_x();
    global.CursorLastY = window_mouse_get_y();
}

function CursorApply(Cursor)
{
    CursorBoot();
    if (global.CursorCurrent == Cursor) return;
    window_set_cursor(Cursor);
    global.CursorCurrent = Cursor;
}

function CursorHide()
{
    CursorApply(cr_none);
}

function CursorPadActive()
{
    var Buttons = [gp_face1, gp_face2, gp_face3, gp_face4, gp_shoulderl, gp_shoulderr,
        gp_shoulderlb, gp_shoulderrb, gp_select, gp_start, gp_stickl, gp_stickr,
        gp_padu, gp_padd, gp_padl, gp_padr];
    for (var Pad = 0; Pad < gamepad_get_device_count(); Pad++)
    {
        if (!gamepad_is_connected(Pad)) continue;
        if (abs(gamepad_axis_value(Pad, gp_axislh)) > 0.5
            || abs(gamepad_axis_value(Pad, gp_axislv)) > 0.5) return true;
        for (var Index = 0; Index < array_length(Buttons); Index++)
        {
            if (gamepad_button_check(Pad, Buttons[Index])) return true;
        }
    }
    return false;
}

//En menús: el mando oculta el cursor y el mouse lo devuelve
function CursorMenuUpdate()
{
    CursorBoot();
    var MouseX = window_mouse_get_x();
    var MouseY = window_mouse_get_y();
    var MouseActive = MouseX != global.CursorLastX
        || MouseY != global.CursorLastY
        || mouse_check_button_pressed(mb_any);
    global.CursorLastX = MouseX;
    global.CursorLastY = MouseY;

    if (CursorPadActive()) global.CursorPadMode = true;
    if (MouseActive) global.CursorPadMode = false;

    if (global.CursorPadMode) CursorApply(cr_none);
    else CursorApply(cr_default);
}

/// @description Vibración de los mandos conectados
function RumbleStart(Left, Right, Milliseconds)
{
    global.RumbleEnd = current_time + Milliseconds;

    for (var Pad = 0; Pad < gamepad_get_device_count(); Pad++)
    {
        if (gamepad_is_connected(Pad)) gamepad_set_vibration(Pad, Left, Right);
    }
}

function RumbleStop()
{
    global.RumbleEnd = 0;

    for (var Pad = 0; Pad < gamepad_get_device_count(); Pad++)
    {
        if (gamepad_is_connected(Pad)) gamepad_set_vibration(Pad, 0, 0);
    }
}

function RumbleUpdate()
{
    if (!variable_global_exists("RumbleEnd") || global.RumbleEnd == 0) return;
    if (current_time >= global.RumbleEnd) RumbleStop();
}
