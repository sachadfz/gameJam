#extends Node2D
#
#@onready var ray_cast_left: RayCast2D = $RayCastLeft
#@onready var ray_cast_right: RayCast2D = $RayCastRight
#@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
#
#@onready var player: CharacterBody2D = $"../Player"
#
#const SPEED = 35
#var direction = 1
#
#func _process(delta: float) -> void:
	#if not player: return
	#var dir = (player.global_position - global_position).normalized()
#
	#position += dir * SPEED * delta
	#
	#if dir.x > 0:
		#animated_sprite_2d.flip_h = false
	#elif dir.x < 0:
		#animated_sprite_2d.flip_h = true
