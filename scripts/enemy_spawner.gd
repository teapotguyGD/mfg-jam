extends Node2D

@onready var gauntlet: Node = $"../.."
@onready var enemies: Node = $"../../Enemies"
@onready var drinks: Node = $"../../../Drinks"

const GROUND_ENEMY = preload("uid://b02i6tuycjkui")
const BASIC_ENEMY = preload("uid://l3wxq6wreeye")
const AIR_ENEMY = preload("uid://coyam2khqio4s")
const ENERGY_DRINK = preload("uid://bowdhikca77go")

func _ready() -> void:
	gauntlet.spawnEnemies.connect(spawn_enemy)

func spawn_enemy(activatedSpawners):
	for spawner in activatedSpawners:
		if spawner == self:
			var enemyPreload
			var drink = false
			
			var metaEnemy = get_meta("enemy", null)
			if metaEnemy == "basic":
				enemyPreload = BASIC_ENEMY
			elif metaEnemy == "air":
				enemyPreload = AIR_ENEMY
			elif metaEnemy == "ground":
				enemyPreload = GROUND_ENEMY
			elif metaEnemy == "drink":
				enemyPreload = ENERGY_DRINK
				drink = true
			
			var newEnemy = enemyPreload.instantiate()
			newEnemy.global_position = global_position
			
			if drink:
				drinks.add_child(newEnemy)
			else: enemies.add_child(newEnemy)
