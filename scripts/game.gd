extends Node2D

@onready var drinks: Node
@onready var current_stage: Node = $currentStage
@onready var player: CharacterBody2D = %player
@onready var transition_animation_player: AnimationPlayer = $CanvasLayer/transitionPanel/AnimationPlayer
@onready var camera: Camera2D = $player/Camera2D
@onready var dialog_animator: AnimationPlayer = $CanvasLayer/dialog/animateDialog
@onready var dialog_label: Label = $CanvasLayer/dialog/Label
@onready var dialog_timer: Timer = $CanvasLayer/dialog/dialogTimer
@onready var beginning_slideshow: Control = $CanvasLayer/beginningSlideshow
@onready var ending_slideshow: Control = $CanvasLayer/endingSlideshow
@onready var thanksForPlaying_animator: AnimationPlayer = $CanvasLayer/thanksForPlaying/AnimationPlayer
@onready var slideshow_bg: Panel = $CanvasLayer/beginningSlideshow/bg

signal energyDrinkCollected
signal nextStage
signal stageStart
signal startGame
signal endGame
signal bossHealthChanged
signal bossSpawned

const STAGES = [ # stages IN ORDER
preload("uid://dw72ydhsn7tl5"),
preload("uid://vuvu36wygvcn"),
preload("uid://dwxhd7wa2e41i"),
preload("uid://sb42pvcaeadb"),
preload("uid://ci5r0rg8xclb4"),
]

var slideshowTextures = []
var currentSlide = 0
var canContinueSlideshow = true
var currentSlideshowType = "nil"

var stageNumber = 0
var talking = false
var talkingTime = 5
var gameStarted = false
var bossTheme = null

var stageThemePlayer

func _ready() -> void:
	_slideshow("beginning")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("continueSlideshow") and not gameStarted:
		next_slide()

func _on_collected(magnitude):
	energyDrinkCollected.emit(magnitude)
	print("emit game signal")

func next_stage():
	stageNumber += 1
	if STAGES.size() < stageNumber:
		print("you win, end game")
		_slideshow("ending")
		return
	
	for child in current_stage.get_children(): child.queue_free()
	var stage = STAGES[stageNumber - 1].instantiate()
	current_stage.add_child.call_deferred(stage)
	
	player.global_position = stage.get_node("spawnPoint").global_position
	camera.reset_smoothing()
	stage.get_node("finishArea").stageFinished.connect(transition)
	
	drinks = stage.get_node("Drinks")
	drinks.child_entered_tree.connect(connectDrink)
	
	stageThemePlayer = stage.get_node_or_null("levelTheme")
	
	var hasBoss = stage.get_node_or_null("bossHere")
	if hasBoss != null:
		hasBoss.bossAdded.connect(bossSpawned.emit)
		hasBoss.bossAdded.connect(getBossTheme)
		hasBoss.bossHurt.connect(bossHealthChanged.emit)
	
	stageStart.emit()
	
	if stage.get_node_or_null("enteranceWall") != null:
		stage.get_node("enteranceWall").get_node("CollisionShape2D").set_deferred("disabled", true) # make sure its off for respawns
	await get_tree().create_timer(1.25).timeout
	if stage.get_node_or_null("enteranceWall") != null:
		stage.get_node("enteranceWall").get_node("CollisionShape2D").set_deferred("disabled", false)

func transition():
	nextStage.emit()
	
	transition_animation_player.play("transition")
	await transition_animation_player.animation_finished
	slideshow_bg.visible = false
	transition_animation_player.play("out")
	
	next_stage()

func connectDrink(drink):
	drink.collected.connect(_on_collected)

func _on_energy_meter_retry() -> void:
	stageNumber -= 1
	nextStage.emit()
	next_stage()

func _on_player_scientist_dialog(dialog) -> void:
	dialog_timer.stop()
	
	if talking:
		dialog_animator.play_backwards("show")
		await dialog_animator.animation_finished
	
	talking = true
	dialog_animator.play("show")
	dialog_label.text = dialog
	dialog_timer.start()
	await dialog_timer.timeout
	if talking:
		dialog_animator.play_backwards("show")
		await dialog_animator.animation_finished
		talking = false

func _slideshow(type):
	currentSlideshowType = type
	
	slideshow_bg.visible = true
	if type == "beginning":
		slideshowTextures.clear()
		for texture in beginning_slideshow.get_children():
			if texture is TextureRect:
				slideshowTextures.append(texture) # assumes that in the editor the slides are how they should in order from top to bottom
		
		slideshowTextures[0].modulate = Color(1.0, 1.0, 1.0, 1.0)
		currentSlide = 0
	elif type == "ending":
		slideshowTextures.clear()
		for texture in ending_slideshow.get_children():
			slideshowTextures.append(texture) # assumes that in the editor the slides are how they should in order from top to bottom
		
		currentSlide = -1
		gameStarted = false
		next_slide()
		endGame.emit()
		ending_slideshow.visible = true

func next_slide():
	if not canContinueSlideshow: return
	canContinueSlideshow = false
	
	currentSlide += 1
	if currentSlide == 0:
		var slideTweenIN = create_tween()
		slideTweenIN.tween_property(slideshowTextures[currentSlide], "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.5)
		
		await slideTweenIN.finished
		canContinueSlideshow = true
		return
	
	if currentSlide > slideshowTextures.size() - 1: # transitioning out of last frame
		if currentSlideshowType == "beginning":
			startGame.emit()
			transition()
			gameStarted = true
			canContinueSlideshow = true
			if currentSlideshowType == "beginning": (func():
				await get_tree().create_timer(1).timeout
				slideshowTextures[currentSlide - 1].modulate = Color(1.0, 1.0, 1.0, 0.0)
			).call()
			return
		elif currentSlideshowType == "ending":
			transition_animation_player.play("transition")
			await transition_animation_player.animation_finished
			slideshow_bg.visible = false
			thanksForPlaying_animator.play("show")
			return
	
	var slideTweenINTO = create_tween()
	slideTweenINTO.tween_property(slideshowTextures[currentSlide], "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.5)
	
	var slideTweenOUT = create_tween()
	slideTweenOUT.tween_property(slideshowTextures[currentSlide - 1], "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.5)
	
	await slideTweenOUT.finished
	canContinueSlideshow = true

func _on_end_game() -> void:
	for stage in current_stage.get_children(): stage.queue_free()

func _on_energy_meter_player_died() -> void:
	if stageThemePlayer != null:
		var tween = create_tween()
		tween.tween_property(stageThemePlayer, "volume_db", -40, 1.5)
	if bossTheme != null:
		var tween = create_tween()
		tween.tween_property(bossTheme, "volume_db", -40, 1.5)

func getBossTheme(boss):
	bossTheme = boss.get_node("sounds/BossTheme")
