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

//El despegue y la cima se reproducen una sola vez
if (
    ActionState != PLAYER_ACTION_STATE.DEAD
    && (
        AnimationState == PLAYER_ANIMATION_STATE.JUMP_START
        || AnimationState == PLAYER_ANIMATION_STATE.JUMP_APEX
    )
)
{
    JumpAnimFinished = true;
    image_index = image_number - 1;
    image_speed = 0;
}

//La animación de victoria se detiene en su último frame
if (
    ActionState == PLAYER_ACTION_STATE.VICTORY
    && VictoryPhase == PLAYER_VICTORY_PHASE.ANIMATING
    && sprite_index == VictorySprite
)
{
    image_index = image_number - 1;
    image_speed = 0;

    VictoryPhase = PLAYER_VICTORY_PHASE.HOLDING;
    VictoryTimer = VictoryHoldFrames;
}