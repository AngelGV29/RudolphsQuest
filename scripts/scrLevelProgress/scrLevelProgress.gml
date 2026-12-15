/// @description Aplica una victoria y devuelve las cuatro marcas mejoradas
function LevelProgressWin(Data, Number, Attempt)
{
    var Progress = Data.Levels[Number - 1];
    var NewMarks = {
        Score: Attempt.Score > Progress.BestScore,
        Coins: Attempt.Coins > Progress.BestCoins,
        Diamonds: Attempt.Diamonds > Progress.BestDiamonds,
        Time: Progress.BestTime < 0 || Attempt.Time < Progress.BestTime
    };
    if (NewMarks.Score) Progress.BestScore = Attempt.Score;
    if (NewMarks.Coins) Progress.BestCoins = Attempt.Coins;
    if (NewMarks.Diamonds) Progress.BestDiamonds = Attempt.Diamonds;
    if (NewMarks.Time) Progress.BestTime = Attempt.Time;
    for (var Gem = 0; Gem < 3; Gem++)
        if (Attempt.Emeralds[Gem]) Progress.Emeralds[Gem] = true;

    Progress.Completed = true;
    if (Number < array_length(Data.Levels)) Data.Levels[Number].Unlocked = true;
    return NewMarks;
}

/// @description Dibuja tres esmeraldas ordenadas por su identificador
function DrawLevelEmeralds(CenterX, CenterY, Taken, PreviouslyTaken)
{
    var PreviousColor = draw_get_color();
    for (var Gem = 0; Gem < 3; Gem++)
    {
        var GemX = CenterX + 30 * (Gem - 1);
        var GemColor = #0c1322;
        if (PreviouslyTaken[Gem]) GemColor = #2e765c;
        if (Taken[Gem]) GemColor = #53e69e;
        draw_set_color(#a7b6c6);
        draw_triangle(GemX - 10, CenterY, GemX, CenterY - 10, GemX + 10, CenterY, false);
        draw_triangle(GemX - 10, CenterY, GemX, CenterY + 10, GemX + 10, CenterY, false);
        draw_set_color(GemColor);
        draw_triangle(GemX - 7, CenterY, GemX, CenterY - 7, GemX + 7, CenterY, false);
        draw_triangle(GemX - 7, CenterY, GemX, CenterY + 7, GemX + 7, CenterY, false);
    }
    draw_set_color(PreviousColor);
}
