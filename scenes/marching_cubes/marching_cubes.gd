extends Node3D

const STANDARD_MATERIAL: Resource = preload("uid://4hla76h7dyli")

var st: SurfaceTool = SurfaceTool.new()
#@onready var mesh_instance_3d: MeshInstance3D = $MeshInstance3D

var corners: Array[Vector3] = [
	Vector3(0,0,0),
	Vector3(0,0,1),
	Vector3(0,1,0),
	Vector3(0,1,1),
	Vector3(1,0,0),
	Vector3(1,0,1),
	Vector3(1,1,0),
	Vector3(1,1,1),
]

var mesh_indices: Array[Vector3i] = [
	
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	for i: int in 10:
		for j: int in 10:
			for k: int in 10:
				_generate_cube(st, Vector3(i * 10, k * 10, -j * 10))
			
	# Add mesh instance to the world
	var mesh_instance_3d: MeshInstance3D = MeshInstance3D.new()
	mesh_instance_3d.mesh = st.commit()
	mesh_instance_3d.material_override = STANDARD_MATERIAL 

	add_child(mesh_instance_3d)
	

func _generate_cube(surface_tool: SurfaceTool, position: Vector3) -> void:
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[2] + position)

		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[1] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[0] + position)
		
		#Second triangle
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[1] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[2] + position)
		
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[3] + position)
		
		#Third triangle
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[1] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[3] + position)
		
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[7] + position)
	
		#Fourth triangle
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[7] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[5] + position)
		
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[1] + position)
	
		#Third face
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[5] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[7] + position)
		
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[6] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[5] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[6] + position)
		
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[4] + position)
	
		#Fourth face
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[4] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[6] + position)
		
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[2] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[4] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[2] + position)
		
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[0] + position)
	
		#Top face
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[3] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[2] + position)
		
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[6] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[6] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[7] + position)
		
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[3] + position)
	
		#Bottom face
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[0] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[1] + position)
		
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[4] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(1, 1))
		surface_tool.add_vertex(corners[4] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 1))
		surface_tool.add_vertex(corners[1] + position)
	
		surface_tool.set_normal(Vector3(0, 0, 1))
		surface_tool.set_uv(Vector2(0, 0))
		surface_tool.add_vertex(corners[5] + position)
		

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
