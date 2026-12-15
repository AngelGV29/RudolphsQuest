/// @description Inicializa los recursos de la partida

//Conservar una sola instancia del controlador
if (instance_number(objGame) > 1)
{
    instance_destroy();
    exit;
}

persistent = true;
SettingsAudioBoot();
MusicBoot();
SettingsInputBoot();
TransitionBoot();
//Evitar resolver dos veces una muerte en el mismo intento
PlayerDeathProcessed = false;
ManagedLevel = false;
LevelNumber = 0;
SavedEmeralds = [false, false, false];
AttemptEmeralds = [false, false, false];
AttemptEmeraldCount = 0;
AttemptStart = { Score: 0, Coins: 0, Diamonds: 0, Lives: 0 };

//Recursos acumulados
Score = 0;
Coins = 0;
Diamonds = 0;

//Estadísticas del intento actual
LevelScore = 0;
LevelCoins = 0;
LevelDiamonds = 0;

//Configuración de vidas
MaxLives = 99;
StartingLives = 3;
Lives = StartingLives;

//Puntos de cada recompensa
CoinPoints = 50;
DiamondPoints = 100;

//Cantidad a recoger para obtener una vida extra
CoinsPerLife = 100;
DiamondsPerLife = 50;

//Reproducciones activas de sonidos de recogida
PickupSoundVoices = [];

//Configuración provisional
PickupSoundMaxVoices = 4;
PickupSoundGain = 0.55;

//Aviso independiente de vida extra
ExtraLifeSound = sndExtraLive;
ExtraLifeSoundVoice = -1;

ExtraLifeSoundPriority = 5;
ExtraLifeSoundGain = 1;

//Efectos de texto flotante generados desde Rudolph
EffectOffsetY = 24;       //altura sobre los pies de Rudolph
EffectStackSpacing = 10;  //separación entre efectos simultáneos
EffectStackMax = 3;

SpawnTextEffect = function(EffectObject, Text, Color = undefined)
{
    var Player = instance_find(objPlayer, 0);

    if (!instance_exists(Player) || !object_exists(EffectObject))
    {
        return noone;
    }

    //Escalonar los efectos que coinciden en el tiempo
    var Stack = min(instance_number(objTextEffect), EffectStackMax);

    var Effect = instance_create_layer(
        Player.x,
        Player.y - EffectOffsetY - Stack * EffectStackSpacing,
        "Effects",
        EffectObject
    );

    Effect.EffectText = Text;

    if (!is_undefined(Color))
    {
        Effect.EffectColor = Color;
    }

    return Effect;
};

//Comenzar un nuevo intento del nivel
ResetLevelStats = function()
{
    LevelScore = 0;
    LevelCoins = 0;
    LevelDiamonds = 0;
    AttemptEmeralds = [false, false, false];
    AttemptEmeraldCount = 0;
};

BeginAttempt = function()
{
    ResetLevelStats();
    PlayerDeathProcessed = false;
    AttemptStart = { Score: Score, Coins: Coins, Diamonds: Diamonds, Lives: Lives };
};

DiscardAttempt = function()
{
    Score = AttemptStart.Score;
    Coins = AttemptStart.Coins;
    Diamonds = AttemptStart.Diamonds;
    Lives = AttemptStart.Lives;
    ResetLevelStats();
};

RestartAttempt = function()
{
    if (PlayerDeathProcessed) return;
    DiscardAttempt();
    MusicStop(0)
    TransitionRestart();
};

LeaveAttempt = function()
{
    if (!ManagedLevel || PlayerDeathProcessed) return;
    DiscardAttempt();
    global.ActiveSaveData.Score = Score;
    global.ActiveSaveData.Coins = Coins;
    global.ActiveSaveData.Diamonds = Diamonds;
    global.ActiveSaveData.Lives = Lives;
    global.ActiveLevelNumber = 0;
    global.ActiveLevelRoom = noone;
    TransitionGoto(rmLevelSelect);
};

CollectEmerald = function(EmeraldId)
{
    if (PlayerDeathProcessed || EmeraldId < 1 || EmeraldId > 3 || floor(EmeraldId) != EmeraldId)
        return false;
    var Index = EmeraldId - 1;
    if (AttemptEmeralds[Index]) return false;
    AttemptEmeralds[Index] = true;
    AttemptEmeraldCount++;
    if (AttemptEmeraldCount == 1) AddScore(400);
    else if (AttemptEmeraldCount == 2) AddScore(800);
    else AddLives(1);
    return true;
};

FinishSavedLevel = function(ElapsedSeconds)
{
    if (!ManagedLevel || PlayerDeathProcessed) return;
    var Data = global.ActiveSaveData;
    var Attempt = {
        Score: LevelScore,
        Coins: LevelCoins,
        Diamonds: LevelDiamonds,
        Time: ElapsedSeconds,
        Emeralds: [AttemptEmeralds[0], AttemptEmeralds[1], AttemptEmeralds[2]]
    };
    var Marks = LevelProgressWin(Data, LevelNumber, Attempt);
    Data.Score = Score;
    Data.Coins = Coins;
    Data.Diamonds = Diamonds;
    Data.Lives = Lives;
    var Saved = SaveSlotWrite(global.ActiveSaveSlot, Data);
    global.PendingLevelOutcome = { GameOver: false, Saved: Saved, Attempt: Attempt, Marks: Marks };
    global.ActiveLevelNumber = 0;
    global.ActiveLevelRoom = noone;
    TransitionGoto(rmLevelSelect);
};

//Añadir puntaje acumulado y del intento
AddScore = function(Amount)
{
    var Points = max(0, floor(Amount));

    Score += Points;
    LevelScore += Points;
};

//Conceder una recompensa de vidas y reproducir su aviso
AddLives = function(Amount)
{
    var Count = max(0, floor(Amount));

    if (Count == 0)
    {
        return 0;
    }

    var PreviousLives = Lives;

    Lives = min(
        Lives + Count,
        MaxLives
    );

    //El aviso representa la recompensa, incluso con 99 vidas
    var CanPlaySound = true;

    if (ExtraLifeSoundVoice != -1)
    {
        CanPlaySound = !audio_is_playing(
            ExtraLifeSoundVoice
        );
    }

    if (CanPlaySound && ExtraLifeSound != -1)
    {
        ExtraLifeSoundVoice = audio_play_sound(
            ExtraLifeSound,
            ExtraLifeSoundPriority,
            false,
            ExtraLifeSoundGain
        );
    }

    //Efecto visual de vida extra
    var LifeGain = Lives - PreviousLives;
    var LifeText = "MAX UP"; //Si está al máximo, no entra en ninguno de los if

    if (LifeGain == 1)
    {
        LifeText = "1UP";
    }
    else if (LifeGain > 1)
    {
        LifeText = string(LifeGain) + "UP";
    }

    SpawnTextEffect(objExtraLiveTextEffect, LifeText);
    
    return Lives - PreviousLives;
};

//Conceder monedas y sus recompensas
AddCoins = function(Amount)
{
    var Count = max(0, floor(Amount));

    if (Count == 0)
    {
        return;
    }

    LevelCoins += Count;

    AddScore(Count * CoinPoints);

    var TotalCoins = Coins + Count;
    var ExtraLives = TotalCoins div CoinsPerLife;

    Coins = TotalCoins mod CoinsPerLife;

    if (ExtraLives > 0)
    {
        AddLives(ExtraLives);
    }
};

//Conceder diamantes y sus recompensas
AddDiamonds = function(Amount)
{
    var Count = max(0, floor(Amount));

    if (Count == 0)
    {
        return;
    }

    LevelDiamonds += Count;

    AddScore(Count * DiamondPoints);
    
    var TotalDiamonds = Diamonds + Count;
    var ExtraLives = TotalDiamonds div DiamondsPerLife;
    
    Diamonds = TotalDiamonds mod DiamondsPerLife;
    
    if (ExtraLives > 0)
    {
        AddLives(ExtraLives);
    }
};

//Restaurar los datos de una partida nueva
ResetRun = function()
{
    //Detener los sonidos de recogida que sigan activos
    var VoiceCount = array_length(PickupSoundVoices);

    for (var Index = 0; Index < VoiceCount; Index += 1)
    {
        var Voice = PickupSoundVoices[Index];

        if (audio_is_playing(Voice))
        {
            audio_stop_sound(Voice);
        }
    }

    PickupSoundVoices = [];
    
    //Detener el aviso de vida extra al restaurar la partida
    if (ExtraLifeSoundVoice != -1)
    {
        if (audio_is_playing(ExtraLifeSoundVoice))
        {
            audio_stop_sound(ExtraLifeSoundVoice);
        }
    }
    
    ExtraLifeSoundVoice = -1;

    //Recursos acumulados
    Score = 0;
    Coins = 0;
    Diamonds = 0;

    //Vidas iniciales
    Lives = StartingLives;

    //Estadísticas del intento
    ResetLevelStats();
};

//Conservar el archivo al agotar las vidas
GameOver = function()
{
    if (ManagedLevel)
    {
        global.PendingLevelOutcome = { GameOver: true };
        global.ActiveLevelNumber = 0;
        global.ActiveLevelRoom = noone;
        TransitionGoto(rmLevelSelect);
        return;
    }
    show_debug_message(
        "GAME OVER: se agotaron las vidas. Reiniciando partida."
    );

    ResetRun();

    TransitionRestart();
};


//Resolver una muerte después de su secuencia audiovisual
CompletePlayerDeath = function()
{
    if (PlayerDeathProcessed)
    {
        return;
    }
    
    PlayerDeathProcessed = true;
    
    Lives = max(Lives - 1, 0);

    if (Lives <= 0)
    {
        GameOver();
        return;
    }

    //Conservar acumulados y comenzar otro intento
    TransitionRestart();
};
