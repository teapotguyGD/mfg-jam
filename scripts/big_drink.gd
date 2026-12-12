extends AnimatedSprite2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

signal collected

var active = true
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "player" and active:
		active = false
		animation_player.play("collect")
		for i in range(11):
			collected.emit()
		print("hit")
