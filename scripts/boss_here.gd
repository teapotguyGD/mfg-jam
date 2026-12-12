extends Node

@onready var enemy_spawner: Node2D = $"../gauntlet/Spawners/enemySpawner"

signal bossAdded
signal bossHurt

var BOSS

func _ready() -> void:
	enemy_spawner.spawn.connect(spawned)

func spawned(boss) -> void:
	bossAdded.emit(boss)
	BOSS = boss
	BOSS.hurt.connect(onBossHurt)

func onBossHurt(health, maxHealth):
	bossHurt.emit(health, maxHealth)
