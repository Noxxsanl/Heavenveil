extends PlayerState
## Niệm phép: đứng yên, hết thời gian khởi động thì phép có tác dụng (docs/dac-ta/chien-dau.md, mục 10).
## Linh Lực trừ đúng lúc đó, nên bị cắt ngang khi đang niệm thì không mất. Phép đánh gần (hit_range) dùng
## vùng chém của người chơi.

var _spell: SkillData
var _attack: AttackData
var _released := false


## msg: "spell" là phép cần niệm.
func enter(msg: Dictionary = {}) -> void:
	_spell = msg["spell"]
	_attack = _spell.attack
	_released = false
	_aim()
	player.start_spell(_spell)


func exit() -> void:
	player.end_spell()


func physics_update(delta: float) -> void:
	var frame := player.action.frame()
	if not _released and frame >= _attack.startup_f:
		_released = true
		# Mục tiêu đã dời chỗ trong lúc niệm thì phép vẫn bay về phía nó
		_aim()
		player.release_spell(_spell)
	if _released and frame >= _attack.cancel_from_f and try_dodge():
		return
	if frame >= _attack.total_f():
		machine.transition_to(&"Idle")
		return
	var speed := _attack.lunge_speed(frame, player.balance.swing_lead_f) * player.action.rate
	if speed > 0.0:
		player.move(player.facing * speed, delta)
	else:
		player.brake(delta)


## Phép chỉ tác dụng lên mình, chôn dưới chân thì không cần quay về phía địch.
func _aim() -> void:
	if _spell.effect == &"mine":
		return
	if _attack.projectile != null or _attack.hit_range > 0.0:
		player.facing = player.strike_direction(_attack)
