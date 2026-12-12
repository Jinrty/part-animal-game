extends Control


func _on_button_pressed() -> void:
	rpc_id(1, "client_click")
	
@rpc("any_peer", "reliable")
func client_click() -> void:
	pass
