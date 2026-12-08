extends CharacterBody2D

@onready var player: CharacterBody2D = %player

const SPEED = 100.0
const AGGRO_DISTANCE = 150

var waypoints = []
var viableWaypoints = []
var chosenWaypoint = null
var movingToWaypoint = false
var attacking = false

func _ready() -> void:
	for waypoint in get_parent().get_parent().get_node("Waypoints").get_children(): # assumes a specific structure, with waypoints being in their node on the same level as the enemies node where this enemy lies
		waypoints.append(waypoint)
	get_next_waypoint() # start patrolling

func _physics_process(delta: float) -> void:
	#if not movingToWaypoint: get_next_waypoint()
	
	velocity = Vector2.ZERO # dont move unless moving towards a waypoint
	if chosenWaypoint != null: # only move if you have a target to go to
		print(chosenWaypoint)
		if global_position.distance_to(chosenWaypoint.global_position) <= 5: # move to next waypoint if close enough to the current target
			get_next_waypoint()
		
		var direction = global_position.direction_to(chosenWaypoint).normalized()
		velocity = direction * SPEED
	
	move_and_slide()

func get_next_waypoint():
	chosenWaypoint = null
	viableWaypoints.clear()
	
	var space_state = get_world_2d().direct_space_state
	for waypoint in waypoints:
		var raycast = PhysicsRayQueryParameters2D.create(global_position, waypoint.global_position)
		raycast.collide_with_bodies = true
		raycast.collision_mask = 1
		raycast.exclude = [self]
		
		var results = space_state.intersect_ray(raycast)
		if results.size() > 0:
			print("hit")
			if results.collider == waypoint:
				viableWaypoints.append(waypoint)
	
	chosenWaypoint = viableWaypoints.pick_random()
	#patrol_waypoint()

func patrol_waypoint():
	var direction = global_position.direction_to(chosenWaypoint).normalized()
	velocity = direction * SPEED

func aggro_check():
	var space_state = get_world_2d().direct_space_state
	var raycast = PhysicsRayQueryParameters2D.create(global_position, player.global_position.normalized() * AGGRO_DISTANCE)
	raycast.collide_with_bodies = true
	raycast.collision_mask = 1
	raycast.exclude = [self]
	
	var results = space_state.intersect_ray(raycast)
	if results.size() > 0:
		if results.collider == player:
			attack()

func attack():
	attacking = true
	# other attacking stuff
