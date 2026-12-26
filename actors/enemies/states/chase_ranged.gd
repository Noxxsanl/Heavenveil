extends EnemyState
## Quái đánh xa đã biết người chơi ở đâu: giữ khoảng keep_min tới keep_max mà đi vòng, có đường bắn
## và có vé thì đứng lại bắn. Người chơi áp sát dưới retreat_range thì lùi nhanh; lùi đủ
## retreat_limit lần, hoặc hết chỗ lùi, thì tiến lại dùng chiêu tầm gần, xong mới được lùi tiếp.

## Hướng lùi: thẳng ra xa người chơi, vướng vách thì thử chếch dần sang hai bên, độ.
const RETREAT_TURNS: Array[float] = [0.0, 40.0, -40.0, 80.0, -80.0]

# Đã lùi mấy lần từ lần dùng chiêu tầm gần gần nhất. Khựng vì trúng đòn không xóa số này
var _retreats := 0
var _retreat_left := 0.0
var _retreat_direction := Vector3.ZERO


func enter(_msg: Dictionary = {}) -> void:
	pick_side()
	_retreat_left = 0.0
	enemy.plan = null
	enemy.model.strafing = true
	enemy.action.release()


func exit() -> void:
	enemy.model.strafing = false


func physics_update(delta: float) -> void:
	if enemy.should_return():
		_retreats = 0
		machine.transition_to(&"Return")
		return
	if enemy.lost_time > 0.0:
		search(delta)
		return
	var offset := enemy.offset_to_target()
	var distance := offset.length()
	if _retreat_left > 0.0 or _starts_retreat(offset):
		_retreat(offset, delta)
	elif _try_attack(offset):
		return
	elif distance < enemy.data.retreat_range:
		# Hết lượt lùi: tiến lại cho vừa tầm đá
		pursue(delta)
	elif distance > enemy.data.keep_max or not enemy.has_clear_line(enemy.target):
		pursue(delta)
	else:
		circle(clampf(distance, enemy.data.keep_min, enemy.data.keep_max), delta)


## Có chiêu vừa tầm, đường bắn trống, đang nhìn về người chơi và xin được vé thì ra đòn.
func _try_attack(offset: Vector3) -> bool:
	enemy.plan = enemy.pick_attack(offset.length())
	if enemy.plan == null or not faces(offset) or not enemy.is_on_screen():
		return false
	var is_shot := enemy.plan.projectile != null
	if is_shot and not enemy.has_clear_line(enemy.target):
		return false
	if not enemy.request_ticket():
		return false
	if not is_shot:
		_retreats = 0
	machine.transition_to(&"Attack", {"attack": enemy.plan})
	return true


## Người chơi áp sát, còn lượt và còn chỗ thì bắt đầu lùi.
func _starts_retreat(offset: Vector3) -> bool:
	if offset.length() >= enemy.data.retreat_range or _retreats >= enemy.data.retreat_limit:
		return false
	_retreat_direction = _open_direction(-offset)
	if _retreat_direction.is_zero_approx():
		_retreats = enemy.data.retreat_limit
		return false
	_retreats += 1
	_retreat_left = enemy.data.retreat_time
	return true


func _retreat(offset: Vector3, delta: float) -> void:
	_retreat_left -= delta
	if offset.length() >= enemy.data.keep_min:
		_retreat_left = 0.0
	elif not has_room(_retreat_direction):
		_retreat_direction = _open_direction(-offset)
		if _retreat_direction.is_zero_approx():
			_retreat_left = 0.0
	enemy.turn_toward(offset, delta)
	enemy.walk(_retreat_direction * enemy.data.retreat_speed + enemy.separation(), delta)


## Hướng còn chỗ đi gần hướng này nhất; bí hết thì bằng 0.
func _open_direction(wanted: Vector3) -> Vector3:
	for turn: float in RETREAT_TURNS:
		var direction := wanted.normalized().rotated(Vector3.UP, deg_to_rad(turn))
		if has_room(direction):
			return direction
	return Vector3.ZERO
