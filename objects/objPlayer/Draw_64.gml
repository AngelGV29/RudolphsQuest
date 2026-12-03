/// @description Muestra temporalmente la vida y el escudo del jugador

draw_set_alpha(1);
draw_set_color(c_white);

draw_text(
    8,
    8,
    "HP: "
    + string(Hp)
    + "/"
    + string(MaxHp)
);

if (Shield > 0)
{
    draw_set_color(c_yellow);
    draw_text(8, 26, "ESCUDO: " + string(Shield));
    draw_set_color(c_white);
}