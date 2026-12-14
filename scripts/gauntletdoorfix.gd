extends AnimationPlayer

func _ready() -> void:
	var door := get_parent()
	root_node = get_path_to(door)
	for anim_name in get_animation_list():
		var anim := get_animation(anim_name).duplicate()
		for i in anim.get_track_count():
			var old_path := String(anim.track_get_path(i))
			var colon_idx := old_path.find(":")
			if colon_idx == -1:
				continue
			var node_part := old_path.substr(0, colon_idx)
			var prop_part := old_path.substr(colon_idx) # e.g. ":position" or ":offset"
			var target_name := node_part.split("/")[-1]  # grabs the exact target node name (e.g. "StaticBody2D" or "Sprite2D")
			
			if target_name == "." or target_name == door.name:
				anim.track_set_path(i, NodePath("." + prop_part))
			else:
				var found := door.find_child(target_name, true, false)
				if found:
					anim.track_set_path(i, NodePath(String(door.get_path_to(found)) + prop_part))
				else:
					# Fallback if the target was named after the old RightDoor
					anim.track_set_path(i, NodePath("." + prop_part))

		get_animation_library("").remove_animation(anim_name)
		get_animation_library("").add_animation(anim_name, anim)
