extends Node

signal connections_updated()

var connected_players: Dictionary[int, Dictionary] = {}
var client_data: Dictionary = {}
var use_steam: bool = true

func create_host(data: Dictionary) -> void:
	if not use_steam:
		var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
		var _error: Error = peer.create_server(8000, 16)
		
		multiplayer.multiplayer_peer = peer
		peer.peer_connected.connect(_host_client_connected)
		peer.peer_disconnected.connect(_host_client_disconnected)
		
		client_data = data
		connected_players.get_or_add(1, data)
	else:
		Steam.lobby_created.connect(_on_steam_lobby_created.bind(data), CONNECT_ONE_SHOT)
		Steam.createLobby(Steam.LobbyType.LOBBY_TYPE_PUBLIC, 4)

func _on_steam_lobby_created(connect_status: int, lobby_id: int, data: Dictionary) -> void:
	if connect_status != 1:
		OS.alert("lobby creation - connected status %s" % [connect_status], "Something went wrong while creating the lobby.")
		get_tree().quit()
	
	Steam.setLobbyJoinable(lobby_id, true)
	Steam.setLobbyData(lobby_id, "lobby_name", "HOUSERETURNSLOBBY:%s" % [data.name])
	
	client_data = data
	connected_players.get_or_add(1, data)
	
	var peer : MultiplayerPeer = SteamMultiplayerPeer.new()
	peer.create_host(0)
	peer.peer_connected.connect(_host_client_connected)
	peer.peer_disconnected.connect(_host_client_disconnected)
	
	multiplayer.multiplayer_peer = peer

func create_client(data: Dictionary) -> void:
	if not use_steam:
		client_data = data
		var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
		var _error: Error = peer.create_client("127.0.0.1", 8000)
		multiplayer.multiplayer_peer = peer

func join_lobby(lobby_id: int, data: Dictionary) -> void:
	client_data = data
	Steam.lobby_joined.connect(_on_lobby_joined, CONNECT_ONE_SHOT)
	Steam.joinLobby(lobby_id)

func _on_lobby_joined(lobby: int, _permissions: int, _locked: bool, _response: int) -> void:
	var host_id: int = Steam.getLobbyOwner(lobby)
	
	var peer: SteamMultiplayerPeer = SteamMultiplayerPeer.new()
	peer.create_client(host_id, 0)
	multiplayer.multiplayer_peer = peer

# CONNECTED -> CLIENT REQUEST DATA -> HOST DATA RECIEVED -> ALL CONNECTIONS UPDATED

func _host_client_connected(id: int) -> void:
	await Global.delay(2.5)
	_client_request_data.rpc_id(id)
	
func _host_client_disconnected(id: int) -> void:
	if connected_players.has(id):
		connected_players.erase(id)
		_all_connections_updated.rpc(connected_players)

@rpc("any_peer")
func _host_data_recieved(peer_id: int, data: Dictionary) -> void:
	connected_players.get_or_add(peer_id, data)
	_all_connections_updated.rpc(connected_players)

@rpc("authority")
func _client_request_data() -> void:
	_host_data_recieved.rpc_id(1, multiplayer.multiplayer_peer.get_unique_id(), client_data)
	
@rpc("authority", "call_local")
func _all_connections_updated(new_connections: Dictionary[int, Dictionary]) -> void:
	connected_players = new_connections
	connections_updated.emit()

func game_end() -> void:
	await Global.delay(4.5)
	_all_send_to_menu.rpc()

@rpc("authority", "call_local")
func _all_send_to_menu() -> void:
	var main_menu_instance = Global.MAIN_MENU.instantiate()
	main_menu_instance.from_game = true
	Global.switch_scene_instance(main_menu_instance)
