extends AnimatedSprite2D

# locks size of sprites

var desiredY = 175

func _process(_delta: float) -> void:
	pass
	var currentTexture = sprite_frames.get_frame_texture(animation, frame)
	var currentResolution = currentTexture.get_size()
	var ratio = currentResolution.y / desiredY
	#print(ratio)
	scale = Vector2(1 / ratio, 1 / ratio)
	
