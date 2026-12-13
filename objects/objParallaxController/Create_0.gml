/// @description Sistema base de parallax: mueve capas de fondo según la cámara

enum PARALLAX_MODE { FACTOR, FIT }

//Conservar un solo controlador por room
if (instance_number(objParallaxController) > 1)
{
    instance_destroy();
    exit;
}

//Tamaño base de la vista, sin zoom
BaseWidth = 352;
BaseHeight = 198;

var CameraRef = instance_find(objCameraController, 0);

if (instance_exists(CameraRef))
{
    BaseWidth = CameraRef.ViewWidth;
    BaseHeight = CameraRef.ViewHeight;
}

Layers = [];

//=============================================================================
// AddLayer(LayerName, ModeX, FactorX, ModeY, FactorY, [Options])
//
// Registra una capa de fondo de la room para que el controlador la mueva
// según la cámara. El orden de las llamadas no importa: el orden de dibujo
// lo define la profundidad de cada capa en el editor de rooms.
// La posición x/y que tenga la capa en el editor se suma como desplazamiento.
//
// LayerName (string)
//   Nombre exacto de la capa de fondo en el editor de rooms. Si no existe se
//   avisa en la consola y la capa se ignora.
//
// ModeX / ModeY (PARALLAX_MODE)
//   Cómo se mueve la capa en cada eje.
//   - FACTOR: se mueve una fracción del movimiento de la cámara (ver Factor).
//             Es el modo para capas con repetición (tiles) en ese eje.
//   - FIT:    ajustado. La capa recorre todo su largo mientras la cámara
//             recorre toda la room: al inicio de la room se ve el inicio de
//             la capa y al final se ve su final. No necesita factor.
//             Si el eje no tiene recorrido de cámara, se ve la parte que
//             indique Anchor (ver Options).
//
// FactorX / FactorY (número)
//   Solo se usa en modo FACTOR; en FIT se ignora.
//   0     = la capa queda fija a la pantalla (no se mueve con la cámara).
//   0..1  = se mueve más lento que el terreno. Cuanto más cerca de 0, más
//           lejana parece (0.1 muy lenta, 0.5 a la mitad de velocidad).
//   1     = se mueve igual que el terreno (como un elemento del nivel).
//   > 1   = más rápida que el terreno (efecto de primer plano).
//
// Options (struct, opcional). Todos sus campos son opcionales y valen 0
// (o false) por defecto:
//
//   AnchorX / AnchorY (0 a 1)
//     Qué parte del sprite se ve cuando el sprite es mayor que la vista.
//     0 = parte inicial (izquierda / arriba), 0.5 = centro,
//     1 = parte final (derecha / abajo). Valores fuera de 0..1 muestran
//     zonas vacías fuera del sprite.
//     - En FIT: solo se usa si el eje no tiene recorrido de cámara (room
//       del mismo tamaño que la vista) o si el eje está bloqueado (Lock).
//     - En FACTOR: parte del sprite visible cuando la cámara está en el
//       punto indicado por Pivot.
//
//   PivotX / PivotY (0 a 1)
//     Solo en FACTOR. En qué punto del recorrido de la cámara se ve
//     exactamente la parte indicada por Anchor.
//     0 = cámara al inicio de la room (izquierda / arriba),
//     0.5 = a la mitad, 1 = al final (derecha / abajo).
//     Ejemplo: en un nivel donde la cámara empieza abajo, PivotY = 1 con
//     AnchorY = 1 muestra la parte inferior del sprite al comenzar.
//
//   OffsetX / OffsetY (píxeles)
//     Desplazamiento fijo añadido al final, para ajustes finos.
//     Positivo mueve la capa a la derecha / abajo; negativo a la izquierda /
//     arriba.
//
//   LockX / LockY (true o false)
//     Solo en FIT. Con true se ignora el progreso de la cámara en ese eje y
//     siempre se usa Anchor. Sirve cuando la room es un poco mayor que la
//     vista y la cámara casi no se mueve (por ejemplo nivel 2 sin
//     objCameraZone).
//
// Ejemplos:
//   AddLayer("Bg_Forest1", PARALLAX_MODE.FACTOR, 0.5, PARALLAX_MODE.FIT, 0);
//   AddLayer("Bg_Cave1", PARALLAX_MODE.FACTOR, 0.5, PARALLAX_MODE.FIT, 0,
//            { AnchorY: 0.5, LockY: true });
//   AddLayer("Bg_Sky2", PARALLAX_MODE.FIT, 0, PARALLAX_MODE.FACTOR, 0.15,
//            { AnchorX: 0.5, AnchorY: 1, PivotY: 1 });
//=============================================================================

//Registrar una capa de fondo de la room
//FACTOR: se mueve a una fracción de la cámara (0 = fija a la pantalla, 1 = como el mundo)
//FIT: recorre todo su largo mientras la cámara recorre toda la room
AddLayer = function(LayerName, ModeX, FactorX, ModeY, FactorY, Options = {})
{
    var LayerId = layer_get_id(LayerName);

    if (LayerId == -1)
    {
        show_debug_message("Parallax: no existe la capa " + LayerName);
        return;
    }

    var BackgroundId = layer_background_get_id(LayerId);
    var SpriteId = layer_background_get_sprite(BackgroundId);

    //Valores por defecto de las opciones; las recibidas los reemplazan
    var Settings = { AnchorX: 0, AnchorY: 0, PivotX: 0, PivotY: 0, OffsetX: 0, OffsetY: 0, LockX: false, LockY: false };
    var OptionNames = variable_struct_get_names(Options);

    for (var NameIndex = 0; NameIndex < array_length(OptionNames); NameIndex += 1)
    {
        Settings[$ OptionNames[NameIndex]] = Options[$ OptionNames[NameIndex]];
    }

    array_push(Layers, {
        LayerId: LayerId,
        ModeX: ModeX,
        FactorX: FactorX,
        ModeY: ModeY,
        FactorY: FactorY,
        AnchorX: Settings.AnchorX,
        AnchorY: Settings.AnchorY,
        PivotX: Settings.PivotX,
        PivotY: Settings.PivotY,
        OffsetX: Settings.OffsetX,
        OffsetY: Settings.OffsetY,
        LockX: Settings.LockX,
        LockY: Settings.LockY,
        BaseX: layer_get_x(LayerId),
        BaseY: layer_get_y(LayerId),
        SpriteWidth: sprite_get_width(SpriteId),
        SpriteHeight: sprite_get_height(SpriteId)
    });
};

//Posición de una capa en un eje
AxisPosition = function(Mode, Factor, Ref, Range, ViewSize, SpriteSize, Anchor, Pivot, Base, Offset, Lock)
{
    if (Mode == PARALLAX_MODE.FIT)
    {
        //Con recorrido de cámara usa su progreso; sin recorrido, o bloqueado, usa el ancla
        var Progress = Anchor;

        if (Range > 0 && !Lock)
        {
            Progress = clamp(Ref / Range, 0, 1);
        }

        return Base + Offset + Ref - Progress * (SpriteSize - ViewSize);
    }

    //FACTOR: con la cámara en Pivot * Range se ve la parte Anchor de la capa
    var PivotPos = Pivot * max(Range, 0);

    return Base + Offset + PivotPos + Anchor * (ViewSize - SpriteSize) + (Ref - PivotPos) * (1 - Factor);
};

//Colocar todas las capas según la posición actual de la cámara
UpdateLayers = function()
{
    var CameraId = view_camera[0];

    //Esquina de la vista base, calculada desde el centro para que el zoom no la mueva
    var RefX = camera_get_view_x(CameraId) + camera_get_view_width(CameraId) * 0.5 - BaseWidth * 0.5;
    var RefY = camera_get_view_y(CameraId) + camera_get_view_height(CameraId) * 0.5 - BaseHeight * 0.5;

    var RangeX = room_width - BaseWidth;
    var RangeY = room_height - BaseHeight;

    for (var Index = 0; Index < array_length(Layers); Index += 1)
    {
        var Item = Layers[Index];

        var LayerX = AxisPosition(
            Item.ModeX, Item.FactorX, RefX, RangeX, BaseWidth, Item.SpriteWidth,
            Item.AnchorX, Item.PivotX, Item.BaseX, Item.OffsetX
        );

        var LayerY = AxisPosition(
            Item.ModeY, Item.FactorY, RefY, RangeY, BaseHeight, Item.SpriteHeight,
            Item.AnchorY, Item.PivotY, Item.BaseY, Item.OffsetY
        );

        layer_x(Item.LayerId, round(LayerX));
        layer_y(Item.LayerId, round(LayerY));
    }
};