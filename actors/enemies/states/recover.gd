extends EnemyState
## Hồi đòn: đứng hở để người chơi đánh trả, hết animation thì trả vé rồi đuổi tiếp.

var _attack: AttackData


## msg: "attack" là chiêu vừa ra.
func enter(msg: Dictionary = {}) -> void:
	_attack = msg["attack"]


func exit() -> void:
	enemy.release_ticket()


func physics_update(delta: float) -> void:
	if enemy.action.frame() >= _attack.total_f():
		machine.transition_to(&"Chase")
		return
	enemy.brake(delta)
