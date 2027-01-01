extends PlayerState
## Bí Kỹ của vũ khí (docs/dac-ta/chien-dau.md, mục 10; docs/dac-ta/cong-phap.md, mục 3). Linh Lực đã trừ lúc
## bấm. Mỗi Bí Kỹ một kiểu, đọc từ dữ liệu. Cột effect: lướt xuyên qua địch (pierce), lùi nhanh và bất tử
## (backstep), thế đỡ rồi chém trả (parry), vừa quay vừa đi (whirl), nhảy tới rồi nện (leap), gạt tên
## (deflect), hiệu ứng có thời hạn (sword_qi). Ngoài ra bắn đạn (projectile), trúng nhiều nhát (hit_step_f);
## còn lại là một đòn đánh có bước tiến.

## Nhảy tới thì rơi cách mục tiêu chừng này mét, tính từ mép thân nó, để không đè lên nó.
const LANDING_GAP := 0.9

var _art: SkillData
var _attack: AttackData
var _time := 0.0
# Đạn, hiệu ứng của chiêu đã ra
var _released := false
# Đã tới nhát thứ mấy của Bí Kỹ nhiều nhát
var _last_hit := 0
# Đã đỡ được đòn, đang chém trả
var _answering := false
# Quãng của cú nhảy, chốt lúc rời đất
var _hop := 0.0


## msg: "art" là Bí Kỹ cần ra.
func enter(msg: Dictionary = {}) -> void:
	_art = msg["art"]
	_answering = false
	player.hurtbox.parried.connect(_on_parried)
	_begin(_art.attack, player.strike_direction(_art.attack))


func exit() -> void:
	player.end_attack()
	player.pass_through_enemies(false)
	player.hurtbox.parried.disconnect(_on_parried)
	player.hurtbox.parrying = false
	player.hurtbox.iframes = false
	player.steady = false


func physics_update(delta: float) -> void:
	var frame := player.action.frame()
	if frame >= _attack.cancel_from_f and try_dodge():
		return
	if frame >= _attack.total_f():
		machine.transition_to(&"Idle")
		return
	if not _released and frame >= _attack.startup_f:
		_released = true
		_release()
	if _attack.hit_step_f > 0:
		_strike_again(frame)
	_travel(frame, delta)
	_time += delta


func _begin(attack: AttackData, direction: Vector3) -> void:
	_attack = attack
	_time = 0.0
	_released = false
	_last_hit = 0
	# Chưa rời đất
	_hop = -1.0
	player.facing = direction
	player.start_attack(_attack, 0.0)


func _is_active(frame: int) -> bool:
	return frame >= _attack.startup_f and frame < _attack.startup_f + _attack.active_f


## Tới khung hiệu lực đầu tiên.
func _release() -> void:
	if _attack.projectile != null:
		player.skills.fire_art(_attack)
	player.effects.apply(_art, _art.effect, _art.magnitude, _art.duration, _art.modifiers)


## Bí Kỹ nhiều nhát: cứ hit_step_f khung là một nhát mới, trúng lại được kẻ vừa trúng.
func _strike_again(frame: int) -> void:
	if not _is_active(frame):
		return
	var hit := floori(float(frame - _attack.startup_f) / _attack.hit_step_f)
	if hit != _last_hit:
		_last_hit = hit
		player.repeat_strike(_attack)


## Đi một nhịp theo kiểu của chiêu, và bật tắt những gì chỉ có trong khung hiệu lực.
func _travel(frame: int, delta: float) -> void:
	var active := _is_active(frame)
	var dash := AttackData.speed_over(_attack.lunge, frame - _attack.startup_f, _attack.active_f)
	dash *= player.action.rate
	match _art.effect:
		&"backstep":
			player.hurtbox.iframes = not reached(_time, _art.duration)
			player.pass_through_enemies(active)
			player.move(-player.facing * dash, delta)
		&"pierce":
			player.pass_through_enemies(active)
			if active:
				player.move(player.facing * dash, delta)
			else:
				player.brake(delta)
		&"parry":
			player.hurtbox.parrying = active and not _answering
			# Chém trả xong nhát mới trúng đòn lại được, để đòn sau của chuỗi không cắt ngang
			player.hurtbox.iframes = _answering and frame < _attack.startup_f + _attack.active_f
			_step_in(frame, delta)
		&"whirl":
			player.steady = active
			if active:
				player.move(player.move_direction() * player.run_speed() * _art.magnitude, delta)
			else:
				player.brake(delta)
		&"leap":
			_leap(frame, delta)
		&"deflect":
			if active:
				player.skills.deflect_shots(_attack)
			_step_in(frame, delta)
		_:
			_step_in(frame, delta)


func _step_in(frame: int, delta: float) -> void:
	var speed := _attack.lunge_speed(frame, player.balance.swing_lead_f) * player.action.rate
	if speed > 0.0:
		player.move(player.facing * speed, delta)
	else:
		player.brake(delta)


## Rời đất ở khung magnitude, chạm đất ở khung hiệu lực đầu tiên. Trên không thì không trúng đòn và bay qua
## đầu địch.
func _leap(frame: int, delta: float) -> void:
	var takeoff := roundi(_art.magnitude)
	var in_air := frame >= takeoff and frame < _attack.startup_f
	player.hurtbox.iframes = in_air
	player.pass_through_enemies(in_air)
	if frame < takeoff:
		player.brake(delta)
		return
	if not in_air:
		# Chạm đất là đứng lại, không trượt theo đà bay
		player.move(Vector3.ZERO, delta)
		return
	if _hop < 0.0:
		_hop = _hop_distance()
	var seconds := (_attack.startup_f - takeoff) / AttackData.FRAMES_PER_SECOND
	player.move(player.facing * _hop / seconds * player.action.rate, delta)


## Nhảy tới sát mục tiêu tự nhắm, xa nhất bằng bước tiến của đòn; không có ai thì nhảy hết quãng.
func _hop_distance() -> float:
	var target := player.targeting.best_target(player.facing, _attack.lunge + _attack.hit_range)
	if target == null:
		return _attack.lunge
	var offset := target.global_position - player.global_position
	offset.y = 0.0
	player.facing = player.facing if offset.is_zero_approx() else offset.normalized()
	var body := (target.owner as EnemyBase).extra_reach if target.owner is EnemyBase else 0.0
	return clampf(offset.length() - LANDING_GAP - body, 0.0, _attack.lunge)


## Có đòn chạm vào thế đỡ: chém trả ngay về phía kẻ đánh.
func _on_parried(info: DamageInfo) -> void:
	player.feel_parry(_attack, info.position)
	_answering = true
	# Trong cùng nhịp có thể còn đòn của kẻ khác
	player.hurtbox.parrying = false
	player.hurtbox.iframes = true
	var direction := player.facing if info.direction.is_zero_approx() else -info.direction
	_begin(_attack.chain_next, direction)
