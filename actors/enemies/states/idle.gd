extends EnemyCalmState
## Đứng gác. Có điểm đi tuần thì nghỉ một lúc rồi đi tiếp.

var _time := 0.0


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	enemy.action.release()


func physics_update(delta: float) -> void:
	if try_join_fight():
		return
	_time += delta
	if not enemy.patrol.is_empty() and reached(_time, enemy.balance.enemy_patrol_rest):
		machine.transition_to(&"Patrol")
		return
	enemy.turn_toward(enemy.watch_direction(), delta * 0.5)
	enemy.brake(delta)
