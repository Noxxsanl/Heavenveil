class_name RestMenu
extends CanvasLayer
## Menu Linh Đài: mở khi người chơi ngồi nghỉ, đóng thì đứng dậy. Hiện chỉ có "Rời đi"; thắp sao, chuẩn
## bị, truyền tống thêm vào từ S8 (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 3).

@export var player: Player

@onready var _title: Label = %Title
@onready var _leave: Button = %Leave


func _ready() -> void:
	visible = false
	if player == null:
		push_error("%s: chưa gán player" % get_path())
		return
	player.rest_started.connect(_open)
	player.rest_ended.connect(hide)
	_leave.pressed.connect(player.end_rest)


## Nút quay lại của tay cầm, Esc: cũng là rời đi.
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		player.end_rest()


func _open(place_name: String) -> void:
	_title.text = place_name
	visible = true
	_leave.grab_focus()
