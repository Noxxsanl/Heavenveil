extends PlayerState
## Đứng yên.


func enter(_msg: Dictionary = {}) -> void:
	player.action.release()


func physics_update(delta: float) -> void:
	if try_dodge() or try_attack():
		return
	if not player.move_direction().is_zero_approx():
		machine.transition_to(&"Move")
		return
	player.move(Vector3.ZERO, delta)
