/// @description Al cruzar la meta, completa el intento actual
var Player = instance_find(objPlayer, 0);
if (!instance_exists(Player)) exit;
if (Player.bbox_right < x - 5 || Player.bbox_left > x + 5) exit;
if (Player.bbox_bottom < y - 40 || Player.bbox_top > y) exit;
var Level = instance_find(objLevelController, 0);
if (instance_exists(Level)) Level.CompleteLevel();
