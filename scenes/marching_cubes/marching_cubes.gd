extends Node3D

const STANDARD_MATERIAL: Resource = preload("uid://4hla76h7dyli")

var st: SurfaceTool = SurfaceTool.new()
#@onready var mesh_instance_3d: MeshInstance3D = $MeshInstance3D

var corners: Array[Vector3] = [
	Vector3(0,0,0),
	Vector3(0,0,1),
	Vector3(0,1,0),
	Vector3(0,1,1),
	Vector3(1,0,0),
	Vector3(1,0,1),
	Vector3(1,1,0),
	Vector3(1,1,1),
]

var mesh_indices: Array[Vector3i] = [
	Vector3i(2,1,0),
	Vector3i(1,2,3),
	Vector3i(1,3,7),
	Vector3i(7,5,1),
	Vector3i(5,7,6),
	Vector3i(5,6,4),
	Vector3i(4,6,2),
	Vector3i(4,2,0),
	Vector3i(3,2,6),
	Vector3i(6,7,3),
	Vector3i(0,1,4),
	Vector3i(4,1,5)
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	for i: int in 10:
		for j: int in 10:
			for k: int in 10:
				_generate_cube(st, Vector3(i * 10, k * 10, -j * 10))
			
	# Add mesh instance to the world
	var mesh_instance_3d: MeshInstance3D = MeshInstance3D.new()
	mesh_instance_3d.mesh = st.commit()
	mesh_instance_3d.material_override = STANDARD_MATERIAL 

	add_child(mesh_instance_3d)
	
func _generate_cube(surface_tool: SurfaceTool, position: Vector3) -> void:
	for i: int in 12:
		var mesh_idx: Vector3i = mesh_indices[i]
		for m: int in 3:
			surface_tool.set_normal(Vector3(0, 0, 1))
			# TODO: fix setting uvs
			surface_tool.set_uv(Vector2(1, 1))
			surface_tool.add_vertex(corners[mesh_idx[m]] + position)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
