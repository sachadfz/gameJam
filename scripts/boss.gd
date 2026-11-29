class_name Boss
extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var game: Game = $".."
const SPEED = 50.0
var angry : AngryCherry
var speed = 50.0

func _ready() -> void:
	animated_sprite.play()
	angry = game.Angry

func _physics_process(delta: float) -> void:
	speed = speed * 1.001
	if not angry : return
	var dir = (angry.global_position - global_position).normalized()
	global_position +=  dir * speed * delta
