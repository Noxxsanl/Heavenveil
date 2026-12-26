class_name BossState
extends EnemyState
## Phần chung của các trạng thái của boss.

var boss: BossBase:
	get:
		return actor as BossBase


## Người chơi đã chết thì thôi đánh, đứng chờ BossArena đưa về như cũ.
func try_stop_fight() -> bool:
	if boss.fighting and boss.target != null and not boss.target.health.is_dead():
		return false
	machine.transition_to(&"Idle")
	return true
