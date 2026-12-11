//GUI de gameplay: solo en rooms con jugador
if (instance_exists(objPlayer) && !instance_exists(objHud))
{
    instance_create_layer(0, 0, "System", objHud);
}