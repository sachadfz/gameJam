class_name Boss
extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var game: Game = $".."
const SPEED = 50.0
var angry : AngryCherry
var speed = 50.0
var health_sad = 100
var health_angry = 150
var bar_red = preload("res://assets/sprites/barHorizontal_red.png")
var bar_yellow = preload("res://assets/sprites/barHorizontal_yellow.png")
@onready var sad_health_bar: TextureProgressBar = $SadHealthBar
@onready var angry_health_bar: TextureProgressBar = $AngryHealthBar

func _ready() -> void:
	angry = game.Angry
	sad_health_bar.texture_progress = bar_yellow
	sad_health_bar.max_value = health_sad
	sad_health_bar.value = health_sad
	sad_health_bar.scale = Vector2(0.2, 0.2)
	angry_health_bar.texture_progress = bar_red
	angry_health_bar.max_value = health_angry
	angry_health_bar.value = health_angry
	angry_health_bar.scale = Vector2(0.2, 0.2)

func _physics_process(delta: float) -> void:
	speed = speed * 1.001
	if not angry: 
		angry = game.Angry
		return
	var dir = (angry.global_position - global_position).normalized()
	global_position +=  dir * speed * delta
	
@rpc("any_peer")
func sad_take_damage(value):
	health_sad -= value
	sad_health_bar.value = health_sad
	print("Took damage from sad")
	if health_sad <= 0 and health_angry <= 0:
		game.die("enemy")
		queue_free()

	
func angry_take_damage(value):
	health_angry -= value
	angry_health_bar.value = health_angry
	print("Took damage from angry")
	if health_sad <= 0 and health_angry <= 0:
		game.die("enemy")
		queue_free()
