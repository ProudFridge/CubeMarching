extends Node3D
class_name MarchingCubes

const STANDARD_MATERIAL: Resource = preload("uid://4hla76h7dyli")

var grid_size: Vector3i = Vector3i(100, 50, 100)

const CORNERS: PackedVector3Array = [
	Vector3i(0,0,0),
	Vector3i(1,0,0),
	Vector3i(1,0,1),
	Vector3i(0,0,1),
	Vector3i(0,1,0),
	Vector3i(1,1,0),
	Vector3i(1,1,1),
	Vector3i(0,1,1),
]

## Coordinates for the edge of each voxel
## TODO: Replace with something compatible with linear interpolation
const EDGES: Array[Vector3] = [
	Vector3(0.5 , 0, 0),
	Vector3(1, 0, 0.5),
	Vector3(0.5, 0, 1),
	Vector3(0, 0, 0.5),
	Vector3(0.5, 1, 0),
	Vector3(1, 1, 0.5),
	Vector3(0.5, 1, 1),
	Vector3(0, 1, 0.5),
	Vector3(0, 0.5, 0),
	Vector3(1, 0.5, 0),
	Vector3(1, 0.5, 1),
	Vector3(0, 0.5, 1),
]

## Array containing arrays that describes the two corners that form each edge, used for interpolation
const EDGES1: Array = [
	[0,1],
	[1,2],
	[2,3],
	[3,0],
	[4,5],
	[5,6],
	[6,7],
	[7,4],
	[0,4],
	[1,5],
	[2,6],
	[3,7],
]

#region
#	vertex number:
#		 4--------------5
#		/|             /|
#	   / |            / |
#	  7--|-----------6  |
#	  |  |           |  |
#	  |  0-----------|- 1
#	  | /            | /
#	  |/             |/ 
#	  3--------------2

#    edge number:
#         -------4-------
#        7|             5|
#       / 8            / |
#      ---|-----6-----/  9
#     11  |          10  |
#      |  -------0----|--|
#      | 3            | 1
#      |/             |/ 
#      ---------2-----/


## Lookup table taken from https://paulbourke.net/geometry/polygonise/
const LOOKUP_TABLE: Array = [
[],
[0, 8, 3],
[0, 1, 9],
[1, 8, 3, 9, 8, 1],
[1, 2, 10],
[0, 8, 3, 1, 2, 10],
[9, 2, 10, 0, 2, 9],
[2, 8, 3, 2, 10, 8, 10, 9, 8],
[3, 11, 2],
[0, 11, 2, 8, 11, 0],
[1, 9, 0, 2, 3, 11],
[1, 11, 2, 1, 9, 11, 9, 8, 11],
[3, 10, 1, 11, 10, 3],
[0, 10, 1, 0, 8, 10, 8, 11, 10],
[3, 9, 0, 3, 11, 9, 11, 10, 9],
[9, 8, 10, 10, 8, 11],
[4, 7, 8],
[4, 3, 0, 7, 3, 4],
[0, 1, 9, 8, 4, 7],
[4, 1, 9, 4, 7, 1, 7, 3, 1],
[1, 2, 10, 8, 4, 7],
[3, 4, 7, 3, 0, 4, 1, 2, 10],
[9, 2, 10, 9, 0, 2, 8, 4, 7],
[2, 10, 9, 2, 9, 7, 2, 7, 3, 7, 9, 4],
[8, 4, 7, 3, 11, 2],
[11, 4, 7, 11, 2, 4, 2, 0, 4],
[9, 0, 1, 8, 4, 7, 2, 3, 11],
[4, 7, 11, 9, 4, 11, 9, 11, 2, 9, 2, 1],
[3, 10, 1, 3, 11, 10, 7, 8, 4],
[1, 11, 10, 1, 4, 11, 1, 0, 4, 7, 11, 4],
[4, 7, 8, 9, 0, 11, 9, 11, 10, 11, 0, 3],
[4, 7, 11, 4, 11, 9, 9, 11, 10],
[9, 5, 4],
[9, 5, 4, 0, 8, 3],
[0, 5, 4, 1, 5, 0],
[8, 5, 4, 8, 3, 5, 3, 1, 5],
[1, 2, 10, 9, 5, 4],
[3, 0, 8, 1, 2, 10, 4, 9, 5],
[5, 2, 10, 5, 4, 2, 4, 0, 2],
[2, 10, 5, 3, 2, 5, 3, 5, 4, 3, 4, 8],
[9, 5, 4, 2, 3, 11],
[0, 11, 2, 0, 8, 11, 4, 9, 5],
[0, 5, 4, 0, 1, 5, 2, 3, 11],
[2, 1, 5, 2, 5, 8, 2, 8, 11, 4, 8, 5],
[10, 3, 11, 10, 1, 3, 9, 5, 4],
[4, 9, 5, 0, 8, 1, 8, 10, 1, 8, 11, 10],
[5, 4, 0, 5, 0, 11, 5, 11, 10, 11, 0, 3],
[5, 4, 8, 5, 8, 10, 10, 8, 11],
[9, 7, 8, 5, 7, 9],
[9, 3, 0, 9, 5, 3, 5, 7, 3],
[0, 7, 8, 0, 1, 7, 1, 5, 7],
[1, 5, 3, 3, 5, 7],
[9, 7, 8, 9, 5, 7, 10, 1, 2],
[10, 1, 2, 9, 5, 0, 5, 3, 0, 5, 7, 3],
[8, 0, 2, 8, 2, 5, 8, 5, 7, 10, 5, 2],
[2, 10, 5, 2, 5, 3, 3, 5, 7],
[7, 9, 5, 7, 8, 9, 3, 11, 2],
[9, 5, 7, 9, 7, 2, 9, 2, 0, 2, 7, 11],
[2, 3, 11, 0, 1, 8, 1, 7, 8, 1, 5, 7],
[11, 2, 1, 11, 1, 7, 7, 1, 5],
[9, 5, 8, 8, 5, 7, 10, 1, 3, 10, 3, 11],
[5, 7, 0, 5, 0, 9, 7, 11, 0, 1, 0, 10, 11, 10, 0],
[11, 10, 0, 11, 0, 3, 10, 5, 0, 8, 0, 7, 5, 7, 0],
[11, 10, 5, 7, 11, 5],
[10, 6, 5],
[0, 8, 3, 5, 10, 6],
[9, 0, 1, 5, 10, 6],
[1, 8, 3, 1, 9, 8, 5, 10, 6],
[1, 6, 5, 2, 6, 1],
[1, 6, 5, 1, 2, 6, 3, 0, 8],
[9, 6, 5, 9, 0, 6, 0, 2, 6],
[5, 9, 8, 5, 8, 2, 5, 2, 6, 3, 2, 8],
[2, 3, 11, 10, 6, 5],
[11, 0, 8, 11, 2, 0, 10, 6, 5],
[0, 1, 9, 2, 3, 11, 5, 10, 6],
[5, 10, 6, 1, 9, 2, 9, 11, 2, 9, 8, 11],
[6, 3, 11, 6, 5, 3, 5, 1, 3],
[0, 8, 11, 0, 11, 5, 0, 5, 1, 5, 11, 6],
[3, 11, 6, 0, 3, 6, 0, 6, 5, 0, 5, 9],
[6, 5, 9, 6, 9, 11, 11, 9, 8],
[5, 10, 6, 4, 7, 8],
[4, 3, 0, 4, 7, 3, 6, 5, 10],
[1, 9, 0, 5, 10, 6, 8, 4, 7],
[10, 6, 5, 1, 9, 7, 1, 7, 3, 7, 9, 4],
[6, 1, 2, 6, 5, 1, 4, 7, 8],
[1, 2, 5, 5, 2, 6, 3, 0, 4, 3, 4, 7],
[8, 4, 7, 9, 0, 5, 0, 6, 5, 0, 2, 6],
[7, 3, 9, 7, 9, 4, 3, 2, 9, 5, 9, 6, 2, 6, 9],
[3, 11, 2, 7, 8, 4, 10, 6, 5],
[5, 10, 6, 4, 7, 2, 4, 2, 0, 2, 7, 11],
[0, 1, 9, 4, 7, 8, 2, 3, 11, 5, 10, 6],
[9, 2, 1, 9, 11, 2, 9, 4, 11, 7, 11, 4, 5, 10, 6],
[8, 4, 7, 3, 11, 5, 3, 5, 1, 5, 11, 6],
[5, 1, 11, 5, 11, 6, 1, 0, 11, 7, 11, 4, 0, 4, 11],
[0, 5, 9, 0, 6, 5, 0, 3, 6, 11, 6, 3, 8, 4, 7],
[6, 5, 9, 6, 9, 11, 4, 7, 9, 7, 11, 9],
[10, 4, 9, 6, 4, 10],
[4, 10, 6, 4, 9, 10, 0, 8, 3],
[10, 0, 1, 10, 6, 0, 6, 4, 0],
[8, 3, 1, 8, 1, 6, 8, 6, 4, 6, 1, 10],
[1, 4, 9, 1, 2, 4, 2, 6, 4],
[3, 0, 8, 1, 2, 9, 2, 4, 9, 2, 6, 4],
[0, 2, 4, 4, 2, 6],
[8, 3, 2, 8, 2, 4, 4, 2, 6],
[10, 4, 9, 10, 6, 4, 11, 2, 3],
[0, 8, 2, 2, 8, 11, 4, 9, 10, 4, 10, 6],
[3, 11, 2, 0, 1, 6, 0, 6, 4, 6, 1, 10],
[6, 4, 1, 6, 1, 10, 4, 8, 1, 2, 1, 11, 8, 11, 1, ],
[9, 6, 4, 9, 3, 6, 9, 1, 3, 11, 6, 3],
[8, 11, 1, 8, 1, 0, 11, 6, 1, 9, 1, 4, 6, 4, 1],
[3, 11, 6, 3, 6, 0, 0, 6, 4],
[6, 4, 8, 11, 6, 8],
[7, 10, 6, 7, 8, 10, 8, 9, 10],
[0, 7, 3, 0, 10, 7, 0, 9, 10, 6, 7, 10],
[10, 6, 7, 1, 10, 7, 1, 7, 8, 1, 8, 0],
[10, 6, 7, 10, 7, 1, 1, 7, 3],
[1, 2, 6, 1, 6, 8, 1, 8, 9, 8, 6, 7],
[2, 6, 9, 2, 9, 1, 6, 7, 9, 0, 9, 3, 7, 3, 9],
[7, 8, 0, 7, 0, 6, 6, 0, 2],
[7, 3, 2, 6, 7, 2],
[2, 3, 11, 10, 6, 8, 10, 8, 9, 8, 6, 7],
[2, 0, 7, 2, 7, 11, 0, 9, 7, 6, 7, 10, 9, 10, 7],
[1, 8, 0, 1, 7, 8, 1, 10, 7, 6, 7, 10, 2, 3, 11],
[11, 2, 1, 11, 1, 7, 10, 6, 1, 6, 7, 1],
[8, 9, 6, 8, 6, 7, 9, 1, 6, 11, 6, 3, 1, 3, 6],
[0, 9, 1, 11, 6, 7],
[7, 8, 0, 7, 0, 6, 3, 11, 0, 11, 6, 0],
[7, 11, 6],
[7, 6, 11],
[3, 0, 8, 11, 7, 6],
[0, 1, 9, 11, 7, 6],
[8, 1, 9, 8, 3, 1, 11, 7, 6],
[10, 1, 2, 6, 11, 7],
[1, 2, 10, 3, 0, 8, 6, 11, 7],
[2, 9, 0, 2, 10, 9, 6, 11, 7],
[6, 11, 7, 2, 10, 3, 10, 8, 3, 10, 9, 8],
[7, 2, 3, 6, 2, 7],
[7, 0, 8, 7, 6, 0, 6, 2, 0],
[2, 7, 6, 2, 3, 7, 0, 1, 9],
[1, 6, 2, 1, 8, 6, 1, 9, 8, 8, 7, 6],
[10, 7, 6, 10, 1, 7, 1, 3, 7],
[10, 7, 6, 1, 7, 10, 1, 8, 7, 1, 0, 8],
[0, 3, 7, 0, 7, 10, 0, 10, 9, 6, 10, 7],
[7, 6, 10, 7, 10, 8, 8, 10, 9],
[6, 8, 4, 11, 8, 6],
[3, 6, 11, 3, 0, 6, 0, 4, 6],
[8, 6, 11, 8, 4, 6, 9, 0, 1],
[9, 4, 6, 9, 6, 3, 9, 3, 1, 11, 3, 6],
[6, 8, 4, 6, 11, 8, 2, 10, 1],
[1, 2, 10, 3, 0, 11, 0, 6, 11, 0, 4, 6],
[4, 11, 8, 4, 6, 11, 0, 2, 9, 2, 10, 9],
[10, 9, 3, 10, 3, 2, 9, 4, 3, 11, 3, 6, 4, 6, 3,],
[8, 2, 3, 8, 4, 2, 4, 6, 2],
[0, 4, 2, 4, 6, 2],
[1, 9, 0, 2, 3, 4, 2, 4, 6, 4, 3, 8],
[1, 9, 4, 1, 4, 2, 2, 4, 6],
[8, 1, 3, 8, 6, 1, 8, 4, 6, 6, 10, 1],
[10, 1, 0, 10, 0, 6, 6, 0, 4],
[4, 6, 3, 4, 3, 8, 6, 10, 3, 0, 3, 9, 10, 9, 3],
[10, 9, 4, 6, 10, 4],
[4, 9, 5, 7, 6, 11],
[0, 8, 3, 4, 9, 5, 11, 7, 6],
[5, 0, 1, 5, 4, 0, 7, 6, 11],
[11, 7, 6, 8, 3, 4, 3, 5, 4, 3, 1, 5],
[9, 5, 4, 10, 1, 2, 7, 6, 11],
[6, 11, 7, 1, 2, 10, 0, 8, 3, 4, 9, 5],
[7, 6, 11, 5, 4, 10, 4, 2, 10, 4, 0, 2],
[3, 4, 8, 3, 5, 4, 3, 2, 5, 10, 5, 2, 11, 7, 6, ],
[7, 2, 3, 7, 6, 2, 5, 4, 9],
[9, 5, 4, 0, 8, 6, 0, 6, 2, 6, 8, 7, ],
[3, 6, 2, 3, 7, 6, 1, 5, 0, 5, 4, 0],
[6, 2, 8, 6, 8, 7, 2, 1, 8, 4, 8, 5, 1, 5, 8],
[9, 5, 4, 10, 1, 6, 1, 7, 6, 1, 3, 7],
[1, 6, 10, 1, 7, 6, 1, 0, 7, 8, 7, 0, 9, 5, 4],
[4, 0, 10, 4, 10, 5, 0, 3, 10, 6, 10, 7, 3, 7, 10],
[7, 6, 10, 7, 10, 8, 5, 4, 10, 4, 8, 10],
[6, 9, 5, 6, 11, 9, 11, 8, 9],
[3, 6, 11, 0, 6, 3, 0, 5, 6, 0, 9, 5],
[0, 11, 8, 0, 5, 11, 0, 1, 5, 5, 6, 11],
[6, 11, 3, 6, 3, 5, 5, 3, 1],
[1, 2, 10, 9, 5, 11, 9, 11, 8, 11, 5, 6],
[0, 11, 3, 0, 6, 11, 0, 9, 6, 5, 6, 9, 1, 2, 10],
[11, 8, 5, 11, 5, 6, 8, 0, 5, 10, 5, 2, 0, 2, 5],
[6, 11, 3, 6, 3, 5, 2, 10, 3, 10, 5, 3],
[5, 8, 9, 5, 2, 8, 5, 6, 2, 3, 8, 2],
[9, 5, 6, 9, 6, 0, 0, 6, 2],
[1, 5, 8, 1, 8, 0, 5, 6, 8, 3, 8, 2, 6, 2, 8],
[1, 5, 6, 2, 1, 6],
[1, 3, 6, 1, 6, 10, 3, 8, 6, 5, 6, 9, 8, 9, 6],
[10, 1, 0, 10, 0, 6, 9, 5, 0, 5, 6, 0],
[0, 3, 8, 5, 6, 10],
[10, 5, 6],
[11, 5, 10, 7, 5, 11],
[11, 5, 10, 11, 7, 5, 8, 3, 0],
[5, 11, 7, 5, 10, 11, 1, 9, 0],
[10, 7, 5, 10, 11, 7, 9, 8, 1, 8, 3, 1],
[11, 1, 2, 11, 7, 1, 7, 5, 1],
[0, 8, 3, 1, 2, 7, 1, 7, 5, 7, 2, 11],
[9, 7, 5, 9, 2, 7, 9, 0, 2, 2, 11, 7],
[7, 5, 2, 7, 2, 11, 5, 9, 2, 3, 2, 8, 9, 8, 2],
[2, 5, 10, 2, 3, 5, 3, 7, 5],
[8, 2, 0, 8, 5, 2, 8, 7, 5, 10, 2, 5],
[9, 0, 1, 5, 10, 3, 5, 3, 7, 3, 10, 2],
[9, 8, 2, 9, 2, 1, 8, 7, 2, 10, 2, 5, 7, 5, 2],
[1, 3, 5, 3, 7, 5],
[0, 8, 7, 0, 7, 1, 1, 7, 5],
[9, 0, 3, 9, 3, 5, 5, 3, 7],
[9, 8, 7, 5, 9, 7],
[5, 8, 4, 5, 10, 8, 10, 11, 8],
[5, 0, 4, 5, 11, 0, 5, 10, 11, 11, 3, 0],
[0, 1, 9, 8, 4, 10, 8, 10, 11, 10, 4, 5],
[10, 11, 4, 10, 4, 5, 11, 3, 4, 9, 4, 1, 3, 1, 4],
[2, 5, 1, 2, 8, 5, 2, 11, 8, 4, 5, 8],
[0, 4, 11, 0, 11, 3, 4, 5, 11, 2, 11, 1, 5, 1, 11],
[0, 2, 5, 0, 5, 9, 2, 11, 5, 4, 5, 8, 11, 8, 5],
[9, 4, 5, 2, 11, 3],
[2, 5, 10, 3, 5, 2, 3, 4, 5, 3, 8, 4],
[5, 10, 2, 5, 2, 4, 4, 2, 0],
[3, 10, 2, 3, 5, 10, 3, 8, 5, 4, 5, 8, 0, 1, 9],
[5, 10, 2, 5, 2, 4, 1, 9, 2, 9, 4, 2],
[8, 4, 5, 8, 5, 3, 3, 5, 1],
[0, 4, 5, 1, 0, 5],
[8, 4, 5, 8, 5, 3, 9, 0, 5, 0, 3, 5],
[9, 4, 5],
[4, 11, 7, 4, 9, 11, 9, 10, 11],
[0, 8, 3, 4, 9, 7, 9, 11, 7, 9, 10, 11],
[1, 10, 11, 1, 11, 4, 1, 4, 0, 7, 4, 11],
[3, 1, 4, 3, 4, 8, 1, 10, 4, 7, 4, 11, 10, 11, 4],
[4, 11, 7, 9, 11, 4, 9, 2, 11, 9, 1, 2],
[9, 7, 4, 9, 11, 7, 9, 1, 11, 2, 11, 1, 0, 8, 3],
[11, 7, 4, 11, 4, 2, 2, 4, 0],
[11, 7, 4, 11, 4, 2, 8, 3, 4, 3, 2, 4],
[2, 9, 10, 2, 7, 9, 2, 3, 7, 7, 4, 9],
[9, 10, 7, 9, 7, 4, 10, 2, 7, 8, 7, 0, 2, 0, 7],
[3, 7, 10, 3, 10, 2, 7, 4, 10, 1, 10, 0, 4, 0, 10],
[1, 10, 2, 8, 7, 4],
[4, 9, 1, 4, 1, 7, 7, 1, 3],
[4, 9, 1, 4, 1, 7, 0, 8, 1, 8, 7, 1],
[4, 0, 3, 7, 4, 3],
[4, 8, 7],
[9, 10, 8, 10, 11, 8],
[3, 0, 9, 3, 9, 11, 11, 9, 10],
[0, 1, 10, 0, 10, 8, 8, 10, 11],
[3, 1, 10, 11, 3, 10],
[1, 2, 11, 1, 11, 9, 9, 11, 8],
[3, 0, 9, 3, 9, 11, 1, 2, 9, 2, 11, 9],
[0, 2, 11, 8, 0, 11],
[3, 2, 11],
[2, 3, 8, 2, 8, 10, 10, 8, 9],
[9, 10, 2, 0, 9, 2],
[2, 3, 8, 2, 8, 10, 0, 1, 8, 1, 10, 8],
[1, 10, 2],
[1, 3, 8, 9, 1, 8],
[0, 9, 1],
[0, 3, 8],
[]];
#endregion

var grid: Array = []
var iso_value: float = 0.2
static var color_gradient: Gradient = Gradient.new()
# TODO: Use this method of storing the mesh instance inside a variable to generate chunks later on
var mesh_instance: MeshInstance3D = MeshInstance3D.new()
var static_body: StaticBody3D = StaticBody3D.new()

# TODO: Remove storing two nosies
var noise: FastNoiseLite = FastNoiseLite.new()
var surface_noise: FastNoiseLite = FastNoiseLite.new()

var _chunks: Array[Chunk] = []
static var max_height: float = 200

func _ready() -> void:
	# Set up gradient
	color_gradient.add_point(0, Color.DARK_RED)
	color_gradient.add_point(1.0, Color.RED)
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

	#add_child(mesh_instance)
	#mesh_instance.material_override = STANDARD_MATERIAL 
	#
	#var array: Array = []
	#for x: int in grid_size.x + 1:
		#var x_array: Array = []
		#for y: int in grid_size.y + 1:
			#var y_array: Array[float] = []
			#for z: int in grid_size.z + 1:
				#y_array.append(0)
			#x_array.append(y_array)
		#array.append(x_array)
	#grid = array
	#
	#for x: int in grid_size.x + 1:
		#for y: int in grid_size.y + 1:
			#for z: int in grid_size.z + 1:
				#var noise_value: float = abs(surface_noise.get_noise_2d(x, z))
				#
				## TODO: Fix this
				#if noise_value * grid_size.y - y < 1 && noise_value * grid_size.y - y > -1:
					#grid[x][y][z] = noise_value
				#elif y < noise_value * grid_size.y:
					#grid[x][y][z] = 1
				#else:
					#grid[x][y][z] = 0
			#
	## Marching cubes
	#_generate_piece()


## Uses the marching cube algorithm to traverse the given [param grid] and instantiates the resulting mesh
static func marche_cubes(voxel_grid: Array, iso_value: float, chunk_position: Vector3i = Vector3i.ZERO, chunk_size: Vector3i = Vector3i(16,16,16)) -> ArrayMesh:
	# Marching cubes
	var st: SurfaceTool = SurfaceTool.new()
	st.clear()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	for i: int in voxel_grid.size() - 1:
		for j: int in voxel_grid[i].size() - 1:
			for k: int in voxel_grid[i][j].size() - 1:
				
				var mesh_indices: Array = LOOKUP_TABLE[_get_voxel_code(voxel_grid, Vector3i(i,j,k), iso_value)]
				
				for c: int in range(mesh_indices.size() - 1, -1, -3):
					var computed_edges: Array[Vector3] = []
					
					for e: int in 3:
						var edge_index: int = mesh_indices[c - e]
						
						var P1: Vector3i = CORNERS[EDGES1[edge_index][0]]
						var P2: Vector3i = CORNERS[EDGES1[edge_index][1]]
						var V1: float = voxel_grid[i + P1.x][j + P1.y][k + P1.z]
						var V2: float = voxel_grid[i + P2.x][j + P2.y][k + P2.z]
						var intersect: Vector3 = Vector3(P1) + (iso_value - V1) * (Vector3((P2 - P1)) / (V2 - V1))
						# TODO: Add option to disable interpolation
						#var point1: Vector3 = (CORNERS[EDGES1[edge_index1][0]] + CORNERS[EDGES1[edge_index1][1]]) / 2
						computed_edges.append(intersect)
						
					var normal: Vector3 = (computed_edges[0] - computed_edges[1]).cross(computed_edges[2] - computed_edges[1]).normalized()
					
					for e: int in 3:
						#st.set_color(Color.from_hsv(randf_range(0, 1), 1, 1))
						var vertex_position: Vector3 = computed_edges[e] + Vector3(i,j,k) + Vector3(chunk_position) * Vector3(chunk_size)
						#st.set_color(Color.from_hsv(vertex_position.y, 1, 1))
						# Set the color of each vertex from a gradient
						# TODO: Set the color of the entire triangle mesh from the position of the center of the mesh
						st.set_color(color_gradient.sample(vertex_position.y / max_height))
						
						st.set_normal(normal)
						st.set_uv(Vector2(1, 1))
						st.add_vertex(vertex_position)
						
	return st.commit()


# Generates 
static func generate_collision_shape(mesh_instance: MeshInstance3D) -> CollisionShape3D:
	var collision_shape: CollisionShape3D = CollisionShape3D.new()
	collision_shape.shape = mesh_instance.mesh.create_trimesh_shape()
	return collision_shape

## Temporary method to generate the starter mesh and collision shape
func _generate_piece() -> void:
	mesh_instance.mesh = marche_cubes(grid, iso_value)
	static_body = StaticBody3D.new()
	add_child(static_body)
	static_body.add_child(generate_collision_shape(mesh_instance))


func _populate_grid() -> Array:
	# Generate the grid for the first time
	var array: Array = []
	for x: int in grid_size.x:
		var x_array: Array = []
		for y: int in grid_size.y:
			var y_array: Array[float] = []
			for z: int in grid_size.z:
				y_array.append(abs(noise.get_noise_3d(x,y,z)))
			x_array.append(y_array)
		array.append(x_array)
	return array

## Instantiates all marching cube combinations
func _instantiate_all_combinations() -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	for i: int in LOOKUP_TABLE.size():
		var array: Array = LOOKUP_TABLE[i]
		for j: int in range(array.size() - 1, -1, -1):
			var edge: int = array[j]
			st.set_normal(Vector3(0, 0, 1))
			st.set_uv(Vector2(1, 1))
			st.add_vertex(EDGES[edge] + Vector3(i,0,0))
	
	var mesh_instance_2d: MeshInstance3D = MeshInstance3D.new()
	mesh_instance_2d.mesh = st.commit()
	add_child(mesh_instance_2d)
	

## Returns the 8 bit representation of a voxel configuration at [param voxel_position] in the [param voxel_grid] as an int
static func _get_voxel_code(voxel_grid: Array, voxel_position: Vector3i, iso_value: float) -> int:
	var cube_index: int = 0

	var corner_position0: Vector3i = voxel_position + Vector3i(CORNERS[0])
	var corner_position1: Vector3i = voxel_position + Vector3i(CORNERS[1])
	var corner_position2: Vector3i = voxel_position + Vector3i(CORNERS[2])
	var corner_position3: Vector3i = voxel_position + Vector3i(CORNERS[3])
	var corner_position4: Vector3i = voxel_position + Vector3i(CORNERS[4])
	var corner_position5: Vector3i = voxel_position + Vector3i(CORNERS[5])
	var corner_position6: Vector3i = voxel_position + Vector3i(CORNERS[6])
	var corner_position7: Vector3i = voxel_position + Vector3i(CORNERS[7])

	if voxel_grid[corner_position0.x][corner_position0.y][corner_position0.z] > iso_value: cube_index |= int(pow(2, 0))
	if voxel_grid[corner_position1.x][corner_position1.y][corner_position1.z] > iso_value: cube_index |= int(pow(2, 1))
	if voxel_grid[corner_position2.x][corner_position2.y][corner_position2.z] > iso_value: cube_index |= int(pow(2, 2))
	if voxel_grid[corner_position3.x][corner_position3.y][corner_position3.z] > iso_value: cube_index |= int(pow(2, 3))
	if voxel_grid[corner_position4.x][corner_position4.y][corner_position4.z] > iso_value: cube_index |= int(pow(2, 4))
	if voxel_grid[corner_position5.x][corner_position5.y][corner_position5.z] > iso_value: cube_index |= int(pow(2, 5))
	if voxel_grid[corner_position6.x][corner_position6.y][corner_position6.z] > iso_value: cube_index |= int(pow(2, 6))
	if voxel_grid[corner_position7.x][corner_position7.y][corner_position7.z] > iso_value: cube_index |= int(pow(2, 7))
	
	return cube_index

func _clear_static_body() -> void:
	var children: Array[Node] = static_body.get_children()
	for child: Node in children:
		child.queue_free()
	static_body.queue_free()

func _generate_chunks() -> void:
	for i: int in range(-2, 2):
		for j: int in range(0, 6):
			for k: int in range(-2, 2):
				var chunk: Chunk = Chunk.new(Vector3i(i,j,k))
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
		#grid = _populate_grid()
		#_generate_piece()
