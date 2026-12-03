/// @description Impulsa a los objetos con gravedad apoyados encima

//Volver al sprite de reposo al terminar el rebote
if (BounceTimer > 0)
{
    BounceTimer -= 1;

    if (BounceTimer == 0)
    {
        sprite_index = RestSprite;
        image_index = 0;
        image_speed = 0;
    }
}

var Players = [];
var Enemies = [];
var Pickups = [];

with (objPlayer) array_push(Players, id);
with (objEnemy) array_push(Enemies, id);
with (objPickupPhysical) array_push(Pickups, id);

//Jugador
for (var Index = 0; Index < array_length(Players); Index += 1)
{
    var Player = Players[Index];

    if (!instance_exists(Player)) continue;
    if (Player.ActionState == PLAYER_ACTION_STATE.DEAD) continue;
    if (!IsStandingOnTop(Player)) continue;

    var Impulse = BounceSpeed;

    if (GameActionActive(GAME_ACTION.JUMP))
    {
        Impulse = BounceSpeedHeld;
    }

    BounceTarget(Player, Impulse);

    //Conservar el impulso horizontal igual que en un salto normal
    var AirLimit = Player.MaxWalkSpeed;

    if (GameActionActive(GAME_ACTION.RUN))
    {
        AirLimit = Player.MaxRunSpeed;
    }

    Player.AirMaxSpeed = max(abs(Player.HSpeed), AirLimit);

    Player.BounceActive = true;
    Player.CoyoteTimer = 0;
    Player.JumpBufferTimer = 0;
}

//Enemigos con gravedad
for (var Index = 0; Index < array_length(Enemies); Index += 1)
{
    var Enemy = Enemies[Index];

    if (!instance_exists(Enemy)) continue;
    if (Enemy.RemovedFromLevel || Enemy.Carrier != noone) continue;
    if (!Enemy.UsesGravity || Enemy.IgnoresTerrain) continue;

    if (
        Enemy.EnemyState == ENEMY_STATE.THROWN
        || Enemy.EnemyState == ENEMY_STATE.DEFEATED
    )
    {
        continue;
    }

    if (!IsStandingOnTop(Enemy)) continue;

    BounceTarget(Enemy, BounceSpeed);
}

//Recogibles con gravedad
for (var Index = 0; Index < array_length(Pickups); Index += 1)
{
    var Pickup = Pickups[Index];

    if (!instance_exists(Pickup)) continue;
    if (Pickup.Collected) continue;
    if (!IsStandingOnTop(Pickup)) continue;

    BounceTarget(Pickup, BounceSpeed);
}