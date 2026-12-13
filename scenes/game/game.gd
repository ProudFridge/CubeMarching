extends Node3D

var terrain_generator: TerrainGenerator = TerrainGenerator.new()
#var terrain_generator1: TerrainGenerator = TerrainGenerator.new()

#@onready var area_3d: Area3D = $Area3D
@onready var player: Player = $Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.global_position.x = 200
	
	terrain_generator.player = player
	#terrain_generator1.player = player
	
	#terrain_generator1.position.x = 200
	add_child(terrain_generator)
	#add_child(terrain_generator1)
