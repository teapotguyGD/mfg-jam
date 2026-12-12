extends Control

@onready var numberUI: TextureRect = $"../intensity/TextureRect"
@onready var fuelUI = $"../intensity/AnimatedSprite2D"

var numbers = [
	"res://assets/sprites/fuel numbers/00_fuel numbers.png",
	"res://assets/sprites/fuel numbers/01_fuel numbers.png",
	"res://assets/sprites/fuel numbers/02_fuel numbers.png",
	"res://assets/sprites/fuel numbers/03_fuel numbers.png",
	"res://assets/sprites/fuel numbers/04_fuel numbers.png",
	"res://assets/sprites/fuel numbers/05_fuel numbers.png",
	"res://assets/sprites/fuel numbers/06_fuel numbers.png",
	"res://assets/sprites/fuel numbers/07_fuel numbers.png",
	"res://assets/sprites/fuel numbers/08_fuel numbers.png",
	"res://assets/sprites/fuel numbers/09_fuel numbers.png",
	"res://assets/sprites/fuel numbers/10_fuel numbers.png",
	"res://assets/sprites/fuel numbers/11_fuel numbers.png",
]

var value = 1

func _on_game_energy_drink_collected() -> void:
	value += 1
	updateUI()

func updateUI():
	set_meta("value", value)
	if value <= 11: # maybe 12
		numberUI.texture = load(numbers[value])
	
	if value == 10: # 10-11
		fuelUI.play("10")
	elif value == 8: # 8-9
		fuelUI.play("8")
	elif value == 6: # 6-7
		fuelUI.play("6")
	elif value == 4: # 4-5
		fuelUI.play("4")
	elif value == 2: # 2-3
		fuelUI.play("2")
	else: # 0-1
		pass


func _on_game_stage_start() -> void:
	value = 1
	set_meta("value", 1)
	updateUI()


func _on_energy_meter_retry() -> void:
	value = 1
	set_meta("value", 1)
	updateUI()
