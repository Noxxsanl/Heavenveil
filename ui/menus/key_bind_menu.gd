class_name KeyBindMenu
extends GameMenu
## Màn Đổi phím: mỗi hành động một hàng, cột bàn phím chuột và cột tay cầm. Bấm một ô rồi nhấn phím
## mới là gán ngay; phím đó đang thuộc hành động khác thì hỏi có đổi chỗ hai hành động không.

## Chờ phím mới chừng này giây, không nhấn gì thì thôi.
const WAIT_TIME := 5.0
## Đẩy cần, bóp cò quá mức này mới tính.
const AXIS_THRESHOLD := 0.6
const ACTION_WIDTH := 300.0
const KEY_WIDTH := 250.0
## Phím để dành: báo lỗi, phím debug, console, và phím của Windows.
const RESERVED_KEYS: Array[Key] = [
	KEY_F1, KEY_F2, KEY_F3, KEY_F4, KEY_F5, KEY_F6, KEY_F7, KEY_F8, KEY_F9, KEY_F10, KEY_F11, KEY_F12,
	KEY_QUOTELEFT, KEY_META, KEY_PRINT,
]
## Cần phải để đổi mục tiêu, lăn chuột cũng vậy (docs/kien-truc.md, mục 13).
const RESERVED_AXES: Array[JoyAxis] = [JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]
const LAST_CLICK_BUTTON := MOUSE_BUTTON_MIDDLE

var _action := &""
var _with_pad := false
var _wait_left := 0.0
# Phím mới đang thuộc hành động khác, chờ người chơi đồng ý đổi chỗ
var _pending: InputEvent
var _cells: Dictionary[StringName, Array] = {}

@onready var _grid: GridContainer = %Grid
@onready var _status: Label = %Status
@onready var _swap_box: HBoxContainer = %SwapBox
@onready var _swap: Button = %Swap
@onready var _keep: Button = %Keep
@onready var _reset_keys: Button = %ResetKeys
@onready var _reset_pad: Button = %ResetPad
@onready var _bottom: HBoxContainer = %Bottom
@onready var _back: Button = %Back


func _setup() -> void:
	for action: StringName in Settings.ACTIONS:
		var label := Label.new()
		label.text = InputPrompt.action_name(action)
		label.custom_minimum_size.x = ACTION_WIDTH
		_grid.add_child(label)
		_cells[action] = [_add_cell(action, false), _add_cell(action, true)]
	_show_keys()
	_swap.pressed.connect(_accept_swap)
	_keep.pressed.connect(_stop)
	_reset_keys.pressed.connect(_reset.bind(false))
	_reset_pad.pressed.connect(_reset.bind(true))
	_back.pressed.connect(close)
	first_focus = _cells[Settings.ACTIONS[0]][0]
	opened.connect(_stop)


func _process(delta: float) -> void:
	if _wait_left <= 0.0:
		return
	_wait_left -= delta
	if _wait_left <= 0.0:
		_stop()
	else:
		_ask_for_key()


## Đang chờ phím mới thì nhận trước cả giao diện, để Enter, mũi tên cũng gán được.
func _input(event: InputEvent) -> void:
	if _wait_left <= 0.0 or not visible:
		return
	if event is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()
	var key := event as InputEventKey
	if key != null and key.pressed and key.physical_keycode == KEY_ESCAPE and _action != &"pause":
		_stop()
		return
	if _is_new_press(event):
		_take(event)


func is_waiting() -> bool:
	return _wait_left > 0.0


func _go_back() -> void:
	if _pending != null:
		_stop()
	else:
		close()


func _add_cell(action: StringName, with_pad: bool) -> Button:
	var button := Button.new()
	button.custom_minimum_size.x = KEY_WIDTH
	button.pressed.connect(_wait_for.bind(action, with_pad))
	_grid.add_child(button)
	return button


func _show_keys() -> void:
	for action: StringName in _cells:
		for with_pad: bool in [false, true]:
			(_cells[action][int(with_pad)] as Button).text = InputPrompt.name_on(action, with_pad)


func _wait_for(action: StringName, with_pad: bool) -> void:
	_stop()
	_action = action
	_with_pad = with_pad
	_wait_left = WAIT_TIME
	_cell().text = "…"
	_ask_for_key()


func _ask_for_key() -> void:
	var ask := tr("Nhấn nút tay cầm cho %s (%d)") if _with_pad else tr("Nhấn phím mới cho %s (%d)")
	_status.text = ask % [InputPrompt.action_name(_action), ceili(_wait_left)]


## Phím vừa nhấn xuống, đúng loại thiết bị đang chờ.
func _is_new_press(event: InputEvent) -> bool:
	if Settings.is_pad(event) != _with_pad:
		return false
	var motion := event as InputEventJoypadMotion
	if motion != null:
		return absf(motion.axis_value) >= AXIS_THRESHOLD
	return event.is_pressed() and not event.is_echo()


func _take(event: InputEvent) -> void:
	var clean := Settings.clean_event(event)
	if clean == null or _is_reserved(clean):
		AudioManager.play_ui(UiSound.REFUSED)
		_wait_left = WAIT_TIME
		return
	var other := Settings.action_using(clean, _action)
	if other == &"":
		Settings.rebind(_action, clean)
		AudioManager.play_ui(UiSound.ACCEPT)
		_stop()
		return
	_wait_left = 0.0
	_pending = clean
	_status.text = tr("%s đang dùng cho %s. Đổi chỗ hai hành động?") % [
			InputPrompt.event_name(clean), InputPrompt.action_name(other)]
	_show_swap(true)
	_swap.grab_focus()


func _is_reserved(event: InputEvent) -> bool:
	if event is InputEventKey:
		return RESERVED_KEYS.has((event as InputEventKey).physical_keycode)
	if event is InputEventJoypadMotion:
		return RESERVED_AXES.has((event as InputEventJoypadMotion).axis)
	if event is InputEventMouseButton:
		var button := (event as InputEventMouseButton).button_index
		return button > LAST_CLICK_BUTTON and button < MOUSE_BUTTON_XBUTTON1
	return false


func _accept_swap() -> void:
	Settings.rebind(_action, _pending)
	_stop()


func _reset(with_pad: bool) -> void:
	Settings.reset_bindings(with_pad)
	_show_keys()
	_status.text = tr("Đã khôi phục nút tay cầm.") if with_pad else tr("Đã khôi phục phím.")


## Thôi chờ, vẽ lại bảng, trả focus về ô vừa bấm.
func _stop() -> void:
	_wait_left = 0.0
	_pending = null
	_show_swap(false)
	_show_keys()
	_status.text = tr("Chọn một ô rồi nhấn phím mới.")
	if _action != &"":
		_cell().grab_focus()
		_action = &""


func _show_swap(on: bool) -> void:
	_swap_box.visible = on
	_bottom.visible = not on


func _cell() -> Button:
	return _cells[_action][int(_with_pad)]
