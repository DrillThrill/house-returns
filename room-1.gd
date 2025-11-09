extends Node2D

const BUDDY = preload("uid://d4aux2uctqhtn")
const PAGE = preload("uid://bynl20v6uqnft")
const BOX = preload("uid://cme5ee5vu5a83")
const HOUSE = preload("uid://bksbn6w1f8lua")

const LOSS_SCREEN = preload("uid://t6mhkdjvffft")
const WIN_SCREEN = preload("uid://ceen7b6hfcore")


var time_left: int = 120

var pages_left: int = 2

const BOX_AMOUNT: int = 15

var current_page: Area2D

func _ready() -> void:
	%CanvasLayer.visible = false
	%CanvasModulate.visible = true
	%MultiplayerSpawner.spawn_function = _custom_spawn
	
	if multiplayer.is_server():
		var chosen_house_id: int = Session.connected_players.keys().pick_random()
		
		for connection in Session.connected_players.keys():
			%MultiplayerSpawner.spawn({"id": connection, "house_id": chosen_house_id})
		
		var positions: Array[Vector2] = []
		
		for index in range(BOX_AMOUNT):
			var box_position: Vector2 = get_tree().get_nodes_in_group("box-location").pick_random().global_position
			positions.append(box_position)

@rpc("any_peer", "call_local")
func _house_ready() -> void:
	%TimerCount.start()
	%HouseMusic.play()
	%CanvasLayer.visible = true
	%Entrance.play()
	color_pulse()

	var house = get_tree().get_first_node_in_group("house")
	house.global_position = %Position.global_position
	house.can_move = true

	if multiplayer.is_server():
		_spawn_page.rpc(get_tree().get_nodes_in_group("page-marker").pick_random().global_position)

#@rpc("authority")
func _all_spawn_boxes(positions: Array[Vector2]) -> void:
	for box_position: Vector2 in positions:
		var box_instance = BOX.instantiate()
		box_instance.global_position = box_position
		add_child(box_instance)

@rpc("authority", "call_local")
func _page_collected() -> void:
	pages_left -= 1
	
	if current_page != null:
		current_page.queue_free()
	
	%PageCount.text = "%s / 10" % [10 - pages_left]
	
	if multiplayer.is_server():
		if pages_left == 0:
			Session.game_end()
			_host_game_end.rpc(pages_left, time_left)
			return
			
		_spawn_page.rpc(get_tree().get_nodes_in_group("page-marker").pick_random().global_position)

@rpc("authority", "call_local")
func _spawn_page(at: Vector2) -> void:
	var page_instance = PAGE.instantiate()
	page_instance.global_position = at
	current_page = page_instance
	add_child.call_deferred(page_instance)

func _custom_spawn(data: Dictionary,) -> Node:
	var id: int = data.id
	var house_id: int = data.house_id
	
	if not id == house_id:
		var buddy_data: Dictionary = Session.connected_players.get(id)
		
		var buddy_instance = BUDDY.instantiate()
		
		buddy_instance.name = str(id)
		buddy_instance.color = buddy_data.color
		buddy_instance.player_name = buddy_data.name
		buddy_instance.global_position = %Position.global_position + Vector2(randi_range(-100, 100), randi_range(-100, 100))
		
		buddy_instance.set_multiplayer_authority(id)
		
		return buddy_instance
	else:
		var house_instance = HOUSE.instantiate()
		house_instance.set_multiplayer_authority(id)
		house_instance.global_position = Vector2(-10000, 0)
		
		return house_instance

func _on_timer_count_timeout() -> void:
	time_left -= 1
	
	if time_left == 69:
		color_pulse()
		%LateText.visible = true
		Interpolator.linear(3.0).tween(%LateText, "modulate", Color(1,0,0,0))
		
		for node in get_tree().get_nodes_in_group("buddy"):
			Interpolator.linear(5.0).tween(node, "camera_shake", 2.5)
	
	
	if time_left < 25:
		%TimerBeep.play()
	
	%Timer.text = "[center][shake rate=20.0 level=20]" + seconds_to_clock(time_left)
	%TimerBackground.text = "[center][shake rate=20.0 level=4000]" + seconds_to_clock(time_left)
	
	if time_left == 0 and multiplayer.is_server():
		_host_game_end.rpc(pages_left, time_left)
		Session.game_end()

@rpc("authority", "call_local")
func _host_game_end(game_pages_left: int, game_time_left: int) -> void:
	var is_this_house: bool = multiplayer.multiplayer_peer.get_unique_id() == get_tree().get_first_node_in_group("house").get_multiplayer_authority()
	
	if is_this_house:
		if game_time_left == 0:
			Global.switch_scene_packed(WIN_SCREEN)
		if game_pages_left == 0:
			Global.switch_scene_packed(LOSS_SCREEN)
	else:
		if game_time_left == 0:
			Global.switch_scene_packed(LOSS_SCREEN)
		if game_pages_left == 0:
			Global.switch_scene_packed(WIN_SCREEN)

func seconds_to_clock(seconds) -> String:
	var minutes = floor(seconds / 60)
	
	var second_string = ""
	if (seconds % 60 < 10):
		second_string += "0" 
	second_string += str(seconds % 60)

	return str(minutes) + ":" + second_string

func color_pulse() -> void:
	%CanvasModulate.color = Color(0.71, 0.0, 0.0, 1.0)
	Interpolator.expo_out(2.0).tween(%CanvasModulate, "color", Color(0.112, 0.0, 0.0, 1.0))
