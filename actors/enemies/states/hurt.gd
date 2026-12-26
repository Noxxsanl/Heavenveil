extends EnemyState
## Quái thường trúng đòn: khựng lại, bị đẩy lùi, mất vé.

var _time := 0.0
var _push := Vector3.ZERO


## msg: "info" là DamageInfo của đòn vừa trúng.
func enter(msg: Dictionary = {}) -> void:
	var info: DamageInfo = msg["info"]
	_time = 0.0
	# Giảm đều từ mức này về 0 thì đi được đúng quãng đẩy lùi
	_push = info.direction * (2.0 * info.knockback / enemy.balance.enemy_hitstun)
	enemy.release_ticket()
	enemy.action.start(&"hurt", 0.03)


func physics_update(delta: float) -> void:
	var hitstun := enemy.balance.enemy_hitstun
	if reached(_time, hitstun):
		machine.transition_to(&"Chase")
		return
	# Vận tốc ở giữa nhịp, để tổng quãng đi đúng bằng quãng đẩy lùi
	var part := (_time + delta * 0.5) / hitstun
	_time += delta
	enemy.move(_push * maxf(1.0 - part, 0.0), delta)
