extends Control

var count:int = 0
var traitor_ID:int
var current_word:String


@rpc("any_peer", "reliable")
func client_clicked() -> void:
	count += 10
	$"Important Count".text = str(count)

func _ready() -> void:
	var temp:int = randi_range(0, NetworkHandler.players.size() - 1)
	traitor_ID = NetworkHandler.players.keys()[temp]
	

func _on_traitor_pressed() -> void:
	rpc("traitor", traitor_ID)

@rpc("authority", "reliable")
func traitor():
	pass
