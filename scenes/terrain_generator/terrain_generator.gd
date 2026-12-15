extends Node3D
class_name TerrainGenerator

var iso_value: float = 0.2
static var color_gradient: Gradient = Gradient.new()

var surface_noise: FastNoiseLite = FastNoiseLite.new()
var generation_type: GENERATION_TYPE = GENERATION_TYPE.SPHERE:
	set(new_value):
		generation_type = new_value
		apply_noise_settings()
# When the generation_type is equal to SPHERE, max_height refers to the maximum radius of the sphere
var max_height: float = 50
var player: Player

var _chunks: Array[Chunk] = []
var _chunk_range: Vector3i = Vector3i(8, 2, 8)

# Used for threads
static var _thread_pool: Array = []
static var _thread_amount: int = 6
static var _is_thread_pool_generated: bool = false

var _generation_queue: Array[Chunk] = []

func _init() -> void:
	if OS.get_name() == "Web":
		_thread_amount = 1
	
	if !_is_thread_pool_generated:
		for i: int in _thread_amount:
			_thread_pool.append(Thread.new()) 
		_is_thread_pool_generated = true

func _ready() -> void:
	# Set up gradient
	color_gradient.add_point(0, Color.BLACK)
	color_gradient.add_point(0.25, Color.SADDLE_BROWN)
	color_gradient.add_point(0.60, Color.GREEN)
	color_gradient.add_point(0.75, Color.DIM_GRAY)
	#color_gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	
	#apply_noise_settings()
		
	#surface_noise.frequency = 0.001
	surface_noise.frequency = 0.01
	surface_noise.seed = randi()
	
	_generate_chunks()


## Applies the proper noise settings for each generation type
# TODO: Maybe replace this with a setting resource
func apply_noise_settings() -> void:
	# Test to generate a surface with no holes
	if generation_type == GENERATION_TYPE.FLAT:
		_chunk_range = Vector3i(8, 2, 8)
		
		surface_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
		surface_noise.fractal_octaves = 5
		surface_noise.fractal_lacunarity = 2
	elif generation_type == GENERATION_TYPE.SPHERE:
		_chunk_range = Vector3i(3, 3, 3)
		
		surface_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		surface_noise.fractal_octaves = 5

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	for i: int in _thread_pool.size():
		if !_thread_pool[i].is_alive() && !_generation_queue.is_empty():
			if _thread_pool[i].is_started():
				_thread_pool[i].wait_to_finish()
			_thread_pool[i] = Thread.new()
			
			# Find chunk closest to the center
			# Sorts the array so that the chunks closest to the center is the first one
			_generation_queue.sort_custom(
				func(a: Chunk, b: Chunk) -> bool:
					var a_distance: float = (Vector3(a.chunk_position * Chunk.chunk_size) + Vector3(Chunk.chunk_size) / 2 - player.global_position).length()
					var b_distance: float = (Vector3(b.chunk_position * Chunk.chunk_size) + Vector3(Chunk.chunk_size) / 2 - player.global_position).length()
					#return (Vector3(a.chunk_position * Chunk.chunk_size) + Vector3(Chunk.chunk_size) / 2 - player.global_position).length() < b.chunk_position.length()
					return a_distance < b_distance
					)
				
			_thread_pool[i].start(_generation_queue.get(0).generate_chunk)
			_generation_queue.remove_at(0)
	

## Temporary function to use on seperate threads
func _work_thread(thread: Thread) -> void:
	if thread.is_started():
		thread.wait_to_finish()
	thread = Thread.new()
	
	# Find chunk closest to the center
	# Sorts the array so that the chunks closest to the center is the first one
	_generation_queue.sort_custom(func(a: Chunk, b: Chunk) -> bool: return a.chunk_position.length() < b.chunk_position.length())
		
	thread.start(_generation_queue.get(0).generate_chunk)
	_generation_queue.remove_at(0)
	
	
func _generate_chunks() -> void:
	for i: int in range(-_chunk_range.x, _chunk_range.x):
		for j: int in range(-_chunk_range.y, _chunk_range.y):
			for k: int in range(-_chunk_range.z, _chunk_range.z):
				var chunk: Chunk = Chunk.new(Vector3i(i,j,k), self)
				_chunks.append(chunk)
	
	for chunk: Chunk in _chunks:
		add_child(chunk)


## Detects if any thread is still working
static func are_threads_alive() -> bool:
	for thread: Thread in _thread_pool:
		if thread.is_alive():
			return true
	return false


func _input(event: InputEvent) -> void:
	# TODO: Fix terrain regeneration crashing when threads havent stopped generating chunks
	if event.is_action_pressed("reload_mesh"):
		if are_threads_alive():
			push_warning("Chunk generation is still ongoing")
		else:
			for chunk: Chunk in _chunks:
				chunk.queue_free()
			
			_chunks.clear()
			_generate_chunks.call_deferred()
		
		
			#_clear_static_body()
			surface_noise.seed = randi()

func add_chunk_to_queue(chunk: Chunk) -> void:
	_generation_queue.append(chunk)


## Returns the current amount of ungenerated chunks
func get_ungenerated_chunk_count() -> int:
	var count: int = 0
	for chunk: Chunk in _chunks:
		if !chunk.is_generated:
			count += 1
	return count

# TODO: Fix threads not being done when quitting the game
#func _exit_tree() -> void:
#	for i: int in _thread_pool.size():
#		_thread_pool[i].wait_to_finish()
#		
#	if _thread.is_started():
#		_thread.wait_to_finish()
#	if _thread1.is_started():
#		_thread1.wait_to_finish()
#	if _thread2.is_started():
#		_thread3.wait_to_finish()
#	if _thread3.is_started():
#		_thread3.wait_to_finish()


# TODO: Maybe move to the Chunk class
enum GENERATION_TYPE {
	FLAT,
	SPHERE
}
