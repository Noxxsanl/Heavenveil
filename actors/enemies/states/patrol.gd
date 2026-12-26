extends EnemyCalmState
## Đi bộ tới điểm tuần kế tiếp rồi về Idle để nghỉ.

var _next := 0


func enter(_msg: Dictionary = {}) -> void:
	enemy.action.release()


func physics_update(delta: float) -> void:
	if try_join_fight():
		return
	var direction := way_to(enemy.home + enemy.patrol[_next], delta)
	if direction.is_zero_approx():
		_next = (_next + 1) % enemy.patrol.size()
		machine.transition_to(&"Idle")
		return
	enemy.turn_toward(direction, delta * 0.5)
	enemy.walk(direction * enemy.data.walk_speed, delta)
