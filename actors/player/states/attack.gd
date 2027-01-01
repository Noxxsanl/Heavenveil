extends PlayerState
## Ra một đòn theo AttackData: các đòn của combo, đòn tụ lực lúc thả, Phản kích. Tư thế, khung bật
## hitbox, tiếng vung, vệt chém và lúc mở cửa sổ nối đòn nằm trong animation; ở đây lo hướng đánh,
## bước tiến, nối đòn, né hủy và phân biệt nhấn với giữ.
## Nhấn Đánh thì vào đòn ngay. Tới lúc sắp vung mà nút vẫn chưa nhả thì đứng lại ở tư thế lấy đà:
## nhả ra là chém tiếp, giữ quá charge_threshold thì sang Charge, bấm Né thì né luôn. Nhờ vậy nhấn
## nhanh không bị trễ, mà giữ nút cũng không ra đòn thường trước rồi mới tụ lực.

var _attack: AttackData
var _combo_open := false
# Nút Đánh của chính đòn này vẫn chưa nhả
var _held := false
# Đã qua khung vung
var _swung := false


## msg: "attack" là đòn cần ra, "charge" là phần tụ lực 0..1.
func enter(msg: Dictionary = {}) -> void:
	_attack = msg["attack"]
	_combo_open = false
	_swung = false
	_held = (
			not player.separate_heavy_button and player.combo.has(_attack)
			and Input.is_action_pressed(&"attack"))
	player.facing = player.strike_direction(_attack)
	player.start_attack(_attack, msg.get("charge", 0.0))


func exit() -> void:
	player.end_attack()


func physics_update(delta: float) -> void:
	if _held and _wait_for_release():
		return
	var frame := player.action.frame()
	if not _swung and frame >= _attack.startup_f:
		_swung = true
		player.skills.follow_up()
	if _attack.cancel_from_f > 0 and frame >= _attack.cancel_from_f and try_dodge():
		return
	# Đổi vũ khí trong menu giữa combo thì chuỗi đòn đã khác, có thể không còn đòn kế
	var next := _next_attack()
	if _combo_open and next != null and try_strike(next):
		return
	if frame >= _attack.total_f():
		machine.transition_to(&"Idle")
		return
	var speed := _attack.lunge_speed(frame, player.balance.swing_lead_f) * player.action.rate
	if speed > 0.0 and not _held:
		player.move(player.facing * speed, delta)
	else:
		player.brake(delta)


func handle_input(event: InputEvent) -> void:
	super(event)
	# Nhấn lần nữa tức là lần nhấn của đòn này đã nhả
	if Settings.pressed(event, &"attack"):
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
		player.facing = player.strike_direction(_attack)
	if not reached(player.charge_held, player.balance.charge_threshold):
		return false
	if try_charge():
		return true
	# Thiếu Thể Lực: đã báo hiệu, chém thường luôn
	_held = false
	player.action.resume()
	return false


## Đòn kế trong combo; null nếu là đòn cuối hoặc không nối tiếp được. Phản kích tính như đòn đầu.
func _next_attack() -> AttackData:
	var index := 0 if _attack == player.counter_attack else player.combo.find(_attack)
	return player.combo[index + 1] if index >= 0 and index + 1 < player.combo.size() else null
