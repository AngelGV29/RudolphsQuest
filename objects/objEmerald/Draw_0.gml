/// @description Las esmeraldas ya guardadas siguen disponibles en otra vuelta
var Alpha = 1;
var Game = instance_find(objGame, 0);
if (instance_exists(Game) && Game.ManagedLevel && EmeraldId >= 1 && EmeraldId <= 3)
{
    if (Game.SavedEmeralds[EmeraldId - 1]) Alpha = 0.38;
}
draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale, image_angle, c_white, Alpha);
