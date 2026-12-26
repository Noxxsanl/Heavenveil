extends BossState
## Giữa hai chiêu: hết khoảng thở thì bốc chiêu hợp với khoảng cách; không có chiêu nào thì đổi chỗ rồi
## chọn lại (docs/dac-ta/ke-dich-va-boss.md, mục 5).

var _rest_left := 0.0
var _radius := 0.0
var _circles := false


func enter(_msg: Dictionary = {}) -> void:
	pick_side()
	_rest_left = boss.roll_rest()
	_radius = randf_range(boss.balance.boss_circle_min, boss.balance.boss_circle_max)
	_circles = randf() < boss.balance.boss_circle_chance
	boss.plan = null
	boss.model.strafing = true
	boss.action.release()


func exit() -> void:
	boss.model.strafing = false


func physics_update(delta: float) -> void:
	if try_stop_fight():
		return
	if boss.has_pending_phase():
		machine.transition_to(&"Roar")
		return
	var offset := boss.offset_to_target()
	_rest_left -= delta
	if _rest_left > 0.0:
		_breathe(offset, delta)
		return
	if faces(offset) and boss.is_on_screen():
		boss.plan = boss.pick_attack(offset.length())
		if boss.plan != null:
			machine.transition_to(&"Attack", {"attack": boss.plan})
			return
	_approach(offset, delta)


func _breathe(offset: Vector3, delta: float) -> void:
	if _circles or offset.length() > boss.balance.boss_stand_reach:
		circle(_radius, delta)
	else:
		boss.turn_toward(offset, delta)
		boss.brake(delta)


## Tới gần, hoặc lùi ra khi đang quá sát mà vẫn không có chiêu nào.
func _approach(offset: Vector3, delta: float) -> void:
	boss.turn_toward(offset, delta)
	var gap := offset.length() - boss.balance.boss_preferred_range
	var speed := boss.data.run_speed if gap > 0.0 else boss.data.walk_speed
	boss.walk(offset.normalized() * clampf(gap * 4.0, -speed, speed), delta)
