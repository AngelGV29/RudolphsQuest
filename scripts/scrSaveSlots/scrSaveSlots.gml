/// @description Persiste los cuatro archivos de progreso de la demo
enum SAVE_SLOT_STATE { EMPTY, VALID, INVALID }

function SaveSlotPath(Slot)
{
    return "slot" + string(Slot) + ".json";
}

function SaveSlotNumber(Value, Minimum)
{
    return is_real(Value) && !is_nan(Value) && !is_infinity(Value)
        && Value >= Minimum && floor(Value) == Value;
}

function SaveSlotNew()
{
    var Levels = [];
    for (var Index = 0; Index < 3; Index++)
    {
        array_push(Levels, {
            Unlocked: Index == 0,
            Completed: false,
            Emeralds: [false, false, false],
            BestScore: -1,
            BestCoins: -1,
            BestDiamonds: -1,
            BestTime: -1
        });
    }
    return { Version: 1, Score: 0, Coins: 0, Diamonds: 0, Lives: 3, Levels: Levels };
}

function SaveSlotValid(Data)
{
    if (!is_struct(Data)) return false;
    if (Data[$ "Version"] != 1
        || !SaveSlotNumber(Data[$ "Score"], 0)
        || !SaveSlotNumber(Data[$ "Coins"], 0)
        || !SaveSlotNumber(Data[$ "Diamonds"], 0)
        || !SaveSlotNumber(Data[$ "Lives"], 0)) return false;

    var Levels = Data[$ "Levels"];
    if (!is_array(Levels) || array_length(Levels) != 3) return false;
    for (var Index = 0; Index < 3; Index++)
    {
        var Level = Levels[Index];
        if (!is_struct(Level)
            || !is_bool(Level[$ "Unlocked"])
            || !is_bool(Level[$ "Completed"])
            || !SaveSlotNumber(Level[$ "BestScore"], -1)
            || !SaveSlotNumber(Level[$ "BestCoins"], -1)
            || !SaveSlotNumber(Level[$ "BestDiamonds"], -1)
            || !SaveSlotNumber(Level[$ "BestTime"], -1)) return false;

        var Emeralds = Level[$ "Emeralds"];
        if (!is_array(Emeralds) || array_length(Emeralds) != 3) return false;
        for (var Gem = 0; Gem < 3; Gem++)
        {
            if (!is_bool(Emeralds[Gem])) return false;
        }
    }
    return true;
}

function SaveSlotReadPath(Path)
{
    if (!file_exists(Path)) return { State: SAVE_SLOT_STATE.EMPTY, Data: undefined };
    try
    {
        var File = file_text_open_read(Path);
        if (File != -1)
        {
            var Text = file_text_read_string(File);
            file_text_close(File);
            var Data = json_parse(Text, undefined, true);
            if (SaveSlotValid(Data)) return { State: SAVE_SLOT_STATE.VALID, Data: Data };
        }
    }
    catch (Error)
    {
        show_debug_message("No se pudo leer " + Path + ": " + string(Error));
    }
    return { State: SAVE_SLOT_STATE.INVALID, Data: undefined };
}

function SaveSlotRead(Slot)
{
    var Path = SaveSlotPath(Slot);
    var Result = SaveSlotReadPath(Path);
    // Recuperar el último archivo si se interrumpió un reemplazo
    if (Result.State == SAVE_SLOT_STATE.EMPTY && file_exists(Path + ".bak"))
    {
        file_rename(Path + ".bak", Path);
        Result = SaveSlotReadPath(Path);
        if (Result.State == SAVE_SLOT_STATE.EMPTY)
            Result = { State: SAVE_SLOT_STATE.INVALID, Data: undefined };
    }
    return Result;
}

function SaveSlotWrite(Slot, Data)
{
    if (!SaveSlotValid(Data)) return false;
    var Path = SaveSlotPath(Slot);
    var Temp = Path + ".tmp";
    var Backup = Path + ".bak";
    try
    {
        SaveSlotRead(Slot);
        if (!file_exists(Path) && file_exists(Backup)) return false;
        var File = file_text_open_write(Temp);
        if (File == -1) return false;
        file_text_write_string(File, json_stringify(Data));
        file_text_close(File);
        if (SaveSlotReadPath(Temp).State != SAVE_SLOT_STATE.VALID) return false;

        if (file_exists(Backup)) file_delete(Backup);
        if (file_exists(Path) && !file_rename(Path, Backup)) return false;
        if (!file_rename(Temp, Path))
        {
            if (file_exists(Backup)) file_rename(Backup, Path);
            return false;
        }
        if (file_exists(Backup)) file_delete(Backup);
        return true;
    }
    catch (Error)
    {
        show_debug_message("No se pudo guardar " + Path + ": " + string(Error));
        return false;
    }
}

function SaveSlotDelete(Slot)
{
    var Path = SaveSlotPath(Slot);
    // Borrar primero el respaldo evita revivir una partida eliminada
    try
    {
        if (file_exists(Path + ".bak")) file_delete(Path + ".bak");
        if (file_exists(Path + ".bak")) return false;
        if (file_exists(Path)) file_delete(Path);
        return !file_exists(Path);
    }
    catch (Error)
    {
        show_debug_message("No se pudo eliminar " + Path + ": " + string(Error));
        return false;
    }
}
