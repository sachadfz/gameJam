class_name Game
extends Node2D

@onready var multiplayer_ui = $UI/Multiplayer
@onready var score_label: Label = $UI/Score
@onready var waiting_join_label: Label = $UI/WaitingJoin
@onready var timer: Timer = $Timer
var score = 0

const PORT: int = 6767
const MAX_PLAYERS: int = 2

const ANGRY = preload("res://scenes/angry_cherry.tscn")
const SAD = preload("res://scenes/sad_cherry.tscn")
const ENEMY = preload("res://scenes/ennemy.tscn")
const BOSS = preload("res://scenes/boss.tscn")

var peer  = ENetMultiplayerPeer.new()

var IPAdress: String = "127.0.0.1"

var Angry: AngryCherry
var Sad: SadCherry

var player_dead = 0
var enemy_dead = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$MultiplayerSpawner.spawn_function = _add_player
	$EnemySpawner.spawn_function = _add_enemy

func _on_timer_timeout() -> void:
	handle_add_enemy()

var has_started: bool = false
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not multiplayer.get_peers().size() == 1: return
	if not is_multiplayer_authority(): return
	
	if has_started == false:
		timer.start()
		has_started = true
		handle_add_enemy()
	
	if player_dead == 2:
		$UI/LOSE.show()
	if enemy_dead == 10:
		$UI/WIN.show()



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
			waiting_join_label.hide()
	)
	$MultiplayerSpawner.spawn(multiplayer.get_unique_id()) # to connect the host
	multiplayer_ui.hide()
	waiting_join_label.show()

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
	multiplayer_ui.hide()

var enemy_id = 0
func handle_add_enemy():
	if enemy_id > 10: return
	$EnemySpawner.spawn(enemy_id)
	enemy_id += 1

func _add_enemy(id):
	var enemy
	if id == 10:
		enemy = BOSS.instantiate()
	else:
		enemy = ENEMY.instantiate()
	enemy.name = "enemy" + str(id)
	enemy.global_position = $Map/EnemySpawn.get_child(id % 4).global_position
	return enemy

@rpc("call_local")
func enemy_dies(who_killed: String):
	match who_killed:
		"sad":
			$Sounds/death1.play()
		"angry":
			$Sounds/death2.play()

func _on_ip_adress_text_changed(new_text: String) -> void:
	IPAdress = new_text

@rpc("any_peer")
func increment_score(value: int):
	score += value
	print(score)
	score_label.text = "You have " + str(score) + " score"

@rpc("any_peer")
func die(who_died: String):
	match who_died:
		"sad":
			print("playerdead")
			player_dead += 1
		"angry":
			print("playerdead")
			player_dead += 1
		"enemy":
			enemy_dead += 1


## tether handling ##
@onready var tether: Line2D = $Tether

var tether_broken = false
var tether_health = 300
const TETHER_MAX_RANGE = 66.0
const CONST_VEC = Vector2(0, -12)
var angry: AngryCherry
var sad: SadCherry

func _physics_process(delta: float) -> void:
	angry = Angry
	sad = Sad 
	if !angry or !sad:
		return
	
	change_color()
	var id = multiplayer.get_unique_id()
	if id != 1:
		apply_tether(angry, sad)
	else:
		apply_tether(sad, angry)

func apply_tether(p1: CharacterBody2D, p2: CharacterBody2D):
	var attach_point = p1.global_position + CONST_VEC
	var player_attach_point = p2.global_position + CONST_VEC
	var diff = player_attach_point - attach_point
	var distance = diff.length()
	
	tether.clear_points()
	if !tether_broken:
		var point1 = (attach_point.x + player_attach_point.x) / 2
		var point2 = ((attach_point.y + player_attach_point.y) / 2) - 20
		tether.add_point(p1.global_position + CONST_VEC)
		tether.add_point(Vector2(point1, point2))
		tether.add_point(p2.global_position + CONST_VEC)
	
	if distance > TETHER_MAX_RANGE and !tether_broken:
		var direction = diff / distance
		if !tether_broken:
			p2.global_position = attach_point + direction * TETHER_MAX_RANGE - CONST_VEC
			p1.global_position.x += direction.x * 0.5
			p1.global_position.y += direction.y * 0.5
		tether_health -= 1

	if tether_health <= 0 and !tether_broken:
		break_tether()
		
func break_tether():
	tether_broken = true
	print("Tether broken!")
	angry.health = 0
	sad.health = 0
	angry.get_node("CollisionShape2D").queue_free()
	sad.get_node("CollisionShape2D").queue_free()

func change_color():
	if tether_health == 200:
		tether.default_color = Color.YELLOW
	elif tether_health == 100:
		tether.default_color = Color.ORANGE
	elif tether_health == 50:
		tether.default_color = Color.RED
