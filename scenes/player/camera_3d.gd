extends Camera3D

var mouse_sensitivity: float = 0.001

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Capture the cursor
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#if Input.get_last_mouse_screen_velocity():
		
	pass


# Copied from https://docs.godotengine.org/en/stable/tutorials/3d/using_transforms.html
var rotation_x: float = 0
var rotation_y: float = 0

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var input_event_mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
		rotation_x -= input_event_mouse_motion.screen_relative.x * mouse_sensitivity
		rotation_y -= input_event_mouse_motion.screen_relative.y * mouse_sensitivity
		
		rotation_y = clamp(rotation_y, -deg_to_rad(70), deg_to_rad(70))
		
		# Reset rotation
		transform.basis = Basis()
		
		# Rotate in y then in x
		rotate_object_local(Vector3(0, 1, 0), rotation_x)
		rotate_object_local(Vector3(1, 0, 0), rotation_y)
		
	
	# Release the cursor
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	if event.is_action_pressed("left_click"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
