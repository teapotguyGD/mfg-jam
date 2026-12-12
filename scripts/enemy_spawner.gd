extends Node2D

@onready var gauntlet: Node = $"../.."
@onready var enemies: Node = $"../../Enemies"
@onready var drinks: Node = $"../../../Drinks"

const GROUND_ENEMY = preload("uid://b02i6tuycjkui")
const BASIC_ENEMY = preload("uid://l3wxq6wreeye")
const AIR_ENEMY = preload("uid://coyam2khqio4s")
const ENERGY_DRINK = preload("uid://bowdhikca77go")
const BOSS = preload("uid://dt5ak3fr6ujgq")
const FINISH_AREA = preload("uid://b1c4btgqj35i3")

signal spawn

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
			elif metaEnemy == "boss":
				enemyPreload = BOSS
			elif metaEnemy == "finish":
				enemyPreload = FINISH_AREA
			
			var newEnemy = enemyPreload.instantiate()
			newEnemy.global_position = global_position
			
			if drink:
				drinks.add_child(newEnemy)
			elif metaEnemy == "finish":
				newEnemy.get_node("CollisionShape2D").scale = 500
			else: enemies.add_child(newEnemy)
			
			spawn.emit(newEnemy)
