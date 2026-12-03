/// @description Muestra recursos acumulados y estadísticas del intento

if (!instance_exists(objPlayer)) exit;

//Conservar la configuración de dibujo anterior
var PreviousColor = draw_get_color();
var PreviousAlpha = draw_get_alpha();
var PreviousHAlign = draw_get_halign();
var PreviousVAlign = draw_get_valign();

var GuiWidth = display_get_gui_width();

var Margin = 8;
var StartY = 26;
var LineHeight = 18;

draw_set_color(c_white);
draw_set_alpha(1);
draw_set_valign(fa_top);

//Recursos acumulados a la izquierda
draw_set_halign(fa_left);

//Dejar espacio al escudo cuando se muestre
var LeftY = StartY;
var HudPlayer = instance_find(objPlayer, 0);

if (instance_exists(HudPlayer) && HudPlayer.Shield > 0)
{
    LeftY += LineHeight;
}

draw_text(Margin, LeftY, "TOTAL");
draw_text(Margin, LeftY + LineHeight, "Score: " + string(Score));
draw_text(Margin, LeftY + LineHeight * 2, "Coins: " + string(Coins));
draw_text(Margin, LeftY + LineHeight * 3, "Diamonds: " + string(Diamonds));
draw_text(Margin, LeftY + LineHeight * 4, "Lives: " + string(Lives));

//Estadísticas del intento a la derecha
draw_set_halign(fa_right);

var RightX = GuiWidth - Margin;

draw_text(RightX, StartY, "INTENTO");

draw_text(
    RightX,
    StartY + LineHeight,
    "Score: " + string(LevelScore)
);

draw_text(
    RightX,
    StartY + LineHeight * 2,
    "Coins: " + string(LevelCoins)
);

draw_text(
    RightX,
    StartY + LineHeight * 3,
    "Diamonds: " + string(LevelDiamonds)
);

//Tiempo del nivel, centrado en la parte superior
var Level = instance_find(
    objLevelController,
    0
);

if (instance_exists(Level))
{
    if (Level.TimerEnabled)
    {
        draw_set_halign(fa_center);
        draw_set_valign(fa_top);

        draw_set_color(c_white);
        draw_set_alpha(1);

        draw_text(
            GuiWidth * 0.5,
            8,
            "TIME: " + string(Level.TimeSeconds)
        );
    }
}

if (ManagedLevel)
    DrawLevelEmeralds(GuiWidth * 0.5, 42, AttemptEmeralds, SavedEmeralds);

//Restaurar la configuración de dibujo
draw_set_color(PreviousColor);
draw_set_alpha(PreviousAlpha);
draw_set_halign(PreviousHAlign);
draw_set_valign(PreviousVAlign);
