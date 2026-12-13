function MusicBoot()
{
    if (variable_global_exists("MusicVoice")) return;

    global.MusicVoice = -1;
    global.MusicTrack = noone;
    global.MusicSavedPositions = {};

    audio_group_load(audiogroup_music);
}

//Solo el tema del menú conserva su posición
function MusicIsResumable(Track)
{
    return Track == sndMusicMenu;
}

//Tema que corresponde a cada room
function MusicTrackForRoom(RoomId)
{
    switch (RoomId)
    {
        case rmMainMenu:
        case rmLevelSelect:
            return sndMusicMenu;
        case rmLevel1: return sndMusicLevel1;
        case rmLevel2: return sndMusicLevel2;
        case rmLevel3: return sndMusicLevel3;
    }

    return noone; //rooms de prueba: sin música
}

//Pedir un tema. Si ya está sonando, no se reinicia
function MusicSetTrack(Track, FadeOutMs = 400)
{
    if (Track == global.MusicTrack) return;

    MusicStop(FadeOutMs);
    global.MusicTrack = Track;
}

function MusicStop(FadeMs = 0)
{
    var Voice = global.MusicVoice;
    var Track = global.MusicTrack;

    //Guardar el segundo actual antes de detenerlo
    if (Voice != -1 && MusicIsResumable(Track) && audio_is_playing(Voice))
    {
        global.MusicSavedPositions[$ audio_get_name(Track)] = audio_sound_get_track_position(Voice);
    }

    global.MusicVoice = -1;
    global.MusicTrack = noone;

    if (Voice == -1) return;

    if (FadeMs <= 0)
    {
        audio_stop_sound(Voice);
        return;
    }

    audio_sound_gain(Voice, 0, FadeMs);
    call_later(
        FadeMs / 1000,
        time_source_units_seconds,
        method({ Voice: Voice }, function() { audio_stop_sound(Voice); })
    );
}

//Inicia el tema pendiente cuando el grupo ya esté cargado
function MusicUpdate()
{
    if (global.MusicTrack == noone || global.MusicVoice != -1) return;
    if (!audio_group_is_loaded(audiogroup_music)) return;

    var Track = global.MusicTrack;

    global.MusicVoice = audio_play_sound(Track, 100, true);

    //Retomar donde se quedó
    var Saved = global.MusicSavedPositions[$ audio_get_name(Track)];
    if (MusicIsResumable(Track) && !is_undefined(Saved))
    {
        audio_sound_set_track_position(global.MusicVoice, Saved);
    }

    audio_sound_gain(global.MusicVoice, 0, 0);
    audio_sound_gain(global.MusicVoice, 1, 600);

    SettingsAudioApply();
}
