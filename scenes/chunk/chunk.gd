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
var is_generated: bool = false
#static var max_height: int = 100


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
	
	mesh_instance.mesh = MarchingCubes.marche_cubes(self, parent.iso_value, parent)
	#var array_mesh: ArrayMesh = mesh_instance.mesh as ArrayMesh
	#array_mesh.get
	#for mesh in array_mesh:
	#	print(mesh)
	
	var collision_shape: CollisionShape3D = MarchingCubes.generate_collision_shape(mesh_instance)
	static_body.add_child(collision_shape)
	
	add_child.call_deferred(mesh_instance)
	add_child.call_deferred(static_body)
	is_generated = true


## Generates the voxel grid using the parent's 3d noise
func _generate_grid() -> void:
	for x: int in chunk_size.x + 1:
		var x_array: Array = []
		for y: int in chunk_size.y + 1:
			var y_array: Array[float] = []
			for z: int in chunk_size.z + 1:
				var noise_value: float = 0
				var voxel_position: Vector3 = Vector3(chunk_position.x * chunk_size.x + x, chunk_position.y * chunk_size.y + y, chunk_position.z * chunk_size.z + z)
				
				# Generate each type of terrain
				if parent.generation_type == TerrainGenerator.GENERATION_TYPE.FLAT:
					noise_value = (parent.max_height - voxel_position.y) / parent.max_height + parent.surface_noise.get_noise_3d(voxel_position.x, 0, voxel_position.z)
				elif parent.generation_type == TerrainGenerator.GENERATION_TYPE.SPHERE:
					var radius: float = voxel_position.length()
					noise_value = (parent.max_height - radius) / parent.max_height + parent.surface_noise.get_noise_3dv(voxel_position)
					#noise_value = ((parent.max_height - radius) + parent.surface_noise.get_noise_3dv(voxel_position.normalized()))/ parent.max_height
					
					#noise_value = (max_height - radius) / max_height + parent.surface_noise.get_noise_3dv(voxel_position)
					
				y_array.append(noise_value)
				
			x_array.append(y_array)
		scalar_grid.append(x_array)
		
