/// @description Reutiliza la recogida base sin caducidad ni movimiento
event_inherited();
CanCollectByThrown = true;
PickupSound = sndCollectEmerald;
image_speed = 1;

ApplyReward = function(Game, Player)
{
    return Game.CollectEmerald(EmeraldId);
};
