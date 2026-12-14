extends Control


func _on_button_pressed() -> void:
	rpc_id(1, "client_clicked")
	
@rpc("any_peer", "reliable")
func client_clicked() -> void:
	pass



@rpc("authority", "reliable")
func traitor(traitor_ID:int):
	var player_id = multiplayer.get_unique_id()
	if(player_id == traitor_ID):
		$Secret.text = "You are a checky traitor"
	else:
		$Secret.text = "good boy"
