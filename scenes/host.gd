extends Control

var count:int = 0

@rpc("any_peer", "reliable")
func on_client_clicked() -> void:
	count += 10
	$"Important Count".text = str(count)
