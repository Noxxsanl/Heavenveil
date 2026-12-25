extends PlayerState
## Né: lộn theo hướng đang bấm; không bấm hướng thì lùi ra sau, mặt vẫn nhìn hướng cũ (QĐ-027). Khung
## bất tử, quãng né, lúc được làm việc khác lấy từ BalanceConfig.

var _time := 0.0
var _direction := Vector3.ZERO
var _distance := 0.0


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	var input := player.move_direction()
	if input.is_zero_approx():
		_direction = -player.facing
		_distance = player.balance.dodge_distance * player.balance.backstep_scale
		player.action.start(&"dodge_back", 0.03)
	else:
		_direction = input.normalized()
		_distance = player.balance.dodge_distance
		player.facing = _direction
		player.action.start(&"dodge", 0.03)


func exit() -> void:
	player.hurtbox.iframes = false


func physics_update(delta: float) -> void:
	var balance := player.balance
	if reached(_time, balance.dodge_cancel_from) and (try_dodge() or try_attack()):
		return
	if reached(_time, balance.dodge_duration):
		machine.transition_to(&"Idle")
		return
	player.hurtbox.iframes = (
			reached(_time, balance.iframes_start) and not reached(_time, balance.iframes_end))
	var before := _travelled(_time)
	_time += delta
	player.move(_direction * ((_travelled(_time) - before) / delta), delta)


## Quãng đã đi sau time giây.
func _travelled(time: float) -> float:
	var part := clampf(time / player.balance.dodge_duration, 0.0, 1.0)
	return _distance * part * (1.0 + player.balance.dodge_burst * (1.0 - part))
