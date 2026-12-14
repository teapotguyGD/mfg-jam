extends TextureProgressBar

@onready var intensity: Control = $"../intensity"
@onready var deathAnimator: AnimationPlayer = $"../deathUI/AnimationPlayer"

signal playerDied
signal retry

var baseDrainRate = 0.25
var drainRateIncrement = 0.25
var activeTween: Tween
var dead = false
var canRetry = false
var gameStarted = false
var drain = true

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("retry") and canRetry:
		canRetry = false
		value = max_value
		dead = false
		retry.emit()
		Engine.time_scale = 1
		deathAnimator.play("retry")

func _process(delta: float) -> void:
	if not gameStarted: return
	
	var drainRate = baseDrainRate + (drainRateIncrement * (intensity.get_meta("value", null) - 1))
	if drain: value -= drainRate * delta
	if value <= 0 and not dead:
		dead = true
		_death()

func _on_game_energy_drink_collected(magnitude) -> void:
	change_value(value + 50 * magnitude)
	print("drink")

func change_value(endValue):
	if endValue < 0: endValue = 0
	if activeTween != null:
		if activeTween.is_valid(): activeTween.kill()
	activeTween = create_tween()
	activeTween.set_ease(Tween.EASE_OUT)
	activeTween.set_trans(Tween.TRANS_QUART)
	activeTween.tween_property(self, "value", endValue, 0.25)

func _on_player_take_damage(damage) -> void:
	change_value(value - damage)

func _on_game_next_stage() -> void:
	change_value(max_value)

func _death():
	playerDied.emit()
	deathAnimator.play("death")
	
	var timeScaleTween = create_tween()
	timeScaleTween.set_ignore_time_scale(true)
	timeScaleTween.tween_property(Engine, "time_scale", 0.01, 3.5)
	
	
	await deathAnimator.animation_finished
	deathAnimator.play("retryNotification")
	canRetry = true

func _on_game_start_game() -> void:
	gameStarted = true


func _on_game_end_game() -> void:
	drain = false
