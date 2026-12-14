extends Label

@export var player: Player

func _process(_delta: float) -> void:
	var pos: Vector3 = player.position
	text = str(snappedf(pos.x, 0.01), " ", snappedf(pos.y, 0.01), " ",snappedf(pos.z, 0.01))
