class_name ChoiceButton
extends Button
## Nút chọn một trong vài giá trị: bấm hoặc nhấn → thì sang giá trị kế, nhấn ← thì lùi lại.

signal chosen(value: Variant)

var _values: Array = []
var _names: Array[String] = []
var _index := 0


func _ready() -> void:
	pressed.connect(_step.bind(1))


func _gui_input(event: InputEvent) -> void:
	for action: StringName in [&"ui_left", &"ui_right"]:
		if not event.is_action_pressed(action):
			continue
		# Giữ cần thì sự kiện vẫn tới liên tục: nhận hết để focus không chạy đi, nhưng chỉ đổi một nấc
		accept_event()
		if Settings.pressed(event, action):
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
