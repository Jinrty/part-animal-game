extends Control


var hint:String = ""
var player_id:int

func _ready() -> void:
	player_id = multiplayer.get_unique_id()

func _on_button_pressed() -> void:
	rpc_id(1, "client_clicked")
	
@rpc("any_peer", "reliable")
func client_clicked() -> void:
	pass


@rpc("authority", "reliable")
func traitor(traitor_ID:int, secret_word:String):
	if(player_id == traitor_ID):
		$Secret.text = "You are a checky traitor"
	else:
		$Secret.text = "good boy, secret word is: " + secret_word


func _on_submit_pressed() -> void:
	rpc_id(1, "submit_hint", hint, player_id)

@rpc("any_peer", "reliable")
func submit_hint(word, player_id) -> void:
	pass


func _on_word_text_changed() -> void:
	hint = $Word.text
