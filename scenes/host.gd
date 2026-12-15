extends Control

var count:int = 0
var traitor_ID:int
var words:Array[String] = []
var secret_word:String
var current_category:String
var current_file = FileAccess.open("res://other_files/traitor_game/animals.txt", FileAccess.READ)
var turn_order:Array = []

func _ready() -> void:
	make_game("Mulitplayer", "Masterpiece", "Minigames")

func make_game(q:String,w:String,e:String) -> void:
	pick_traitor()
	add_words()
	pick_word()
	load_turn_order()
	load_UI()

func pick_traitor() -> void:
	var temp:int = randi_range(0, NetworkHandler.players.size() - 1)
	traitor_ID = NetworkHandler.players.keys()[temp]

func add_words() -> void:
	var directory = DirAccess.open("res://other_files/traitor_game")
	var files:Array = directory.get_files()
	for i in files:
		if ".tmp" in i:
			files.erase(i)
	
	var path:String = "res://other_files/traitor_game/" + files[randi_range(0, files.size() - 1)]
	current_file = FileAccess.open(path, FileAccess.READ)
	
	var file_as_text = current_file.get_as_text()
	var seperate_words = file_as_text.split("\n")
	for x in seperate_words:
		if(x != ""):
			words.append(x)

func pick_word() -> void:
	var temp:int = randi_range(0, words.size() - 1)
	secret_word = words[temp]
	
func load_turn_order() -> void:
	var temp = NetworkHandler.players.keys()
	
	temp.shuffle()
	turn_order = temp.duplicate()
	
		

func load_UI() -> void:
	for x in words:
		$Options.text += " " + x

#=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=


@rpc("any_peer", "reliable")
func submit_hint(word, player_id) -> void:	
	$"Current hint".text = "The hint from " + NetworkHandler.players[player_id]["name"] + " is: " + word
	
func _on_traitor_pressed() -> void:
	rpc("traitor", traitor_ID, secret_word)

@rpc("authority", "reliable")
func traitor():
	pass
	
	
