extends Node3D

var terrain_generator: TerrainGenerator = TerrainGenerator.new()
#@onready var area_3d: Area3D = $Area3D
@onready var player: Player = $Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_child(terrain_generator)

func _process(delta: float) -> void:
	var gravity: float = 9.8
	# v = vi + a * t
	#player.up_direction = player.position.normalized()
	
	#var velocity: Vector3 = player.velocity + gravity * -player.position.normalized() * delta
	player.velocity = player.velocity + gravity * -player.position.normalized() * delta
	#player.position = player.position + velocity * delta 
	player.position = player.position + player.velocity * delta 
	#area_3d.gravity_direction = player.position.normalized()
