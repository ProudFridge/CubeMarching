extends Node3D

var terrain_generator: TerrainGenerator = TerrainGenerator.new()
var terrain_type: TerrainGenerator.GENERATION_TYPE = TerrainGenerator.GENERATION_TYPE.FLAT

#@onready var area_3d: Area3D = $Area3D
@onready var player: Player = $Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
		
	terrain_generator.player = player
	#terrain_generator1.player = player
	
	#terrain_generator1.position.x = 200
	add_child(terrain_generator)
	#add_child(terrain_generator1)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("next_generation_type"):
		terrain_type = ((terrain_type + 1) % TerrainGenerator.GENERATION_TYPE.size()) as TerrainGenerator.GENERATION_TYPE
		print(TerrainGenerator.GENERATION_TYPE.find_key(terrain_type))
