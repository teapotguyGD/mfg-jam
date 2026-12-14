extends CharacterBody2D

@onready var player: CharacterBody2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var missile_explode: AudioStreamPlayer2D = $AudioStreamPlayer2D

var boss

var direction
var rangeOfError = 30.0 # in degrees
var hit = false

var initalDirection = Vector2.UP.rotated(deg_to_rad(randf_range(-rangeOfError, rangeOfError)))
var targeting = false

var SPEED = 1500

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	add_collision_exception_with(boss)
	
	get_node("CollisionShape2D").set_deferred("disabled", true)
	look_at(global_position + initalDirection)
	await get_tree().create_timer(1).timeout
	get_node("CollisionShape2D").set_deferred("disabled", false)
	targetPlayer()

func _physics_process(_delta: float) -> void:
	if not hit:
		if targeting:
			velocity = direction * SPEED
		else:
			velocity = initalDirection * SPEED
	else: velocity = Vector2.ZERO
	
	move_and_slide()
	
	if get_slide_collision_count() > 0 and not hit:
		hit = true
		explode()

func explode():
	get_node("CollisionShape2D").set_deferred("disabled", true) # stop missile from physically colliding
	
	animated_sprite.play("explode")
	animation_player.play("explode") # performs queue_free() at the end AND activates hitbox
	
	missile_explode.volume_db = -10 + randf_range(-3, 3)
	missile_explode.pitch_scale = 1 + randf_range(-0.2, 0.2)
	missile_explode.play()

func targetPlayer():
	direction = global_position.direction_to(player.global_position)
	direction = direction.rotated(deg_to_rad(randf_range(-rangeOfError, rangeOfError))) # give the accuracy error
	#SPEED *= 1.5
	
	look_at(global_position + direction)
	targeting = true
	
	get_tree().create_timer(5).timeout.connect(explode) # makes sure it explodes on its own if it shoots into the sky
