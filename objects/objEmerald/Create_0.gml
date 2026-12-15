/// @description Reutiliza la recogida base sin caducidad ni movimiento
event_inherited();
CanCollectByThrown = true;
PickupSound = sndCollectEmerald;
//Color del efecto de texto flotante
EffectColor = #63C74D;
image_speed = 1;

ApplyReward = function(Game, Player)
{
    return Game.CollectEmerald(EmeraldId);
};
