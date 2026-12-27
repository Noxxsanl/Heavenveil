class_name GameMenu
extends CanvasLayer
## Phần chung của các menu: mở, đóng, đặt focus để tay cầm dùng được ngay, nút quay lại (Esc, B) và âm
## của nút. Menu con mở bằng open_child(): menu mẹ ẩn đi, menu con đóng thì hiện lại đúng chỗ cũ.
## Lớp kế thừa viết lại _setup() để dựng nội dung, và _go_back() nếu nút quay lại không phải là đóng.

signal opened
signal closed

## Nút nhận focus khi mở; bỏ trống thì không đặt.
@export var first_focus: Control

var _return_focus: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_setup()
	UiSound.attach(self)


func _unhandled_input(event: InputEvent) -> void:
	# Khung báo lỗi F8 mở đè lên menu này thì nút quay lại là của khung đó
	if visible and not BugReport.is_open() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_go_back()


func open() -> void:
	visible = true
	if first_focus != null:
		first_focus.grab_focus()
	AudioManager.play_ui(UiSound.OPEN)
	opened.emit()


func close() -> void:
	if not visible:
		return
	visible = false
	AudioManager.play_ui(UiSound.CLOSE)
	closed.emit()


## Mở một menu con và ẩn menu này; menu con đóng thì hiện lại, focus về nút vừa bấm.
func open_child(child: GameMenu) -> void:
	_return_focus = get_viewport().gui_get_focus_owner()
	visible = false
	child.closed.connect(_on_child_closed, CONNECT_ONE_SHOT)
	child.open()


## Dựng nội dung trước khi gắn âm. Lớp kế thừa viết lại.
func _setup() -> void:
	pass


func _go_back() -> void:
	close()


func _on_child_closed() -> void:
	visible = true
	# Nút vừa bấm có thể đã ẩn đi, như Đột phá sau khi đột phá xong
	var target := first_focus
	if is_instance_valid(_return_focus) and _return_focus.is_visible_in_tree():
		target = _return_focus
	if target != null:
		target.grab_focus()
	AudioManager.play_ui(UiSound.BACK)
