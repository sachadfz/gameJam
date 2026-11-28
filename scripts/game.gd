extends Node2D

@onready var multiplmayer_ui = $UI/Multiplayer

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
			_add_player(id)
	)
	$MultiplayerSpawner.spawn(multiplayer.get_unique_id()) # to connect the host
	multiplmayer_ui.hide()

# pas sur de la return value
func _add_player(id: int):
	print(id)
	if id == 1:
		Angry = ANGRY.instantiate()
		Angry.name = str(id)
		return Angry
	else:
		Sad = SAD.instantiate()
		Sad.name = str(id)
		return Sad

func _on_join_pressed() -> void:
	var error = peer.create_client(IPAdress, PORT)
	if error != OK:
		print("error joining the game: " + error)
		return

	multiplayer.multiplayer_peer = peer
	multiplmayer_ui.hide()


func _on_line_edit_text_submitted(new_text: String) -> void:
	IPAdress = new_text
