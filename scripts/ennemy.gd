class_name Enemy
extends CharacterBody2D

@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
#const enemy = preload("res://scenes/ennemy.tscn") 
@onready var game: Game = $".."
@onready var angry_health_bar: TextureProgressBar = $AngryHealthBar
@onready var sad_health_bar: TextureProgressBar = $SadHealthBar
var bar_red = preload("res://assets/sprites/barHorizontal_red.png")
var bar_yellow = preload("res://assets/sprites/barHorizontal_yellow.png")

var angry: AngryCherry

const SPEED = 50
var direction = 1
var health_sad = 40
var health_angry = 50
var id = 0

func _ready():
	play_sound.rpc("spawn_sound")
	animated_sprite_2d.play()
	angry = game.Angry
	sad_health_bar.texture_progress = bar_yellow
	sad_health_bar.max_value = health_sad
	sad_health_bar.value = health_sad
	sad_health_bar.scale = Vector2(0.1, 0.1)
	angry_health_bar.texture_progress = bar_red
	angry_health_bar.max_value = health_angry
	angry_health_bar.value = health_angry
	angry_health_bar.scale = Vector2(0.1, 0.1)

#@rpc("any_peer")
func _physics_process(delta: float) -> void:
	if not angry : return
	var dir = (angry.global_position - global_position).normalized()
	#var vec = Vector2(1, 1)
	global_position +=  dir * SPEED * delta
	
	if dir.x > 0:
		animated_sprite_2d.flip_h = false
	elif dir.x < 0:
		animated_sprite_2d.flip_h = true

@rpc("any_peer")
func sad_take_damage(value):
	health_sad -= value
	sad_health_bar.value = health_sad
	print("Took damage from sad")
	if health_sad <= 0 and health_angry <= 0:
		game.enemy_dies.rpc("sad")
		game.die("enemy")
		queue_free()
	
func angry_take_damage(value):
	health_angry -= value
	angry_health_bar.value = health_angry
	print("Took damage from angry")
	if health_sad <= 0 and health_angry <= 0:
		game.enemy_dies.rpc("angry")
		game.die("enemy")
		queue_free()

var spawn_sound = 0
@rpc("call_local")
func play_sound(sound_string: String):
	match sound_string:
		"spawn_sound":
			if spawn_sound % 2 == 0:
				$spawn1.play()
			else:
				$spawn2.play()
			spawn_sound += 1
