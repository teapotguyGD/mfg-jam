extends CharacterBody2D

@onready var player: CharacterBody2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animated_sprite: AnimatedSprite2D = $flipNode/AnimatedSprite2D
@onready var finish_area: Area2D = $"../../../finishArea"
@onready var flip_node: Node2D = $flipNode
@onready var missile_spawn: Node2D = $flipNode/missileSpawn
@onready var attacks_node: Node = $"../../bossAttacks"
@onready var jumpHitboxCollider: CollisionShape2D = $jumpHitbox/CollisionShape2D
@onready var punch_spawn: Node2D = $flipNode/punchSpawn
@onready var punch_reach: Node2D = $flipNode/punchReach
@onready var hurtbox: Area2D = $hurtbox
@onready var sounds: Node = $sounds

const SPEED = 300.0
const JUMP_VELOCITY = -3000.0

const MISSILE = preload("uid://cc7amidxcxexp")
const SHOCKWAVE = preload("uid://b7i1pfxpx5xf8")
const FIST = preload("uid://bgfym4v7s0nht")
const PUNCH_LINK = preload("uid://c20rfkdpdy1gd")

signal hurt

var attackBreather = 2 # in seconds
var attackDB = false
var attacking = false

var health = 35
var maxHealth = health
var dead = false

var lastAttack = "missiles"
var direction = 1
var jumping = false
var triggerJump = false
var moveX = true
var gravityModifier = 1
var xModifier = 1

var iFrameTime = 0.25
var invincible = false

var attacks = {
	"jump": jump,
	"missiles": missiles,
	"punch": punch,
}

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * gravityModifier * delta
	
	if dead: velocity.x = 0; move_and_slide(); return
	
	for body in hurtbox.get_overlapping_bodies():
		if body.name == "player" and body.get_meta("diving", false) == true and not invincible:
			health -= 1
			print("ow")
			hurt.emit(health, maxHealth)
			
			triggerIFrames()
			
			if health <= 0 and not dead: die(); return
			if not dead:
				animation_player.play("hurt")
				playSound(sounds.get_node("AudioStreamPlayer2D"))
	
	if triggerJump and not jumping:
		triggerJump = false
		jumping = true
		velocity.y += JUMP_VELOCITY
		(func():
			await get_tree().create_timer(0.5).timeout # prevent it from instantly ending
			while is_on_floor() == false:
				#velocity.x = move_toward(velocity.x, SPEED * direction, SPEED * delta * 25)
				await get_tree().process_frame
			jumping = false
		).call()
	
	if not attackDB and not attacking: # no attackDB and not attacking
		get_attack()
	elif not attacking and not jumping: # you have attackDB but arent attacking
		velocity.x = move_toward(velocity.x, SPEED * direction, SPEED * delta * 5)
		animated_sprite.play("walk")
	elif attacking and jumping:
		velocity.x = move_toward(velocity.x, SPEED * direction * xModifier, SPEED * 250)
	
	if attacking and not jumping:
		velocity.x = 0
	
	if moveX == false: velocity.x = 0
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
	face_player()
	triggerJump = true
	if dead: return
	if not dead: animated_sprite.play("jump")
	xModifier = 2
	await get_tree().create_timer(0.5).timeout
	xModifier = 25
	while animated_sprite.is_playing() == true:
		face_player()
		await get_tree().process_frame
	if not dead: animated_sprite.play("fall")
	if dead: return
	moveX = false
	gravityModifier = 5
	
	while jumping == true: await get_tree().process_frame
	if dead: return
	if not dead: animated_sprite.play("land")
	(func():
		jumpHitboxCollider.set_deferred("disabled", false)
		await get_tree().create_timer(0.25).timeout
		jumpHitboxCollider.set_deferred("disabled", true)
	).call()
	# shockwaves and direct damage
	playSound(sounds.get_node("BossSlam"))
	
	var giveDirection = 1
	for i in range(2):
		var newShockwave = SHOCKWAVE.instantiate()
		newShockwave.direction = giveDirection
		newShockwave.global_position = global_position - get_node("CollisionShape2D").position
		newShockwave.global_position.y += (get_node("CollisionShape2D").shape.height / 2) - 80
		attacks_node.add_child(newShockwave)
		
		giveDirection = -giveDirection
	
	await animated_sprite.animation_finished
	if dead: return
	moveX = true
	gravityModifier = 1
	
	attacking = false
	attack_debounce(attackBreather)

func missiles():
	attacking = true
	face_player()
	if not dead: animated_sprite.play("missiles")
	await animated_sprite.animation_finished
	animated_sprite.play("firingMissiles")
	for i in range(randi_range(5,10)):
		if dead: return
		var newMissile = MISSILE.instantiate()
		newMissile.global_position = missile_spawn.global_position
		newMissile.boss = self
		attacks_node.add_child(newMissile)
		playSound(sounds.get_node("MissileLaunch"))
		await get_tree().create_timer(randf_range(0.05, 0.15)).timeout
	
	if not dead: animated_sprite.play_backwards("missiles")
	await animated_sprite.animation_finished
	attacking = false
	attackDB = true
	attack_debounce(attackBreather)

func punch():
	attacking = true
	attackDB = true
	
	if dead: return
	face_player()
	animated_sprite.play("windup")
	await animated_sprite.animation_finished
	if dead: return
	animated_sprite.play("punching")
	
	var newFist = FIST.instantiate()
	newFist.global_position = punch_spawn.global_position
	if direction == -1: newFist.flip_v = true
	attacks_node.add_child(newFist)
	
	var newLink = PUNCH_LINK.instantiate()
	newLink.firstObj = punch_spawn
	newLink.secondObj = newFist
	if direction == -1: newLink.flip_h = false
	if newLink.flip_h == true:
		newLink.get_node("hitbox").position.x = 350
		newLink.offset.x = -50
	else:
		newLink.get_node("hitbox").position.x = 50
		newLink.offset.x = 50
	
	attacks_node.add_child(newLink)
	
	var fistTween = create_tween()
	fistTween.set_ease(Tween.EASE_OUT)
	fistTween.set_trans(Tween.TRANS_SINE)
	fistTween.tween_property(newFist, "global_position", punch_reach.global_position, 1)
	
	sounds.get_node("Boing").pitch_scale = 1 + randf_range(-0.2, 0.2)
	sounds.get_node("Boing").volume_db = -20 + randf_range(-3, 3)
	sounds.get_node("Boing").play()
	
	await fistTween.finished
	if dead: return
	var fistOUTTween = create_tween()
	fistOUTTween.set_ease(Tween.EASE_IN)
	fistOUTTween.set_trans(Tween.TRANS_SINE)
	fistOUTTween.tween_property(newFist, "global_position", punch_spawn.global_position, 1)
	
	await fistOUTTween.finished
	if dead: return
	newFist.queue_free()
	newLink.queue_free()
	animated_sprite.play_backwards("windup")
	
	await animated_sprite.animation_finished
	if dead: return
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

func die():
	dead = true
	animation_player.play("death") # DO NOT PERFORM QUEUE_FREE() WITH THIS!!!!!
	animated_sprite.play("death")
	
	var themeTween = create_tween()
	themeTween.tween_property(sounds.get_node("BossTheme"), "volume_db", -40, 1.5)
	sounds.get_node("death").play()
	
	for attack in attacks_node.get_children(): # remove punch attack stuff
		attack.queue_free()
	
	await get_tree().create_timer(3).timeout
	finish_area.set_deferred("monitoring", true)

func triggerIFrames():
	invincible = true
	await get_tree().create_timer(iFrameTime).timeout
	invincible = false

func playSound(sound):
	sound.pitch_scale = 1 + randf_range(-0.2, 0.2)
	sound.volume_db = -10 + randf_range(-3, 3)
	sound.play()


func _on_boss_theme_finished() -> void:
	sounds.get_node("BossTheme").play()
