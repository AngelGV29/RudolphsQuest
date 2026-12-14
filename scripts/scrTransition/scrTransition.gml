enum TRANSITION_STATE { IDLE, CLOSING, WAITING, HOLD, OPENING }

//Estado global; la pantalla inicia negra (WAITING) y se abre en el primer Room Start
function TransitionBoot()
{
    if (variable_global_exists("Transition")) return;

    global.Transition = {
        State: TRANSITION_STATE.WAITING,
        Amount: 0,              //0 = todo negro, 1 = todo visible
        Timer: 0,
        CloseFrames: 42,        //0.7 s
        OpenFrames: 54,         //0.9 s
        HoldFrames: 10,         //Pausa en negro tras cargar la room
        GraceFrames: 15,        //Gracia tras abrirse por completo
        Grace: 0,
        OnRestart: true,        //Usar también al reiniciar el nivel
        TargetRoom: noone,
        Restart: false,
        Segments: 96,
        CenterX: 0.5,
        CenterY: 0.5,
        DebugGuide: false
    };
}

function TransitionEase(Value)
{
    Value = clamp(Value, 0, 1);

    return Value * Value * (3 - 2 * Value);
}

function TransitionBusy()
{
    return variable_global_exists("Transition")
        && global.Transition.State != TRANSITION_STATE.IDLE;
}

//El gameplay espera mientras la transición está activa o en su tiempo de gracia
function GameplayLocked()
{
    if (!variable_global_exists("Transition")) return false;

    return global.Transition.State != TRANSITION_STATE.IDLE
        || global.Transition.Grace > 0;
}

function TransitionGoto(TargetRoom)
{
    //Sin objGame no hay quien actualice la transición
    if (!instance_exists(objGame))
    {
        room_goto(TargetRoom);
        return true;
    }

    TransitionBoot();

    if (global.Transition.State != TRANSITION_STATE.IDLE) return false;

    global.Transition.State = TRANSITION_STATE.CLOSING;
    global.Transition.TargetRoom = TargetRoom;
    global.Transition.Restart = false;

    return true;
}

function TransitionRestart()
{
    if (!instance_exists(objGame) || !variable_global_exists("Transition")
        || !global.Transition.OnRestart)
    {
        room_restart();
        return true;
    }

    if (global.Transition.State != TRANSITION_STATE.IDLE) return false;

    global.Transition.State = TRANSITION_STATE.CLOSING;
    global.Transition.Restart = true;

    return true;
}

//Llamar en el Room Start de objGame
function TransitionRoomStart()
{
    TransitionBoot();

    var T = global.Transition;

    if (T.State == TRANSITION_STATE.WAITING)
    {
        T.State = TRANSITION_STATE.HOLD;
        T.Timer = T.HoldFrames;
    }
    else if (T.State == TRANSITION_STATE.CLOSING)
    {
        //La room cambió por otra vía: no dejar la pantalla negra
        T.State = TRANSITION_STATE.IDLE;
        T.Amount = 1;
    }
}

//Llamar en el Step de objGame
function TransitionUpdate()
{
    TransitionBoot();

    var T = global.Transition;

    switch (T.State)
    {
        case TRANSITION_STATE.CLOSING:
            T.Amount = max(0, T.Amount - 1 / max(1, T.CloseFrames));

            if (T.Amount <= 0)
            {
                T.State = TRANSITION_STATE.WAITING;

                if (T.Restart) room_restart();
                else room_goto(T.TargetRoom);
            }
            break;

        case TRANSITION_STATE.HOLD:
            T.Timer -= 1;

            if (T.Timer <= 0) T.State = TRANSITION_STATE.OPENING;
            break;

        case TRANSITION_STATE.OPENING:
            T.Amount = min(1, T.Amount + 1 / max(1, T.OpenFrames));

            if (T.Amount >= 1)
            {
                T.State = TRANSITION_STATE.IDLE;
                T.Grace = T.GraceFrames;
            }
            break;

        case TRANSITION_STATE.IDLE:
            if (T.Grace > 0) T.Grace -= 1;
            break;
    }
}

//Llamar SOLO en el evento Draw GUI End de objGame
function TransitionDraw()
{
    if (!variable_global_exists("Transition")) return;

    var T = global.Transition;

    var Width = display_get_gui_width();
    var Height = display_get_gui_height();
    var CenterX = Width * T.CenterX;
    var CenterY = Height * T.CenterY;

    var PreviousColor = draw_get_color();
    var PreviousAlpha = draw_get_alpha();

    if (T.State != TRANSITION_STATE.IDLE)
    {
        var MaxRadius = max(
            point_distance(CenterX, CenterY, 0, 0),
            point_distance(CenterX, CenterY, Width, 0),
            point_distance(CenterX, CenterY, 0, Height),
            point_distance(CenterX, CenterY, Width, Height)
        );

        var Radius = MaxRadius * TransitionEase(T.Amount);

        draw_set_color(c_black);
        draw_set_alpha(1);

        if (Radius <= 0)
        {
            draw_rectangle(-1, -1, Width + 1, Height + 1, false);
        }
        else
        {
            var Outer = MaxRadius * 1.1;

            draw_primitive_begin(pr_trianglestrip);

            for (var Index = 0; Index <= T.Segments; Index += 1)
            {
                var Angle = 360 * Index / T.Segments;

                draw_vertex(CenterX + lengthdir_x(Radius, Angle), CenterY + lengthdir_y(Radius, Angle));
                draw_vertex(CenterX + lengthdir_x(Outer, Angle), CenterY + lengthdir_y(Outer, Angle));
            }

            draw_primitive_end();
        }
    }

    if (T.DebugGuide)
    {
        draw_set_alpha(1);
        draw_set_color(c_fuchsia);
        draw_rectangle(0, 0, Width - 1, Height - 1, true);
        draw_line(CenterX - 8, CenterY, CenterX + 8, CenterY);
        draw_line(CenterX, CenterY - 8, CenterX, CenterY + 8);
    }

    draw_set_color(PreviousColor);
    draw_set_alpha(PreviousAlpha);
}