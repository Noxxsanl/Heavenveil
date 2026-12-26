class_name ResultMenu
extends GameMenu
## Bảng kết quả khi xong Thí Luyện hoặc hạ được boss: vài con số của lượt chơi và các việc làm tiếp.
## Game dừng trong lúc bảng mở.

## Người chơi chọn một nút; id là khóa trong choices của show_result().
signal chosen(id: StringName)

const HOLD_ID := &"result"
## Bảng hiện ra giữa lúc còn đang bấm né, bấm đánh: để nút ngủ chừng này giây cho khỏi chọn nhầm.
const LOCK_TIME := 0.8

@onready var _title: Label = %Title
@onready var _rows: GridContainer = %Rows
@onready var _buttons: VBoxContainer = %Buttons


func _exit_tree() -> void:
	if visible:
		TimeScale.hold_pause(HOLD_ID, false)


## rows: tên → giá trị. choices: id → chữ trên nút, nút đầu nhận focus sau LOCK_TIME giây.
func show_result(
		title: String, rows: Dictionary[String, String], choices: Dictionary[StringName, String]
) -> void:
	_clear(_rows)
	_clear(_buttons)
	_title.text = title
	for row: String in rows:
		var row_name := Label.new()
		row_name.text = row
		_rows.add_child(row_name)
		var value := Label.new()
		value.text = rows[row]
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_rows.add_child(value)
	for id: StringName in choices:
		var button := Button.new()
		button.text = choices[id]
		button.disabled = true
		button.pressed.connect(_choose.bind(id))
		_buttons.add_child(button)
	UiSound.attach(_buttons)
	TimeScale.hold_pause(HOLD_ID, true)
	open()
	await get_tree().create_timer(LOCK_TIME, true, false, true).timeout
	if visible:
		_unlock()


## Phải chọn một nút, không đóng bằng nút quay lại.
func _go_back() -> void:
	pass


func _choose(id: StringName) -> void:
	TimeScale.hold_pause(HOLD_ID, false)
	close()
	chosen.emit(id)


func _unlock() -> void:
	for child: Node in _buttons.get_children():
		(child as Button).disabled = false
	(_buttons.get_child(0) as Button).grab_focus()


func _clear(parent: Node) -> void:
	for child: Node in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
