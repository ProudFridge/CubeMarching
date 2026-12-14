extends PanelContainer

@onready var rich_text_label: RichTextLabel = $RichTextLabel

var text: Array[String] = [
	"W/A/S/D: Move around",
	"Space: Jump",
	"E: Toggle the flashlight",
	"R: Regenerate chunks",
	"Alt: Toggle flight",
	"Q: Hide this window"
	
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var compiled_text: String = text[0]
	for i: int in range(1, text.size()):
		compiled_text += "\n" + text[i]
	rich_text_label.text = compiled_text
	
	
	pass # Replace with function body.

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("hide_info_panel"):
		visible = !visible

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
