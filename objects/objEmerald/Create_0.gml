/// @description Reutiliza la recogida base sin caducidad ni movimiento
event_inherited();
PickupSound = sndCollectEmerald;
image_speed = 0;

ApplyReward = function(Game, Player)
{
    return Game.CollectEmerald(EmeraldId);
};
