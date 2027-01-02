extends EnemyState
## Quái thường trúng đòn: khựng lại, bị đẩy lùi, mất vé. Trúng chấn động thì choáng lâu hơn nhiều.

var _time := 0.0
var _stun := 0.0
var _push := Vector3.ZERO


## msg: "info" là DamageInfo của đòn vừa trúng.
func enter(msg: Dictionary = {}) -> void:
	var info: DamageInfo = msg["info"]
	_time = 0.0
	# Đang choáng vì chấn động mà trúng đòn nữa thì vẫn choáng cho hết giờ
	var dazed := enemy.stun_left > enemy.balance.enemy_hitstun
	_stun = enemy.stun_left if dazed else enemy.balance.enemy_hitstun
	# Giảm đều từ mức này về 0 thì đi được đúng quãng đẩy lùi
	_push = info.direction * (2.0 * info.knockback / enemy.balance.enemy_hitstun)
	enemy.release_ticket()
	enemy.action.start(&"stagger" if dazed else &"hurt", 0.03)


func physics_update(delta: float) -> void:
	if reached(_time, _stun):
		machine.transition_to(&"Chase")
		return
	# Vận tốc ở giữa nhịp, để tổng quãng đi đúng bằng quãng đẩy lùi
	var part := (_time + delta * 0.5) / enemy.balance.enemy_hitstun
	_time += delta
	enemy.move(_push * maxf(1.0 - part, 0.0), delta)
