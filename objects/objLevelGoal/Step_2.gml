/// @description Al tocar la meta, completa el intento actual
var Player = instance_find(objPlayer, 0);
if (!instance_exists(Player)) exit;
if (Player.bbox_right < bbox_left || Player.bbox_left > bbox_right) exit;
if (Player.bbox_bottom < bbox_top || Player.bbox_top > bbox_bottom) exit;
var Level = instance_find(objLevelController, 0);
if (instance_exists(Level) && Level.CompleteLevel())
{
    audio_play_sound(sndLevelGoal, 1, false);
}
