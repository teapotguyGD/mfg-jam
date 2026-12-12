extends Node2D

@onready var drinksNode = $"../Drinks"

var respawnTime = 10 # in seconds

const ENERGY_DRINK = preload("uid://bowdhikca77go")

func _ready() -> void:
	spawn_drink()

func spawn_drink():
	var newDrink = ENERGY_DRINK.instantiate()
	newDrink.global_position = global_position
	newDrink.collected.connect(func():
		await get_tree().create_timer(respawnTime).timeout
		spawn_drink()
	)
	drinksNode.add_child(newDrink)
