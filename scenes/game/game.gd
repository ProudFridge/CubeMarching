extends Node3D

var terrain_generator: TerrainGenerator = TerrainGenerator.new()

#@onready var area_3d: Area3D = $Area3D
@onready var player: Player = $Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_child(terrain_generator)
