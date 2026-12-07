extends AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

signal collected

var active = true
func _on_area_2d_body_entered(_body: Node2D) -> void:
	if active:
		active = false
		animation_player.play("collect")
		collected.emit()
		print("hit")
