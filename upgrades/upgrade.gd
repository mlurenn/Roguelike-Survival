class_name Upgrade
extends Resource

enum Stat { 
	MOV_SPEED,
	MAX_HEALTH, RESTORE_HEALTH,
	PICKUP_RANGE, XP_GAIN,
	PROJECTILE_SPEED, PROJECTILE_AMOUNT, PROJECTILE_PIERCING,
	WEAPON_DAMAGE, ATTACK_SPEED, ATTACK_RANGE
	}

@export var display_name: String
@export var description: String
@export var stat: Stat
@export var amount: float
