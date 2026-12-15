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
            Item.AnchorX, Item.PivotX, Item.BaseX, Item.OffsetX, Item.LockX
        );

        var LayerY = AxisPosition(
            Item.ModeY, Item.FactorY, RefY, RangeY, BaseHeight, Item.SpriteHeight,
            Item.AnchorY, Item.PivotY, Item.BaseY, Item.OffsetY, Item.LockY
        );

        layer_x(Item.LayerId, round(LayerX));
        layer_y(Item.LayerId, round(LayerY));
    }
};