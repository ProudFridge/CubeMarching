extends Node3D

const STANDARD_MATERIAL: Resource = preload("uid://4hla76h7dyli")

var configurations: Array = [
	[],
	[Vector3(0,0.5,1), Vector3(0,0,0.5),Vector3(0.5,0,1)]
]

var spacing: float = 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	for i: int in 10:
		for j: int in 10:
			for k: int in 10:
				CubeMesh.generate_cube(st, Vector3(i * spacing, k * spacing, -j * spacing))
			
	# Add mesh instance to the world
	var mesh_instance_3d: MeshInstance3D = MeshInstance3D.new()
	mesh_instance_3d.mesh = st.commit()
	mesh_instance_3d.material_override = STANDARD_MATERIAL 

	add_child(mesh_instance_3d)
