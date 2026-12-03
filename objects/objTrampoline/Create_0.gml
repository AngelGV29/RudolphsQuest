/// @description Configura el trampolín

//Velocidad del rebote (en píxeles por paso, hacia arriba)
BounceSpeed = 5.5;
//Velocidad del rebote del jugador si mantiene el salto
BounceSpeedHeld = 7;

//Sprite de reposo (el asignado al objeto) y sprite de rebote
RestSprite = sprite_index;
BounceSprite = sprTrampolineBounce;
BounceFrames = 12;
BounceTimer = 0;

//Sonido del rebote
BounceSound = sndTrampoline;
BounceSoundGain = 1;

//Conservar la máscara de reposo al cambiar de sprite
if (mask_index == -1)
{
    mask_index = sprite_index;
}

image_speed = 0;

//Comprobar que el objetivo está apoyado encima, no a los lados
IsStandingOnTop = function(Target)
{
    var Standing = false;
    var Spring = id;

    with (Target)
    {
        Standing = VSpeed >= 0
            && !place_meeting(x, y, Spring)
            && place_meeting(x, y + 1, Spring);
    }

    return Standing;
};

//Cambiar al sprite de rebote y reproducir su sonido
StartBounceEffect = function()
{
    sprite_index = BounceSprite;
    image_index = 0;
    image_speed = 1;
    BounceTimer = BounceFrames;

    if (BounceSound != -1)
    {
        audio_play_sound(BounceSound, 1, false, BounceSoundGain);
    }
};

//Aplicar el impulso vertical
BounceTarget = function(Target, Impulse)
{
    Target.VSpeed = -Impulse;
    Target.VSubPixel = 0;

    StartBounceEffect();
};