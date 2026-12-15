extends RichTextLabel

@export var game: Game
var original_text: String = "Chunks Left: "

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	text = original_text + str(game.terrain_generator.get_ungenerated_chunk_count())
