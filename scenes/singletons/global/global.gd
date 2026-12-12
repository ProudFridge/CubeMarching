extends Node


func _input(event: InputEvent) -> void:
	if OS.get_name() != "Web" && event.is_action_pressed("quit"):
		get_tree().quit()
