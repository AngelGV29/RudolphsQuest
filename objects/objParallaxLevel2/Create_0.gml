/// @description Capas de fondo del nivel 2
event_inherited();

//Sin movimiento vertical de cámara, AnchorY elige qué franja de 198 px se ve de cada sprite de 27070
//(0 = parte superior, 0.5 = centro, 1 = parte inferior)
var View = { AnchorY: 0.5, LockY: true };

AddLayer("Bg_ShCave1", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FIT, 0, View);
AddLayer("Bg_Cave1", PARALLAX_MODE.FACTOR, 0.50, PARALLAX_MODE.FIT, 0, View);
AddLayer("Bg_Cave2", PARALLAX_MODE.FACTOR, 0.35, PARALLAX_MODE.FIT, 0, View);
AddLayer("Bg_ShCave2", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FIT, 0, View);
AddLayer("Bg_Cave3", PARALLAX_MODE.FACTOR, 0.20, PARALLAX_MODE.FIT, 0, View);
AddLayer("Bg_Cave4", PARALLAX_MODE.FACTOR, 0.10, PARALLAX_MODE.FIT, 0, View);