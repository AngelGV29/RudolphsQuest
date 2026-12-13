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
AddLayer = function(LayerName, ModeX, FactorX, ModeY, FactorY)
{
    var LayerId = layer_get_id(LayerName);

    if (LayerId == -1)
    {
        show_debug_message("Parallax: no existe la capa " + LayerName);
        return;
    }

    var BackgroundId = layer_background_get_id(LayerId);
    var SpriteId = layer_background_get_sprite(BackgroundId);

    array_push(Layers, {
        LayerId: LayerId,
        ModeX: ModeX,
        FactorX: FactorX,
        ModeY: ModeY,
        FactorY: FactorY,
        BaseX: layer_get_x(LayerId),
        BaseY: layer_get_y(LayerId),
        SpriteWidth: sprite_get_width(SpriteId),
        SpriteHeight: sprite_get_height(SpriteId)
    });
};

//Colocar todas las capas según la posición actual de la cámara
UpdateLayers = function()
{
    var CameraId = view_camera[0];

    //Esquina de la vista base, calculada desde el centro para que el zoom no la mueva
    var RefX = camera_get_view_x(CameraId) + camera_get_view_width(CameraId) * 0.5 - BaseWidth * 0.5;
    var RefY = camera_get_view_y(CameraId) + camera_get_view_height(CameraId) * 0.5 - BaseHeight * 0.5;

    //Progreso de la cámara dentro de la room (0 a 1)
    var RangeX = room_width - BaseWidth;
    var RangeY = room_height - BaseHeight;
    var ProgressX = 0;
    var ProgressY = 0;

    if (RangeX > 0)
    {
        ProgressX = clamp(RefX / RangeX, 0, 1);
    }

    if (RangeY > 0)
    {
        ProgressY = clamp(RefY / RangeY, 0, 1);
    }

    for (var Index = 0; Index < array_length(Layers); Index += 1)
    {
        var Item = Layers[Index];
        var LayerX = Item.BaseX;
        var LayerY = Item.BaseY;

        if (Item.ModeX == PARALLAX_MODE.FIT)
        {
            LayerX += RefX - ProgressX * (Item.SpriteWidth - BaseWidth);
        }
        else
        {
            LayerX += RefX * (1 - Item.FactorX);
        }

        if (Item.ModeY == PARALLAX_MODE.FIT)
        {
            LayerY += RefY - ProgressY * (Item.SpriteHeight - BaseHeight);
        }
        else
        {
            LayerY += RefY * (1 - Item.FactorY);
        }

        layer_x(Item.LayerId, round(LayerX));
        layer_y(Item.LayerId, round(LayerY));
    }
};