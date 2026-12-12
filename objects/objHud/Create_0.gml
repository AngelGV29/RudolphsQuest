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
IconSize = 14;
RowHeight = 14;
RowGap = 1; //separación entre filas
ElementGap = 2; //separación entre elementos
TextGap = 1; //separación entre icono y texto
IconGap = 0; //separación entre corazones o esmeraldas contiguos
TextOffsetY = 0; //ajuste vertical fino del texto

//Formato
CounterDigits = 2;
ScoreDigits = 10;
TimeDigits = 3; //dígitos reservados para el tiempo, para que el grupo no se mueva
LetterSpacing = 1; //píxeles extra entre letras (negativo = más juntas)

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

DrawIcon = function(Sprite, X, Y)
{
    if (Sprite == -1)
    {
        return;
    }

    draw_sprite(
        Sprite,
        0,
        floor(X) + sprite_get_xoffset(Sprite),
        floor(Y) + sprite_get_yoffset(Sprite)
    );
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

DrawHud = function()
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

    //Izquierda, fila 1: vidas y corazones (el escudo se superpone a la salud)
    DrawIcon(SprLives, X, Row1Y);
    DrawLabel(X + IconSize + TextGap, Row1Y, string(Game.Lives));

    X += IconSize + TextGap + CounterWidth + ElementGap;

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

        DrawIcon(HeartSprite, X, Row1Y);
        X += IconSize + IconGap;
    }

    //Izquierda, fila 2: monedas y diamantes
    var Icons = [SprCoin, SprDiamond];
    var Values = [Game.Coins, Game.Diamonds];

    X = MarginX;

    for (var CounterIndex = 0; CounterIndex < 2; CounterIndex += 1)
    {
        DrawIcon(Icons[CounterIndex], X, Row2Y);
        DrawLabel(
            X + IconSize + TextGap,
            Row2Y,
            string(Values[CounterIndex])
        );

        X += IconSize + TextGap + CounterWidth + ElementGap;
    }

    //Centro, fila 1: icono del temporizador y tiempo, centrados como un grupo
    if (Data.TimerEnabled)
    {
        var TimeText = string(Data.TimeSeconds);
        var TimeSlots = max(TimeDigits, string_length(TimeText));
        var TimeWidth = MeasureText(string_repeat("0", TimeSlots));
        var GroupWidth = IconSize + TextGap + TimeWidth;
        var GroupX = GuiW * 0.5 - GroupWidth * 0.5;

        DrawIcon(SprTimer, GroupX, Row1Y);
        DrawLabel(GroupX + IconSize + TextGap, Row1Y, TimeText);
    }

    //Derecha, fila 1: puntaje de 10 dígitos
    var ScoreLimit = power(10, ScoreDigits) - 1;
    var ScoreText = string_replace_all(
        string_format(min(Game.Score, ScoreLimit), ScoreDigits, 0),
        " ",
        "0"
    );

    DrawLabel(RightX, Row1Y, ScoreText, fa_right);

    if (SprScore != -1)
    {
        DrawIcon(
            SprScore,
            RightX - MeasureText(ScoreText) - TextGap - IconSize,
            Row1Y
        );
    }

    //Derecha, fila 2: esmeraldas del nivel
    var EmeraldCount = array_length(Game.AttemptEmeralds);
    var BlockWidth = EmeraldCount * IconSize + (EmeraldCount - 1) * IconGap;

    X = RightX - BlockWidth;

    for (var EmeraldIndex = 0; EmeraldIndex < EmeraldCount; EmeraldIndex += 1)
    {
        var EmeraldSprite = SprEmeraldEmpty;

        if (Game.AttemptEmeralds[EmeraldIndex])
        {
            EmeraldSprite = SprEmerald;
        }

        DrawIcon(EmeraldSprite, X, Row2Y);
        X += IconSize + IconGap;
    }

    draw_set_font(PreviousFont);
    draw_set_color(PreviousColor);
    draw_set_alpha(PreviousAlpha);
    draw_set_halign(PreviousHAlign);
    draw_set_valign(PreviousVAlign);
};

RefreshData();