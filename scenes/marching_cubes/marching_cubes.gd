extends Node3D

var st: SurfaceTool = SurfaceTool.new()
#@onready var mesh_instance_3d: MeshInstance3D = $MeshInstance3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Prepare attributes for add_vertex.
	st.set_normal(Vector3(0, 0, 1))
	st.set_uv(Vector2(0, 0))
	# Call last for each vertex, adds the above attributes.
	st.add_vertex(Vector3(-1, -1, 0))

	st.set_normal(Vector3(0, 0, 1))
	st.set_uv(Vector2(0, 1))
	st.add_vertex(Vector3(-1, 1, 0))

	st.set_normal(Vector3(0, 0, 1))
	st.set_uv(Vector2(1, 1))
	st.add_vertex(Vector3(1, 1, 0))
	
	# Commit to a mesh.
	var mesh: ArrayMesh = st.commit()
	
	for i: int in 10:
		# Add meshInstance to the world
		var mesh_instance_3d: MeshInstance3D = MeshInstance3D.new()
		mesh_instance_3d.position.x = i * 50
		mesh_instance_3d.mesh = mesh
		print(mesh_instance_3d.position)
		add_child(mesh_instance_3d)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
