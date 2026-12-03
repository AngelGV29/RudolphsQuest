/// @description Conserva la pose final de muerte

if (
    ActionState == PLAYER_ACTION_STATE.DEAD
    && sprite_index == DeathSprite
)
{
    image_index = image_number - 1;
    image_speed = 0;

    DeathAnimationFinished = true;
}

//Mantener la pose final del salto si el ascenso dura más que la animación
if (
    ActionState != PLAYER_ACTION_STATE.DEAD
    && AnimationState == PLAYER_ANIMATION_STATE.JUMP
)
{
    image_index = image_number - 1;
    image_speed = 0;
}