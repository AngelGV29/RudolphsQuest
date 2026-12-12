/// @description Inicializa la GUI de gameplay

//Conservar una sola instancia
if (instance_number(objHud) > 1)
{
    instance_destroy();
    exit;
}

Game = instance_find(objGame, 0);

//Tamaño lógico de la GUI: el mismo de la vista de la cámara
GuiWidth = 352;
GuiHeight = 198;

var CameraRef = instance_find(objCameraController, 0);

if (instance_exists(CameraRef))
{
    GuiWidth = CameraRef.ViewWidth;
    GuiHeight = CameraRef.ViewHeight;
}

display_set_gui_size(GuiWidth, GuiHeight);

//Distribución en píxeles de GUI
MarginX = 2; //separación con los costados
MarginY = 2; //separación con el borde superior
RowHeight = 14;
RowGap = 2; //separación entre filas
ElementGap = 3; //separación entre elementos
TextGap = 2; //separación entre icono y texto
IconGap = 0; //separación entre corazones o esmeraldas contiguos
TextOffsetY = 0; //ajuste vertical fino del texto
LivesIconOffsetY = -5;  //ajuste vertical fino del icono de vidas
LivesPrefix = "x"; //texto antes del número de vidas
ScoreLabel = "SCORE:";
ScoreLabelGap = 3; //separación entre "SCORE:" y los dígitos
DebugGuides = false; //true = dibuja el contorno de cada fila para calibrar

//Transparencia cuando el jugador sube hasta el HUD
FadeEnabled = true;
FadeAlpha = 0.35; //opacidad mientras el jugador está en la franja del HUD
FadeSpeed = 0.2; //velocidad de cambio por cuadro (0 a 1)
FadePaddingY = 3; //píxeles extra bajo la segunda fila
HudAlpha = 1;
HudSurface = -1;

//Formato
CounterDigits = 2;
ScoreDigits = 10;
TimeDigits = 3; //dígitos reservados para el tiempo, para que el grupo no se mueva
LetterSpacing = 2; //píxeles extra entre letras (negativo = más juntas)

//Texto
TextFont = fntHud;
TextColor = c_white;
OutlineEnabled = true;
OutlineColor = c_black;

//Iconos (-1 = sin icono)
SprLives = sprHudLives;
SprCoin = sprHudCoin;
SprDiamond = sprHudDiamond;
SprHeart = sprHudHeart;
SprHeartEmpty = sprHudHeartEmpty;
SprShield = sprHudShield;
SprTimer = sprHudTimer;
SprEmerald = sprHudEmerald;
SprEmeraldEmpty = sprHudEmeraldEmpty;
SprScore = -1;

//Datos copiados mientras existen jugador y nivel (la pausa los desactiva)
Data = { Hp: 0, MaxHp: 4, Shield: 0, MaxShield: 4, TimerEnabled: false, TimeSeconds: 0 };

RefreshData = function()
{
    var Player = instance_find(objPlayer, 0);

    if (instance_exists(Player))
    {
        Data.Hp = Player.Hp;
        Data.MaxHp = Player.MaxHp;
        Data.Shield = Player.Shield;
        Data.MaxShield = Player.MaxShield;
    }

    var Level = instance_find(objLevelController, 0);

    if (instance_exists(Level))
    {
        Data.TimerEnabled = Level.TimerEnabled;
        Data.TimeSeconds = Level.TimeSeconds;
    }
};

//Ancho y alto reales del dibujo, según la máscara de colisión del sprite
IconWidth = function(Sprite)
{
    if (Sprite == -1)
    {
        return 0;
    }

    return sprite_get_bbox_right(Sprite) - sprite_get_bbox_left(Sprite) + 1;
};

IconHeight = function(Sprite)
{
    if (Sprite == -1)
    {
        return 0;
    }

    return sprite_get_bbox_bottom(Sprite) - sprite_get_bbox_top(Sprite) + 1;
};

//Dibuja el icono con su borde izquierdo en X y centrado verticalmente en su área
//(por defecto, una fila). Devuelve el ancho del dibujo. Requiere origen (0, 0).
DrawIcon = function(Sprite, X, RowY, AreaHeight = -1)
{
    if (Sprite == -1)
    {
        return 0;
    }

    if (AreaHeight < 0)
    {
        AreaHeight = RowHeight;
    }

    var ArtHeight = IconHeight(Sprite);
    var DrawX = floor(X) - sprite_get_bbox_left(Sprite);
    var DrawY = RowY + floor((AreaHeight - ArtHeight) * 0.5) - sprite_get_bbox_top(Sprite);

    draw_sprite(Sprite, 0, DrawX, DrawY);

    return IconWidth(Sprite);
};

//Ancho de un texto con el espaciado entre letras
MeasureText = function(Text)
{
    var Length = string_length(Text);

    if (Length == 0)
    {
        return 0;
    }

    var Total = 0;

    for (var CharIndex = 1; CharIndex <= Length; CharIndex += 1)
    {
        Total += string_width(string_char_at(Text, CharIndex));
    }

    return Total + (Length - 1) * LetterSpacing;
};

//Dibuja un texto letra por letra, desde X hacia la derecha
DrawChars = function(X, Y, Text)
{
    var CharX = X;
    var Length = string_length(Text);

    for (var CharIndex = 1; CharIndex <= Length; CharIndex += 1)
    {
        var Character = string_char_at(Text, CharIndex);

        draw_text(CharX, Y, Character);
        CharX += string_width(Character) + LetterSpacing;
    }
};

//Texto centrado verticalmente en su fila, con borde opcional y alineación propia
DrawLabel = function(X, RowY, Text, HAlign = fa_left)
{
    var TextX = floor(X);

    if (HAlign == fa_center)
    {
        TextX = floor(X - MeasureText(Text) * 0.5);
    }
    else if (HAlign == fa_right)
    {
        TextX = floor(X - MeasureText(Text));
    }

    var TextY = floor(RowY + RowHeight * 0.5 + TextOffsetY);

    //Primero todos los bordes y después el relleno, para que no se tapen entre letras
    if (OutlineEnabled)
    {
        draw_set_color(OutlineColor);

        for (var OffsetY = -1; OffsetY <= 1; OffsetY += 1)
        {
            for (var OffsetX = -1; OffsetX <= 1; OffsetX += 1)
            {
                if (OffsetX != 0 || OffsetY != 0)
                {
                    DrawChars(TextX + OffsetX, TextY + OffsetY, Text);
                }
            }
        }
    }

    draw_set_color(TextColor);
    DrawChars(TextX, TextY, Text);
};

DrawHudContent = function()
{
    if (!instance_exists(Game))
    {
        Game = instance_find(objGame, 0);

        if (!instance_exists(Game))
        {
            return;
        }
    }

    RefreshData();

    var PreviousFont = draw_get_font();
    var PreviousColor = draw_get_color();
    var PreviousAlpha = draw_get_alpha();
    var PreviousHAlign = draw_get_halign();
    var PreviousVAlign = draw_get_valign();

    draw_set_font(TextFont);
    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);

    var GuiW = display_get_gui_width();
    var RightX = GuiW - MarginX;
    var Row1Y = MarginY;
    var Row2Y = MarginY + RowHeight + RowGap;
    var CounterWidth = MeasureText(string_repeat("0", CounterDigits));
    var X = MarginX;
    var IconW = 0;

    //Izquierda: icono de vidas alto, centrado a lo largo de las dos filas
    var LivesAreaHeight = RowHeight * 2 + RowGap;
    var LivesWidth = MeasureText(LivesPrefix + string_repeat("0", CounterDigits));

    IconW = DrawIcon(SprLives, X, Row1Y + LivesIconOffsetY, LivesAreaHeight);

    //El resto de la zona izquierda empieza a la derecha del icono
    var LeftContentX = X + IconW + TextGap;

    //Fila 1: número de vidas y corazones (el escudo se superpone a la salud)
    DrawLabel(LeftContentX, Row1Y, LivesPrefix + string(Game.Lives));

    X = LeftContentX + LivesWidth + ElementGap;

    for (var HeartIndex = 0; HeartIndex < Data.MaxHp; HeartIndex += 1)
    {
        var HeartSprite = SprHeartEmpty;

        if (HeartIndex < Data.Hp)
        {
            HeartSprite = SprHeart;
        }

        if (HeartIndex < Data.Shield)
        {
            HeartSprite = SprShield;
        }

        X += DrawIcon(HeartSprite, X, Row1Y) + IconGap;
    }

    //Fila 2: monedas y diamantes
    var Icons = [SprCoin, SprDiamond];
    var Values = [Game.Coins, Game.Diamonds];

    X = LeftContentX;

    for (var CounterIndex = 0; CounterIndex < 2; CounterIndex += 1)
    {
        IconW = DrawIcon(Icons[CounterIndex], X, Row2Y);
        DrawLabel(
            X + IconW + TextGap,
            Row2Y,
            string(Values[CounterIndex])
        );

        X += IconW + TextGap + CounterWidth + ElementGap;
    }

    //Centro, fila 1: icono del temporizador y tiempo, centrados como un grupo
    if (Data.TimerEnabled)
    {
        var TimeText = string(Data.TimeSeconds);
        var TimeSlots = max(TimeDigits, string_length(TimeText));
        var TimeWidth = MeasureText(string_repeat("0", TimeSlots));
        var TimerW = IconWidth(SprTimer);
        var GroupWidth = TimerW + TextGap + TimeWidth;
        var GroupX = GuiW * 0.5 - GroupWidth * 0.5;

        DrawIcon(SprTimer, GroupX, Row1Y);
        DrawLabel(GroupX + TimerW + TextGap, Row1Y, TimeText);
    }

    //Derecha, fila 1: "SCORE:" y puntaje de 10 dígitos
    var ScoreLimit = power(10, ScoreDigits) - 1;
    var ScoreText = string_replace_all(
        string_format(min(Game.Score, ScoreLimit), ScoreDigits, 0),
        " ",
        "0"
    );

    DrawLabel(RightX, Row1Y, ScoreText, fa_right);
    DrawLabel(
        RightX - MeasureText(ScoreText) - ScoreLabelGap,
        Row1Y,
        ScoreLabel,
        fa_right
    );

    //Derecha, fila 2: esmeraldas del nivel
    var EmeraldCount = array_length(Game.AttemptEmeralds);
    var EmeraldW = IconWidth(SprEmerald);
    var BlockWidth = EmeraldCount * EmeraldW + (EmeraldCount - 1) * IconGap;

    X = RightX - BlockWidth;

    for (var EmeraldIndex = 0; EmeraldIndex < EmeraldCount; EmeraldIndex += 1)
    {
        var EmeraldSprite = SprEmeraldEmpty;

        if (Game.AttemptEmeralds[EmeraldIndex])
        {
            EmeraldSprite = SprEmerald;
        }

        X += DrawIcon(EmeraldSprite, X, Row2Y) + IconGap;
    }

    //Guías de calibración: contorno de cada fila
    if (DebugGuides)
    {
        draw_set_color(c_fuchsia);
        draw_set_alpha(0.6);
        draw_rectangle(0, Row1Y, GuiW - 1, Row1Y + RowHeight - 1, true);
        draw_rectangle(0, Row2Y, GuiW - 1, Row2Y + RowHeight - 1, true);
    }

    draw_set_font(PreviousFont);
    draw_set_color(PreviousColor);
    draw_set_alpha(PreviousAlpha);
    draw_set_halign(PreviousHAlign);
    draw_set_valign(PreviousVAlign);
};

//Ajusta la opacidad según si el jugador está dentro de la franja del HUD
UpdateFade = function()
{
    var Player = instance_find(objPlayer, 0);

    //En pausa el jugador no existe: se conserva el último valor
    if (!instance_exists(Player))
    {
        return;
    }

    var Target = 1;

    if (FadeEnabled)
    {
        var CameraId = view_camera[0];
        var ScaleY = display_get_gui_height() / max(1, camera_get_view_height(CameraId));
        var PlayerTop = (Player.bbox_top - camera_get_view_y(CameraId)) * ScaleY;
        var BandBottom = MarginY + RowHeight * 2 + RowGap + FadePaddingY;

        if (PlayerTop < BandBottom)
        {
            Target = FadeAlpha;
        }
    }

    HudAlpha = lerp(HudAlpha, Target, FadeSpeed);

    if (abs(HudAlpha - Target) < 0.01)
    {
        HudAlpha = Target;
    }
};

//Dibuja la GUI, con transparencia de grupo cuando hace falta
DrawHud = function()
{
    UpdateFade();

    if (HudAlpha >= 0.999)
    {
        DrawHudContent();
        return;
    }

    var SurfaceW = display_get_gui_width();
    var SurfaceH = display_get_gui_height();

    if (!surface_exists(HudSurface))
    {
        HudSurface = surface_create(SurfaceW, SurfaceH);
    }

    surface_set_target(HudSurface);
    draw_clear_alpha(c_black, 0);
    DrawHudContent();
    surface_reset_target();

    draw_surface_ext(HudSurface, 0, 0, 1, 1, 0, c_white, HudAlpha);
};

RefreshData();