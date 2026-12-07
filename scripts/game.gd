extends Node2D

@onready var drinks: Node = $currentStage/Drinks
@onready var fans: Node = $currentStage/Fans

signal energyDrinkCollected

func _ready() -> void:
	for drink in drinks.get_children():
		drink.collected.connect(_on_collected)

func _on_collected():
	energyDrinkCollected.emit()
	print("emit game signal")
