extends PlayerState
## Đứng yên; đang khóa mục tiêu thì xoay theo nó.


func enter(_msg: Dictionary = {}) -> void:
	player.action.release()


func physics_update(delta: float) -> void:
	if try_dodge() or try_attack():
		return
	if not player.move_direction().is_zero_approx():
		machine.transition_to(&"Move")
		return
	player.face(player.facing)
	player.move(Vector3.ZERO, delta)
