extends AudioStreamPlayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tween = create_tween()
	tween.tween_property(self, "volume_db", -5, 1.5)


func _on_finished() -> void:
	self.play()
