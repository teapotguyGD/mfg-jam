extends Area2D

signal stageFinished

var emitted = false

func _on_body_entered(body: Node2D) -> void:
	if body.name == "player" and not emitted:
		emitted = true
		stageFinished.emit()
