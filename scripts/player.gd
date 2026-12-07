extends CharacterBody2D

# you need to separate fan interference and l/r movement so that even if you cant move l/r, fans still push you, yes this IS a bug. FIX IT!!!

@onready var intensity: Control = $"../CanvasLayer/intensity"
@onready var hitbox: Area2D = $hitbox
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

const BASE_SPEED = 500.0
const JUMP_VELOCITY = -700.0
const GRAVITY_MODIFIER = 2
const FAN_STRENGTH = 400
const DIVE_STRENGTH = 10000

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
var maxDiveSpeed = 1000

var gravity = true # apply gravity or not
var canIdle = true

var inputlock = false
func _physics_process(delta: float) -> void:
	fanned = false
	for area in hitbox.get_overlapping_areas(): # whole block just checks if you're in a fan
		if area.get_meta("fan", false) == true:
			var fan = area.get_parent()
			fanned = true
			fanDir = fan.global_position.direction_to(fan.get_node("Area2D").get_node("CollisionShape2D").global_position).normalized()
	
	if is_on_floor() or sticky: # checks and sets stable property
		stable = true
	elif not is_on_floor():
		stable = false
	
	if not stable and not diving and not sticky and gravity:
		animated_sprite.play("fall") # play fall anim
	
	var speed = BASE_SPEED + (50 * (intensity.get_meta("value", null) - 1)) # gets speed this frame
	if sticky: # stop movement while on sticky wall
		velocity.y = move_toward(velocity.y, 0, speed)
		animated_sprite.play("wall hang")
	
	var dive = Input.is_action_pressed("dive")
	if dive and not diveDB and not stable and not sticky and not diving: # checks if you can dive and want to
		diveDB = true
		inputlock = true
		gravity = false
		canIdle = false
		animated_sprite.play("into dive") # play into dive animation
		animated_sprite.animation_finished.connect(func(): diving = true, CONNECT_ONE_SHOT) # queue diving loop animation, CONNECT_ONE_SHOT removes the connection after being fired once
		
		velocity = Vector2.ZERO # stall the player in place
		#await get_tree().create_timer(0.05).timeout
		#diving = true
	
	if not stable and gravity: # apply gravity
		velocity += get_gravity() * delta * GRAVITY_MODIFIER
		
	var direction := Input.get_axis("left", "right") # get input axis
	if direction == 0 and not sticky and canIdle and stable: animated_sprite.play("idle")
	
	if diving: # physics loop mid-dive
		if stable:
			if not endingDive: # nested conditional so it doesnt accidentally fall into the else block
				print("end dive")
				endingDive = true
				velocity = Vector2.ZERO
				await get_tree().create_timer(0.2).timeout # slight pause to show impact better
				diving = false
				canIdle = true
				endingDive = false
				inputlock = false
				gravity = true
				diveCD()
		else: # dive velocity modifications
			animated_sprite.play("dive")
			velocity.x += DIVE_STRENGTH * delta * lastDir
			velocity.y += DIVE_STRENGTH * delta
			
			velocity.x = max(velocity.x, maxDiveSpeed) if lastDir > 0 else min(velocity.x, -maxDiveSpeed)  # cap velocity so you dont go TOO fast
			velocity.y = max(velocity.y, maxDiveSpeed)
	
	if Input.is_action_pressed("jump") and stable and not inputlock: # process jump action
		print("jump")
		if sticky: # extra velocity modifications if jumping off a sticky wall
			runStickyBuffer()
			lastFrameSticky = false
			var dir = sign(global_position.x - currentStickyPos.x) # sign() returns -1 or 1 based on the difference
			velocity.x = dir * (speed * 1.2)
			velocity.y = JUMP_VELOCITY * 1.25
		else: # normal jump velocity modifications
			velocity.y = JUMP_VELOCITY
	
	
	var movementVelocityX = 0
	var windVelocity = Vector2.ZERO
	if not diving and not sticky: # wind calculations
		pass # wind calc
		pass # movement calc
		pass # add velocities
		if not inputlock: # only run this if you arent on a sticky wall / diving
			if direction == 1:
				animated_sprite.flip_h = false
			elif direction == -1: animated_sprite.flip_h = true
			
			if direction != 0:
				lastDir = direction
				if stable: animated_sprite.play("run" if speed > 600 else "walk") # play walk/run animation based on speed
			
			
			
			var wind = fanDir * FAN_STRENGTH if fanned else Vector2.ZERO # account for fan interference
			var accel = speed * 2.5 if fanned else speed * 5 # make fan alter acceleration
			velocity.x = move_toward(velocity.x, direction * speed + wind.x, accel * delta)
			
			if fanned and fanDir.y != 0: # causes bobbing at the top of vertical fans, only applies if its vertical
				velocity.y = move_toward(velocity.y, 0, 2500 * delta) # shrink vertical velocity
				velocity.y += wind.y * 20 * delta
				velocity.y = max(velocity.y, -1000) # cap vertical velocity so you dont go flying into space
	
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
					break

func runStickyBuffer(): # makes it so after leaving a sticky wall you can't re-stick for a brief moment
	canStick = false
	await get_tree().create_timer(stickyBuffer).timeout
	canStick = true

func diveCD():
	await get_tree().create_timer(0.5).timeout
	diveDB = false
