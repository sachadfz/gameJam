class_name AngryCherry
extends CharacterBody2D

const SPEED = 100.0
const JUMP_VELOCITY = -300.0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@onready var texture_progress_bar: TextureProgressBar = $HealthBar
var bar_red = preload("res://assets/sprites/barHorizontal_red.png")

@onready var game: Game = $".."

var health = 150

var can_slash = true

var which_play = 0

const ANGRY_DAMAGE = 10

func _ready() -> void:
	texture_progress_bar.max_value = health
	texture_progress_bar.value = health
	texture_progress_bar.scale = Vector2(0.2, 0.2)
	texture_progress_bar.texture_progress = bar_red

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _physics_process(delta: float) -> void:
	# without this and the set_multiplayer_authority(name.to_int()) every user could control the player
	if not is_multiplayer_authority(): return

	if not multiplayer.get_peers().size() == 1: return
	
	if health <= 0: return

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
		if which_play == 0:
			play_sound.rpc("sword_sound_one")
		elif which_play == 1:
			play_sound.rpc("sword_sound_two")
		elif which_play == 2:
			play_sound.rpc("sword_sound_three")
		which_play += 1
		if which_play > 2:
			which_play = 0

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
		
	if body is Enemy or body is Boss:
		body.angry_take_damage(ANGRY_DAMAGE)

@rpc("any_peer")
func take_damage(amount):
	if health <= 0: return
	health -= amount
	texture_progress_bar.value = health
	
	print("Angry took damage")
	game.increment_score(10)

	if health <= 0:
		game.die("angry")
		play_sound.rpc("dying_sound")
		print("Angry cherry dead")


@rpc("call_local")
func play_sound(sound_string: String):
	match sound_string:
		"sword_sound_one":
			$SwordSound_one.play()
		"sword_sound_two":
			$SwordSound_two.play()
		"sword_sound_three":
			$SwordSound_three.play()
		"dying_sound":
			$DyingSound.play()
