extends Node2D

@onready var drinks: Node
@onready var current_stage: Node = $currentStage
@onready var player: CharacterBody2D = %player
@onready var transition_animation_player: AnimationPlayer = $CanvasLayer/transitionPanel/AnimationPlayer
@onready var camera: Camera2D = $player/Camera2D


signal energyDrinkCollected
signal nextStage
signal stageStart

const STAGES = [preload("uid://b3ol26ch20r38"), # stages IN ORDER
preload("uid://cvn3up2edwdc1"),
]

var stageNumber = 0

func _ready() -> void:
	next_stage()

func _on_collected():
	energyDrinkCollected.emit()
	print("emit game signal")

func next_stage():
	stageNumber += 1
	if STAGES.size() < stageNumber:
		print("you win, end game")
		return
	
	for child in current_stage.get_children(): child.queue_free()
	var stage = STAGES[stageNumber - 1].instantiate()
	current_stage.add_child.call_deferred(stage)
	
	player.global_position = stage.get_node("spawnPoint").global_position
	camera.reset_smoothing()
	stage.get_node("finishArea").stageFinished.connect(transition)
	
	drinks = stage.get_node("Drinks")
	for drink in drinks.get_children():
		drink.collected.connect(_on_collected)
	
	stageStart.emit()
	
	await get_tree().create_timer(1.25).timeout
	if current_stage.get_node_or_null("enteranceWall") != null: # will scream at you, ignore it
		current_stage.get_node("enteranceWall").get_node("CollisionShape2D").set_deferred("disabled", false)

func transition():
	nextStage.emit()
	
	transition_animation_player.play("transition")
	await transition_animation_player.animation_finished
	transition_animation_player.play("out")
	
	next_stage()
