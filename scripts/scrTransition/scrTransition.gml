enum TRANSITION_STATE { NONE, IDLE, CLOSING, WAITING, HOLD, OPENING, CLOSED }

//Estado global de la transición; la pantalla inicia negra y se abre
function TransitionBoot()
{
    if (variable_global_exists("Transition")) return;

    global.Transition = {
        State: TRANSITION_STATE.CLOSED,
        Timer: 0,
        CloseFrames: 42,        //0.7 s
        OpenFrames: 54,         //0.9 s
        IntroGraceFrames: 15,
        OnRestart: true,
        Segments: 96,
        Pending: undefined,
        CenterX: 0.5,           //Centro del círculo (0 a 1 del ancho del GUI)
        CenterY: 0.5,           //Centro del círculo (0 a 1 del alto del GUI)
        DebugGuide: false       //true = dibuja el borde del GUI y su centro
    };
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
    if (!instance_exists(objGame))
    {
        room_restart();
        return true;
    }

    TransitionBoot();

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

//Llamar en el evento Draw GUI End de objGame
function TransitionDraw()
{
    var Data = global.Transition;

    var Width = display_get_gui_width();
    var Height = display_get_gui_height();
    var CenterX = Width * Data.CenterX;
    var CenterY = Height * Data.CenterY;

    var PreviousColor = draw_get_color();
    var PreviousAlpha = draw_get_alpha();

    if (Data.State != TRANSITION_STATE.NONE)
    {
        var Open = 0;

        if (Data.State == TRANSITION_STATE.CLOSING)
        {
            Open = 1 - TransitionEase(Data.Timer / Data.CloseFrames);
        }
        else if (Data.State == TRANSITION_STATE.OPENING)
        {
            Open = TransitionEase(Data.Timer / Data.OpenFrames);
        }

        //Radio hasta la esquina más lejana desde el centro
        var MaxRadius = max(
            point_distance(CenterX, CenterY, 0, 0),
            point_distance(CenterX, CenterY, Width, 0),
            point_distance(CenterX, CenterY, 0, Height),
            point_distance(CenterX, CenterY, Width, Height)
        );

        var Radius = MaxRadius * Open;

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

            for (var Index = 0; Index <= Data.Segments; Index += 1)
            {
                var Angle = 360 * Index / Data.Segments;

                draw_vertex(CenterX + lengthdir_x(Radius, Angle), CenterY + lengthdir_y(Radius, Angle));
                draw_vertex(CenterX + lengthdir_x(Outer, Angle), CenterY + lengthdir_y(Outer, Angle));
            }

            draw_primitive_end();
        }
    }

    //Diagnóstico: borde del GUI, centro y tamaños
    if (Data.DebugGuide)
    {
        draw_set_alpha(1);
        draw_set_color(c_fuchsia);
        draw_rectangle(0, 0, Width - 1, Height - 1, true);
        draw_line(CenterX - 8, CenterY, CenterX + 8, CenterY);
        draw_line(CenterX, CenterY - 8, CenterX, CenterY + 8);
        draw_set_color(c_white);
        draw_text(4, Height - 24, "GUI " + string(Width) + "x" + string(Height)
            + "  Ventana " + string(window_get_width()) + "x" + string(window_get_height()));
    }

    draw_set_color(PreviousColor);
    draw_set_alpha(PreviousAlpha);
}