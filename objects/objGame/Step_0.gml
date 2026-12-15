TransitionUpdate();
RumbleUpdate();
MusicUpdate();

//Cortar la música del nivel al morir
var MusicPlayer = instance_find(objPlayer, 0);
if (instance_exists(MusicPlayer) && MusicPlayer.ActionState == PLAYER_ACTION_STATE.DEAD)
{
    MusicStop(150);
}