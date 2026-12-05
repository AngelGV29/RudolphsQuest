/// @description Dibuja el texto con borde

var PreviousFont = draw_get_font();
var PreviousColor = draw_get_color();
var PreviousAlpha = draw_get_alpha();
var PreviousHAlign = draw_get_halign();
var PreviousVAlign = draw_get_valign();

draw_set_font(EffectFont);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_alpha(image_alpha);

var DrawX = round(x);
var DrawY = round(y);

if (OutlineEnabled)
{
    draw_set_color(OutlineColor);

    for (var OffsetY = -OutlineSize; OffsetY <= OutlineSize; OffsetY += 1)
    {
        for (var OffsetX = -OutlineSize; OffsetX <= OutlineSize; OffsetX += 1)
        {
            if (OffsetX != 0 || OffsetY != 0)
            {
                draw_text(DrawX + OffsetX, DrawY + OffsetY, EffectText);
            }
        }
    }
}

draw_set_color(EffectColor);
draw_text(DrawX, DrawY, EffectText);

draw_set_font(PreviousFont);
draw_set_color(PreviousColor);
draw_set_alpha(PreviousAlpha);
draw_set_halign(PreviousHAlign);
draw_set_valign(PreviousVAlign);