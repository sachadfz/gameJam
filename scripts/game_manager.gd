extends Node

var score = 0
@onready var score_label: Label = $ScoreLabel
@onready var game: Node2D = $".."
@onready var tether: Line2D = $Tether

var tether_broken = false
var tether_health = 300
const TETHER_MAX_RANGE = 66.0
const CONST_VEC = Vector2(0, -12)
var angry: AngryCherry
var sad: SadCherry

func _ready() -> void:
	process_physics_priority = -1

func add_point(value: int):
	score += value
	score_label.text = "You have " + str(score) + " score"
	print(score)

func _physics_process(delta: float) -> void:
	angry = game.Angry
	sad = game.Sad 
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
		var point2 = ((attach_point.y + player_attach_point.y) / 2) - 10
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
	angry.get_node("CollisionShape2D").queue_free()
	sad.get_node("CollisionShape2D").queue_free()

func change_color():
	if tether_health == 200:
		tether.default_color = Color.YELLOW
	elif tether_health == 100:
		tether.default_color = Color.ORANGE
	elif tether_health == 50:
		tether.default_color = Color.RED
