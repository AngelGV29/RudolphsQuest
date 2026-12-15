/// @description Inicializa la interfaz de inicio y de selección
enum MENU_PANEL { BASE, SLOTS, SETTINGS, CONFIRM, LEVEL_DETAILS, VICTORY, GAME_OVER }
enum MENU_SLOTS { MANAGE, COPY, SAVE, LOAD }

OnMainMenu = room == rmMainMenu;
SettingsAudioBoot();
SettingsInputBoot();
if (OnMainMenu || !variable_global_exists("ActiveSaveSlot"))
{
    global.ActiveSaveSlot = 0;
    global.ActiveSaveData = undefined;
    global.ActiveLevelNumber = 0;
    global.ActiveLevelRoom = noone;
    global.BeginSavedLevel = false;
    global.PendingLevelOutcome = undefined;
}

WorldTitle = "Mundo 1";
LevelCatalog = [
    { Title: "Nivel 1", TargetRoom: rmLevel1 },
    { Title: "Nivel 2", TargetRoom: rmLevel2 },
    { Title: "Nivel 3", TargetRoom: rmLevel3 }
];
SelectedLevel = 0;
Panel = MENU_PANEL.BASE;
SlotMode = MENU_SLOTS.MANAGE;
SlotsReturnPanel = MENU_PANEL.BASE;
Focus = 0;
if (!OnMainMenu && global.ActiveSaveSlot != 0) Focus = 3;
BaseFocus = Focus;
ExitDelay = -1;
ExitAfterSound = function()
{
    ExitDelay = 0.25;
};
ManagerFocus = 0;
SelectedSlot = 0;
CopySource = 0;
SlotEntries = [];
LastDirection = 0;
RepeatDelay = 0;
PreviousMouseX = device_mouse_x_to_gui(0);
PreviousMouseY = device_mouse_y_to_gui(0);
Notice = "";
SettingsTab = 0;
SettingsPicker = false;
CaptureAction = -1;
SettingsAudioDrag = -1;
SettingsResizeSteps = 0;
SettingsSoundsDirty = false;
SettingsSoundDelay = 0;
SettingsNames = ["Izquierda", "Derecha", "Correr", "Saltar",
    "Martillazo", "Recoger / lanzar", "Lanzamiento alto", "Pausa"];
SettingsPadNames = ["Correr", "Saltar", "Martillazo", "Recoger / lanzar", "Pausa"];
SettingsTabs = ["Vídeo y sonido", "Mouse y teclado", "Mando"];
CaptureKeys = SettingsKeys();
CapturePad = SettingsPadButtons();

MakeButton = function(Label, X, Y, W, H, Enabled = true)
{
    return { Label: Label, Left: X, Top: Y, Right: X + W, Bottom: Y + H, Enabled: Enabled };
};

MainButtons = [
    MakeButton("Jugar", 218, 152, 204, 36),
    MakeButton("Ajustes", 218, 198, 204, 36),
    MakeButton("Salir", 218, 244, 204, 36)
];
LevelButtons = [
    MakeButton("Regresar", 44, 36, 112, 32),
    MakeButton("Guardar", 164, 258, 142, 38, global.ActiveSaveSlot != 0),
    MakeButton("Cargar", 334, 258, 142, 38)
];
for (var LevelIndex = 0; LevelIndex < 3; LevelIndex++)
    array_push(LevelButtons, MakeButton(LevelCatalog[LevelIndex].Title, 76 + 166 * LevelIndex, 132, 156, 97, global.ActiveSaveSlot != 0));
ConfirmButtons = [
    MakeButton("Aceptar", 174, 207, 136, 36),
    MakeButton("Cancelar", 330, 207, 136, 36)
];
BackButtons = [MakeButton("Regresar", 108, 80, 98, 29)];

ResolutionLabel = function(Index)
{
    var Sizes = SettingsResolutions();
    return string(Sizes[Index][0]) + " x " + string(Sizes[Index][1]);
};

SettingsButtons = function()
{
    if (SettingsPicker)
    {
        return [
            MakeButton("Regresar", 108, 63, 98, 25),
            MakeButton(ResolutionLabel(0), 216, 118, 208, 30),
            MakeButton(ResolutionLabel(1), 216, 158, 208, 30),
            MakeButton(ResolutionLabel(2), 216, 198, 208, 30)
        ];
    }

    var Buttons = [
        MakeButton("Regresar", 108, 63, 98, 25),
        MakeButton(SettingsTabs[0], 108, 96, 136, 25),
        MakeButton(SettingsTabs[1], 252, 96, 136, 25),
        MakeButton(SettingsTabs[2], 396, 96, 136, 25),
        MakeButton("Restablecer", 232, 300, 176, 26)
    ];
    if (SettingsTab == 0)
    {
        var Check = "[ ]";
        if (global.GameSettings.Fullscreen) Check = "[X]";
        array_push(Buttons, MakeButton(ResolutionLabel(global.GameSettings.Resolution) + "  v", 276, 137, 210, 26));
        array_push(Buttons, MakeButton(Check + " Pantalla completa", 276, 172, 210, 26));
        array_push(Buttons, MakeButton("", 276, 207, 210, 26));
        array_push(Buttons, MakeButton("", 276, 242, 210, 26));
    }
    else
    {
        var PadTab = SettingsTab == 2;
        var Bindings = global.GameSettings.Keys;
        if (PadTab) Bindings = global.GameSettings.Pad;
        for (var Index = 0; Index < array_length(Bindings); Index++)
        {
            var RowY = 128 + Index * 20;
            var Label = SettingsBindingLabel(Bindings[Index], PadTab);
            if (CaptureAction == Index) Label = "Pulsa un control...";
            array_push(Buttons, MakeButton(Label, 328, RowY, 152, 19));
        }
    }
    return Buttons;
};

PersistSettings = function()
{
    Notice = "";
    if (!SettingsAudioSave()) Notice = "No se pudieron guardar los ajustes.";
    SettingsSoundsDirty = false;
};

ChangeSettingsVolume = function(Index, Value)
{
    var Volume = round(clamp(Value, 0, 100));
    if (Index == 7) global.AudioSettings.Effects = Volume;
    else global.AudioSettings.Music = Volume;
    SettingsAudioApply();
    SettingsSoundsDirty = true;
    SettingsSoundDelay = 0.4;
};

ApplySettingsVideo = function()
{
    SettingsWindowMode();
    SettingsResizeSteps = 10;
    PersistSettings();
};

ActivateSettings = function()
{
    if (SettingsPicker)
    {
        if (Focus != 0)
        {
            global.GameSettings.Resolution = Focus - 1;
            ApplySettingsVideo();
        }
        SettingsPicker = false;
        Focus = 5;
        return;
    }
    if (Focus == 0)
    {
        ClosePanel();
        return;
    }
    if (Focus <= 3)
    {
        SettingsTab = Focus - 1;
        return;
    }
    if (Focus == 4)
    {
        if (SettingsTab == 0)
        {
            global.GameSettings.Resolution = 2;
            global.GameSettings.Fullscreen = false;
            global.AudioSettings.Effects = 100;
            global.AudioSettings.Music = 100;
            SettingsAudioApply();
            ApplySettingsVideo();
        }
        else
        {
            if (SettingsTab == 1) global.GameSettings.Keys = SettingsKeyDefaults();
            else global.GameSettings.Pad = SettingsPadDefaults();
            PersistSettings();
        }
        return;
    }
    if (SettingsTab == 0)
    {
        if (Focus == 5)
        {
            SettingsPicker = true;
            Focus = global.GameSettings.Resolution + 1;
        }
        else if (Focus == 6)
        {
            global.GameSettings.Fullscreen = !global.GameSettings.Fullscreen;
            ApplySettingsVideo();
        }
    }
        else
    {
        CaptureAction = Focus - 5;
        Notice = "";
    }
};

UpdateBindingCapture = function()
{
    var Cancel = keyboard_check_pressed(vk_escape);
    if (mouse_check_button_pressed(mb_left))
        Cancel = Cancel || point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), 108, 63, 206, 88);
    if (Cancel)
    {
        MenuSound(true);
        CaptureAction = -1;
        Notice = "";
        return;
    }
    var Code = undefined;
    var Index = CaptureAction;
    var Bindings = global.GameSettings.Keys;
    var Names = SettingsNames;
    if (SettingsTab == 1)
    {
        for (var Scan = 0; Scan < array_length(CaptureKeys); Scan++)
        {
            if (!SettingsKeyActive(CaptureKeys[Scan], true)) continue;
            Code = CaptureKeys[Scan];
            break;
        }
    }
    else
    {
        Bindings = global.GameSettings.Pad;
        Names = SettingsPadNames;
        for (var Pad = 0; Pad < gamepad_get_device_count() && is_undefined(Code); Pad++)
        {
            if (!gamepad_is_connected(Pad)) continue;
            for (var Scan = 0; Scan < array_length(CapturePad); Scan++)
            {
                if (!gamepad_button_check_pressed(Pad, CapturePad[Scan])) continue;
                Code = CapturePad[Scan];
                break;
            }
        }
    }
    if (is_undefined(Code)) return;

    //Si otra acción ya usa el control, recibe el que tenía esta
    var SwapName = "";
    var Used = SettingsBindingIndex(Bindings, Code);
    if (Used >= 0 && Used != Index)
    {
        if (SettingsTab == 1 && Bindings[Index] == vk_escape)
        {
            Notice = "Escape solo puede usarse para Pausa.";
            return;
        }
        Bindings[Used] = Bindings[Index];
        SwapName = Names[Used];
    }
    Bindings[Index] = Code;
    MenuSound();
    if (SettingsTab == 1) global.GameSettings.Keys = Bindings;
    else global.GameSettings.Pad = Bindings;
    CaptureAction = -1;
    PersistSettings();
    if (SwapName != "" && Notice == "") Notice = "Intercambiado con: " + SwapName;
};

ReadSlots = function()
{
    SlotEntries = [];
    for (var Index = 1; Index <= 4; Index++)
        array_push(SlotEntries, SaveSlotRead(Index));
};

GetSlotTitle = function()
{
    switch (SlotMode)
    {
        case MENU_SLOTS.COPY: return "Elige el destino de la copia";
        case MENU_SLOTS.SAVE: return "Guardar partida";
        case MENU_SLOTS.LOAD: return "Cargar partida";
        default: return "Selecciona una partida";
    }
};

GetButtons = function()
{
    if (Panel == MENU_PANEL.BASE)
    {
        if (OnMainMenu) return MainButtons;
        return LevelButtons;
    }
    if (Panel == MENU_PANEL.CONFIRM) return ConfirmButtons;
    if (Panel == MENU_PANEL.SETTINGS) return SettingsButtons();
    if (Panel == MENU_PANEL.VICTORY)
    {
        if (Outcome.Saved) return [MakeButton("Continuar", 246, 256, 148, 32)];
        return [
            MakeButton("Continuar", 145, 256, 162, 32),
            MakeButton("Reintentar guardado", 332, 256, 162, 32)
        ];
    }
    if (Panel == MENU_PANEL.GAME_OVER)
        return [MakeButton("Volver al inicio", 145, 200, 162, 34), MakeButton("Cargar partida", 332, 200, 162, 34)];
    if (Panel == MENU_PANEL.LEVEL_DETAILS)
    {
        var Progress = global.ActiveSaveData.Levels[SelectedLevel];
        return [BackButtons[0], MakeButton("Jugar", 246, 249, 148, 32, Progress.Unlocked)];
    }

    var Buttons = [BackButtons[0]];
    for (var Index = 0; Index < 4; Index++)
    {
        var Entry = SlotEntries[Index];
        var Caption = "Slot " + string(Index + 1);
        switch (Entry.State)
        {
            case SAVE_SLOT_STATE.EMPTY: Caption += "\nVacío"; break;
            case SAVE_SLOT_STATE.INVALID: Caption += "\nNo legible"; break;
            case SAVE_SLOT_STATE.VALID:
                Caption += "\nPuntos: " + string(Entry.Data.Score);
                break;
        }
        var Enabled = true;
        if (SlotMode == MENU_SLOTS.COPY) Enabled = Index + 1 != CopySource;
        if (SlotMode == MENU_SLOTS.LOAD) Enabled = Entry.State == SAVE_SLOT_STATE.VALID;
        array_push(Buttons, MakeButton(Caption, 111 + 106 * Index, 144, 100, 65, Enabled));
    }

    if (SlotMode == MENU_SLOTS.MANAGE)
    {
        var State = SAVE_SLOT_STATE.EMPTY;
        if (SelectedSlot != 0) State = SlotEntries[SelectedSlot - 1].State;
        array_push(Buttons, MakeButton("Nueva partida", 111, 234, 100, 38, SelectedSlot != 0));
        array_push(Buttons, MakeButton("Continuar", 217, 234, 100, 38, State == SAVE_SLOT_STATE.VALID));
        array_push(Buttons, MakeButton("Copiar", 323, 234, 100, 38, State == SAVE_SLOT_STATE.VALID));
        array_push(Buttons, MakeButton("Eliminar", 429, 234, 100, 38, State != SAVE_SLOT_STATE.EMPTY));
    }
    return Buttons;
};

OpenSlots = function(Mode)
{
    SlotsReturnPanel = Panel;
    BaseFocus = Focus;
    SlotMode = Mode;
    SelectedSlot = 0;
    Notice = "";
    ReadSlots();
    Panel = MENU_PANEL.SLOTS;
    Focus = 1;
    var Buttons = GetButtons();
    while (Focus < array_length(Buttons) && !Buttons[Focus].Enabled) Focus++;
    if (Focus >= array_length(Buttons)) Focus = 0;
};

ClosePanel = function()
{
    Notice = "";
    if (Panel == MENU_PANEL.CONFIRM)
    {
        Panel = ConfirmReturnPanel;
        Focus = ConfirmReturnFocus;
        return;
    }
    if (Panel == MENU_PANEL.SLOTS && SlotMode == MENU_SLOTS.COPY)
    {
        SlotMode = MENU_SLOTS.MANAGE;
        SelectedSlot = CopySource;
        Focus = ManagerFocus;
        return;
    }
    if (Panel == MENU_PANEL.SLOTS)
    {
        Panel = SlotsReturnPanel;
        Focus = BaseFocus;
        return;
    }
    Panel = MENU_PANEL.BASE;
    Focus = BaseFocus;
};

Ask = function(Title, Body, Action)
{
    ConfirmTitle = Title;
    ConfirmBody = Body;
    ConfirmAction = Action;
    ConfirmReturnPanel = Panel;
    ConfirmReturnFocus = Focus;
    Panel = MENU_PANEL.CONFIRM;
    Focus = 1;
};

//Siguiente botón habilitado dentro de un rango, dando la vuelta
BumperTarget = function(Buttons, Current, Direction, First, Last)
{
    var Total = Last - First + 1;
    var Offset = Current - First;

    for (var Tries = 1; Tries <= Total; Tries++)
    {
        var Index = First + (((Offset + Direction * Tries) mod Total) + Total) mod Total;
        if (Buttons[Index].Enabled) return Index;
    }

    return Current;
};

//Navegación con LB (-1) y RB (+1); devuelve true si movió el selector
BumperNavigate = function(Direction)
{
    var Buttons = GetButtons();
    var Target = Focus;

    switch (Panel)
    {
        case MENU_PANEL.SETTINGS:
            if (SettingsPicker) return false;
            SettingsTab = (SettingsTab + Direction + 3) mod 3;
            Focus = SettingsTab + 1;
            MenuSound(Direction < 0);
            return true;

        case MENU_PANEL.CONFIRM:
            Focus = (Focus + Direction + 2) mod 2;
            return true;

        case MENU_PANEL.SLOTS:
            if (SlotMode == MENU_SLOTS.MANAGE && Focus >= 5)
            {
                Target = BumperTarget(Buttons, Focus, Direction, 5, 8);
            }
            else if (Focus >= 1 && Focus <= 4)
            {
                Target = BumperTarget(Buttons, Focus, Direction, 1, 4);
            }
            else
            {
                //Desde Regresar, entrar a la fila de slots
                Target = SelectedSlot;
                if (Target < 1 || !Buttons[Target].Enabled)
                    Target = BumperTarget(Buttons, 0, 1, 1, 4);
            }
            Focus = Target;
            return true;

        case MENU_PANEL.BASE:
            if (OnMainMenu) return false;
            if (Focus >= 3)
            {
                Target = BumperTarget(Buttons, Focus, Direction, 3, 5);
            }
            else
            {
                Target = 3 + SelectedLevel;
                if (!Buttons[Target].Enabled)
                    Target = BumperTarget(Buttons, 2, 1, 3, 5);
                if (Target < 3) return false;
            }
            Focus = Target;
            return true;
    }

    return false;
};

UseSlot = function(Slot, Data)
{
    global.ActiveSaveSlot = Slot;
    global.ActiveSaveData = Data;
    LevelButtons[1].Enabled = true;
    for (var Card = 3; Card <= 5; Card++) LevelButtons[Card].Enabled = true;
    if (OnMainMenu)
        room_goto(rmLevelSelect);
    else
    {
        Panel = MENU_PANEL.BASE;
        Focus = 3;
        BaseFocus = Focus;
        SelectedLevel = 0;
        Notice = "Partida " + string(Slot) + " cargada.";
    }
};

LoadSelected = function()
{
    var Result = SaveSlotRead(SelectedSlot);
    if (Result.State == SAVE_SLOT_STATE.VALID) UseSlot(SelectedSlot, Result.Data);
    else
    {
        ReadSlots();
        Focus = 0;
        Notice = "No se pudo cargar la partida.";
    }
};

OverwriteText = function(Slot)
{
    if (SlotEntries[Slot - 1].State == SAVE_SLOT_STATE.EMPTY)
        return "Si el slot " + string(Slot) + " tiene datos, se sobrescribirán.";
    return "El contenido del slot " + string(Slot) + " se perderá.";
};

Activate = function(BackInput = false)
{
    if (TransitionBusy()) return;
    // Una sola respuesta por acción, incluso cuando se cierran varios paneles.
    if (Panel == MENU_PANEL.SETTINGS && SettingsTab == 0 && !SettingsPicker && Focus >= 7) return;
    if (Panel == MENU_PANEL.SLOTS && SlotMode == MENU_SLOTS.MANAGE
        && Focus >= 1 && Focus <= 4 && SelectedSlot == Focus
        && SlotEntries[Focus - 1].State != SAVE_SLOT_STATE.VALID) return;
    var GoingBack = BackInput || (Panel == MENU_PANEL.CONFIRM && Focus == 1);
    if (Focus == 0 && (Panel == MENU_PANEL.SLOTS || Panel == MENU_PANEL.SETTINGS
        || Panel == MENU_PANEL.LEVEL_DETAILS || Panel == MENU_PANEL.GAME_OVER
        || (Panel == MENU_PANEL.BASE && !OnMainMenu))) GoingBack = true;
    MenuSound(GoingBack);
    Notice = "";
    switch (Panel)
    {
        case MENU_PANEL.BASE:
            if (OnMainMenu)
            {
                if (Focus == 0) OpenSlots(MENU_SLOTS.MANAGE);
                else if (Focus == 1)
                {
                    BaseFocus = Focus;
                    Panel = MENU_PANEL.SETTINGS;
                    SettingsTab = 0;
                    SettingsPicker = false;
                    CaptureAction = -1;
                    Focus = 0;
                }
                else Ask("Salir del juego", "¿Quieres cerrar Rudolph's Quest?", ExitAfterSound);
            }
            else if (Focus == 0)
                Ask("Volver al inicio", "Se perderán los cambios sin guardar.", function() { room_goto(rmMainMenu); });
            else if (Focus == 1) OpenSlots(MENU_SLOTS.SAVE);
            else if (Focus == 2) OpenSlots(MENU_SLOTS.LOAD);
            else
            {
                BaseFocus = Focus;
                SelectedLevel = Focus - 3;
                Panel = MENU_PANEL.LEVEL_DETAILS;
                Focus = 0;
                if (global.ActiveSaveData.Levels[SelectedLevel].Unlocked) Focus = 1;
            }
            break;
        case MENU_PANEL.CONFIRM:
            var Action = ConfirmAction;
            var Approved = Focus == 0;
            ClosePanel();
            if (Approved) Action();
            break;
        case MENU_PANEL.SETTINGS:
            ActivateSettings();
            break;
        case MENU_PANEL.VICTORY:
            if (Focus == 0)
            {
                Panel = MENU_PANEL.BASE;
                Focus = 3;
                if (!Outcome.Saved) Notice = "Guardado pendiente. Usa Guardar para reintentar.";
            }
            else
            {
                Outcome.Saved = SaveSlotWrite(global.ActiveSaveSlot, global.ActiveSaveData);
                if (Outcome.Saved) Focus = 0;
            }
            break;
        case MENU_PANEL.GAME_OVER:
            if (Focus == 0) room_goto(rmMainMenu);
            else OpenSlots(MENU_SLOTS.LOAD);
            break;
        case MENU_PANEL.LEVEL_DETAILS:
            if (Focus == 0)
            {
                ClosePanel();
                break;
            }
            if (global.ActiveSaveData.Levels[SelectedLevel].Unlocked)
            {
                global.ActiveLevelNumber = SelectedLevel + 1;
                global.ActiveLevelRoom = LevelCatalog[SelectedLevel].TargetRoom;
                global.BeginSavedLevel = true;
                TransitionGoto(LevelCatalog[SelectedLevel].TargetRoom);
            }
            break;
        case MENU_PANEL.SLOTS:
            if (Focus == 0)
            {
                ClosePanel();
                return;
            }
            if (Focus <= 4)
            {
                //Un segundo clic (o A) sobre el slot ya seleccionado equivale a Continuar
                var AlreadySelected = SlotMode == MENU_SLOTS.MANAGE && SelectedSlot == Focus;
                SelectedSlot = Focus;
                if (AlreadySelected)
                {
                    if (SlotEntries[Focus - 1].State == SAVE_SLOT_STATE.VALID) LoadSelected();
                    return;
                }

                //Al elegir un slot, el selector pasa a sus acciones
                if (SlotMode == MENU_SLOTS.MANAGE)
                {
                    Focus = 5;
                    if (SlotEntries[SelectedSlot - 1].State == SAVE_SLOT_STATE.VALID) Focus = 6;
                    return;
                }

                if (SlotMode == MENU_SLOTS.COPY)
                    Ask("Copiar partida", OverwriteText(SelectedSlot), function()
                    {
                        var Origin = SaveSlotRead(CopySource);
                        if (Origin.State == SAVE_SLOT_STATE.VALID && SaveSlotWrite(SelectedSlot, Origin.Data))
                        {
                            SelectedSlot = CopySource;
                            ClosePanel();
                            Focus = SelectedSlot;
                            ReadSlots();
                            Notice = "Partida copiada.";
                        }
                        else Notice = "No se pudo copiar la partida.";
                    });
                else if (SlotMode == MENU_SLOTS.SAVE)
                    Ask("Guardar partida", OverwriteText(SelectedSlot), function()
                    {
                        if (SaveSlotWrite(SelectedSlot, global.ActiveSaveData))
                        {
                            global.ActiveSaveSlot = SelectedSlot;
                            ClosePanel();
                            Notice = "Partida guardada en el slot " + string(global.ActiveSaveSlot) + ".";
                        }
                        else Notice = "No se pudo guardar la partida.";
                    });
                else if (SlotMode == MENU_SLOTS.LOAD)
                    Ask("Cargar partida", "Se perderán los cambios sin guardar.", function() { LoadSelected(); });
                return;
            }

            switch (Focus)
            {
                case 5:
                    Ask("Nueva partida", OverwriteText(SelectedSlot), function()
                    {
                        var Data = SaveSlotNew();
                        if (SaveSlotWrite(SelectedSlot, Data)) UseSlot(SelectedSlot, Data);
                        else Notice = "No se pudo crear la partida.";
                    });
                    break;
                case 6:
                    LoadSelected();
                    break;
                case 7:
                    CopySource = SelectedSlot;
                    ManagerFocus = Focus;
                    SlotMode = MENU_SLOTS.COPY;
                    Focus = 1;
                    if (CopySource == 1) Focus = 2;
                    break;
                case 8:
                    Ask("Eliminar partida", "El contenido del slot " + string(SelectedSlot) + " se perderá.", function()
                    {
                        if (SaveSlotDelete(SelectedSlot))
                        {
                            Focus = SelectedSlot;
                            ReadSlots();
                            Notice = "Partida eliminada.";
                        }
                        else Notice = "No se pudo eliminar la partida.";
                    });
                    break;
            }
            break;
    }
};

DrawButtons = function(Buttons, Highlight, LevelCards = false)
{
    for (var Index = 0; Index < array_length(Buttons); Index++)
    {
        var Button = Buttons[Index];
        var Selected = Index == Highlight;
        var ActiveSlot = false;
        if (Panel == MENU_PANEL.SLOTS && Index > 0 && Index <= 4)
        {
            if (SlotMode == MENU_SLOTS.MANAGE) ActiveSlot = Index == SelectedSlot;
            else if (SlotMode == MENU_SLOTS.COPY) ActiveSlot = Index == CopySource;
            else ActiveSlot = Index == global.ActiveSaveSlot;
        }
        var CenterX = (Button.Left + Button.Right) / 2;
        var CenterY = (Button.Top + Button.Bottom) / 2;
        var BorderColor = #64718a;
        var FillColor = #222f46;
        var LabelColor = c_white;
        if (ActiveSlot) BorderColor = #8dc9a0;
        if (Selected)
        {
            BorderColor = #f6ce75;
            FillColor = #533f37;
            LabelColor = #ffe8aa;
        }
        if (!Button.Enabled) LabelColor = #8c97aa;

        if (LevelCards && Index >= 3)
        {
            DrawLevelCard(Button, Index - 3, BorderColor);
            continue;
        }
        draw_set_color(BorderColor);
        draw_rectangle(Button.Left, Button.Top, Button.Right, Button.Bottom, false);
        draw_set_color(FillColor);
        draw_rectangle(Button.Left + 2, Button.Top + 2, Button.Right - 2, Button.Bottom - 2, false);
        draw_set_color(LabelColor);
        MenuText(CenterX, CenterY, Button.Label, Button.Right - Button.Left - 12,
            Button.Bottom - Button.Top - 5);
    }
};

DrawLevelCard = function(Button, Index, BorderColor)
{
    var Status = "BLOQUEADO";
    var FillColor = #673440;
    if (global.ActiveSaveSlot != 0)
    {
        var Level = global.ActiveSaveData.Levels[Index];
        if (Level.Completed)
        {
            Status = "VENCIDO";
            FillColor = #284d78;
        }
        else if (Level.Unlocked)
        {
            Status = "DISPONIBLE";
            FillColor = #285641;
        }
    }
    var CenterX = (Button.Left + Button.Right) / 2;
    draw_set_color(BorderColor);
    draw_rectangle(Button.Left, Button.Top, Button.Right, Button.Bottom - 23, false);
    draw_set_color(FillColor);
    draw_rectangle(Button.Left + 2, Button.Top + 2, Button.Right - 2, Button.Bottom - 25, false);
    draw_set_color(c_white);
    var InnerWidth = Button.Right - Button.Left - 14;
    MenuText(CenterX, Button.Top + 25, string(Index + 1), InnerWidth, 32, 32);
    MenuText(CenterX, Button.Top + 54, Status, InnerWidth);
    MenuText(CenterX, Button.Bottom - 10, Button.Label, InnerWidth);
};

FormatLevelRecord = function(Value, Unit)
{
    if (Value < 0) return "Sin marca";
    return string(Value) + Unit;
};

if (!OnMainMenu && variable_global_exists("PendingLevelOutcome") && is_struct(global.PendingLevelOutcome))
{
    Outcome = global.PendingLevelOutcome;
    global.PendingLevelOutcome = undefined;
    if (Outcome.GameOver)
    {
        Panel = MENU_PANEL.GAME_OVER;
        Focus = 1;
    }
    else
    {
        Panel = MENU_PANEL.VICTORY;
        Focus = 0;
    }
}

//Orden vertical del panel de ajustes: Regresar, pestañas, filas, Restablecer
SettingsVerticalFocus = function(Current, Direction, Count)
{
    var Tab = SettingsTab + 1;

    if (Direction > 0)
    {
        if (Current == 0) return Tab;
        if (Current >= 1 && Current <= 3) return 5;
        if (Current == 4) return 4;
        if (Current < Count - 1) return Current + 1;
        return 4;
    }

    if (Current <= 3) return 0;
    if (Current == 4) return Count - 1;
    if (Current == 5) return Tab;
    return Current - 1;
};
