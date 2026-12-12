extends AnimatedSprite2D

var direction
const SPEED = 1250

func _ready() -> void:
	if direction == 1:
		flip_h = false
	else: flip_h = true

func _physics_process(delta: float) -> void:
	global_position.x += SPEED * direction * delta
