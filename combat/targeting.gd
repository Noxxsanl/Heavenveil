class_name Targeting
extends Node
## Chọn mục tiêu cho người chơi (docs/dac-ta/chien-dau.md, mục 11). Tự nhắm mềm: đòn đánh hơi lệch
## thì xoay về kẻ địch ở gần hướng đó. Khóa mục tiêu: bấm lock_on để khóa hoặc nhả, lăn chuột hay
## gạt cần phải để đổi sang địch khác. Mục tiêu là Hurtbox, nên vật nào đánh được thì nhắm được.

## Vừa khóa, đổi hoặc nhả mục tiêu; nhả thì target là null.
signal target_changed(target: Hurtbox)

const WORLD_MASK := 1
const ENEMY_HURTBOX_MASK := 64
## Nhìn từ độ cao này so với chân người ngắm, tới chỗ cao hơn giữa thân mục tiêu chừng này mét: qua
## được vách cao 1 m, giống cách quái nhìn người chơi.
const EYE_HEIGHT := 1.35
const LOOK_RAISE := 0.4
## Gạt cần phải: chỉ xét địch lệch hướng gạt ít hơn góc này. Hướng tính trên màn hình, từ mục tiêu
## đang khóa tới địch đó.
const FLICK_DEG := 75.0

@export var balance: BalanceConfig
## Người ngắm: khoảng cách và hướng tính từ đây.
@export var body: Node3D

## Mục tiêu đang khóa; null là không khóa.
var target: Hurtbox
## Hướng nhìn của người ngắm, để chọn mục tiêu khi khóa bằng tay cầm. Nhân vật gán mỗi nhịp.
var facing := Vector3.BACK
## Tắt khi nhân vật đã chết: nhả khóa và không nhận phím.
var enabled := true:
	set(value):
		enabled = value
		_wants_toggle = false
		set_process_unhandled_input(value)
		if not value:
			release()

## Tắt khi cần phải và con lăn đang dùng việc khác (vòng chọn): không đổi mục tiêu, khóa vẫn giữ.
var switching := true

# Phím vừa bấm, xét ở nhịp vật lý kế tiếp vì phải dò vách
var _wants_toggle := false
var _by_mouse := false
var _wheel_step := 0
# Cần phải đã về giữa, gạt lần nữa mới đổi tiếp
var _stick_ready := true
var _hidden_time := 0.0


func _physics_process(delta: float) -> void:
	if _wants_toggle:
		_wants_toggle = false
		_set_target(null if is_locked() else _first_target())
	if is_locked() and _should_release(delta):
		release()
	if not switching:
		# Cần phải đang là của vòng chọn: vòng đóng rồi cũng phải thả cần về giữa mới đổi mục tiêu
		_stick_ready = false
	elif is_locked():
		_read_switch()
	_wheel_step = 0


func _unhandled_input(event: InputEvent) -> void:
	if Settings.pressed(event, &"lock_on"):
		_wants_toggle = true
		_by_mouse = event is InputEventMouseButton
		return
	var button := event as InputEventMouseButton
	if button == null or not button.pressed:
		return
	if button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_wheel_step = 1
	elif button.button_index == MOUSE_BUTTON_WHEEL_UP:
		_wheel_step = -1


func is_locked() -> bool:
	return target != null


func release() -> void:
	_set_target(null)


## Hướng tới mục tiêu đang khóa, độ dài 1. Đứng trùng chỗ với nó thì trả về fallback.
func lock_direction(fallback: Vector3) -> Vector3:
	var offset := _offset_to(target)
	return fallback if offset.is_zero_approx() else offset.normalized()


## Tự nhắm mềm: hướng tới mục tiêu hợp nhất quanh direction, trong reach mét. Không có ai thì trả về chính
## direction.
func soft_lock(direction: Vector3, reach: float) -> Vector3:
	var hurtbox := _soft_target(direction, reach)
	return direction if hurtbox == null else _offset_to(hurtbox).normalized()


## Mục tiêu của phép, pháp bảo đánh thẳng vào một kẻ: đang khóa thì là nó, không thì kẻ tự nhắm trúng.
## null là không có ai trong tầm.
func best_target(direction: Vector3, reach: float) -> Hurtbox:
	if is_locked():
		return target if _offset_to(target).length() <= reach else null
	return _soft_target(direction, reach)


## Kẻ gần nhất trong reach mét, ở phía nào cũng được; đang khóa ai trong tầm thì là kẻ đó. null là không có.
func nearest(reach: float) -> Hurtbox:
	if is_locked() and _offset_to(target).length() <= reach:
		return target
	var best: Hurtbox = null
	for hurtbox: Hurtbox in _in_reach(reach):
		if best == null or _offset_to(hurtbox).length() < _offset_to(best).length():
			best = hurtbox
	return best


## Kẻ hợp nhất trong hình nón quanh direction: ưu tiên ở gần và nằm giữa hình nón.
func _soft_target(direction: Vector3, reach: float) -> Hurtbox:
	var half_cone := deg_to_rad(balance.soft_lock_angle * 0.5)
	var best: Hurtbox = null
	var best_score := INF
	for hurtbox: Hurtbox in _in_reach(reach):
		var offset := _offset_to(hurtbox)
		var angle := direction.angle_to(offset)
		var score := offset.length() / reach + angle / half_cone
		if angle <= half_cone and score < best_score:
			best_score = score
			best = hurtbox
	return best


## Không có vách nào giữa người ngắm và mục tiêu này.
func has_clear_line(hurtbox: Hurtbox) -> bool:
	var query := PhysicsRayQueryParameters3D.create(
			body.global_position + Vector3.UP * EYE_HEIGHT,
			hurtbox.global_position + Vector3.UP * LOOK_RAISE, WORLD_MASK)
	return body.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Mục tiêu khi vừa bấm khóa: bằng chuột thì kẻ gần con trỏ nhất, bằng tay cầm thì kẻ gần nhất, ưu
## tiên phía trước mặt. Chỉ khóa kẻ đang ở trong khung hình.
func _first_target() -> Hurtbox:
	var camera := get_viewport().get_camera_3d()
	var cursor := get_viewport().get_mouse_position()
	var best: Hurtbox = null
	var best_score := INF
	for hurtbox: Hurtbox in _in_reach(balance.lock_on_range):
		if camera == null or not camera.is_position_in_frustum(hurtbox.global_position):
			continue
		var offset := _offset_to(hurtbox)
		# Ở sau lưng thì coi như xa gấp đôi
		var score := offset.length() * (1.0 + facing.angle_to(offset) / PI)
		if _by_mouse:
			score = camera.unproject_position(hurtbox.global_position).distance_to(cursor)
		if score < best_score:
			best_score = score
			best = hurtbox
	return best


func _read_switch() -> void:
	var stick := Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down")
	var next: Hurtbox = null
	if stick.is_zero_approx():
		_stick_ready = true
	elif _stick_ready:
		_stick_ready = false
		next = _target_toward(stick)
	if _wheel_step != 0:
		next = _target_around(_wheel_step)
	if next != null:
		_set_target(next)


## Kẻ kế tiếp quanh người: step 1 là theo chiều kim đồng hồ nhìn từ trên xuống, −1 là ngược lại.
func _target_around(step: int) -> Hurtbox:
	var from := _offset_to(target)
	var best: Hurtbox = null
	var best_angle := INF
	for hurtbox: Hurtbox in _in_reach(balance.lock_on_range):
		if hurtbox == target:
			continue
		var turn := from.signed_angle_to(_offset_to(hurtbox), Vector3.DOWN) * step
		var angle := fposmod(turn, TAU)
		if angle < best_angle:
			best_angle = angle
			best = hurtbox
	return best


## Kẻ gần nhất về phía gạt cần, tính trên màn hình từ mục tiêu đang khóa.
func _target_toward(stick: Vector2) -> Hurtbox:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return null
	var from := camera.unproject_position(target.global_position)
	var best: Hurtbox = null
	var best_score := INF
	for hurtbox: Hurtbox in _in_reach(balance.lock_on_range):
		if hurtbox == target:
			continue
		var offset := camera.unproject_position(hurtbox.global_position) - from
		var angle := absf(rad_to_deg(stick.angle_to(offset)))
		var score := offset.length() * (1.0 + angle / FLICK_DEG)
		if angle <= FLICK_DEG and score < best_score:
			best_score = score
			best = hurtbox
	return best


## Nhả khi mục tiêu đã chết, ở quá xa, hoặc khuất sau vách quá lâu.
func _should_release(delta: float) -> bool:
	if target.invulnerable:
		return true
	_hidden_time = 0.0 if has_clear_line(target) else _hidden_time + delta
	return (
			_offset_to(target).length() > balance.lock_on_range
			or _hidden_time >= balance.lock_break_time)


func _set_target(next: Hurtbox) -> void:
	if target == next:
		return
	if is_locked():
		target.locked = false
		target.tree_exiting.disconnect(release)
	target = next
	_hidden_time = 0.0
	if next != null:
		next.locked = true
		# Mục tiêu bị xóa khỏi cảnh thì nhả ngay
		next.tree_exiting.connect(release)
	target_changed.emit(next)


## Mọi mục tiêu đánh được trong tầm này, không có vách che.
func _in_reach(reach: float) -> Array[Hurtbox]:
	var found: Array[Hurtbox] = []
	for node: Node in get_tree().get_nodes_in_group(Hurtbox.GROUP):
		var hurtbox := node as Hurtbox
		if hurtbox.collision_layer & ENEMY_HURTBOX_MASK == 0 or hurtbox.invulnerable:
			continue
		if _offset_to(hurtbox).length() <= reach and has_clear_line(hurtbox):
			found.append(hurtbox)
	return found


## Từ người ngắm tới mục tiêu, trên mặt đất.
func _offset_to(hurtbox: Hurtbox) -> Vector3:
	var offset := hurtbox.global_position - body.global_position
	return Vector3(offset.x, 0.0, offset.z)
