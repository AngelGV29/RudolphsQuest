/// @description Carga una partida al entrar y comienza un intento nuevo
TransitionRoomStart();

MusicSetTrack(MusicTrackForRoom(room));

ManagedLevel = false;
if (variable_global_exists("ActiveLevelRoom"))
    ManagedLevel = global.ActiveLevelRoom == room && global.ActiveLevelNumber >= 1
        && global.ActiveLevelNumber <= 3 && is_struct(global.ActiveSaveData);

if (ManagedLevel)
{
    SettingsWindowMode();
    LevelNumber = global.ActiveLevelNumber;
    var Data = global.ActiveSaveData;
    if (global.BeginSavedLevel)
    {
        Score = Data.Score;
        Coins = Data.Coins;
        Diamonds = Data.Diamonds;
        Lives = Data.Lives;
        global.BeginSavedLevel = false;
    }
    SavedEmeralds = Data.Levels[LevelNumber - 1].Emeralds;
}
BeginAttempt();

if (ManagedLevel)
    instance_create_layer(0, 0, "System", objPauseController);

if (instance_exists(objPlayer) && !instance_exists(objHud))
{
    instance_create_layer(0, 0, "System", objHud);
}
