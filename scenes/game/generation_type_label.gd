extends RichTextLabel

@export var game: Game

var original_text: String = "Terrain Type: "

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	game.generation_type_changed.connect(_on_generation_type_changed)
	text = original_text + TerrainGenerator.GENERATION_TYPE.find_key(game.terrain_type)

func _on_generation_type_changed() -> void:
	text = original_text + TerrainGenerator.GENERATION_TYPE.find_key(game.terrain_type)
