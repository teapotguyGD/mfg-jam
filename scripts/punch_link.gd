extends Sprite2D

var firstObj
var secondObj

var scaleRatio = 0.1

func _process(_delta: float) -> void:
	if firstObj != null and secondObj != null:
		var firstPos = firstObj.global_position
		var secondPos = secondObj.global_position
		var xDistance = abs(firstPos.x - secondPos.x)
		
		global_position = (firstPos + secondPos) / 2 # go to the midpoint of the 2 positions
		
		scale.x = (xDistance / get_node("hitbox/CollisionShape2D").shape.size.x) * scaleRatio # set to x when not rotated and stuff
