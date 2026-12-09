extends Node

# structure for these are this: there must be a right and left door but there CAN be more, just name them "door". Enemies go in enemies node, etc. Add enemy_spawner scenes and set their metadata appropriately to make the gauntlet data. Edit door position in scene this the gauntlet is placed in.

@onready var player: CharacterBody2D
@onready var left_door: StaticBody2D = $Doors/Node2D/leftDoor
@onready var right_door: StaticBody2D = $Doors/Node2D2/rightDoor
@onready var doors: Node = $Doors
@onready var spawners: Node = $Spawners
@onready var enemies: Node = $Enemies

signal spawnEnemies

var collisionSafetyBufferX = 100
var reqYBuffer = 264
var activated = false
var wave = 0
var waveIntermission = 1
var chilldudewaitforenemiestospawn = false
var ended = false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

func _physics_process(_delta: float) -> void:
	if ended: return
	
	if player.global_position.x > left_door.global_position.x + collisionSafetyBufferX and player.global_position.x < right_door.global_position.x - collisionSafetyBufferX and player.global_position.y > left_door.global_position.y - reqYBuffer and player.global_position.y < left_door.global_position.y + reqYBuffer and not activated:
		activated = true
		
		for doorNode in doors.get_children(): # shut doors
			var door = doorNode.get_children()[0]
			door.get_node("AnimationPlayer").play("close")
		
		next_wave()
	
	if activated and not chilldudewaitforenemiestospawn:
		if enemies.get_children().size() <= 0:
			next_wave()

func next_wave():
	chilldudewaitforenemiestospawn = true
	wave += 1
	
	await get_tree().create_timer(waveIntermission).timeout # little chill buffer
	
	var triggeredSpawners = []
	for spawner in spawners.get_children():
		var WAVE = spawner.get_meta("wave", 999)
		if WAVE == wave: triggeredSpawners.append(spawner)
	
	if triggeredSpawners.size() <= 0:
		end_gauntlet()
	else:
		spawnEnemies.emit(triggeredSpawners)
		
		while enemies.get_children().size() <= 0: await get_tree().process_frame # wait until an enemy loads
		chilldudewaitforenemiestospawn = false

func end_gauntlet():
	ended = true
	
	for doorNode in doors.get_children():
		var door = doorNode.get_children()[0]
		door.get_node("AnimationPlayer").play("open")
