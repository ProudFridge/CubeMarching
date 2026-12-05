extends SpotLight3D

var original_energy: float = light_energy
var is_toggled: bool = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_flashlight"):
		if is_toggled:
			is_toggled = false
			light_energy = 0
		else:
			is_toggled = true
			light_energy = original_energy
