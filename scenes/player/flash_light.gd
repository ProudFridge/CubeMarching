extends SpotLight3D

var original_energy: float = light_energy
var is_toggled: bool = true

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_flashlight"):
		if is_toggled:
			is_toggled = false
			light_energy = 0
		else:
			is_toggled = true
			light_energy = original_energy
