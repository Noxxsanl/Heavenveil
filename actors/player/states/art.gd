extends PlayerState
## Bí Kỹ của vũ khí (docs/dac-ta/chien-dau.md, mục 10). Linh Lực đã trừ lúc bấm. Mỗi Bí Kỹ một kiểu, đọc từ
## dữ liệu: lướt xuyên qua địch (effect pierce), lùi nhanh và bất tử (backstep), bắn đạn (projectile), trúng
## nhiều nhát (hit_step_f), còn lại là một đòn đánh có bước tiến.

var _art: SkillData
var _attack: AttackData
var _time := 0.0
var _fired := false
# Đã tới nhát thứ mấy của Bí Kỹ nhiều nhát
var _last_hit := 0


func enter(_msg: Dictionary = {}) -> void:
	_art = player.art
	_attack = _art.attack
	_time = 0.0
	_fired = false
	_last_hit = 0
	player.facing = player.strike_direction(_attack)
	player.start_attack(_attack, 0.0)


func exit() -> void:
	player.end_attack()
	player.pass_through_enemies(false)
	player.hurtbox.iframes = false


func physics_update(delta: float) -> void:
	var frame := player.action.frame()
	if frame >= _attack.cancel_from_f and try_dodge():
		return
	if frame >= _attack.total_f():
		machine.transition_to(&"Idle")
		return
	if not _fired and _attack.projectile != null and frame >= _attack.startup_f:
		_fired = true
		player.skills.fire_art(_attack)
	if _attack.hit_step_f > 0:
		_strike_again(frame)
	_travel(frame, delta)
	_time += delta


## Bí Kỹ nhiều nhát: cứ hit_step_f khung là một nhát mới, trúng lại được kẻ vừa trúng.
func _strike_again(frame: int) -> void:
	if frame < _attack.startup_f or frame >= _attack.startup_f + _attack.active_f:
		return
	var hit := floori(float(frame - _attack.startup_f) / _attack.hit_step_f)
	if hit != _last_hit:
		_last_hit = hit
		player.repeat_strike(_attack)


func _travel(frame: int, delta: float) -> void:
	var active := frame >= _attack.startup_f and frame < _attack.startup_f + _attack.active_f
	var dash := AttackData.speed_over(_attack.lunge, frame - _attack.startup_f, _attack.active_f)
	dash *= player.action.rate
	if _art.effect == &"backstep":
		player.hurtbox.iframes = not reached(_time, _art.duration)
		player.pass_through_enemies(active)
		player.move(-player.facing * dash, delta)
	elif _art.effect == &"pierce":
		player.pass_through_enemies(active)
		if active:
			player.move(player.facing * dash, delta)
		else:
			player.brake(delta)
	else:
		var speed := _attack.lunge_speed(frame, player.balance.swing_lead_f) * player.action.rate
		if speed > 0.0:
			player.move(player.facing * speed, delta)
		else:
			player.brake(delta)
