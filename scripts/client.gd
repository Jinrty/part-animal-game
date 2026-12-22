extends Control

var hint:String = ""
var player_id:int

func _ready() -> void:
	player_id = multiplayer.get_unique_id()
	rpc_id(1, "client_ready")
	show_wait_screen()


@rpc("any_peer", "reliable")
func client_ready() -> void:
	pass

@rpc("authority", "reliable")
func traitor() -> void:
	$Secret.text = "You are a checky traitor"

@rpc("authority", "reliable")
func innocent(word):
	$Secret.text = "You are good, secret word is: " + word

func _on_submit_pressed() -> void:
	rpc_id(1, "submit_hint", hint, player_id)
	show_wait_screen()

@rpc("any_peer", "reliable")
func submit_hint(word, player_id) -> void:
	pass

@rpc("authority", "reliable")
func show_turn_screen() -> void:
	hide_screens()
	$Turn_screen.visible = true
	

@rpc("authority", "reliable")
func show_wait_screen() -> void:
	hide_screens()
	$Wait_screen.visible = true


@rpc("authority", "reliable")
func show_circle_end_screen(is_spy: bool) -> void:
	hide_screens()
	$Circle_end_screen.visible = true
	
	if is_spy:
		$Circle_end_screen/Label.text = "Your vote doesnt count!"

func hide_screens() -> void:
	$Turn_screen.visible = false
	$Wait_screen.visible = false
	$Circle_end_screen.visible = false


func _on_word_text_changed() -> void:
	hint = $Turn_screen/Word.text
