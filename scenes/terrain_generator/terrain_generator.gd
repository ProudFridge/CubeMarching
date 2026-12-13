extends Node3D
class_name TerrainGenerator

var iso_value: float = 0.2
static var color_gradient: Gradient = Gradient.new()

# TODO: Remove one of the two nosies
var noise: FastNoiseLite = FastNoiseLite.new()
var surface_noise: FastNoiseLite = FastNoiseLite.new()
#var generation_type: GENERATION_TYPE = GENERATION_TYPE.FLAT
static var generation_type: GENERATION_TYPE = GENERATION_TYPE.SPHERE
# When the generation_type is equal to SPHERE, max_height refers to the maximum radius of the sphere
var max_height: float = 200

var _chunks: Array[Chunk] = []
var _chunk_range: Vector3i = Vector3i(4, 5, 4)


# Used for threads
static var _thread_pool: Array = []

# Manually create each thread
# TODO: figure out a way to automatically create these without performance loss
static var _thread: Thread = Thread.new()
static var _thread1: Thread = Thread.new()
static var _thread2: Thread = Thread.new()
static var _thread3: Thread = Thread.new()

# Anything bigger than 1 causes the game to lag
static var _thread_amount: int = 1
static var _is_thread_pool_generated: bool = false

var _generation_queue: Array[Chunk] = []

func _init() -> void:
	if !_is_thread_pool_generated:
		for i: int in _thread_amount:
			_thread_pool.append(Thread.new()) 
		_is_thread_pool_generated = true

func _ready() -> void:
	# Set up gradient
	color_gradient.add_point(0, Color.DARK_RED)
	color_gradient.add_point(0.5, Color.BLUE)
	color_gradient.add_point(1.0, Color.RED)
	#color_gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	
	# Set up noise
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.0001
	noise.seed = randi()
	
	# Test to generate a surface with no holes
	surface_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	#surface_noise.frequency = 0.001
	surface_noise.frequency = 0.01
	surface_noise.seed = randi()
	
	_generate_chunks()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	#for thread: Thread in _thread_pool:
	#	if !thread.is_alive() && !_generation_queue.is_empty():
	#		if thread.is_started():
	#			thread.wait_to_finish()
	#		thread = Thread.new()
	#		
	#		# Find chunk closest to the center
	#		# Sorts the array so that the chunks closest to the center is the first one
	#		_generation_queue.sort_custom(func(a: Chunk, b: Chunk) -> bool: return a.chunk_position.length() < b.chunk_position.length())
	#			
	#		thread.start(_generation_queue.get(0).generate_chunk)
	#		_generation_queue.remove_at(0)
	
	if !_thread.is_alive() && !_generation_queue.is_empty():
		if _thread.is_started():
			_thread.wait_to_finish()
		_thread = Thread.new()
		
		# Find chunk closest to the center
		# Sorts the array so that the chunks closest to the center is the first one
		_generation_queue.sort_custom(func(a: Chunk, b: Chunk) -> bool: return a.chunk_position.length() < b.chunk_position.length())
			
		_thread.start(_generation_queue.get(0).generate_chunk)
		_generation_queue.remove_at(0)
	
	if !_thread1.is_alive() && !_generation_queue.is_empty():
		if _thread1.is_started():
			_thread1.wait_to_finish()
		_thread1 = Thread.new()
		
		# Find chunk closest to the center
		# Sorts the array so that the chunks closest to the center is the first one
		_generation_queue.sort_custom(func(a: Chunk, b: Chunk) -> bool: return a.chunk_position.length() < b.chunk_position.length())
			
		_thread1.start(_generation_queue.get(0).generate_chunk)
		_generation_queue.remove_at(0)
	
	if !_thread2.is_alive() && !_generation_queue.is_empty():
		if _thread2.is_started():
			_thread2.wait_to_finish()
		_thread2 = Thread.new()
		
		# Find chunk closest to the center
		# Sorts the array so that the chunks closest to the center is the first one
		_generation_queue.sort_custom(func(a: Chunk, b: Chunk) -> bool: return a.chunk_position.length() < b.chunk_position.length())
			
		_thread2.start(_generation_queue.get(0).generate_chunk)
		_generation_queue.remove_at(0)
	
	if !_thread3.is_alive() && !_generation_queue.is_empty():
		if _thread3.is_started():
			_thread3.wait_to_finish()
		_thread3 = Thread.new()
		
		# Find chunk closest to the center
		# Sorts the array so that the chunks closest to the center is the first one
		_generation_queue.sort_custom(func(a: Chunk, b: Chunk) -> bool: return a.chunk_position.length() < b.chunk_position.length())
			
		_thread3.start(_generation_queue.get(0).generate_chunk)
		_generation_queue.remove_at(0)
	
	if !_thread.is_alive() && !_generation_queue.is_empty():
		_work_thread(_thread)
	
	if !_thread1.is_alive() && !_generation_queue.is_empty():
		_work_thread(_thread1)
	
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


func _input(event: InputEvent) -> void:
	# TODO: Fix terrain regeneration crashing when threads havent stopped generating chunks
	if event.is_action_pressed("reload_mesh"):
		for chunk: Chunk in _chunks:
			chunk.queue_free()
		_chunks.clear()
		_generate_chunks.call_deferred()
		
		
		#_clear_static_body()
		surface_noise.seed = randi()

# TODO: Maybe move to the Chunk class
enum GENERATION_TYPE {
	FLAT,
	SPHERE
}
