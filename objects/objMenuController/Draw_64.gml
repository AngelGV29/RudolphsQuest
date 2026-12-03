/// @description Dibuja la pantalla y el panel activo
var PreviousColor = draw_get_color();
var PreviousAlpha = draw_get_alpha();
var PreviousFont = draw_get_font();
var PreviousHAlign = draw_get_halign();
var PreviousVAlign = draw_get_valign();
draw_set_alpha(1);
draw_set_font(-1);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(#131c30);
draw_rectangle(0, 0, 640, 360, false);
draw_set_color(#29374d);
draw_rectangle(28, 18, 612, 342, true);
draw_set_color(#f6ce75);
if (OnMainMenu)
{
    draw_text_transformed(320, 75, "Rudolph's Quest", 2, 2, 0);
    draw_text(320, 108, "S H A T T E R E D    C R O W N");
}
else
{
    draw_text_transformed(320, 54, WorldTitle, 1.7, 1.7, 0);
    draw_set_color(#bcc8d8);
    draw_text(320, 92, "Selecciona un nivel");
    if (global.ActiveSaveSlot != 0)
    {
        draw_set_halign(fa_right);
        draw_text(595, 51, "Puntaje total: " + string(global.ActiveSaveData.Score));
        draw_set_halign(fa_center);
        draw_set_color(#bcc8d8);
        draw_text(320, 244, "Partida activa: slot " + string(global.ActiveSaveSlot));
    }
    else draw_text(320, 244, "Carga una partida para jugar.");
}
var BaseHighlight = -1;
if (Panel == MENU_PANEL.BASE) BaseHighlight = Focus;
if (OnMainMenu) DrawButtons(MainButtons, BaseHighlight);
else DrawButtons(LevelButtons, BaseHighlight, true);
draw_set_color(#bcc8d8);
draw_text(320, 327, "Flechas o mando para navegar  /  Enter, A o clic para elegir");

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
    if (Panel == MENU_PANEL.VICTORY) Bottom = 302;
    var Right = 640 - Left;
    draw_set_color(#f6ce75);
    draw_rectangle(Left, Top, Right, Bottom, false);
    draw_set_color(#1a263c);
    draw_rectangle(Left + 2, Top + 2, Right - 2, Bottom - 2, false);
    draw_set_color(c_white);
    if (Panel == MENU_PANEL.CONFIRM)
    {
        draw_text(320, 135, ConfirmTitle);
        draw_text(320, 167, ConfirmBody);
    }
    else if (Panel == MENU_PANEL.SETTINGS)
    {
        draw_text(320, 75, "Ajustes");
    }
    else if (Panel == MENU_PANEL.GAME_OVER)
    {
        draw_text_transformed(320, 124, "Game Over", 1.5, 1.5, 0);
        draw_text(320, 161, "Te quedaste sin vidas. Tu archivo sigue intacto.");
    }
    else if (Panel == MENU_PANEL.VICTORY)
    {
        var Attempt = Outcome.Attempt;
        var Marks = Outcome.Marks;
        draw_text_transformed(320, 99, "Nivel completado", 1.5, 1.5, 0);
        if (Marks.Score || Marks.Coins || Marks.Diamonds || Marks.Time)
        {
            draw_set_color(#f6ce75);
            draw_text(320, 124, "Nuevo record");
        }
        DrawLevelEmeralds(320, 150, Attempt.Emeralds, [false, false, false]);
        var Labels = ["Puntaje: ", "Monedas: ", "Diamantes: ", "Tiempo: "];
        var Values = [Attempt.Score, Attempt.Coins, Attempt.Diamonds, string(Attempt.Time) + " s"];
        var Improved = [Marks.Score, Marks.Coins, Marks.Diamonds, Marks.Time];
        draw_set_halign(fa_left);
        for (var Stat = 0; Stat < 4; Stat++)
        {
            draw_set_color(c_white);
            draw_text(170, 174 + Stat * 18, Labels[Stat]);
            if (Improved[Stat]) draw_set_color(#f6ce75);
            draw_text(305, 174 + Stat * 18, string(Values[Stat]));
        }
        draw_set_halign(fa_center);
        draw_set_color(#f6ce75);
        if (!Outcome.Saved) draw_text(320, 293, "No se pudo guardar. El resultado sigue en memoria.");
    }
    else if (Panel == MENU_PANEL.LEVEL_DETAILS)
    {
        var Level = global.ActiveSaveData.Levels[SelectedLevel];
        draw_text_transformed(320, 102, LevelCatalog[SelectedLevel].Title, 1.5, 1.5, 0);
        draw_text(320, 126, "Esmeraldas conseguidas");
        DrawLevelEmeralds(320, 148, Level.Emeralds, [false, false, false]);
        draw_set_color(c_white);
        draw_set_halign(fa_left);
        draw_text(171, 178, "Máximo puntaje: " + FormatLevelRecord(Level.BestScore, ""));
        draw_text(171, 199, "Máximo de monedas: " + FormatLevelRecord(Level.BestCoins, ""));
        draw_text(171, 220, "Máximo de diamantes: " + FormatLevelRecord(Level.BestDiamonds, ""));
        draw_text(171, 241, "Menor tiempo: " + FormatLevelRecord(Level.BestTime, " s"));
        draw_set_halign(fa_center);
        if (!Level.Unlocked) draw_text(455, 264, "Bloqueado");
    }
    else
    {
        draw_text(320, 116, GetSlotTitle());
        if (SlotMode == MENU_SLOTS.MANAGE)
        {
            draw_set_color(#bcc8d8);
            var Prompt = "Primero selecciona un slot.";
            if (SelectedSlot != 0) Prompt = "Slot " + string(SelectedSlot) + " seleccionado.";
            draw_text(320, 221, Prompt);
        }
    }
    DrawButtons(GetButtons(), Focus);
    if (Panel == MENU_PANEL.SETTINGS)
    {
        if (SettingsPicker)
        {
            draw_set_color(c_white);
            draw_text(320, 100, "Elige el tamaño de ventana");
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
                draw_text(155, 150, "Resolución");
                draw_text(155, 185, "Modo de video");
                draw_text(155, 220, "Efectos");
                draw_text(155, 255, "Banda sonora");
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
                    draw_text(445, SliderY, string(Volume) + "%");
                }
            }
            else
            {
                var RowNames = SettingsNames;
                if (SettingsTab == 2) RowNames = SettingsPadNames;
                for (var Index = 0; Index < array_length(RowNames); Index++)
                    draw_text(155, 141 + Index * 20, RowNames[Index]);
            }
            draw_set_halign(fa_center);
            if (CaptureAction >= 0)
            {
                draw_set_color(#bcc8d8);
                draw_text(320, 292, "Escape cancela la asignación");
            }
            else if (SettingsTab == 2)
            {
                draw_set_color(#bcc8d8);
                                draw_text(320, 273, "Movimiento y lanzamiento alto: stick izquierdo o cruceta");
            }
        }
    }
}
if (Notice != "")
{
    draw_set_color(#f6ce75);
    var NoticeY = 307;
    if (Panel == MENU_PANEL.SETTINGS) NoticeY = 345;
    draw_text(320, NoticeY, Notice);
}
draw_set_font(PreviousFont);
draw_set_halign(PreviousHAlign);
draw_set_valign(PreviousVAlign);
draw_set_alpha(PreviousAlpha);
draw_set_color(PreviousColor);
