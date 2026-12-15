extends RichTextLabel

var added_text: Array[String] = [
	"W/A/S/D: Move around",
	"Space: Jump",
	"E: Toggle the flashlight",
	"R: Regenerate chunks",
	"Tab: Cycle through generation types",
	"Alt: Toggle flight",
	"Q: Hide this window",
	
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var compiled_text: String = added_text[0]
	for i: int in range(1, added_text.size()):
		compiled_text += "\n" + added_text[i]
	text = compiled_text
