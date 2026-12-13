/// @description Capas de fondo del nivel 3
event_inherited();

//Horizontal: los sprites miden 480 px y la vista 352, AnchorX 0.5 muestra el centro
//Vertical: la cámara empieza abajo (PivotY 1), donde se ve la parte inferior del sprite (AnchorY 1)
var Start = { AnchorX: 0.5, AnchorY: 1, PivotY: 1 };


AddLayer("Bg_ShSky1", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FIT, 0, Start);
AddLayer("Bg_Sky1", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FACTOR, 0.25, Start);
AddLayer("Bg_ShSky2", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FIT, 0, Start);
AddLayer("Bg_Sky2", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FACTOR, 0.15, Start);
AddLayer("Bg_ShSky3", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FIT, 0, Start);
AddLayer("Bg_Sky3", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FACTOR, 0.08, 0);
AddLayer("Bg_Sky4", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FIT, 0, Start);