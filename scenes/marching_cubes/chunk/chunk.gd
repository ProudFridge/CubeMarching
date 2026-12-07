extends Node3D
class_name Chunk

#static var chunk_size: Vector3i = Vector3i(16,16,16)
static var chunk_size: Vector3i = Vector3i(32,32,32)

var parent: MarchingCubes

## Store the mesh instance
var mesh_instance: MeshInstance3D = MeshInstance3D.new()
## Store the collision shape
var static_body: StaticBody3D = StaticBody3D.new()
var scalar_grid: Array = []
var chunk_position: Vector3i
var max_height: int = 50

func _init(chunk_position: Vector3i) -> void:
	self.chunk_position = chunk_position

func _ready() -> void:
	add_child(mesh_instance)
	add_child(static_body)
	_generate_grid()
	generate_chunk()
	

func generate_chunk() -> void:
	mesh_instance.mesh = MarchingCubes.marche_cubes(scalar_grid, parent.iso_value, chunk_position, chunk_size)
	static_body.add_child(MarchingCubes.generate_collision_shape(mesh_instance))

func _generate_grid() -> void:
	var array: Array = []
	for x: int in chunk_size.x + 1:
		var x_array: Array = []
		for y: int in chunk_size.y + 1:
			var y_array: Array[float] = []
			for z: int in chunk_size.z + 1:
				y_array.append(0)
			x_array.append(y_array)
		array.append(x_array)
	scalar_grid = array
	
	# Have to use +1 or else there will be gaps between each chunk
	for x: int in chunk_size.x + 1:
		for y: int in chunk_size.y + 1:
			for z: int in chunk_size.z + 1:
				var noise_value: float = abs(parent.surface_noise.get_noise_3d(
					x + chunk_position.x * chunk_size.x,
					y + chunk_position.y * chunk_size.y, 
					z + chunk_position.z * chunk_size.z))
				
				#var noise_value: float = abs(parent.surface_noise.get_noise_2d(
					#x + chunk_position.x * chunk_size.x,
					#z + chunk_position.z * chunk_size.z))	
				
				scalar_grid[x][y][z] = noise_value
				## TODO: Fix this
				#if noise_value * parent.grid_size.y - y < 1 && noise_value * parent.grid_size.y - y > -1:
					#scalar_grid[x][y][z] = noise_value
				#elif y + chunk_position.y * chunk_size.y < noise_value * max_height:
					#scalar_grid[x][y][z] = 1
				#else:
					#scalar_grid[x][y][z] = 0
			
