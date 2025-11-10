extends Node2D

const ROOM_1 = preload("uid://yqsmuny1ukm1")
const LOBBY_BUTTON = preload("uid://cn88upepsqnvr")
const PLAYER_CARD = preload("uid://b7kaqgyme6n3b")

var from_game: bool = false

func _ready() -> void:
	Session.connections_updated.connect(_on_connections_updated)
	%VHSOverlay.visible = true
	%Start.visible = false
	
	if from_game:		
		if multiplayer.is_server():
			%Start.visible = true
		_on_connections_updated()

func _process(_delta: float) -> void:
	%BudyBase.self_modulate = %ColorPicker.color

func _on_host_pressed() -> void:
	Session.create_host({ "color": %ColorPicker.color, "name": %NameEdit.text })

	_hide_setup()
	
	var card_instance = PLAYER_CARD.instantiate()
	
	card_instance.player_name = %NameEdit.text
	card_instance.color = %ColorPicker.color
	
	%CardContainer.add_child(card_instance)
	%Start.visible = true
	%Start.disabled = Session.connected_players.size() < 2

func _hide_setup() -> void:	
	%PlayerList.visible = true
	%LobbyPanel.visible = false
	
	%NameEdit.visible = false
	%ColorPicker.visible = false
	%BudyBase.visible = false
	
	%Host.visible = false
	%Join.visible = false

func _on_connections_updated() -> void:
	%Connecting.visible = false
	_hide_setup()
	
	for child in %CardContainer.get_children():
		child.queue_free()
	
	for connection: Dictionary in Session.connected_players.values():
		var card_instance = PLAYER_CARD.instantiate()
		card_instance.player_name = connection.name
		card_instance.color = connection.color
		%CardContainer.add_child(card_instance)
		
	%Start.disabled = Session.connected_players.size() < 2

func _on_join_pressed() -> void:
	if Session.use_steam:
		Steam.addRequestLobbyListDistanceFilter(Steam.LOBBY_DISTANCE_FILTER_WORLDWIDE)
		Steam.lobby_match_list.connect(_on_lobby_match_list, CONNECT_ONE_SHOT)
		Steam.requestLobbyList()
	else:
		Session.create_client({ "color": %ColorPicker.color, "name": %NameEdit.text })

func _on_lobby_match_list(lobby_ids: Array) -> void:
	%LobbyPanel.visible = true
	
	for child in %LobbiesContainer.get_children():
		child.queue_free()
		
	for lobby_id in lobby_ids:
		var lobby_name: String = Steam.getLobbyData(lobby_id, "lobby_name")
		
		if not lobby_name.begins_with("HOUSERETURNSLOBBY:"):
			continue
		
		var button_instance: Button = LOBBY_BUTTON.instantiate()
		button_instance.text = lobby_name.trim_prefix("HOUSERETURNSLOBBY:") + "'s Lobby"
		button_instance.pressed.connect(_on_lobby_button_pressed.bind(lobby_id))
		%LobbiesContainer.add_child(button_instance)
		
func _on_lobby_button_pressed(lobby_id: int) -> void:
	%Connecting.visible = true
	Session.join_lobby(lobby_id, { "color": %ColorPicker.color, "name": %NameEdit.text })
	_hide_setup()
	await Global.delay(3.0)

func _on_line_edit_text_changed(new_text: String) -> void:
	%Host.disabled = new_text.is_empty()
	%Join.disabled = new_text.is_empty()
	
func _on_start_pressed() -> void:
	_all_switch_scene.rpc()

@rpc("authority", "call_local")
func _all_switch_scene() ->	 void:
	Global.switch_scene_packed(ROOM_1)
