class_name AttributeRow
extends Button
## Một dòng thuộc tính của Tinh Đồ: icon, tên, số điểm, và hai nút − +. Dòng đang chọn thì ← → bớt, thêm
## một điểm; giữ phím thì đổi liên tục. Bấm vào dòng cũng là thêm một điểm. Dòng chỉ hiện số và báo người
## chơi muốn gì; được hay không là do StarChart.

## Người chơi muốn thêm (1) hoặc bớt (−1) một điểm.
signal changed(attribute: StringName, by: int)

const HEIGHT := 50.0
const ICON_SIZE := 32.0
const POINTS_WIDTH := 116.0
const STEP_WIDTH := 36.0
const SIDE_MARGIN := 18

var attribute: StringName

var _name_label := Label.new()
var _points := Label.new()
var _minus := Button.new()
var _plus := Button.new()


func _ready() -> void:
	custom_minimum_size.y = HEIGHT
	var margins := MarginContainer.new()
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margins.add_theme_constant_override(&"margin_left", SIDE_MARGIN)
	margins.add_theme_constant_override(&"margin_right", SIDE_MARGIN)
	margins.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margins)
	var line := HBoxContainer.new()
	line.add_theme_constant_override(&"separation", 12)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margins.add_child(line)
	var picture := TextureRect.new()
	picture.texture = StatText.ICONS[attribute]
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.custom_minimum_size = Vector2.ONE * ICON_SIZE
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(picture)
	_name_label.text = tr(StatText.ATTRIBUTES[attribute])
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(_name_label)
	_add_step_button(line, _minus, "◄", -1)
	_points.custom_minimum_size.x = POINTS_WIDTH
	_points.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_child(_points)
	_add_step_button(line, _plus, "►", 1)
	pressed.connect(changed.emit.bind(attribute, 1))
	focus_entered.connect(_paint)
	focus_exited.connect(_paint)
	_paint()


func _gui_input(event: InputEvent) -> void:
	for action: StringName in [&"ui_left", &"ui_right"]:
		if not event.is_action_pressed(action, true):
			continue
		# Nhận hết để focus không chạy đi; cần của tay cầm thì mỗi lần đẩy chỉ tính một nấc
		accept_event()
		if Settings.pressed(event, action) or event.is_echo():
			changed.emit(attribute, -1 if action == &"ui_left" else 1)
		return


## from là số đang có, to là số sau khi xác nhận.
func show_points(from: int, to: int) -> void:
	_points.text = str(to) if from == to else "%d → %d" % [from, to]


func set_steps(can_lower: bool, can_raise: bool) -> void:
	_minus.disabled = not can_lower
	_plus.disabled = not can_raise


func _add_step_button(line: Control, button: Button, text_shown: String, by: int) -> void:
	button.text = text_shown
	button.custom_minimum_size.x = STEP_WIDTH
	# Nút nằm trong nút: bỏ khung và lề của Theme cho gọn
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled", &"hover_pressed"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(func() -> void:
		grab_focus()
		changed.emit(attribute, by))
	line.add_child(button)


## Dòng đang chọn có nền son, nên chữ đổi sang màu sáng như chữ của nút.
func _paint() -> void:
	var color := get_theme_color(&"font_focus_color" if has_focus() else &"font_color", &"Button")
	for label: Label in [_name_label, _points]:
		label.add_theme_color_override(&"font_color", color)
	for button: Button in [_minus, _plus]:
		for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color"]:
			button.add_theme_color_override(state, color)
