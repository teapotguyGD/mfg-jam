extends CharacterBody2D

@onready var front: RayCast2D = $pivot/front
@onready var bottom: RayCast2D = $pivot/bottom
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animated_sprite: AnimatedSprite2D = $pivot/AnimatedSprite2D
@onready var pivot: Node = $pivot
@onready var hurtbox: Area2D = $hurtbox

const SPEED = 100

var direction = 1
var active = false
var canSwitch = true
var turnDB = false

var health = 2
var invincible = false
var iFrames = 0.25 # in seconds
var dead = false

var spawned = false

func _ready() -> void:
	animation_player.play("spawn")
	await animation_player.animation_finished
	spawned = true

func _physics_process(delta: float) -> void:
	if dead or not spawned: return
	
	if front.is_colliding() or not bottom.is_colliding(): # switch if not over ground
		switchDirection()
	velocity.x = SPEED * direction # velocity calculations
	velocity.y += get_gravity().y * delta
	animated_sprite.play("move")
	move_and_slide()

func switchDirection():
	pivot.scale.x = -pivot.scale.x # invert scale for x, basically using flip_H but it has a functional difference
	direction = -direction # change movement direction

func _on_hurtbox_body_entered(body: Node2D) -> void:
	print("hurt basicEnemy")
	if body.name == "player" and body.get_meta("diving", false) == true:
		print("ow")
		health -= 1
		
		invincible = true
		(func(): # runs independently, allowing you to continue without worrying about the await timer
			await get_tree().create_timer(iFrames).timeout
			invincible = false).call()
		
		if health <= 0 and not dead: die(); return
		animation_player.play("hurt")

func die():
	dead = true
	animation_player.play("death")
	animated_sprite.play("death")
