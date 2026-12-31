extends Control

@onready var screens: Dictionary = {
	"Turn" : $Turn_screen,
	"Wait" : $Wait_screen,
	"Circle_end" : $Circle_end_screen,
	"Spy_circle_end" : $Spy_Circle_end_screen,
	"Vote" : $Vote_screen
	}

var hint:String = ""
var player_id:int


func _ready() -> void:
	player_id = multiplayer.get_unique_id()
	rpc_id(1, "client_ready")
	set_screen("Wait")
	load_votes()
	print("ME: ", player_id, " PLAYERS: ", NetworkHandler.players.keys())

func load_votes() -> void:
	print("[VOTE] id=", player_id, " keys=", NetworkHandler.players.keys())
	for i in NetworkHandler.players:
		if i == 1:
			continue
		var info : Dictionary = NetworkHandler.players[i]
		var temp_butt = Button.new()
		temp_butt.text = info["name"] + str(i)
		$Vote_screen/VBoxContainer.add_child(temp_butt)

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
	$Turn_screen/Word.text = ""
	show_wait_screen()

@rpc("any_peer", "reliable")
func submit_hint(word, player_id) -> void:
	pass

@rpc("authority", "reliable")
func show_turn_screen() -> void:
	set_screen("Turn")
	

@rpc("authority", "reliable")
func show_wait_screen() -> void:
	set_screen("Wait")

@rpc("authority", "reliable")
func show_circle_end_screen(is_spy: bool) -> void:
	if is_spy:
		set_screen("Spy_circle_end")
	else:
		set_screen("Circle_end")

@rpc("authority", "reliable")
func show_vote_screen() -> void:
	set_screen("Vote")

func hide_screens() -> void:
	$Turn_screen.visible = false
	$Wait_screen.visible = false
	$Circle_end_screen.visible = false
	$Spy_Circle_end_screen.visible = false

func set_screen(screen: String) -> void:
	hide_screens()
	if not screen in screens.keys():
		print("There isnt screen like this")
		return
	
	screens[screen].visible = true


func _on_word_text_changed() -> void:
	hint = $Turn_screen/Word.text

func _on_i_know_pressed() -> void:
	rpc_id(1, "vote", true)
	set_screen("Wait")

func _on_i_dont_pressed() -> void:
	rpc_id(1, "vote", false)
	set_screen("Wait")
	
@rpc("any_peer", "reliable")
func vote(vote_for: bool) -> void:
	pass
	
