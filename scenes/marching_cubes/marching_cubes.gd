extends Node3D

const STANDARD_MATERIAL: Resource = preload("uid://4hla76h7dyli")

var configurations: Array = [
	[],
	[Vector3(0,0.5,1), Vector3(0,0,0.5),Vector3(0.5,0,1)]
]

const CORNERS: PackedVector3Array = [
	Vector3i(0,0,0),
	Vector3i(0,0,1),
	Vector3i(0,1,0),
	Vector3i(0,1,1),
	Vector3i(1,0,0),
	Vector3i(1,0,1),
	Vector3i(1,1,0),
	Vector3i(1,1,1),
]

var spacing: float = 5

var grid: Array = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_generate_lookup_table()
	
	# Generate the grid
	for x: int in 10:
		var x_array: Array = []
		for y: int in 10:
			var y_array: Array[float] = []
			for z: int in 10:
				y_array.append(randf_range(0, 1))
			x_array.append(y_array)
		grid.append(x_array)
		
	var s: SurfaceTool = SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_POINTS)
	for i: int in grid.size():
		for j: int in grid[i].size():
			for k: int in grid[i][j].size():
				if grid[i][j][k] > 0.8:
					s.set_normal(Vector3(0, 0, 1))
					s.set_uv(Vector2(1, 1))
					s.add_vertex(Vector3(i, j, k))
	
	# Add mesh instance to the world
	var mesh_instance_3d1: MeshInstance3D = MeshInstance3D.new()
	mesh_instance_3d1.mesh = s.commit()
	mesh_instance_3d1.material_override = STANDARD_MATERIAL 

	add_child(mesh_instance_3d1)
	
	var s1: SurfaceTool = SurfaceTool.new()
	s1.begin(Mesh.PRIMITIVE_TRIANGLES)
	s1.set_normal(Vector3(0, 0, 1))
	s1.set_uv(Vector2(1, 1))
	s1.add_vertex(Vector3(0.5, 0, 0))
	
	s1.set_normal(Vector3(0, 0, 1))
	s1.set_uv(Vector2(1, 1))
	s1.add_vertex(Vector3(0, 0, 0.5))
	
	s1.set_normal(Vector3(0, 0, 1))
	s1.set_uv(Vector2(1, 1))
	s1.add_vertex(Vector3(0, 0.5, 0))
	
	
	# Add mesh instance to the world
	var mesh_instance_3d11: MeshInstance3D = MeshInstance3D.new()
	mesh_instance_3d11.mesh = s1.commit()
	mesh_instance_3d11.material_override = STANDARD_MATERIAL 

	add_child(mesh_instance_3d11)
	
	# Generate meshes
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

	#add_child(mesh_instance_3d)

## Generates the lookup table containing the triangle coordinates for each mesh
func _generate_lookup_table() -> void:
	var count: int = 0
	for i: int in 8:
		for j: int in range(i, 8):
			print(count)
			count += 1
	
	pass
