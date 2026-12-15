/// @description Inicializa el comportamiento del duende salvaje

//Inicializar propiedades heredadas
event_inherited();

//Permitir que el duende sea aplastado
CanBeFlattened = true;
CanBeCarried = true;
CanBeHitByThrown = true;
DropsDiamond = true;

//Sonido al dañar al jugador
DamageLaughSound = sndLaughterGoblin;
DamageLaughGain = 1;

//Recursos de cada estado
StateSpriteNormal = sprWildGoblinPlaceholder;
StateMaskNormal = sprWildGoblinMask;
StateAnimSpeedNormal = 1;

StateSpriteFlattened = sprWildGoblinFlattenedPlaceholder;
StateMaskFlattened = sprWildGoblinFlattenedMask;

StateSpriteWaking = sprWildGoblinWakingPlaceholder;

//Efecto visual de derrota
DefeatSprite = sprWildGoblinDefeated;
DefeatFrames = 18;

//Propiedades del duende
ContactDamage = 1;
MoveSpeed = 0.50;

UsesGravity = true;
Gravity = 0.16;
MaxFallSpeed = 5.90;
Facing = -1;

//Avanzar constantemente
UpdateNormalState = function()
{
    HSpeed = MoveSpeed * Facing;
};

//Girar al tocar una pared
OnWallHit = function()
{
    Facing *= -1;
    HSpeed = 0;
};

//Girar si dañó al jugador desde atrás
OnPlayerDamaged = function(Player, PlayerSide)
{
    PlayEnemySound(DamageLaughSound, DamageLaughGain);
    
    var HitFromBehind =
        PlayerSide == -Facing;

    if (HitFromBehind)
    {
        Facing = PlayerSide;

        HSpeed =
            MoveSpeed
            * Facing;

        image_xscale = Facing;
    }
};

//Aplicar también las propiedades del estado inicial
OnStateEnter(EnemyState);