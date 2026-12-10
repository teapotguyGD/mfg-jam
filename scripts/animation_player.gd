extends AnimationPlayer

@onready var animated_sprite: AnimatedSprite2D = %player/AnimatedSprite2D

func _process(_delta: float) -> void: # keep animation speed consistent with a changing time scale, for both this animator AND the players animator.
	var timeScale = Engine.time_scale
	speed_scale = 1.0 / timeScale
	animated_sprite.speed_scale = 1.0 / timeScale
