extends PlayerState
## Trúng đòn: choáng nhẹ, bị đẩy lùi; từ hurt_dodge_from được né. Hết choáng thì một lúc sau mới bị
## choáng lại (stun_immunity), để không bị khóa liên hoàn.

var _time := 0.0
var _push := Vector3.ZERO


## msg: "info" là DamageInfo của đòn vừa trúng.
func enter(msg: Dictionary = {}) -> void:
	var info: DamageInfo = msg["info"]
	_time = 0.0
	# Giảm đều từ mức này về 0 thì đi được đúng quãng đẩy lùi
	_push = info.direction * (2.0 * info.knockback / player.balance.player_hitstun)
	player.action.start(&"hurt", 0.03)


func exit() -> void:
	player.stun_immunity_left = player.balance.stun_immunity


func physics_update(delta: float) -> void:
	var balance := player.balance
	if reached(_time, balance.hurt_dodge_from) and try_dodge():
		return
	if reached(_time, balance.player_hitstun):
		machine.transition_to(&"Idle")
		return
	# Vận tốc ở giữa nhịp, để tổng quãng đi đúng bằng quãng đẩy lùi
	var part := (_time + delta * 0.5) / balance.player_hitstun
	_time += delta
	player.move(_push * maxf(1.0 - part, 0.0), delta)
