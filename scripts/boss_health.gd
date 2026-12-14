extends TextureProgressBar

@onready var animation_player: AnimationPlayer = $AnimationPlayer

var activeTween: Tween
var dead = false

func _process(_delta: float) -> void:
	if value <= 0 and not dead:
		dead = true
		animation_player.play("death")

func change_value(endValue, maxHealth):
	max_value = maxHealth
	
	if endValue < 0: endValue = 0
	if activeTween != null:
		if activeTween.is_valid(): activeTween.kill()
	activeTween = create_tween()
	activeTween.set_ease(Tween.EASE_OUT)
	activeTween.set_trans(Tween.TRANS_QUART)
	activeTween.tween_property(self, "value", endValue, 0.25)

func _on_game_boss_health_changed(newValue, maxHealth) -> void:
	change_value(newValue, maxHealth)

func _on_game_boss_spawned(_boss) -> void:
	animation_player.play("appear")

func _on_energy_meter_retry() -> void:
	animation_player.play("RESET")
	value = max_value
	dead = false
