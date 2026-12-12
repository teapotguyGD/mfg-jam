extends Control

@onready var numberUI: TextureRect = $"../intensity/TextureRect"
@onready var fuelUI = $"../intensity/AnimatedSprite2D"
@onready var overdrive_shader: ColorRect = $"../overdriveShader"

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
var shaderTween: Tween
var overdrive = false

func _on_game_energy_drink_collected() -> void:
	value += 1
	updateUI()

func updateUI():
	set_meta("value", value)
	if value <= 11: # maybe 12
		numberUI.texture = load(numbers[value])
	#print("Value: ", value, " | Overdrive: ", overdrive)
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
	
	if value >= 11:
		overdrive = true
		#print("ACTIVATING 11 MODE")
		if shaderTween and shaderTween.is_valid():
			shaderTween.kill()
		
		shaderTween = create_tween()
		shaderTween.set_ease(Tween.EASE_OUT)
		shaderTween.set_trans(Tween.TRANS_CUBIC)
		shaderTween.tween_property(overdrive_shader.material, "shader_parameter/hue_shift", 0.05, 0.5)
	else:
		if overdrive == false: return
		overdrive = false
		#print("DEACTIVATING 11 MODE - value: ", value)
		if shaderTween and shaderTween.is_valid():
			shaderTween.kill()
		
		shaderTween = create_tween()
		shaderTween.set_ease(Tween.EASE_OUT)
		shaderTween.set_trans(Tween.TRANS_CUBIC)
		shaderTween.tween_property(overdrive_shader.material, "shader_parameter/hue_shift", 0, 0.5)


func _on_game_stage_start() -> void:
	value = 1
	set_meta("value", 1)
	updateUI()


func _on_energy_meter_retry() -> void:
	value = 1
	set_meta("value", 1)
	updateUI()
