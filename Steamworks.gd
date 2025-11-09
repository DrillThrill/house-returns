extends Node

func initialize_steam() -> void:
	var initialize_response: Dictionary = Steam.steamInitEx(480)

	match initialize_response.status:
		1:
			OS.alert(initialize_response.verbal, "Error while connecting to steam.")
			get_tree().quit()
		2:
			OS.alert(initialize_response.verbal, "Connection to Steam has failed. Is steam running?")
			get_tree().quit()
		3:
			OS.alert(initialize_response.verbal, "Steam Client is outdated. Please Update.")
			get_tree().quit()

func _process(_delta: float) -> void:
	Steam.run_callbacks()
