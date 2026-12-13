/// @description Capas de fondo del nivel 1
event_inherited();

//De la más cercana a la más lejana
//Horizontal: bosques por factor, sombreados ajustados. Vertical: todas ajustadas.
AddLayer("Bg_Forest1", PARALLAX_MODE.FACTOR, 0.50, PARALLAX_MODE.FIT, 0);
AddLayer("Bg_ShForest1", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FIT, 0);
AddLayer("Bg_Forest2", PARALLAX_MODE.FACTOR, 0.30, PARALLAX_MODE.FIT, 0);
AddLayer("Bg_ShForest2", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FIT, 0);
AddLayer("Bg_Forest3", PARALLAX_MODE.FACTOR, 0.15, PARALLAX_MODE.FIT, 0);