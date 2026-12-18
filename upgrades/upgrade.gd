class_name Upgrade
extends Resource

enum Stat { 
	MOV_SPEED, MAX_HEALTH, RESTORE_HEALTH,
	WPN_DAMAGE, PICKUP_RANGE, PROJECTILE_SPEED,
	PROJECTILE_AMOUNT, XP_GAIN
	}

@export var display_name: String
@export var description: String
@export var stat: Stat
@export var amount: float # Amount in % (amount 15 = 15% = 1.15)
