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
//Color del efecto de texto flotante
EffectColor = #FEE761;

//Texto cuando el escudo ya está completo
MaxText = "MAX SP";

image_speed = 0;

ApplyReward = function(Game, Player)
{
    RewardAmount = Player.AddShield(ShieldAmount);

    return true;
};


GetEffectText = function(Game, Player, PointsGained)
{
    if (RewardAmount > 0)
    {
        return "+" + string(RewardAmount) + "SP";
    }

    return MaxText;
};