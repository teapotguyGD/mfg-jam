extends Sprite2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D

signal collected

var active = true
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "player" and active:
		active = false
		animation_player.play("collect")
		collected.emit(10)
		print("hit")
		
		audio_stream_player_2d.pitch_scale = 1 + randf_range(-0.1, 0.1)
		audio_stream_player_2d.volume_db = -10 + randf_range(-3, 3)
		audio_stream_player_2d.play()
