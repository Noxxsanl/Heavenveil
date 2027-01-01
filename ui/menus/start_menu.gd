class_name StartMenu
extends GameMenu
## Hỏi nhân vật mới bắt đầu từ đâu: từ Mở đầu, hay đi thẳng tới bản đồ thử. Chỉ hỏi khi máy này đã có một nhân vật đi
## hết Mở đầu (docs/dac-ta/mo-dau.md, mục 1).

## Đã chọn; menu này vừa đóng.
signal chosen(from_prologue: bool)

@onready var _prologue: Button = %Prologue
@onready var _skip: Button = %Skip
@onready var _back: Button = %Back


func _setup() -> void:
	first_focus = _prologue
	_prologue.pressed.connect(_choose.bind(true))
	_skip.pressed.connect(_choose.bind(false))
	_back.pressed.connect(close)


func _choose(from_prologue: bool) -> void:
	close()
	chosen.emit(from_prologue)
