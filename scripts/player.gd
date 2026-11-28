class_name AngryCherry
extends CharacterBody2D

const SPEED = 100.0
const JUMP_VELOCITY = -300.0
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _physics_process(delta: float) -> void:
	# without this and the set_multiplayer_authority(name.to_int()) every user could control the player
	if not is_multiplayer_authority(): return

	# if not moving, direction = 1, moving left = -1, moving right = 1
	var direction_h := Input.get_axis("move_left", "move_right")
	var direction_v := Input.get_axis("move_up", "move_down")

	# Animations
	if direction_h == 0 and direction_v == 0:
		animated_sprite_2d.play("idle_angry")
	else:
		animated_sprite_2d.play("run_angry")
	
	if direction_h > 0:
		animated_sprite_2d.flip_h = false
	elif direction_h < 0:
		animated_sprite_2d.flip_h = true
	
	if direction_h:
		velocity.x = direction_h * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if direction_v:
		velocity.y = direction_v * SPEED
	else:
		velocity.y = move_toward(velocity.y, 0, SPEED)

	move_and_slide()
