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
MarginX = 3; //separación con los costados
MarginY = 3; //separación con el borde superior
IconSize = 16;
RowHeight = 16;
RowGap = 2; //separación entre filas
ElementGap = 4; //separación entre elementos
TextGap = 2; //separación entre icono y texto
IconGap = 0; //separación entre corazones o esmeraldas contiguos
TextOffsetY = 0; //ajuste vertical fino del texto

//Formato
CounterDigits = 2;
ScoreDigits = 10;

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

//Texto centrado verticalmente en su fila, con borde opcional
DrawLabel = function(X, RowY, Text)
{
    var TextX = floor(X);
    var TextY = floor(RowY + RowHeight * 0.5 + TextOffsetY);

    if (OutlineEnabled)
    {
        draw_set_color(OutlineColor);

        for (var OffsetY = -1; OffsetY <= 1; OffsetY += 1)
        {
            for (var OffsetX = -1; OffsetX <= 1; OffsetX += 1)
            {
                if (OffsetX != 0 || OffsetY != 0)
                {
                    draw_text(TextX + OffsetX, TextY + OffsetY, Text);
                }
            }
        }
    }

    draw_set_color(TextColor);
    draw_text(TextX, TextY, Text);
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
    draw_set_valign(fa_middle);

    var GuiW = display_get_gui_width();
    var RightX = GuiW - MarginX;
    var Row1Y = MarginY;
    var Row2Y = MarginY + RowHeight + RowGap;
    var X = MarginX;

    //Izquierda, fila 1: vidas, monedas y diamantes
    var Icons = [SprLives, SprCoin, SprDiamond];
    var Values = [Game.Lives, Game.Coins, Game.Diamonds];
    var CounterWidth = string_width(string_repeat("0", CounterDigits));

    draw_set_halign(fa_left);

    for (var CounterIndex = 0; CounterIndex < 3; CounterIndex += 1)
    {
        DrawIcon(Icons[CounterIndex], X, Row1Y);
        DrawLabel(
            X + IconSize + TextGap,
            Row1Y,
            string(Values[CounterIndex])
        );

        X += IconSize + TextGap + CounterWidth + ElementGap;
    }

    //Izquierda, fila 2: corazones de HP y escudo (se pierden de derecha a izquierda)
    X = MarginX;

    for (var HeartIndex = 0; HeartIndex < Data.MaxHp; HeartIndex += 1)
    {
        var HeartSprite = SprHeartEmpty;

        if (HeartIndex < Data.Hp)
        {
            HeartSprite = SprHeart;
        }

        DrawIcon(HeartSprite, X, Row2Y);
        X += IconSize + IconGap;
    }

    X += ElementGap - IconGap;

    for (var ShieldIndex = 0; ShieldIndex < min(Data.Shield, Data.MaxShield); ShieldIndex += 1)
    {
        DrawIcon(SprShield, X, Row2Y);
        X += IconSize + IconGap;
    }

    //Centro: icono del temporizador arriba y tiempo debajo
    if (Data.TimerEnabled)
    {
        DrawIcon(SprTimer, GuiW * 0.5 - IconSize * 0.5, Row1Y);

        draw_set_halign(fa_center);
        DrawLabel(GuiW * 0.5, Row2Y, string(Data.TimeSeconds));
    }

    //Derecha, fila 1: puntaje de 10 dígitos
    var ScoreLimit = power(10, ScoreDigits) - 1;
    var ScoreText = string_replace_all(
        string_format(min(Game.Score, ScoreLimit), ScoreDigits, 0),
        " ",
        "0"
    );

    draw_set_halign(fa_right);
    DrawLabel(RightX, Row1Y, ScoreText);

    if (SprScore != -1)
    {
        DrawIcon(
            SprScore,
            RightX - string_width(ScoreText) - TextGap - IconSize,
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