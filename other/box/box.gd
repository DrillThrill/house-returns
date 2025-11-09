extends RigidBody2D

func _enter_tree() -> void:
	set_multiplayer_authority(1)

func _ready() -> void:
	if not is_multiplayer_authority():
		freeze = true
