extends Node3D
class_name Chunk

#static var chunk_size: Vector3i = Vector3i(16,16,16)
static var chunk_size: Vector3i = Vector3i(32,32,32)

var parent: MarchingCubes

## Store the mesh instance
var mesh_instance: MeshInstance3D
## Store the collision shape
var static_body: StaticBody3D
var scalar_grid: Array = []
var chunk_position: Vector3i
var max_height: int = 250

static var _thread: Thread = Thread.new()
static var _next_gen: Array[Chunk] = []
static var _generated_first: bool = false

func _init(p_chunk_position: Vector3i) -> void:
	_next_gen.append(self)
	_thread = Thread.new()
	
	#for i: int in _thread_pool_amount:
		#_thread_pool[Thread.new()] = true
	
	self.chunk_position = p_chunk_position

#func _ready() -> void:
	#_thread = Thread.new()
	#_thread.start(generate_chunk)

func _process(delta: float) -> void:
	if _generated_first == false && !_next_gen.is_empty():
		_thread.start(_next_gen.get(0).generate_chunk)
		_next_gen.remove_at(0)
		_generated_first = true
	
	if !_thread.is_alive() && !_next_gen.is_empty():
		_thread.wait_to_finish()
		_thread = Thread.new()
		_thread.start(_next_gen.get(0).generate_chunk)
		_next_gen.remove_at(0)
		#print("is_alive")

func generate_chunk() -> void:
	_generate_grid()
	
	mesh_instance = MeshInstance3D.new()
	static_body = StaticBody3D.new()
	mesh_instance.material_override = preload("uid://4hla76h7dyli")
	
	mesh_instance.mesh = MarchingCubes.marche_cubes(scalar_grid, parent.iso_value, chunk_position, chunk_size)
	var collision_shape: CollisionShape3D = MarchingCubes.generate_collision_shape(mesh_instance)
	static_body.add_child(collision_shape)
	
	add_child.call_deferred(mesh_instance)
	add_child.call_deferred(static_body)
	
func _generate_grid() -> void:
	#var array: Array = []
	#for x: int in chunk_size.x + 1:
		#var x_array: Array = []
		#for y: int in chunk_size.y + 1:
			#var y_array: Array[float] = []
			#for z: int in chunk_size.z + 1:
				#y_array.append(0)
			#x_array.append(y_array)
		#array.append(x_array)
	#scalar_grid = array
	#
	#scalar_grid = []
	# Have to use +1 or else there will be gaps between each chunk
	for x: int in chunk_size.x + 1:
		var x_array: Array = []
		for y: int in chunk_size.y + 1:
			var y_array: Array[float] = []
			for z: int in chunk_size.z + 1:
				var noise_value: float = abs(parent.surface_noise.get_noise_3d(
					x + chunk_position.x * chunk_size.x,
					y + chunk_position.y * chunk_size.y, 
					z + chunk_position.z * chunk_size.z))
				
				var height: float = chunk_position.y * chunk_size.y + y
				y_array.append(noise_value * clampf((max_height - height) / max_height, 0, 1))
				
				#var noise_value: float = abs(parent.surface_noise.get_noise_2d(
					#x + chunk_position.x * chunk_size.x,
					#z + chunk_position.z * chunk_size.z))	
				
				#scalar_grid[x][y][z] = noise_value
				## TODO: Fix this
				#if noise_value * parent.grid_size.y - y < 1 && noise_value * parent.grid_size.y - y > -1:
					#scalar_grid[x][y][z] = noise_value
				#elif y + chunk_position.y * chunk_size.y < noise_value * max_height:
					#scalar_grid[x][y][z] = 1
				#else:
					#scalar_grid[x][y][z] = 0
			x_array.append(y_array)
		scalar_grid.append(x_array)
		
# Thread must be disposed (or "joined"), for portability.
func _exit_tree() -> void:
	_thread.wait_to_finish()
