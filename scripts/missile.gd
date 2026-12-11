extends CharacterBody2D

@onready var player: CharacterBody2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var boss

var direction
var rangeOfError = 30.0 # in degrees
var hit = false

const SPEED = 1000

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	add_collision_exception_with(boss)
	
	direction = global_position.direction_to(player.global_position)
	direction = direction.rotated(deg_to_rad(randf_range(-rangeOfError, rangeOfError))) # give the accuracy error
	
	look_at(global_position + direction)
	
	get_tree().create_timer(5).timeout.connect(explode) # makes sure it explodes on its own if it shoots into the sky

func _physics_process(_delta: float) -> void:
	if not hit:
		velocity = direction * SPEED
	else: velocity = Vector2.ZERO
	
	move_and_slide()
	
	if get_slide_collision_count() > 0 and not hit:
		hit = true
		explode()

func explode():
	get_node("CollisionShape2D").set_deferred("disabled", true) # stop missile from physically colliding
	
	animated_sprite.play("explode")
	animation_player.play("explode") # performs queue_free() at the end AND activates hitbox
