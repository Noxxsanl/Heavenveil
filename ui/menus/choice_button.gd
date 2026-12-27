class_name ChoiceButton
extends Button
## Nút chọn một trong vài giá trị: bấm hoặc nhấn → thì sang giá trị kế, nhấn ← thì lùi lại.

signal chosen(value: Variant)

## Giữ ← → quá chừng này giây thì chạy liên tục, mỗi nấc cách nhau chừng này giây.
const HOLD_DELAY := 0.4
const HOLD_STEP := 0.05

## Danh sách dài như số lượng thì cho giữ phím để chạy, tới đầu hoặc cuối thì dừng.
var runs_on_hold := false

var _values: Array = []
var _names: Array[String] = []
var _index := 0
var _held := 0.0


func _ready() -> void:
	pressed.connect(_step.bind(1))


func _process(delta: float) -> void:
	var side := 0
	if runs_on_hold and has_focus():
		side = int(Input.is_action_pressed(&"ui_right")) - int(Input.is_action_pressed(&"ui_left"))
	if side == 0:
		_held = 0.0
		return
	_held += delta
	while _held >= HOLD_DELAY + HOLD_STEP:
		_held -= HOLD_STEP
		if _index + side >= 0 and _index + side < _values.size():
			_step(side)


func _gui_input(event: InputEvent) -> void:
	for action: StringName in [&"ui_left", &"ui_right"]:
		if not event.is_action_pressed(action, true):
			continue
		# Giữ cần hay giữ phím thì sự kiện vẫn tới liên tục: nhận hết để focus không chạy đi, nhưng chỉ đổi
		# một nấc
		accept_event()
		if not event.is_echo() and Settings.pressed(event, action):
			AudioManager.play_ui(UiSound.ACCEPT)
			_step(-1 if action == &"ui_left" else 1)
		return


## values và names cùng thứ tự; current là giá trị đang dùng.
func setup(values: Array, names: Array[String], current: Variant) -> void:
	_values = values
	_names = names
	show_value(current)


func show_value(current: Variant) -> void:
	_index = maxi(_values.find(current), 0)
	text = "◄  %s  ►" % _names[_index]


func _step(by: int) -> void:
	show_value(_values[posmod(_index + by, _values.size())])
	chosen.emit(_values[_index])
