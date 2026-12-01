/// @description Carga una partida al entrar y comienza un intento nuevo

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

// Colocar una meta y tres esmeraldas solo en los mapas provisionales
if (ManagedLevel && (room == rmTest05 || room == rmTest06 || room == rmTest04))
{
    instance_create_layer(64, 480, "Pickups", objEmerald, { EmeraldId: 1 });
    instance_create_layer(90, 450, "Pickups", objEmerald, { EmeraldId: 2 });
    instance_create_layer(116, 480, "Pickups", objEmerald, { EmeraldId: 3 });
    instance_create_layer(139, 480, "Entities", objLevelGoal);
}
