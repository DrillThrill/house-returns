extends Node

const MAIN_MENU = preload("uid://debxrqh5127bv")

func _ready() -> void:
	Steamworks.initialize_steam()

func tween(target: Object, property: String, final_value: Variant, duration: float, transition: Tween.TransitionType = Tween.TransitionType.TRANS_EXPO, easing: Tween.EaseType = Tween.EaseType.EASE_OUT):
	var new_tween: Tween = create_tween()
	new_tween.set_ease(easing)
	new_tween.set_trans(transition)
	new_tween.tween_property(target, property, final_value, duration)
	
	return new_tween

func delay(amount_seconds: float = 0.5) -> Signal:
	return get_tree().create_timer(amount_seconds).timeout

func switch_current_scene(scene_path: String) -> void:
	if get_tree().current_scene != null:
		get_tree().current_scene.queue_free()
		get_tree().current_scene = null
	
	var new_scene: PackedScene = load(scene_path)

	var instances_scene := new_scene.instantiate()
	get_tree().root.add_child(instances_scene)
	get_tree().current_scene = instances_scene

func switch_scene_packed(scene: PackedScene) -> void:
	if get_tree().current_scene != null:
		get_tree().current_scene.queue_free()
		get_tree().current_scene = null
	var scene_instance = scene.instantiate()
	get_tree().root.add_child(scene_instance)
	get_tree().current_scene = scene_instance

func switch_scene_instance(instance: Node):
	if get_tree().current_scene != null:
		get_tree().current_scene.queue_free()
		get_tree().current_scene = null
	get_tree().root.add_child(instance)
	get_tree().current_scene = instance

func random_chance(chance: float) -> bool:
	return randf_range(0,100) <= chance
