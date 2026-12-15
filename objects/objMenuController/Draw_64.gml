/// @description Dibuja la pantalla y el panel activo
var PreviousColor = draw_get_color();
var PreviousAlpha = draw_get_alpha();
var PreviousFont = draw_get_font();
var PreviousHAlign = draw_get_halign();
var PreviousVAlign = draw_get_valign();
draw_set_alpha(1);
var PreviousFilter = gpu_get_texfilter();
gpu_set_texfilter(false);
draw_set_font(fntMenu);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(#131c30);
draw_rectangle(0, 0, 640, 360, false);
draw_set_color(#29374d);
draw_rectangle(28, 18, 612, 342, true);
draw_set_color(#f6ce75);
if (OnMainMenu)
{
    MenuText(320, 75, "Rudolph's Quest", 542, 32, 32);
    MenuText(320, 108, "S H A T T E R E D    C R O W N", 530);
}
else
{
    MenuText(320, 54, WorldTitle, 184, 28, 28);
    draw_set_color(#bcc8d8);
    MenuText(320, 92, "Selecciona un nivel", 510);
    if (global.ActiveSaveSlot != 0)
    {
        draw_set_halign(fa_right);
        MenuText(595, 51, "Puntaje total: " + string(global.ActiveSaveData.Score), 168);
        draw_set_halign(fa_center);
        draw_set_color(#bcc8d8);
        MenuText(320, 244, "Partida activa: slot " + string(global.ActiveSaveSlot), 500);
    }
    else MenuText(320, 244, "Carga una partida para jugar.", 500);
}
var BaseHighlight = -1;
if (Panel == MENU_PANEL.BASE) BaseHighlight = Focus;
if (OnMainMenu) DrawButtons(MainButtons, BaseHighlight);
else DrawButtons(LevelButtons, BaseHighlight, true);
draw_set_color(#bcc8d8);
MenuText(320, 327, "Flechas o mando para navegar  /  Enter, A o clic para elegir", 540);

if (Panel != MENU_PANEL.BASE)
{
    draw_set_alpha(0.72);
    draw_set_color(c_black);
    draw_rectangle(0, 0, 640, 360, false);
    draw_set_alpha(1);
    var Left = 98;
    var Top = 70;
    var Bottom = 258;
    if (Panel == MENU_PANEL.SLOTS || Panel == MENU_PANEL.LEVEL_DETAILS || Panel == MENU_PANEL.VICTORY)
    {
        Left = 96;
        Bottom = 290;
    }
    if (Panel == MENU_PANEL.CONFIRM) Top = 103;
    if (Panel == MENU_PANEL.SETTINGS)
    {
        Top = 55;
        Bottom = 335;
    }
    if (Panel == MENU_PANEL.VICTORY) Bottom = 312;
    var Right = 640 - Left;
    draw_set_color(#f6ce75);
    draw_rectangle(Left, Top, Right, Bottom, false);
    draw_set_color(#1a263c);
    draw_rectangle(Left + 2, Top + 2, Right - 2, Bottom - 2, false);
    draw_set_color(c_white);
    if (Panel == MENU_PANEL.CONFIRM)
    {
        MenuText(320, 135, ConfirmTitle, 408, 22, 22);
        MenuText(320, 167, ConfirmBody, 410);
    }
    else if (Panel == MENU_PANEL.SETTINGS)
    {
        if (Notice != "")
        {
            draw_set_color(#f6ce75);
            MenuText(368, 75, Notice, 296);
        }
        else if (CaptureAction >= 0) MenuText(368, 75, "Escape cancela la asignación", 296);
        else MenuText(320, 75, "Ajustes", 206, 20, 20);
    }
    else if (Panel == MENU_PANEL.GAME_OVER)
    {
        MenuText(320, 124, "Game Over", 404, 28, 28);
        MenuText(320, 161, "Te quedaste sin vidas. Tu archivo sigue intacto.", 414);
    }
    else if (Panel == MENU_PANEL.VICTORY)
    {
        var Attempt = Outcome.Attempt;
        var Marks = Outcome.Marks;
        MenuText(320, 99, "Nivel completado", 410, 24, 24);
        if (Marks.Score || Marks.Coins || Marks.Diamonds || Marks.Time)
        {
            draw_set_color(#f6ce75);
            MenuText(320, 124, "Nuevo récord", 400);
        }
        DrawLevelEmeralds(320, 150, Attempt.Emeralds, [false, false, false]);
        var Labels = ["Puntaje: ", "Monedas: ", "Diamantes: ", "Tiempo: "];
        var Values = [Attempt.Score, Attempt.Coins, Attempt.Diamonds, string(Attempt.Time) + " s"];
        var Improved = [Marks.Score, Marks.Coins, Marks.Diamonds, Marks.Time];
        draw_set_halign(fa_left);
        for (var Stat = 0; Stat < 4; Stat++)
        {
            draw_set_color(c_white);
            MenuText(170, 174 + Stat * 18, Labels[Stat], 123);
            if (Improved[Stat]) draw_set_color(#f6ce75);
            MenuText(305, 174 + Stat * 18, string(Values[Stat]), 215);
        }
        draw_set_halign(fa_center);
        draw_set_color(#f6ce75);
        if (!Outcome.Saved) MenuText(320, 299, "No se pudo guardar. El resultado sigue en memoria.", 414, 14, 14);
    }
    else if (Panel == MENU_PANEL.LEVEL_DETAILS)
    {
        var Level = global.ActiveSaveData.Levels[SelectedLevel];
        MenuText(320, 102, LevelCatalog[SelectedLevel].Title, 202, 22, 22);
        MenuText(320, 126, "Esmeraldas conseguidas", 390);
        DrawLevelEmeralds(320, 148, Level.Emeralds, [false, false, false]);
        draw_set_color(c_white);
        draw_set_halign(fa_left);
        MenuText(153, 174, "Máximo puntaje: " + FormatLevelRecord(Level.BestScore, ""), 348);
        MenuText(153, 194, "Máximo de monedas: " + FormatLevelRecord(Level.BestCoins, ""), 348);
        MenuText(153, 214, "Máximo de diamantes: " + FormatLevelRecord(Level.BestDiamonds, ""), 348);
        MenuText(153, 234, "Menor tiempo: " + FormatLevelRecord(Level.BestTime, " s"), 348);
        draw_set_halign(fa_center);
        if (!Level.Unlocked) MenuText(455, 264, "Bloqueado", 108);
    }
    else
    {
        MenuText(320, 120, GetSlotTitle(), 410, 18, 18);
        if (SlotMode == MENU_SLOTS.MANAGE)
        {
            draw_set_color(#bcc8d8);
            var Prompt = "Primero selecciona un slot.";
            if (SelectedSlot != 0) Prompt = "Slot " + string(SelectedSlot) + " seleccionado.";
            MenuText(320, 221, Prompt, 418);
        }
    }
    DrawButtons(GetButtons(), Focus);
    if (Panel == MENU_PANEL.SETTINGS)
    {
        if (SettingsPicker)
        {
            draw_set_color(c_white);
            MenuText(320, 102, "Elige el tamaño de ventana", 416);
        }
        else
        {
            var TabLeft = 111 + SettingsTab * 144;
            draw_set_color(#8dc9a0);
            draw_rectangle(TabLeft, 119, TabLeft + 130, 121, false);
            draw_set_color(c_white);
            draw_set_halign(fa_left);
            if (SettingsTab == 0)
            {
                MenuText(155, 150, "Resolución", 110);
                MenuText(155, 185, "Modo de vídeo", 110);
                MenuText(155, 220, "Efectos", 110);
                MenuText(155, 255, "Banda sonora", 110);
                for (var Row = 0; Row < 2; Row++)
                {
                    var Volume = global.AudioSettings.Effects;
                    if (Row == 1) Volume = global.AudioSettings.Music;
                    var SliderY = 220 + Row * 35;
                    var Thumb = 289 + 148 * Volume / 100;
                    draw_set_color(#0c1322);
                    draw_rectangle(289, SliderY - 3, 437, SliderY + 3, false);
                    draw_set_color(#8dc9a0);
                    draw_rectangle(289, SliderY - 3, Thumb, SliderY + 3, false);
                    draw_set_color(#f6ce75);
                    draw_rectangle(Thumb - 2, SliderY - 7, Thumb + 2, SliderY + 7, false);
                    draw_set_color(c_white);
                    MenuText(445, SliderY, string(Volume) + "%", 34);
                }
            }
            else
            {
                var RowNames = SettingsNames;
                if (SettingsTab == 2) RowNames = SettingsPadNames;
                for (var Index = 0; Index < array_length(RowNames); Index++)
                    MenuText(155, 137.5 + Index * 20, RowNames[Index], 158);
            }
            draw_set_halign(fa_center);
            if (SettingsTab == 2)
            {
                draw_set_color(#bcc8d8);
                MenuText(320, 273, "Movimiento y lanzamiento alto: stick izquierdo o cruceta", 410);
            }
        }
    }
}
if (Notice != "" && Panel != MENU_PANEL.SETTINGS)
{
    draw_set_color(#f6ce75);
    MenuText(320, 307, Notice, 514);
}
gpu_set_texfilter(PreviousFilter);
draw_set_font(PreviousFont);
draw_set_halign(PreviousHAlign);
draw_set_valign(PreviousVAlign);
draw_set_alpha(PreviousAlpha);
draw_set_color(PreviousColor);
