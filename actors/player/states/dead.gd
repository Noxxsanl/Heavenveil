extends PlayerState
## Khí Huyết về 0. Chưa có Linh Đài (S5) nên tạm sống lại tại chỗ sau REVIVE_TIME giây.

const REVIVE_TIME := 2.5

var _time := 0.0


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	player.hurtbox.invulnerable = true
	player.buffer.clear()
	player.action.start(&"dead", 0.06)


func physics_update(delta: float) -> void:
	_time += delta
	if _time >= REVIVE_TIME:
		player.revive()
		machine.transition_to(&"Idle")
		return
	player.brake(delta)


## Đã chết thì không nhận phím.
func handle_input(_event: InputEvent) -> void:
	pass
