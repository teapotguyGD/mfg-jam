extends ProgressBar

@onready var intensity: Control = $"../intensity"

var baseDrainRate = 5
var activeTween: Tween

func _process(delta: float) -> void:
	var drainRate = baseDrainRate + (3 * (intensity.get_meta("value", null) - 1))
	value -= drainRate * delta
	if value <= 0:
		print("death")

func _on_game_energy_drink_collected() -> void:
	change_value(value + 40)
	print("drink")

func change_value(endValue):
	if endValue < 0: endValue = 0
	if activeTween != null:
		if activeTween.is_valid(): activeTween.kill()
	activeTween = create_tween()
	activeTween.set_ease(Tween.EASE_OUT)
	activeTween.set_trans(Tween.TRANS_QUART)
	activeTween.tween_property(self, "value", endValue, 0.25)
	
