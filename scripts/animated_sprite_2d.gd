extends AnimatedSprite2D

# locks size of sprites

var desiredX = 64
var desiredY = 175

func _process(_delta: float) -> void:
	pass
	var currentTexture = sprite_frames.get_frame_texture(animation, frame)
	var currentResolution = currentTexture.get_size()
	var Yratio = currentResolution.y / desiredY
	print(Yratio)
	scale = Vector2(1 / Yratio, 1 / Yratio)
	
