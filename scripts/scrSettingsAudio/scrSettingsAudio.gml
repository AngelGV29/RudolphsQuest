/// @description Carga y aplica los volúmenes independientes
function SettingsAudioBoot()
{
    if (variable_global_exists("AudioSettings")) return;
    global.AudioSettings = { Effects: 100, Music: 100 };
    var Path = "settings.json";
    if (!file_exists(Path) && file_exists(Path + ".bak"))
        file_rename(Path + ".bak", Path);
    var Data = SettingsReadFile(Path);
    var Audio = SettingsAudioData(Data);
    if (is_struct(Audio)) global.AudioSettings = Audio;
    SettingsAudioApply();
}

function SettingsReadFile(Path)
{
    if (!file_exists(Path)) return undefined;
    try
    {
        var File = file_text_open_read(Path);
        if (File == -1) return undefined;
        var Text = file_text_read_string(File);
        file_text_close(File);
        var Data = json_parse(Text, undefined, true);
        if (is_struct(Data) && Data[$ "Version"] == 1) return Data;
    }
    catch (Error)
    {
        show_debug_message("No se pudieron leer los ajustes de audio: " + string(Error));
    }
    return undefined;
}

function SettingsAudioData(Data)
{
    if (!is_struct(Data)) return undefined;
    var Audio = Data[$ "Audio"];
    if (is_struct(Audio)
        && SaveSlotNumber(Audio[$ "Effects"], 0) && Audio.Effects <= 100
        && SaveSlotNumber(Audio[$ "Music"], 0) && Audio.Music <= 100)
        return Audio;
    return undefined;
}

function SettingsAudioApply()
{
    audio_group_set_gain(audiogroup_default, global.AudioSettings.Effects / 100, 0);
    audio_group_set_gain(audiogroup_music, global.AudioSettings.Music / 100, 0);
}

function SettingsAudioSave()
{
    SettingsInputBoot();
    var Path = "settings.json";
    var Temp = Path + ".tmp";
    var Backup = Path + ".bak";
    try
    {
        if (!file_exists(Path) && file_exists(Backup))
            if (!file_rename(Backup, Path)) return false;
        var File = file_text_open_write(Temp);
        if (File == -1) return false;
        var Controls = global.GameSettings;
        var Data = { Version: 1, Audio: global.AudioSettings,
            Video: { Resolution: Controls.Resolution, Fullscreen: Controls.Fullscreen },
            Keys: Controls.Keys, Pad: Controls.Pad };
        file_text_write_string(File, json_stringify(Data));
        file_text_close(File);
        if (!is_struct(SettingsAudioData(SettingsReadFile(Temp)))) return false;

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
        show_debug_message("No se pudieron guardar los ajustes de audio: " + string(Error));
        return false;
    }
}
