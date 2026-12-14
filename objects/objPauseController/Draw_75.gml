/// @description Captura el último cuadro y alterna la simulación tras el dibujado
if (State == PAUSE_STATE.RUNNING)
{
    if (surface_exists(FrozenFrame)) surface_free(FrozenFrame);
    FrozenFrame = -1;
    exit;
}

if (State == PAUSE_STATE.REQUESTED)
{
    if (!CanPause())
    {
        State = PAUSE_STATE.RUNNING;
        exit;
    }

    if (surface_exists(FrozenFrame)) surface_free(FrozenFrame);
    FrozenFrame = -1;
    if (surface_exists(application_surface))
    {
        FrozenFrame = surface_create(surface_get_width(application_surface), surface_get_height(application_surface));
        if (surface_exists(FrozenFrame)) surface_copy(FrozenFrame, 0, 0, application_surface);
    }

    // objGame no actualiza el mundo y debe poder resolver la salida o el reinicio
    FrozenInstances = [];
var Count = instance_number(all);
for (var Index = 0; Index < Count; Index++)
{
    var InstanceId = instance_find(all, Index);
    if (InstanceId != noone && InstanceId != id && InstanceId.object_index != objGame && InstanceId.object_index != objHud)
        array_push(FrozenInstances, InstanceId);
}
for (var Index = 0; Index < array_length(FrozenInstances); Index++)
    instance_deactivate_object(FrozenInstances[Index]);

    State = PAUSE_STATE.OPEN;
    MenuSound();
    Focus = 0;
    LastDirection = 0;
    Drag = -1;
    PreviousMouseX = device_mouse_x_to_gui(0) * 640 / max(1, display_get_gui_width());
    PreviousMouseY = device_mouse_y_to_gui(0) * 360 / max(1, display_get_gui_height());
}

if (Queued != PAUSE_ACTION.NONE)
{
    var Action = Queued;
    Queued = PAUSE_ACTION.NONE;
    FlushAudio();
    for (var Index = 0; Index < array_length(FrozenInstances); Index++)
        instance_activate_object(FrozenInstances[Index]);
    FrozenInstances = [];
    if (surface_exists(FrozenFrame))
        draw_surface_stretched(FrozenFrame, 0, 0, display_get_gui_width(), display_get_gui_height());
    
    //Redibujar la GUI para que no desaparezca durante este cuadro
    var ResumeHud = instance_find(objHud, 0);

    if (instance_exists(ResumeHud))
    {
        ResumeHud.DrawHud();
    }
    
    State = PAUSE_STATE.RUNNING;

    var Game = instance_find(objGame, 0);
    if (instance_exists(Game))
    {
        if (Action == PAUSE_ACTION.RESTART) Game.RestartAttempt();
        else if (Action == PAUSE_ACTION.LEAVE) Game.LeaveAttempt();
    }
    exit;
}

var PrevWorld = matrix_get(matrix_world);
var PrevColor = draw_get_color();
var PrevAlpha = draw_get_alpha();
var PrevFont = draw_get_font();
var PrevHAlign = draw_get_halign();
var PrevVAlign = draw_get_valign();

matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0,
    display_get_gui_width() / 640, display_get_gui_height() / 360, 1));
draw_set_alpha(1);
draw_set_font(fntMenu);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(#131c30);
if (surface_exists(FrozenFrame)) draw_surface_stretched(FrozenFrame, 0, 0, 640, 360);
else draw_rectangle(0, 0, 640, 360, false);
//La GUI de gameplay se dibuja antes del oscurecimiento para que se oscurezca como el resto
var HudInstance = instance_find(objHud, 0);

if (instance_exists(HudInstance))
{
    var MenuMatrix = matrix_get(matrix_world);

    matrix_set(matrix_world, PrevWorld);
    HudInstance.DrawHud();
    matrix_set(matrix_world, MenuMatrix);
}
var PrevFilter = gpu_get_texfilter();
gpu_set_texfilter(false);
draw_set_font(fntMenu);
draw_set_color(c_black);
draw_set_alpha(0.52);
draw_rectangle(0, 0, 640, 360, false);
draw_set_alpha(1);
draw_set_color(#f6ce75);
draw_rectangle(165, 24, 475, 333, false);
draw_set_color(#1a263c);
draw_rectangle(167, 26, 473, 331, false);
draw_set_color(c_white);
MenuText(320, 46, "Pausa", 278, 24, 24);
for (var Index = 0; Index < 3; Index++) PauseButton(Rows[Index], Focus == Index);
draw_set_color(#bcc8d8);
MenuText(320, 189, "Volumen", 278);
PauseSlider(Rows[3], global.AudioSettings.Effects, Focus == 3);
PauseSlider(Rows[4], global.AudioSettings.Music, Focus == 4);
PauseButton(Rows[5], Focus == 5);
draw_set_color(#bcc8d8);
if (AudioSaveError) MenuText(320, 319, "No se pudo guardar el volumen.", 286);
else MenuText(320, 319, "Usa el control de pausa para continuar", 286);

if (State == PAUSE_STATE.CONFIRM)
{
    draw_set_color(c_black);
    draw_set_alpha(0.72);
    draw_rectangle(0, 0, 640, 360, false);
    draw_set_alpha(1);
    draw_set_color(#f6ce75);
    draw_rectangle(135, 107, 505, 252, false);
    draw_set_color(#1a263c);
    draw_rectangle(137, 109, 503, 250, false);
    draw_set_color(c_white);
    var Message = "Reiniciar nivel";
    if (ConfirmAction == PAUSE_ACTION.LEAVE) Message = "Salir del nivel";
    MenuText(320, 140, Message, 340, 24, 24);
    MenuText(320, 170, "No se conserva lo obtenido en este intento.", 340);
    PauseButton(ConfirmRows[0], ConfirmFocus == 0);
    PauseButton(ConfirmRows[1], ConfirmFocus == 1);
}

gpu_set_texfilter(PrevFilter);
matrix_set(matrix_world, PrevWorld);
draw_set_color(PrevColor);
draw_set_alpha(PrevAlpha);
draw_set_font(PrevFont);
draw_set_halign(PrevHAlign);
draw_set_valign(PrevVAlign);
