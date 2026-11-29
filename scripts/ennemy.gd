class_name Enemy
extends Node2D

@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
#const enemy = preload("res://scenes/ennemy.tscn") 
@onready var game: Game = $".."

var angry: AngryCherry

const SPEED = 100
var direction = 1
var health_sad = 50
var health_angry = 50
var id = 0

func _ready():
	animated_sprite_2d.play()
	angry = game.Angry

#@rpc("any_peer")
func _process(delta: float) -> void:
	if not angry : return
	var dir = (angry.global_position - global_position).normalized()
	#var vec = Vector2(1, 1)
	global_position +=  dir * SPEED * delta
	
	if dir.x > 0:
		animated_sprite_2d.flip_h = false
	elif dir.x < 0:
		animated_sprite_2d.flip_h = true
