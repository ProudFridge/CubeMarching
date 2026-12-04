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

const EDGES: Array = [
	[0,1],
	[1,5],
	[5,4],
	[4,0],
	[0,2],
	[1,3],
	[5,7],
	[4,6],
	[6,2],
	[2,3],
	[3,7],
	[7,6]
]

var spacing: float = 5

var grid: Array = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#_generate_lookup_table()
	#
	# Generate the grid
	for x: int in 10:
		var x_array: Array = []
		for y: int in 10:
			var y_array: Array[float] = []
			for z: int in 10:
				y_array.append(randi_range(0, 1))
				#y_array.append(1)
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
	
	var threshold: float = 0.5
	
	var vertices: PackedVector3Array = []
	for i: int in grid.size() - 1:
		for j: int in grid[i].size() - 1:
			for k: int in grid[i][j].size() - 1:
				print(_get_binary_code(grid, Vector3i(i,j,k)))
				
				s1.set_normal(Vector3(0, 0, 1))
				s1.set_uv(Vector2(1, 1))
				s1.add_vertex(Vector3(0.5, 0, 0) + Vector3(i,j,k))
				
				s1.set_normal(Vector3(0, 0, 1))
				s1.set_uv(Vector2(1, 1))
				s1.add_vertex(Vector3(0, 0, 0.5) + Vector3(i,j,k))
				
				s1.set_normal(Vector3(0, 0, 1))
				s1.set_uv(Vector2(1, 1))
				s1.add_vertex(Vector3(0, 0.5, 0) + Vector3(i,j,k))
	
	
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

## Returns the binary code of a voxel at [param voxel_position] in the [param grid]
func _get_binary_code(grid: Array, voxel_position: Vector3i) -> int:
	# TODO: Remove the i,j,k variable and simply use the vector for the grid index
	var i: int = voxel_position.x
	var j: int = voxel_position.y
	var k: int = voxel_position.z
	
	var c1: int = grid[i][j][k]
	var c2: int = grid[i][j][k + 1]
	var c3: int = grid[i][j + 1][k]
	var c4: int = grid[i][j + 1][k + 1]
	var c5: int = grid[i + 1][j][k]
	var c6: int = grid[i + 1][j][k + 1]
	var c7: int = grid[i + 1][j + 1][k]
	var c8: int = grid[i + 1][j + 1][k + 1]

	# Convert the vertices of each voxel into a binary code that can be used to find the proper mesh in the lookup table
	return c8 * pow(10, 7) + c7 * pow(10, 6) + c6 * pow(10, 5) + c5 * pow(10, 4) + c4 * pow(10, 3) + c3 * pow(10, 2) + c2 * pow(10, 1) + c1

## Generates the lookup table containing the triangle coordinates for each mesh
func _generate_lookup_table() -> void:
	var count: int = 0
	var lookup_table: Array = []
	
	for c1: int in 2:
		for c2: int in 2:
			for c3: int in 2:
				for c4: int in 2:
					for c5: int in 2:
						for c6: int in 2:
							for c7: int in 2:
								for c8: int in 2:
									lookup_table.append([c1,c2,c3,c4,c5,c6,c7,c8])
									count += 1
	for array: Array in lookup_table:
		print(array)
	#print(lookup_table)
	print(count)
	pass
