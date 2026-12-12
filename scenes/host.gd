extends Control

var count:int = 0

@rpc("any_peer", "reliable")
func on_client_clicked() -> void:
	count += 1
	$"Important Count".text = str(count)
