extends Node3D
class_name Chunk

#static var chunk_size: Vector3i = Vector3i(16,16,16)
static var chunk_size: Vector3i = Vector3i(32,32,32)

var parent: TerrainGenerator

## Store the mesh instance
var mesh_instance: MeshInstance3D
## Store the collision shape
var static_body: StaticBody3D

var scalar_grid: Array = []
var chunk_position: Vector3i
var max_height: int = 250


func _init(p_chunk_position: Vector3i, p_parent: TerrainGenerator) -> void:
	parent = p_parent
	parent._generation_queue.append(self)
	
	#for i: int in _thread_pool_amount:
		#_thread_pool[Thread.new()] = true
	
	self.chunk_position = p_chunk_position


func generate_chunk() -> void:
	_generate_grid()
	
	mesh_instance = MeshInstance3D.new()
	static_body = StaticBody3D.new()
	mesh_instance.material_override = preload("uid://4hla76h7dyli")
	
	mesh_instance.mesh = MarchingCubes.marche_cubes(scalar_grid, parent.iso_value, parent.color_gradient, chunk_position, chunk_size)
	var collision_shape: CollisionShape3D = MarchingCubes.generate_collision_shape(mesh_instance)
	static_body.add_child(collision_shape)
	
	add_child.call_deferred(mesh_instance)
	add_child.call_deferred(static_body)


## Generates the voxel grid using the parent's 3d noise
func _generate_grid() -> void:
	for x: int in chunk_size.x + 1:
		var x_array: Array = []
		for y: int in chunk_size.y + 1:
			var y_array: Array[float] = []
			for z: int in chunk_size.z + 1:
				#var noise_value: float = abs(parent.surface_noise.get_noise_3d(
				#	x + chunk_position.x * chunk_size.x,
				#	y + chunk_position.y * chunk_size.y, 
				#	z + chunk_position.z * chunk_size.z))
				#
				#var height: float = chunk_position.y * chunk_size.y + y
				var voxel_position: Vector3 = Vector3(chunk_position.x * chunk_size.x + x, chunk_position.y * chunk_size.y + y, chunk_position.z * chunk_size.z + z)
				var radius: float = voxel_position.length()
				#y_array.append(noise_value * clampf((parent.max_height - height) / parent.max_height, 0, 1))
				#y_array.append(noise_value * clampf((parent.max_height - radius) / parent.max_height, 0, 1))
				#if radius < parent.max_height:
				
				#var noise_value: float = abs(parent.surface_noise.get_noise_3dv(voxel_position.normalized()))
				var noise_value: float = (50 - radius) / 50 + parent.surface_noise.get_noise_3dv(voxel_position)
				# Spherical terrain generation
				#y_array.append(1 * clampf((50 - radius) / 50, 0, 1))
				y_array.append(noise_value)
				#if radius < 50:
				#	y_array.append(1)
				#else:
				#	y_array.append(0)
				
			x_array.append(y_array)
		scalar_grid.append(x_array)
		
