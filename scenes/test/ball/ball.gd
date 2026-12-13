extends RigidBody3D

@export var radius: float = 5

@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D
@onready var mesh_instance_3d: MeshInstance3D = $MeshInstance3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	collision_shape_3d.shape.radius = radius
	mesh_instance_3d.mesh.radius = radius
	mesh_instance_3d.mesh.height = radius * 2
	
	apply_central_force(Vector3(100,0,0))
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
