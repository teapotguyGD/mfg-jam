extends CharacterBody2D

@onready var intensity: Control = $"../CanvasLayer/intensity"
@onready var hitbox: Area2D = $hitbox
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hurt_animator: AnimationPlayer = $hurtAnimator

const BASE_SPEED = 500.0
const JUMP_VELOCITY = -800.0
const GRAVITY_MODIFIER = 2
const FAN_STRENGTH = 400
const DIVE_STRENGTH = 10000

signal takeDamage

var currentStickyPos
var stable = false
var sticky = false
var lastFrameSticky = false
var canStick = true # if off, not pressing anything doesnt diminish velocity
var stickyBuffer = 0.2

var lastDir = 1

var fanned = false
var fanDir

var diveDB = false
var diving = false
var endingDive = false
var maxDiveSpeed = 1500
var endDive = false
var nearDive = false

var gravity = true
var canIdle = true

var invincible = false
var iFrames = 1.5 # seconds

var jumping = false

var inputlock = false
var doNathan = false

func _ready() -> void:
	add_to_group("player")

func _physics_process(delta: float) -> void:
	endDive = false
	fanned = false
	for area in hitbox.get_overlapping_areas(): # whole block just checks if you're in a fan or dive orb
		if area.get_meta("fan", false) == true:
			var fan = area.get_parent()
			fanned = true
			fanDir = fan.global_position.direction_to(fan.get_node("Area2D").get_node("CollisionShape2D").global_position).normalized()
		elif area.get_meta("diveOrb", false) == true and diving:
			endDive = true
		
		if area.get_meta("damage", 58008) != 58008: # hahaha funny number
			if area.get_meta("diveSaves", false) == true and nearDive:
				print("saved from dmg")
			else: hurt(area.get_meta("damage"), iFrames)
	
	if is_on_floor() or sticky: # checks and sets stable property
		stable = true
	elif not is_on_floor():
		stable = false
	
	if not stable and not diving and not sticky and gravity and not jumping:
		animated_sprite.play("fall") # play fall anim
	
	var speed = BASE_SPEED + (50 * (intensity.get_meta("value", null) - 1)) # gets speed this frame
	if sticky: # stop movement while on sticky wall
		velocity.y = move_toward(velocity.y, 0, speed)
		animated_sprite.play("wall hang")
		jumping = false
	
	var dive = Input.is_action_pressed("dive")
	if dive and not diveDB and not stable and not sticky and not diving and not doNathan: # checks if you can dive and want to
		diveDB = true
		inputlock = true
		gravity = false
		canIdle = false
		animated_sprite.play("into dive") # play into dive animation
		animated_sprite.animation_finished.connect(func(): diving = true; nearDive = true; set_meta("diving", true), CONNECT_ONE_SHOT) # queue diving loop animation, CONNECT_ONE_SHOT removes the connection after being fired once
		
		velocity = Vector2.ZERO # stall the player in place
	
	if not stable and gravity: # apply gravity
		velocity += get_gravity() * delta * GRAVITY_MODIFIER
		
	var direction := Input.get_axis("left", "right") # get input axis
	if direction == 0 and not sticky and canIdle and stable and not doNathan: animated_sprite.play("idle")
	
	if diving: # physics loop mid-dive
		if stable or endDive or doNathan:
			if not endingDive: # nested conditional so it doesnt accidentally fall into the else block
				print("end dive")
				endingDive = true
				if endDive:
					velocity.x = lastDir * (speed * 1.5)
					velocity.y = JUMP_VELOCITY * 1.3
				else: velocity = Vector2.ZERO
				if not endDive: await get_tree().create_timer(0.2).timeout # slight pause to show impact better
				diving = false
				(func():
					await get_tree().create_timer(0.2 if endDive else 0.01).timeout
					set_meta("diving", false)
				).call()
				(func():
					await get_tree().create_timer(0.2).timeout
					nearDive = false
				).call()
				
				canIdle = true
				endingDive = false
				inputlock = false
				gravity = true
				diveCD(0.25 if endDive else 0.5)
		elif not endingDive: # dive velocity modifications
			animated_sprite.play("dive")
			velocity.x += DIVE_STRENGTH * delta * lastDir
			velocity.y += DIVE_STRENGTH * delta
			
			velocity.x = min(velocity.x, maxDiveSpeed) if lastDir > 0 else max(velocity.x, -maxDiveSpeed)  # cap velocity so you dont go TOO fast
			velocity.y = min(velocity.y, maxDiveSpeed)
	
	if Input.is_action_pressed("jump") and stable and not inputlock and not doNathan: # process jump action
		print("jump")
		if sticky: # extra velocity modifications if jumping off a sticky wall
			runStickyBuffer()
			lastFrameSticky = false
			var dir = sign(global_position.x - currentStickyPos.x) # sign() returns -1 or 1 based on the difference
			velocity.x = dir * (speed * 1.2)
			velocity.y = JUMP_VELOCITY * 1.25
		else: # normal jump velocity modifications
			jumping = true
			animated_sprite.play("jump")
			(func():
				#await get_tree().create_timer(0.2).timeout
				await animated_sprite.animation_finished
				jumping = false
			).call()
			velocity.y = JUMP_VELOCITY
	
	
	var windVelocity = Vector2.ZERO
	if not diving and not sticky: # wind calculations
		if fanned:
			windVelocity = fanDir * FAN_STRENGTH
			if fanDir.y != 0:
				velocity.y = move_toward(velocity.y, 0, 2500 * delta) # shrink vertical velocity
				velocity.y += windVelocity.y * 20 * delta
				velocity.y = max(velocity.y, -1000) # cap vertical velocity so you dont go flying into space
		
		if not inputlock:
			if direction == 1:
				animated_sprite.flip_h = false
			elif direction == -1: animated_sprite.flip_h = true
			
			if direction != 0:
				lastDir = direction
				if stable and not jumping: animated_sprite.play("run" if speed > 600 else "walk") # play walk/run animation based on speed
			
			var accel = speed * 2.5 if fanned else speed * 5 # make fan alter acceleration
			velocity.x = move_toward(velocity.x, direction * speed + windVelocity.x, accel * delta)
		else:
			velocity.x = move_toward(velocity.x, windVelocity.x, 2.5 * delta)
	
	move_and_slide()
	
	sticky = false
	for i in get_slide_collision_count(): # checks if you're on a sticky wall
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider is TileMapLayer:
			var hitPos = collision.get_position() - collision.get_normal()
			var tile_coordinates = collider.local_to_map(collider.to_local(hitPos))
			var tileData = collider.get_cell_tile_data(tile_coordinates)
			if tileData:
				var isSticky = tileData.get_custom_data("sticky")
				if isSticky and canStick:
					sticky = true
					if not lastFrameSticky:
						animated_sprite.flip_h = !animated_sprite.flip_h
					lastFrameSticky = true
					currentStickyPos = collider.to_global(collider.map_to_local(tile_coordinates))
					print("sticky")
				var dealsDamage = tileData.get_custom_data("damage")
				if dealsDamage and dealsDamage > 0:
					hurt(dealsDamage, iFrames)

func runStickyBuffer(): # makes it so after leaving a sticky wall you can't re-stick for a brief moment
	canStick = false
	await get_tree().create_timer(stickyBuffer).timeout
	if not diving: canStick = true

func diveCD(time):
	await get_tree().create_timer(time).timeout
	diveDB = false

func hurt(damage, iTime):
	if invincible: return
	invincible = true
	animation_player.play("iframes")
	(func(): # runs independently, allowing you to continue without worrying about the await timer
		await get_tree().create_timer(iTime).timeout
		invincible = false
		animation_player.stop()
	).call()
	takeDamage.emit(damage)
	hurt_animator.play("hurt")

func _on_game_next_stage() -> void:
	doNathan = true
	jumping = false
	while doNathan == true: # move doNathan block into physics process and update stuff accordingly inside the player code
		var speed = BASE_SPEED + (50 * (intensity.get_meta("value", null) - 1))
		if animated_sprite.animation != "fall": animated_sprite.play("run")
		velocity.x = move_toward(velocity.x, speed, speed * 5)
		
		await get_tree().process_frame

func _on_game_stage_start() -> void:
	doNathan = false # make another thing for entering the stage
