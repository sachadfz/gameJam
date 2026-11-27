extends Node2D

@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 40
var direction = 1

func _process(delta: float) -> void:
	if ray_cast_right.is_colliding() or ray_cast_left.is_colliding():
		direction *= -1
		animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h
	position.x += (SPEED * delta) * direction
