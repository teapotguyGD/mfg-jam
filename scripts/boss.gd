extends CharacterBody2D

@onready var player: CharacterBody2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animated_sprite: AnimatedSprite2D = $flipNode/AnimatedSprite2D
@onready var finish_area: Area2D = $"../../../finishArea"
@onready var flip_node: Node2D = $flipNode
@onready var missile_spawn: Node2D = $flipNode/missileSpawn
@onready var missiles_node: Node = $"../../Missiles"

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

const MISSILE = preload("uid://cc7amidxcxexp")

var attackBreather = 1 # in seconds
var attackDB = false
var attacking = false

var health = 5
var dead = false

var lastAttack = "missiles"
var direction = 1

var attacks = {
	"jump": jump,
	"missiles": missiles,
	"punch": punch,
}

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if dead: velocity.x = 0; move_and_slide(); return
	
	if not attackDB and not attacking: # no attackDB and not attacking
		get_attack()
	elif not attacking: # you have attackDB but arent attacking
		velocity.x = move_toward(velocity.x, SPEED * direction, SPEED * delta * 5)
		animated_sprite.play("walk")
	
	if attacking:
		velocity = Vector2.ZERO
	
	move_and_slide()

func get_attack():
	var validAttacks = attacks.duplicate()
	validAttacks.erase(lastAttack)
	
	var chosenAttack = validAttacks.keys().pick_random()
	lastAttack = chosenAttack
	validAttacks[chosenAttack].call()

func jump():
	attacking = true
	attackDB = true
	# attack stuff
	attacking = false
	attack_debounce(attackBreather)

func missiles():
	attacking = true
	face_player()
	if not dead: animated_sprite.play("missiles")
	await animated_sprite.animation_finished
	for i in range(randi_range(5,10)):
		if dead: return
		var newMissile = MISSILE.instantiate()
		newMissile.global_position = missile_spawn.global_position
		newMissile.boss = self
		missiles_node.add_child(newMissile)
		await get_tree().create_timer(randf_range(0.25, 0.45)).timeout
	
	if not dead: animated_sprite.play_backwards("missiles")
	await animated_sprite.animation_finished
	attacking = false
	attackDB = true
	attack_debounce(attackBreather)

func punch():
	attacking = true
	attackDB = true
	# attack stuff
	attacking = false
	attack_debounce(attackBreather)

func attack_debounce(time):
	face_player()
	await get_tree().create_timer(time).timeout
	attackDB = false

func face_player():
	var toPlayer = global_position.direction_to(player.global_position).normalized()
	direction = sign(toPlayer.x) # sign makes it either -1 or 1
	if direction == 0: direction = 1
	
	if direction == 1:
		flip_node.scale = Vector2(1, 1)
	else:
		flip_node.scale = Vector2(-1, 1)

func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.name == "player" and body.get_meta("diving", false) == true:
		health -= 1
		print("ow")
		
		if health <= 0 and not dead: die(); return
		animation_player.play("hurt")

func die():
	dead = true
	animation_player.play("death") # DO NOT PERFORM QUEUE_FREE() WITH THIS!!!!!
	animated_sprite.play("death")
	
	await get_tree().create_timer(3).timeout
	finish_area.set_deferred("monitoring", true)
