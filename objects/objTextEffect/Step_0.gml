/// @description Eleva y desvanece el texto

y -= RiseSpeed;

EffectTimer += 1;

if (EffectTimer > FadeStartFrames)
{
    image_alpha = max(
        0,
        1 - (EffectTimer - FadeStartFrames) / max(1, EffectFrames - FadeStartFrames)
    );
}

if (EffectTimer >= EffectFrames)
{
    instance_destroy();
}