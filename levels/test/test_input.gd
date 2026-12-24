extends Control
## Cảnh thử Input Map (S1-03): bấm phím, nút chuột hoặc nút tay cầm thì tên hành động hiện ra.
## Hiện cả hành động đang giữ, vector move và aim (nghiêng cần ít thì độ dài nhỏ hơn 1) và tên
## tay cầm đang cắm. Danh sách hành động và phím: docs/kien-truc.md, mục 13.

## Số dòng giữ lại trong danh sách vừa bấm.
const HISTORY_SIZE := 14

var _actions: Array[StringName] = []
var _history: PackedStringArray = []
# Hành động đã ghi trong khung hình _logged_frame, để nhiều sự kiện cùng khung không ghi trùng
var _logged_actions: Array[StringName] = []
var _logged_frame := -1

@onready var _joypads: Label = %Joypads
@onready var _held: Label = %Held
@onready var _move: Label = %Move
@onready var _aim: Label = %Aim
@onready var _history_label: Label = %History


func _ready() -> void:
	for action in InputMap.get_actions():
		if not String(action).begins_with("ui_"):
			_actions.append(action)
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_update_joypads()


func _process(_delta: float) -> void:
	var held: PackedStringArray = []
	for action in _actions:
		if Input.is_action_pressed(action):
			held.append(String(action))
	_held.text = ", ".join(held) if not held.is_empty() else "—"
	var move := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	_move.text = "(%.2f, %.2f)    %.2f" % [move.x, move.y, move.length()]
	var aim := Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down")
	_aim.text = "(%.2f, %.2f)    %.2f" % [aim.x, aim.y, aim.length()]


func _input(event: InputEvent) -> void:
	# Ghi ngay tại sự kiện đã bật hành động, để dòng lịch sử đúng phím hay nút đã bấm.
	# Không dùng Input.is_action_just_pressed_by_event: sự kiện chuột tới _input là bản sao đã
	# đổi sang tọa độ viewport, khác bản Input đã ghi nhận, nên với nút chuột hàm đó trả về false.
	var frame := Engine.get_process_frames()
	if frame != _logged_frame:
		_logged_frame = frame
		_logged_actions.clear()
	for action in _actions:
		if action in _logged_actions:
			continue
		if event.is_action_pressed(action) and Input.is_action_just_pressed(action):
			_logged_actions.append(action)
			_add_history("%s    ←  %s" % [action, event.as_text()])


func _add_history(line: String) -> void:
	_history.insert(0, line)
	if _history.size() > HISTORY_SIZE:
		_history.resize(HISTORY_SIZE)
	_history_label.text = "\n".join(_history)


func _update_joypads() -> void:
	var names: PackedStringArray = []
	for device in Input.get_connected_joypads():
		names.append("%d: %s" % [device, Input.get_joy_name(device)])
	_joypads.text = ", ".join(names) if not names.is_empty() else "—"


func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	_update_joypads()
