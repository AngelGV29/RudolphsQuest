/// @description Define video y entradas independientes de teclado/mouse y mando
enum GAME_ACTION { LEFT, RIGHT, RUN, JUMP, HAMMER, PICKUP, THROW_UP, PAUSE }

function SettingsKeyDefaults()
{
    return [ord("A"), ord("D"), vk_shift, vk_space, -mb_left, -mb_right, ord("W"), vk_tab];
}

function SettingsPadDefaults()
{
    return [gp_face4, gp_face2, gp_shoulderrb, gp_shoulderlb, gp_face3, gp_start];
}

function SettingsKeys()
{
    var Keys = [vk_space, vk_shift, vk_control, vk_alt, vk_enter, vk_tab,
        vk_left, vk_right, vk_up, vk_down, vk_backspace,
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
    if (SettingsBindingsValid(Pad, SettingsPadButtons(), 6)) global.GameSettings.Pad = Pad;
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
        else if (SettingsPadActive(Pad, global.GameSettings.Pad[Action - 2], Pressed))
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
    }
    return chr(Code);
}
