extends Node
class_name CubeMesh

static var corners: Array[Vector3] = [
	Vector3(0,0,0),
	Vector3(0,0,1),
	Vector3(0,1,0),
	Vector3(0,1,1),
	Vector3(1,0,0),
	Vector3(1,0,1),
	Vector3(1,1,0),
	Vector3(1,1,1),
]

static var mesh_indices: Array[Vector3i] = [
	Vector3i(2,1,0),
	Vector3i(1,2,3),
	Vector3i(1,3,7),
	Vector3i(7,5,1),
	Vector3i(5,7,6),
	Vector3i(5,6,4),
	Vector3i(4,6,2),
	Vector3i(4,2,0),
	Vector3i(3,2,6),
	Vector3i(6,7,3),
	Vector3i(0,1,4),
	Vector3i(4,1,5)
]

## Generates a cube mesh
static func generate_cube(surface_tool: SurfaceTool, position: Vector3) -> void:
	for i: int in 12:
		var mesh_idx: Vector3i = mesh_indices[i]
		for m: int in 3:
			surface_tool.set_normal(Vector3(0, 0, 1))
			# TODO: fix setting uvs
			surface_tool.set_uv(Vector2(1, 1))
			surface_tool.add_vertex(corners[mesh_idx[m]] + position)
