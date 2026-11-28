extends Node2D

@onready var multiplmayer_ui = $UI/Multiplayer

const PORT: int = 6767
const IP_ADRESS: String = "127.0.0.1"
const MAX_PLAYERS: int = 2

const PLAYER = preload("res://scenes/player.tscn")

var peer  = ENetMultiplayerPeer.new()

var players: Array[Player] = []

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
func _add_player(id: int) -> Player:
	var player = PLAYER.instantiate()
	player.name = str(id)
	# set the player pos on the spawn point
	player.global_position = $Map.get_child(players.size()).global_position
	
	players.append(player)
	return player

func _on_join_pressed() -> void:
	var error = peer.create_client(IP_ADRESS, PORT)
	if error != OK:
		print("error joining the game: " + error)
		return

	multiplayer.multiplayer_peer = peer
	multiplmayer_ui.hide()
