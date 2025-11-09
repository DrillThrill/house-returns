extends Control

@export var player_name: String = "Player"
@export var color: Color = Color.WHITE

func _ready() -> void:
	%Label.text = player_name
	modulate = color
