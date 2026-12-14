extends Control

var count:int = 0
var traitor_ID:int
var words:Array[String] = []
var secret_word:String
var current_category:String
var current_file = FileAccess.open("res://other_files/traitor_game/animals.txt", FileAccess.READ)


func _ready() -> void:
	set_up_game()

func set_up_game() -> void:
	pick_traitor()
	add_words()
	pick_word()
	load_UI()

func pick_traitor() -> void:
	var temp:int = randi_range(0, NetworkHandler.players.size() - 1)
	traitor_ID = NetworkHandler.players.keys()[temp]

func add_words() -> void:
	var file_as_text = current_file.get_as_text()
	var seperate_words = file_as_text.split("\n")
	for x in seperate_words:
		if(x != ""):
			words.append(x)
	print(words)

func pick_word() -> void:
	var temp:int = randi_range(0, words.size() - 1)
	secret_word = words[temp]

func load_UI() -> void:
	for x in words:
		$Options.text += " " + x

#=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=

@rpc("any_peer", "reliable")
func client_clicked() -> void:
	count += 10
	$"Important Count".text = str(count)


@rpc("any_peer", "reliable")
func submit_hint(word, player_id) -> void:	
	$"Current hint".text = "The hint from " + NetworkHandler.players[player_id]["name"] + " is: " + word
	
func _on_traitor_pressed() -> void:
	rpc("traitor", traitor_ID, secret_word)

@rpc("authority", "reliable")
func traitor():
	pass
	
	
