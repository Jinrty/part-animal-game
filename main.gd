extends Control


var num_of_players:int = 0


func _ready() -> void:
	multiplayer.peer_connected.connect(player_connected)

func _on_server_pressed() -> void:
	NetworkHandler.create_game()


func _on_client_pressed() -> void:
	NetworkHandler.join_game()

func player_connected(id:int) -> void:
	num_of_players += 1


func _on_start_pressed() -> void:
	NetworkHandler.start_game_for_everyone()
