extends PlayerState
## Chạy; nghiêng cần ít thì đi chậm. Đang khóa mục tiêu thì chạy hướng nào mặt cũng nhìn mục tiêu.


func enter(_msg: Dictionary = {}) -> void:
	player.action.release()


func exit() -> void:
	player.model.strafing = false


func physics_update(delta: float) -> void:
	if try_dodge() or try_attack():
		return
	var direction := player.move_direction()
	if direction.is_zero_approx():
		machine.transition_to(&"Idle")
		return
	player.face(direction.normalized())
	player.model.strafing = player.targeting.is_locked()
	player.move(direction * player.balance.move_speed, delta)
