class_name EnemyCalmState
extends EnemyState
## Phần chung của Idle và Patrol: chưa vào trận, còn nhìn quanh, nghe tiếng động và tin báo.


## Thấy người chơi, bị đánh hay được báo tin thì vào trận. Trả về true khi đã chuyển trạng thái.
func try_join_fight() -> bool:
	enemy.look_for_player()
	if enemy.target == null:
		return false
	machine.transition_to(&"Chase")
	return true
