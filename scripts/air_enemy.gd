extends CharacterBody2D

@onready var player: CharacterBody2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: CollisionShape2D = $hitbox/CollisionShape2D
@onready var hurtbox: Area2D = $hurtbox
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var attackSound: AudioStreamPlayer2D = $attack
@onready var stuckSound: AudioStreamPlayer2D = $stuck
@onready var death: AudioStreamPlayer2D = $death

const SPEED = 250.0
const ATTACK_SPEED = 500 # speed of the attack dash
const AGGRO_DISTANCE = 300
const ATTACK_CD = 2.5
const STUN_TIME = 1.5
const ATTACK_MAX_TIME = 2

var waypoints = []
var viableWaypoints = []
var chosenWaypoint = null
var attacking = false
var attackDB = false
var hitGround = false
var attackDirection = null
var repositioning = false
var natrualEndedAttack = false

var health = 1
var invincible = false
var iFrames = 0.25 # in seconds
var dead = false
var spawned = false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	
	for waypoint in get_parent().get_parent().get_node("Waypoints").get_children(): # assumes a specific structure, with waypoints being in their node on the same level as the enemies node where this enemy lies
		waypoints.append(waypoint)
	
	animation_player.play("spawn")
	await animation_player.animation_finished
	spawned = true
	get_next_waypoint() # start patrolling

func _physics_process(_delta: float) -> void:
	if dead or not spawned: return
	
	aggro_check()
	
	velocity = Vector2.ZERO # dont move unless moving towards a waypoint
	if chosenWaypoint != null and not attacking and not repositioning: # only move if you have a target to go to
		if global_position.distance_to(chosenWaypoint.global_position) <= 5: # move to next waypoint if close enough to the current target
			get_next_waypoint()
			if chosenWaypoint == null: return
		
		var direction = global_position.direction_to(chosenWaypoint.global_position).normalized()
		velocity = direction * SPEED
		if direction.x > 0:
			animated_sprite.flip_h = true
		elif direction.x < 0: animated_sprite.flip_h = false
		animated_sprite.play("float")
	if chosenWaypoint == null and not attacking and not repositioning:
		get_next_waypoint()
	
	if attacking and attackDirection != null:
		velocity = attackDirection * ATTACK_SPEED
	
	move_and_slide()
	if attacking and get_slide_collision_count() > 0:
		hitGround = true

func get_next_waypoint(): # can select waypoint its already at, not neccessarily too bad yet
	chosenWaypoint = null
	viableWaypoints.clear()
	
	var space_state = get_world_2d().direct_space_state
	for waypoint in waypoints:
		var raycast = PhysicsRayQueryParameters2D.create(global_position, waypoint.global_position)
		raycast.collide_with_bodies = true
		raycast.collision_mask = 1
		raycast.exclude = [self]
		
		var results = space_state.intersect_ray(raycast)
		if results.is_empty():
			print("hit")
			viableWaypoints.append(waypoint)
	
	if viableWaypoints.size() > 0:
		chosenWaypoint = viableWaypoints.pick_random()
	else: reposition()

func patrol_waypoint():
	var direction = global_position.direction_to(chosenWaypoint).normalized()
	velocity = direction * SPEED

func aggro_check():
	var space_state = get_world_2d().direct_space_state
	var targetPos = global_position + global_position.direction_to(player.global_position).normalized() * AGGRO_DISTANCE
	var raycast = PhysicsRayQueryParameters2D.create(global_position, targetPos)
	raycast.collide_with_bodies = true
	raycast.collision_mask = (1 << 0) | (1 << 1) # 1, 2
	raycast.exclude = [self]
	
	var results = space_state.intersect_ray(raycast)
	if results.size() > 0:
		if results.collider == player and not attackDB and not repositioning:
			attack()

func attack():
	attackDB = true
	attacking = true
	chosenWaypoint = null
	
	animated_sprite.play("windup")
	
	attackDirection = global_position.direction_to(player.global_position).normalized() # visual rotation
	
	if attackDirection.x >= 0:
		animated_sprite.flip_h = true
		animated_sprite.rotation = attackDirection.angle() - deg_to_rad(30)
	else:
		animated_sprite.flip_h = false
		animated_sprite.rotation = attackDirection.angle() + deg_to_rad(-180 + 30)
	
	#if attackDirection.x >= 0:
		#animated_sprite.flip_h = true
		#animated_sprite.look_at(global_position + attackDirection)
	#else:
		#animated_sprite.flip_h = false
		#animated_sprite.look_at(global_position - attackDirection)
	#
	#if animated_sprite.rotation_degrees >= 0:
		#animated_sprite.rotation_degrees -= 30
	#else: animated_sprite.rotation_degrees += 30
	#
	#if abs(animated_sprite.rotation_degrees) > 90:
		#animated_sprite.flip_v = true
	#else: animated_sprite.flip_v = false # visual rotation end
	
	await animated_sprite.animation_finished
	if repositioning: attacking = false; attackDB = false; return
	if not dead: hitbox.set_deferred("disabled", false)
	animated_sprite.play("drill")
	
	attackSound.volume_db = 0 + randf_range(-3, 3)
	attackSound.pitch_scale = 1 + randf_range(-0.1, 0.1)
	attackSound.play()
	
	hitGround = false
	natrualEndedAttack = false
	(func():
		await get_tree().create_timer(ATTACK_MAX_TIME).timeout
		natrualEndedAttack = true
	).call()
	
	while not hitGround and not natrualEndedAttack: await get_tree().process_frame # wait until hitGround is true
	# hit ground stuff
	animated_sprite.play("stunned")
	attackSound.stop()
	
	stuckSound.volume_db = -5 + randf_range(-3, 3)
	stuckSound.pitch_scale = 1 + randf_range(-0.1, 0.1)
	stuckSound.play()
	
	if animated_sprite.rotation_degrees >= 0:
		animated_sprite.rotation_degrees -= 30
	else: animated_sprite.rotation_degrees += 30
	
	attackDirection = null
	hitbox.set_deferred("disabled", true)
	if not natrualEndedAttack: await get_tree().create_timer(STUN_TIME).timeout # only stun if it hits the ground
	print("can move again")
	animated_sprite.rotation_degrees = 0
	#animated_sprite.flip_v = false
	attacking = false
	
	(func(): # keep at the end of this function, after the attack ends
		await get_tree().create_timer(ATTACK_CD).timeout
		attackDB = false
	).call()

func _on_hurtbox_body_entered(body: Node2D) -> void:
	print("body entered")
	if body.name == "player" and body.get_meta("diving", false) == true:
		health -= 1
		print("ow")
		
		invincible = true
		(func(): # runs independently, allowing you to continue without worrying about the await timer
			await get_tree().create_timer(iFrames).timeout
			invincible = false
		).call()
		
		if health <= 0 and not dead: die(); return
		if not dead: animation_player.play("hurt")

func die():
	dead = true
	animation_player.play("death")
	animated_sprite.play("death")
	
	death.pitch_scale = 1 + randf_range(-0.1, 0.1)
	death.volume_db = -10 + randf_range(-3, 3)
	death.play()

func reposition():
	animated_sprite.play("float")
	repositioning = true
	animation_player.play("reposition") # animation does hitbox/hurtbox disable changing on itself
	await animation_player.animation_finished
	global_position = waypoints.pick_random().global_position
	animation_player.play("reappear") # animation does hitbox/hurtbox disable changing on itself
	await animation_player.animation_finished
	repositioning = false
