extends PlayerState
## Niệm phép: đứng yên, hết thời gian khởi động thì phép bay ra (docs/dac-ta/chien-dau.md, mục 10).

var _attack: AttackData
var _released := false


func enter(_msg: Dictionary = {}) -> void:
	_attack = player.spell.attack
	_released = false
	player.facing = player.strike_direction(_attack)
	player.action.start(_attack.animation, 0.06)


func physics_update(delta: float) -> void:
	var frame := player.action.frame()
	if not _released and frame >= _attack.startup_f:
		_released = true
		# Mục tiêu đã dời chỗ trong lúc niệm thì phép vẫn bay về phía nó
		player.facing = player.strike_direction(_attack)
		player.release_spell()
	if _released and frame >= _attack.cancel_from_f and try_dodge():
		return
	if frame >= _attack.total_f():
		machine.transition_to(&"Idle")
		return
	player.brake(delta)
