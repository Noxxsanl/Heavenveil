extends PlayerState
## Bí Kỹ của vũ khí: lướt tới trong khung hiệu lực, chém xuyên qua kẻ địch, vách thì chặn lại
## (docs/dac-ta/chien-dau.md, mục 10). Linh Lực đã trừ lúc bấm.

var _attack: AttackData


func enter(_msg: Dictionary = {}) -> void:
	_attack = player.art.attack
	player.facing = player.strike_direction(_attack)
	player.start_attack(_attack, 0.0)


func exit() -> void:
	player.end_attack()
	player.pass_through_enemies(false)


func physics_update(delta: float) -> void:
	var frame := player.action.frame()
	if frame >= _attack.cancel_from_f and try_dodge():
		return
	if frame >= _attack.total_f():
		machine.transition_to(&"Idle")
		return
	var dashing := frame >= _attack.startup_f and frame < _attack.startup_f + _attack.active_f
	player.pass_through_enemies(dashing)
	if dashing:
		var speed := AttackData.speed_over(
				_attack.lunge, frame - _attack.startup_f, _attack.active_f)
		player.move(player.facing * speed, delta)
	else:
		player.brake(delta)
