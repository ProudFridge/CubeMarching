extends Node3D

var terrain_generator: TerrainGenerator = TerrainGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_child(terrain_generator)
