extends EnemyState
## Ngã xuống, nằm enemy_corpse_time giây rồi chìm xuống đất và biến mất. Chết vì Đoạt Mệnh thì đứng
## gập trên lưỡi kiếm, người chơi rút kiếm ra mới ngã.

const SINK_TIME := 0.5
## Ngã xong còn nằm ít nhất chừng này giây rồi mới chìm; động tác ngã của boss dài hơn quái thường.
const LIE_TIME := 0.8
const SINK_DEPTH := 0.7
## Bị đẩy xa hơn đòn thường chừng này lần, và trượt trong chừng này giây.
const PUSH_SCALE := 1.6
const PUSH_TIME := 0.35
## Khung rút kiếm ra trong động tác executed.
const PULL_OUT_F := 33

var _time := 0.0
var _push := Vector3.ZERO
var _pierced := false


## msg: "info" là DamageInfo của đòn cuối.
func enter(msg: Dictionary = {}) -> void:
	var info: DamageInfo = msg["info"]
	_time = 0.0
	_push = info.direction * (2.0 * info.knockback * PUSH_SCALE / PUSH_TIME)
	enemy.die()
	# current_animation rỗng khi động tác đã dừng, khác với assigned_animation
	_pierced = enemy.action.current_animation == &"executed"
	if not _pierced:
		enemy.action.start(&"dead", 0.06)


func physics_update(delta: float) -> void:
	if _pierced:
		enemy.brake(delta)
		if enemy.action.frame() < PULL_OUT_F:
			return
		_pierced = false
		enemy.action.start(&"dead", 0.1)
		return
	_time += delta
	enemy.move(_push * maxf(1.0 - _time / PUSH_TIME, 0.0), delta)
	var fall_time := enemy.action.get_animation(&"dead").length
	var sinking := (_time - maxf(enemy.balance.enemy_corpse_time, fall_time + LIE_TIME)) / SINK_TIME
	if sinking >= 1.0:
		enemy.queue_free()
	elif sinking > 0.0:
		enemy.model.position.y = -sinking * (SINK_DEPTH + enemy.extra_reach)
