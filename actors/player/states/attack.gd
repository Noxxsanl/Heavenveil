extends PlayerState
## Ra một đòn theo AttackData: các đòn của combo, và đòn tụ lực lúc thả. Tư thế, khung bật hitbox,
## tiếng vung, vệt chém và lúc mở cửa sổ nối đòn nằm trong animation; ở đây lo hướng đánh, bước tiến,
## nối đòn, né hủy và phân biệt nhấn với giữ.
## Nhấn Đánh thì vào đòn ngay. Tới lúc sắp vung mà nút vẫn chưa nhả thì đứng lại ở tư thế lấy đà: nhả
## ra là chém tiếp, giữ quá charge_threshold thì sang Charge, bấm Né thì né luôn. Nhờ vậy nhấn nhanh
## không bị trễ, mà giữ nút cũng không ra đòn thường trước rồi mới tụ lực.

var _attack: AttackData
var _combo_open := false
# Nút Đánh của chính đòn này vẫn chưa nhả
var _held := false


## msg: "attack" là đòn cần ra (bỏ trống: đòn đầu của combo), "charge" là phần tụ lực 0..1.
func enter(msg: Dictionary = {}) -> void:
	_attack = msg.get("attack", player.combo[0])
	_combo_open = false
	_held = (
			not player.separate_heavy_button and player.combo.has(_attack)
			and Input.is_action_pressed(&"attack"))
	player.facing = player.aim_direction()
	player.start_attack(_attack, msg.get("charge", 0.0))


func exit() -> void:
	player.end_attack()


func physics_update(delta: float) -> void:
	if _held and _wait_for_release():
		return
	var frame := player.action.frame()
	if _attack.cancel_from_f > 0 and frame >= _attack.cancel_from_f and try_dodge():
		return
	if _combo_open and player.take_press(&"attack"):
		machine.transition_to(&"Attack", {"attack": _next_attack()})
		return
	if frame >= _attack.total_f():
		machine.transition_to(&"Idle")
		return
	var lunge_from := _attack.startup_f - player.balance.swing_lead_f
	var lunge_to := _attack.startup_f + _attack.active_f
	if frame >= lunge_from and frame < lunge_to and not _held:
		var seconds := (lunge_to - lunge_from) / AttackData.FRAMES_PER_SECOND
		player.move(player.facing * (_attack.lunge / seconds), delta)
	else:
		player.brake(delta)


func handle_input(event: InputEvent) -> void:
	super(event)
	# Nhấn lần nữa tức là lần nhấn của đòn này đã nhả
	if event.is_action_pressed(&"attack"):
		_held = false
		player.action.resume()


## Animation gọi ở khung combo_from_f: từ đây nhấn Đánh, hoặc đã nhấn sớm, thì ra đòn kế.
func open_combo_window() -> void:
	_combo_open = _next_attack() != null


## Đang giữ nút Đánh. Trả về true khi đã chuyển sang trạng thái khác.
func _wait_for_release() -> bool:
	if not Input.is_action_pressed(&"attack"):
		_held = false
		player.action.resume()
		return false
	if player.action.frame() >= _attack.startup_f - player.balance.swing_lead_f:
		if try_dodge():
			return true
		player.action.hold()
		player.facing = player.aim_direction()
	if not reached(player.charge_held, player.balance.charge_threshold):
		return false
	if try_charge():
		return true
	# Thiếu Thể Lực: đã báo hiệu, chém thường luôn
	_held = false
	player.action.resume()
	return false


## Đòn kế trong combo; null nếu đây là đòn cuối hoặc không thuộc combo.
func _next_attack() -> AttackData:
	var index := player.combo.find(_attack)
	return player.combo[index + 1] if index >= 0 and index + 1 < player.combo.size() else null
