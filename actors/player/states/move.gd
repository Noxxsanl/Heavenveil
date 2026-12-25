extends PlayerState
## Chạy; nghiêng cần ít thì đi chậm.


func enter(_msg: Dictionary = {}) -> void:
	player.action.release()


func physics_update(delta: float) -> void:
	if try_dodge() or try_attack():
		return
	var direction := player.move_direction()
	if direction.is_zero_approx():
		machine.transition_to(&"Idle")
		return
	player.facing = direction.normalized()
	player.move(direction * player.balance.move_speed, delta)
