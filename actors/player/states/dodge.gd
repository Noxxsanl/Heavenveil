extends PlayerState
## Né: lộn theo hướng đang bấm; không bấm hướng thì lùi ra sau, mặt vẫn nhìn hướng cũ (QĐ-027).
## Khung bất tử, quãng né, lúc được làm việc khác theo kiểu né của tải trọng (DodgeProfile); lội nước sâu
## thì né ngắn hơn.
## Đòn chạm vào ngay đầu cú né là Né Chuẩn: bất tử luôn và được Đánh ngay (docs/dac-ta/chien-dau.md,
## mục 6; QĐ-028).

var _time := 0.0
var _direction := Vector3.ZERO
var _distance := 0.0
var _profile: DodgeProfile
# Cú né này đã là Né Chuẩn
var _perfect := false


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	_perfect = false
	_profile = DodgeProfile.of(player.loadout.load_kind(), player.balance)
	_distance = _profile.distance * player.stats.value(&"dodge_distance_mult") * player.ground_dodge_scale
	# Động tác lộn dài đúng bằng né thường; kiểu khác thì chạy nhanh, chậm theo
	var speed := player.balance.dodge_duration / _profile.duration
	player.hurtbox.perfect_dodged.connect(_on_perfect_dodged)
	var input := player.move_direction()
	if input.is_zero_approx():
		_direction = -player.facing
		_distance *= player.balance.backstep_scale
		player.action.start(&"dodge_back", 0.03, speed)
	else:
		_direction = input.normalized()
		player.facing = _direction
		player.action.start(&"dodge", 0.03, speed)


func exit() -> void:
	player.hurtbox.perfect_dodged.disconnect(_on_perfect_dodged)
	player.hurtbox.perfect_window = false
	player.hurtbox.iframes = false


func physics_update(delta: float) -> void:
	if _perfect and try_attack():
		return
	if reached(_time, _profile.cancel_from) and (try_dodge() or try_attack()):
		return
	if reached(_time, _profile.duration):
		machine.transition_to(&"Idle")
		return
	player.hurtbox.perfect_window = not _perfect and not reached(_time, player.perfect_window())
	player.hurtbox.iframes = (
			(_perfect or reached(_time, _profile.iframes_start))
			and not reached(_time, _profile.iframes_end))
	var before := _travelled(_time)
	_time += delta
	player.move(_direction * ((_travelled(_time) - before) / delta), delta)


## Bất tử ngay trong nhịp này, vì có thể còn đòn của địch khác chạm vào cùng lúc.
func _on_perfect_dodged(_info: DamageInfo) -> void:
	_perfect = true
	player.hurtbox.iframes = true


## Quãng đã đi sau time giây.
func _travelled(time: float) -> float:
	var part := clampf(time / _profile.duration, 0.0, 1.0)
	return _distance * part * (1.0 + player.balance.dodge_burst * (1.0 - part))
