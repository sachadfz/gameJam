extends Area2D

@onready var timer: Timer = $Timer
var can_damage = true

func _on_body_entered(body: Node2D) -> void:
	print("body entered")
	if can_damage:
		if body is SadCherry:
			print("Sad took damage")
			body.take_damage.rpc_id(body.get_multiplayer_authority(), 10)
			can_damage = false
			timer.start()
		if body is AngryCherry:
			print("Angry took damage")
			body.take_damage.rpc_id(body.get_multiplayer_authority(), 10)
			can_damage = false
			timer.start()



func _on_timer_timeout() -> void:
	can_damage = true
