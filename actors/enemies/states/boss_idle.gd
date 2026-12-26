extends BossState
## Đứng chờ: chưa mở trận, hoặc người chơi vừa chết. Không tự đi tìm ai.


func enter(_msg: Dictionary = {}) -> void:
	boss.action.release()


func physics_update(delta: float) -> void:
	boss.brake(delta)
