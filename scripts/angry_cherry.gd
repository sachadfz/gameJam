class_name AngryCherry
extends CharacterBody2D

const SPEED = 100.0
const JUMP_VELOCITY = -300.0
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var health = 150

var can_slash = true

const ANGRY_DAMAGE = 15

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _physics_process(delta: float) -> void:
	# without this and the set_multiplayer_authority(name.to_int()) every user could control the player
	if not is_multiplayer_authority(): return

	$Sword.look_at(get_global_mouse_position())
	if get_global_mouse_position().x < global_position.x:
		$Sword/SwordSprite.flip_v = true
	else:
		$Sword/SwordSprite.flip_v = false
	
	# if not moving, direction = 1, moving left = -1, moving right = 1
	if Input.is_action_pressed("attack") and can_slash:
		$Sword/SwordSprite.play()
		$Sword/SwordSprite/Area2D/CollisionShape2D/AnimationPlayer.play("hitbox")
		can_slash = false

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

func _on_sword_sprite_animation_finished() -> void:
	can_slash = true
	$Sword/SwordSprite.stop()
	$Sword/SwordSprite/Area2D/CollisionShape2D/AnimationPlayer.play("RESET")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if not is_multiplayer_authority(): return

	if body is SadCherry:
		body.take_damage.rpc_id(body.get_multiplayer_authority(), ANGRY_DAMAGE)

@rpc("any_peer")
func take_damage(amount):
	health -= amount
	
	print("Angry took damage")

	if health <= 0:
		print("Angry cherry dead")
		#queue_free()
