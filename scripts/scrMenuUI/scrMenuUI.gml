/// @description Ajusta el texto al espacio útil sin cambiar su proporción
function MenuText(X, Y, Label, MaxWidth, MaxHeight = 16, Size = 16)
{
    if (Label == "") return;
    var Scale = min(Size / 48, MaxWidth / max(1, string_width(Label)),
        MaxHeight / max(1, string_height(Label)));
    draw_text_transformed(X, Y, Label, Scale, Scale, 0);
}

function MenuSound(GoingBack = false)
{
    var Sound = sndAcceptOptionMenu;
    if (GoingBack) Sound = sndCancelOptionMenu;
    return audio_play_sound(Sound, 10, false);
}
