extends Area2D

const SPEED = 300
const BANANA_BULLET_DAMAGE = 5

func _physics_process(delta: float) -> void:
	position += transform.x * SPEED * delta

func _on_body_entered(body: Node2D) -> void:
	if not is_multiplayer_authority(): return

	# TODO add the enemy condition
	if body is AngryCherry:
		body.take_damage.rpc_id(body.get_multiplayer_authority(), BANANA_BULLET_DAMAGE)
		
	if body is Enemy:
		body.sad_take_damage.rpc_id(body.get_multiplayer_authority(), BANANA_BULLET_DAMAGE)

	remove_bullet.rpc()

@rpc("call_local")
func remove_bullet():
	queue_free()
