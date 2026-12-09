extends Node2D

@onready var gauntlet: Node = $"../.."
@onready var enemies: Node = $"../../Enemies"

const GROUND_ENEMY = preload("uid://b02i6tuycjkui")
const BASIC_ENEMY = preload("uid://l3wxq6wreeye")
const AIR_ENEMY = preload("uid://coyam2khqio4s")


func _ready() -> void:
	gauntlet.spawnEnemies.connect(spawn_enemy)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func spawn_enemy(activatedSpawners):
	for spawner in activatedSpawners:
		if spawner == self:
			var enemyPreload
			
			var metaEnemy = get_meta("enemy", null)
			if metaEnemy == "basic":
				enemyPreload = BASIC_ENEMY
			elif metaEnemy == "air":
				enemyPreload = AIR_ENEMY
			elif metaEnemy == "ground":
				enemyPreload = GROUND_ENEMY
			
			var newEnemy = enemyPreload.instantiate()
			newEnemy.global_position = global_position
			enemies.add_child(newEnemy)
