extends Control

signal start

const word_packs: Dictionary = {
	"Animals" : ["Wolf", "Lion", "Goose", "Dog", "Cat", "Horse", "Bee",
	"Goat", "Chameleon", "Pig", "Cow", "Ant", "Monkey", "Lizard", "Parrot",
	"Rat", "Elephant", "Ladybug", "Frog", "Hiena", "Snake", "Whale", "Shark",
	"Octopus", "Eagle"],
	
	"Food" : ["Sushi", "Sandwich", "Tomato soup", "Cereal", "Ice Cream", "Pizza", "Cake"]
}

var count:int = 0
var traitor_ID:int
var words:Array = []
var secret_word:String
var current_category:String
var turn_order:Array = []
var current_player_index:int
var circle:int = 1
var players_ready:int
var total_votes:int = 0
var votes_for:int = 0

func _ready() -> void:
	make_game("Multiplayer", "Masterpiece", "Minigames")


func make_game(q:String,w:String,e:String) -> void:
	pick_traitor()
	add_words()
	pick_word()
	load_turn_order()
	load_UI()
	await start
	alert()
	show_turn_or_wait_screen(turn_order[current_player_index])
	print(secret_word)

func pick_traitor() -> void:
	var temp:int = randi_range(0, NetworkHandler.players.size() - 1)
	traitor_ID = NetworkHandler.players.keys()[temp]

func add_words() -> void:
	var temp_categories = word_packs.keys()
	current_category = temp_categories[randi_range(0, temp_categories.size() - 1)]
	words = word_packs[current_category]
	
func pick_word() -> void:
	var temp:int = randi_range(0, words.size() - 1)
	secret_word = words[temp]
	
func load_turn_order() -> void:
	var temp = NetworkHandler.players.keys()
	
	temp.shuffle()
	turn_order = temp.duplicate()
	current_player_index = 0
	
func alert() -> void:
	for x in NetworkHandler.players.keys():
		if x == traitor_ID:
			rpc_id(traitor_ID, "traitor")
		else:
			rpc_id(x, "innocent", secret_word)		

func load_UI() -> void:
	for x in words:
		$Options.text += " " + x
		

#=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=

@rpc("any_peer", "reliable")
func client_ready() -> void:
	players_ready += 1
	if players_ready == NetworkHandler.players.size():
		start.emit()

@rpc("any_peer", "reliable")
func submit_hint(word, player_id) -> void:	
	$"Current hint".text = "The hint from " + NetworkHandler.players[player_id]["name"] + " is: " + word
	if  current_player_index == turn_order.size() - 1:
		
		current_player_index = 0
		print("circle finished")
		
		if circle == 3:
			rpc("show_vote_screen")
			return
		
		for player_ID in turn_order:
			if player_ID == traitor_ID:
				rpc_id(player_ID ,"show_circle_end_screen", true)
			else:
				rpc_id(player_ID ,"show_circle_end_screen", false)
	else:
		current_player_index += 1
		show_turn_or_wait_screen(turn_order[current_player_index])
	

@rpc("authority", "reliable")
func traitor():
	pass

@rpc("authority", "reliable")
func innocent(word):
	pass

func show_turn_or_wait_screen(target_ID: int) -> void:
	for id in turn_order:
		if id == target_ID:
			rpc_id(target_ID, "show_turn_screen")
		else:
			rpc_id(id, "show_wait_screen")
	
@rpc("authority", "reliable")
func show_turn_screen() -> void:
	pass

@rpc("authority", "reliable")
func show_wait_screen() -> void:
	pass
	
@rpc("authority", "reliable")
func show_circle_end_screen() -> void:
	pass

@rpc("authority", "reliable")
func show_vote_screen() -> void:
	pass
	
@rpc("any_peer", "reliable")
func vote(vote_for: bool) -> void:
	total_votes += 1
	if vote_for:
		votes_for += 1
	
	if total_votes == turn_order.size() - 1:
		print("All votes!")
		if votes_for != total_votes:
			total_votes = 0
			votes_for = 0
			circle += 1
			current_player_index = 0
				
			show_turn_or_wait_screen(turn_order[0])
		else:
			rpc("show_vote_screen")
	
func manage_turn() -> void:
	return
