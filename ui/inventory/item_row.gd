class_name ItemRow
extends Button
## Một dòng trong danh sách của bảng trang bị, Tâm Khiếu, Bí Kỹ: hình, tên ở bên trái, chữ phụ ở bên phải.

const HEIGHT := 54.0
const ICON_SIZE := 32.0
const SIDE_MARGIN := 18

var _icon := TextureRect.new()
var _title := Label.new()
var _note := Label.new()


func _init() -> void:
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
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.custom_minimum_size = Vector2.ONE * ICON_SIZE
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(_icon)
	line.add_child(_title)
	_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_note.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	line.add_child(_note)
	focus_entered.connect(_paint)
	focus_exited.connect(_paint)


func _ready() -> void:
	_paint()


func show_text(icon_shown: Texture2D, title: String, note: String) -> void:
	_icon.texture = icon_shown
	_title.text = title
	_note.text = note


## Khóa: còn bấm được bằng chuột nhưng không nhận focus, để tay cầm và chuột lướt qua không chọn nhầm.
func set_locked(locked: bool) -> void:
	focus_mode = Control.FOCUS_NONE if locked else Control.FOCUS_ALL


## Dòng đang chọn có nền son, nên chữ đổi sang màu sáng như chữ của nút.
func _paint() -> void:
	var color := get_theme_color(&"font_focus_color" if has_focus() else &"font_color", &"Button")
	for label: Label in [_title, _note]:
		label.add_theme_color_override(&"font_color", color)
