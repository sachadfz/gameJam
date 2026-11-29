class_name SadCherry
extends CharacterBody2D

const SPEED = 100.0
const JUMP_VELOCITY = -300.0
const BANANA_BULLET = preload("res://scenes/banana_bullet.tscn")
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var game: Game = $".."

var health = 150

var which_play = 0
var can_shoot = true

@onready var texture_progress_bar: TextureProgressBar = $HealthBar
var bar_yellow = preload("res://assets/sprites/barHorizontal_yellow.png")

func _ready() -> void:
	texture_progress_bar.max_value = health
	texture_progress_bar.value = health
	texture_progress_bar.scale = Vector2(0.2, 0.2)
	texture_progress_bar.texture_progress = bar_yellow

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _physics_process(delta: float) -> void:
	# without this and the set_multiplayer_authority(name.to_int()) every user could control the player
	if not is_multiplayer_authority(): return
	
	if health <= 0: return
	
	$GunContainer.look_at(get_global_mouse_position())
	
	if get_global_mouse_position().x < global_position.x:
		$GunContainer/GunSprite.flip_v = true
	else:
		$GunContainer/GunSprite.flip_v = false
	
	if Input.is_action_just_pressed("attack") and can_shoot:
		banana_shoot.rpc(multiplayer.get_unique_id())
		$GunContainer/GunSprite.play()
		if which_play == 0:
			play_sound.rpc("shoot_sound_one")
		elif which_play == 1:
			play_sound.rpc("shoot_sound_two")
		elif which_play == 2:
			play_sound.rpc("shoot_sound_three")
		which_play += 1
		if which_play > 2:
			which_play = 0
		can_shoot = false
		
	# if not moving, direction = 1, moving left = -1, moving right = 1
	var direction_h := Input.get_axis("move_left", "move_right")
	var direction_v := Input.get_axis("move_up", "move_down")

	# Animations
	if direction_h == 0 and direction_v == 0:
		animated_sprite_2d.play("idle_scared")
	else:
		animated_sprite_2d.play("run_scared")
	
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

@rpc("call_local")
func banana_shoot(id):
	var bullet = BANANA_BULLET.instantiate()
	get_parent().add_child(bullet)
	bullet.set_multiplayer_authority(id)
	bullet.transform = $GunContainer/GunSprite/Muzzel.global_transform

@rpc("any_peer")
func take_damage(amount):
	if health <= 0: return
	health -= amount
	texture_progress_bar.value = health

	print("Sad took damage")
	game.increment_score.rpc_id(1, 10)

	if health <= 0:
		play_sound.rpc("dying_sound")
		game.die.rpc_id(1, "sad")
		print("Sad cherry dead")

func _on_gun_sprite_animation_finished() -> void:
	$GunContainer/GunSprite.stop()
	can_shoot = true
	
@rpc("call_local")
func play_sound(sound_string: String):
	match sound_string:
		"shoot_sound_one":
			$ShootSound_one.play()
		"shoot_sound_two":
			$ShootSound_two.play()
		"shoot_sound_three":
			$ShootSound_three.play()
		"dying_sound":
			$DyingSound.play()
