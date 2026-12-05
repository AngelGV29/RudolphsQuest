/// @description Configura el minicorazón
event_inherited();

//Recogida directa por Rudolph
CanCollectByThrown = false;

//Cantidad de salud recuperada
HealAmount = 1;

//No desaparece por tiempo
HasLifetime = false;

//Sonido de recogida
PickupSound = sndCollectMiniHeart;
//Color del efecto de texto flotante
EffectColor = #E43B44;

//Texto cuando la salud ya está completa
MaxText = "MAX HP";

image_speed = 0;

//Aplicar el beneficio y consumir incluso con salud completa
ApplyReward = function(Game, Player)
{
    RewardAmount = Player.RecoverHp(HealAmount);

    return true;
};


GetEffectText = function(Game, Player, PointsGained)
{
    if (RewardAmount > 0)
    {
        return "+" + string(RewardAmount) + "HP";
    }

    return MaxText;
};
