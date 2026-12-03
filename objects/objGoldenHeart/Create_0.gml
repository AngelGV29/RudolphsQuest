/// @description Configura el corazón dorado
event_inherited();

//Recogida directa por Rudolph
CanCollectByThrown = false;

//Puntos de escudo concedidos
ShieldAmount = 2;

//No desaparece por tiempo
HasLifetime = false;

//Sonido provisional hasta tener uno propio
PickupSound = sndCollectGoldenHeart;

image_speed = 0;

ApplyReward = function(Game, Player)
{
    Player.AddShield(ShieldAmount);

    return true;
};