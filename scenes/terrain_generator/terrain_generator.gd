extends Node3D
class_name TerrainGenerator

var iso_value: float = 0.2
static var color_gradient: Gradient = Gradient.new()

# TODO: Remove one of the two nosies
var noise: FastNoiseLite = FastNoiseLite.new()
var surface_noise: FastNoiseLite = FastNoiseLite.new()

var _chunks: Array[Chunk] = []
var _chunk_range: Vector3i = Vector3i(5, 5, 5)
static var max_height: float = 200

# Used for threads
var _thread_pool: Array = []
var _thread_amount: int = 1

var _generation_queue: Array[Chunk] = []
var _generated_first: bool = false

func _init() -> void:
	for i: int in _thread_amount:
		_thread_pool.append(Thread.new()) 

func _ready() -> void:
	# Set up gradient
	color_gradient.add_point(0, Color.DARK_RED)
	color_gradient.add_point(0.5, Color.BLUE)
	color_gradient.add_point(1.0, Color.RED)
	#color_gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	print(color_gradient.sample(0.5))
	
	# Set up noise
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.001
	noise.seed = randi()
	
	# Test to generate a surface with no holes
	surface_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	#surface_noise.frequency = 0.001
	surface_noise.frequency = 0.005
	surface_noise.seed = randi()
	
	_generate_chunks()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	#if _generated_first == false && !_generation_queue.is_empty():
	#	_thread.start(_generation_queue.get(0).generate_chunk)
	#	_generation_queue.remove_at(0)
	#	_generated_first = true
	
	for thread: Thread in _thread_pool:
		if !thread.is_alive() && !_generation_queue.is_empty():
			if thread.is_started():
				thread.wait_to_finish()
			thread = Thread.new()
			thread.start(_generation_queue.get(0).generate_chunk)
			_generation_queue.remove_at(0)


func _generate_chunks() -> void:
	for i: int in range(-_chunk_range.x, _chunk_range.x):
		for j: int in range(0, _chunk_range.y):
			for k: int in range(-_chunk_range.z, _chunk_range.z):
				var chunk: Chunk = Chunk.new(Vector3i(i,j,k), self)
				chunk.parent = self
				_chunks.append(chunk)
	
	for chunk: Chunk in _chunks:
		add_child(chunk)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("reload_mesh"):
		for chunk: Chunk in _chunks:
			chunk.queue_free()
		_chunks.clear()
		_generate_chunks.call_deferred()
		
		
		#_clear_static_body()
		surface_noise.seed = randi()
