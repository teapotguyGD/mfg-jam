extends CharacterBody2D

@onready var front: RayCast2D = $pivot/front
@onready var bottom: RayCast2D = $pivot/bottom
@onready var attackbox: Area2D = $pivot/attackbox
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animated_sprite: AnimatedSprite2D = $pivot/AnimatedSprite2D
@onready var pivot: Node = $pivot
@onready var hitbox: CollisionShape2D = $pivot/hitbox/CollisionShape2D
@onready var hurtbox: Area2D = $hurtbox
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var punch: AudioStreamPlayer2D = $punch
@onready var death: AudioStreamPlayer2D = $death

const SPEED = 100

var direction = 1
var active = false
var canSwitch = true
var turnDB = false
var attacking = false
var attackCD = 0.01 # in seconds
var attackDB = false

var health = 2
var invincible = false
var iFrames = 0.25 # in seconds
var dead = false

var spawned = false
func _ready() -> void:
	if [1, 2].pick_random() == 1: switchDirection()
	
	animation_player.play("spawn")
	await animation_player.animation_finished
	spawned = true

func _physics_process(delta: float) -> void:
	if attacking or dead or not spawned: return
	
	if not attackDB:
		for body in attackbox.get_overlapping_bodies():
			if body.name == "player":
				var spaceState = get_world_2d().direct_space_state
				var raycast = PhysicsRayQueryParameters2D.create(global_position, body.global_position)
				raycast.collide_with_bodies = true
				raycast.exclude = [self]
				raycast.collision_mask = (1 << 0) | (1 << 1) # 1, 2
				
				var success = false
				var results = spaceState.intersect_ray(raycast)
				if results.size() > 0 and results.collider == body:
					success = true
				
				if success: attack(); return
	
	if front.is_colliding() or not bottom.is_colliding(): # switch if not over ground
		switchDirection()
	velocity.x = SPEED * direction # velocity calculations
	velocity.y += get_gravity().y * delta
	animated_sprite.play("move")
	move_and_slide()

func switchDirection():
	pivot.scale.x = -pivot.scale.x # invert scale for x, basically using flip_H but it has a functional difference
	direction = -direction # change movement direction

func attack():
	attacking = true
	attackDB = true
	
	if not dead: animated_sprite.play("attack") # if not dead is probably unneccesary for this line, but better to be safe than sorry
	await get_tree().create_timer(0.2).timeout # windup time
	if not dead:
		hitbox.set_deferred("disabled", false)
		punch.pitch_scale = 1 + randf_range(-0.1, 0.1)
		punch.volume_db = -5 + randf_range(-3, 3)
		punch.play()
	await get_tree().create_timer(0.4).timeout # attacking time
	hitbox.set_deferred("disabled", true)
	if animated_sprite.is_playing(): await animated_sprite.animation_finished
	attacking = false
	
	(func(): # runs independently, allowing you to continue without worrying about the await timer
		await get_tree().create_timer(attackCD).timeout
		attackDB = false).call()

func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.name == "player" and body.get_meta("diving", false) == true:
		health -= 1
		
		invincible = true
		(func(): # runs independently, allowing you to continue without worrying about the await timer
			await get_tree().create_timer(iFrames).timeout
			invincible = false).call()
		
		if health <= 0 and not dead: die(); return
		if not dead:
			animation_player.play("hurt")
			audio_stream_player_2d.pitch_scale = 1 + randf_range(-0.1, 0.1)
			audio_stream_player_2d.volume_db = -10 + randf_range(-3, 3)
			audio_stream_player_2d.play()

func die():
	dead = true
	animation_player.play("death")
	animated_sprite.play("death")
	
	death.volume_db = -10 + randf_range(-3, 3)
	death.pitch_scale = 1 + randf_range(-0.1, 0.1)
	death.play()
