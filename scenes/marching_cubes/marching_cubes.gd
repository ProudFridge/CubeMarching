extends Node3D

const STANDARD_MATERIAL: Resource = preload("uid://4hla76h7dyli")

var st: SurfaceTool = SurfaceTool.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	for i: int in 10:
		for j: int in 10:
			for k: int in 10:
				CubeMesh.generate_cube(st, Vector3(i * 10, k * 10, -j * 10))
			
	# Add mesh instance to the world
	var mesh_instance_3d: MeshInstance3D = MeshInstance3D.new()
	mesh_instance_3d.mesh = st.commit()
	mesh_instance_3d.material_override = STANDARD_MATERIAL 

	add_child(mesh_instance_3d)
