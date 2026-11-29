class_name Game
extends Node2D

@onready var multiplmayer_ui = $UI/Multiplayer
@onready var score_label: Label = $UI/Score

var score = 0

const PORT: int = 6767
const MAX_PLAYERS: int = 2

const ANGRY = preload("res://scenes/angry_cherry.tscn")
const SAD = preload("res://scenes/sad_cherry.tscn")

var peer  = ENetMultiplayerPeer.new()

var IPAdress: String = "127.0.0.1"

var Angry: AngryCherry
var Sad: SadCherry

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$MultiplayerSpawner.spawn_function = _add_player

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_host_pressed() -> void:
	var error = peer.create_server(PORT, MAX_PLAYERS - 1)
	if error != OK:
		print("error hosting the game: " + error)
		return
	
	multiplayer.multiplayer_peer = peer
	multiplayer.peer_connected.connect(
		func(id: int):
			print("Peer " + str(id) + " has joined the game")
			$MultiplayerSpawner.spawn(id)
	)
	$MultiplayerSpawner.spawn(multiplayer.get_unique_id()) # to connect the host
	multiplmayer_ui.hide()

# pas sur de la return value
func _add_player(id: int):
	if id == 1:
		Angry = ANGRY.instantiate()
		Angry.name = str(id)
		Angry.global_position = $Map/CherrySpawn/AngrySpawn.global_position
		return Angry
	else:
		Sad = SAD.instantiate()
		Sad.name = str(id)
		Sad.global_position = $Map/CherrySpawn/SadSpawn.global_position
		return Sad

func _on_join_pressed() -> void:
	var error = peer.create_client(IPAdress, PORT)
	if error != OK:
		print("error joining the game: " + error)
		return

	multiplayer.multiplayer_peer = peer
	multiplmayer_ui.hide()

func _on_ip_adress_text_changed(new_text: String) -> void:
	IPAdress = new_text

func get_random_enemy_spawnpoint():
	return $Map/EnemySpawn.get_children().pick_random().global_position

@rpc("any_peer")
func increment_score(value: int):
	score += value
	print(score)
	score_label.text = "You have " + str(score) + " score"
