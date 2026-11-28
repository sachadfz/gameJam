extends Node2D

const PORT: int = 6767
const IP_ADRESS: String = "127.0.0.1"
const MAX_PLAYERS: int = 2

var peer  = ENetMultiplayerPeer.new()
@export var player_scene: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_host_pressed() -> void:
	peer.create_server(PORT, MAX_PLAYERS - 1)
	multiplayer.multiplayer_peer = peer
	multiplayer.peer_connected.connect(_add_player)
	_add_player() # to connect the host
	
func _add_player(id = 1) -> void:
	# this create a player
	var player = player_scene.instantiate()
	# set the name for authority
	player.name = str(id)
	# this set the player as a child
	call_deferred("add_child", player)

func _on_join_pressed() -> void:
	peer.create_client(IP_ADRESS, PORT)
	multiplayer.multiplayer_peer = peer
