extends EnemyState
## Bị Định Thân Phù giữ: đứng sững giữa động tác đang làm, tới hết giờ thì đánh tiếp. Trúng đòn vẫn mất máu
## và đầy Thế, nhưng không khựng; Phá Thế thì thoát ra để choáng (docs/dac-ta/trang-bi-va-che-tao.md, mục 13).
## Kẻ chưa thấy người chơi mà bị giữ thì lúc cử động lại được mới đuổi theo.

const BOUND_COLOR := Color(0.93, 0.78, 0.4, 0.45)

var _time_left := 0.0
var _binder: Player


## msg: "time" là số giây bị giữ, "by" là người dán bùa.
func enter(msg: Dictionary = {}) -> void:
	_time_left = msg["time"]
	_binder = msg["by"]
	enemy.release_ticket()
	enemy.action.hold()
	enemy.hit_flash.tint = BOUND_COLOR


func exit() -> void:
	enemy.action.resume()
	enemy.hit_flash.tint = Color.TRANSPARENT


func physics_update(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		enemy.notice(_binder)
		machine.transition_to(&"Chase")
		return
	enemy.halt()
	enemy.move(Vector3.ZERO, delta)
