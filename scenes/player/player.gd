extends CharacterBody3D
class_name Player

const SPEED: float = 5.0
var current_speed: float = SPEED
var boost_speed: float = 15
const JUMP_VELOCITY: float = 5

var is_creative: bool = false

@onready var camera_3d: Camera3D = $Camera3D
@onready var ray_cast_3d: RayCast3D = $RayCast3D
@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D
@onready var gpu_particles_3d: GPUParticles3D = $GPUParticles3D

func _physics_process(delta: float) -> void:
	#up_direction = global_position.normalized()
	#up_direction = Vector3.UP
	#look_at(up_direction)
	
	if Input.is_action_pressed("sprint"):
		current_speed = boost_speed
	else:
		current_speed = SPEED
	
	
	# Add the gravity.
	#if not is_creative and not is_on_floor():
	#	var gravity: Vector3 = -up_direction * get_gravity().length()
	#	velocity += gravity * delta
	#
	#if Input.is_action_pressed("jump") and is_on_floor():
	#	velocity = JUMP_VELOCITY * up_direction
	#
	
	if not is_creative and not is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_pressed("jump") and is_on_floor():
		velocity = JUMP_VELOCITY * up_direction
	
	# Handle jump and creative mode.
	if !is_creative:
		if Input.is_action_just_pressed("jump") and (is_on_floor() or is_on_wall()) :
			velocity.y = JUMP_VELOCITY
	else:		
		if Input.is_action_pressed("jump") and Input.is_action_pressed("ctrl"):
			velocity.y = 0
		elif Input.is_action_pressed("jump"):
			velocity.y = JUMP_VELOCITY
		elif Input.is_action_pressed("ctrl"):
			velocity.y = -JUMP_VELOCITY
		else:
			velocity.y = 0
		
	# Get the input direction and handle the movement/deceleration.
	var input_dir: Vector2 = Input.get_vector("walk_left", "walk_right", "walk_forwards", "walk_backwards")
	#var direction: Vector3 = (camera_3d.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)
	
	# Enable particles
	if is_on_floor() and direction:
		gpu_particles_3d.emitting = true
	else:
		gpu_particles_3d.emitting = false
	
	move_and_slide()
	

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_creative"):
		is_creative = !is_creative
