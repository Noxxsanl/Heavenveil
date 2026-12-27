class_name ItemSlot
extends Button
## Một ô vuông có hình món đồ: dùng trong lưới túi đồ, bảng trang bị, vòng chọn. Góc dưới phải là số lượng,
## góc trên trái là dấu của món đang mặc hoặc đang lắp. Ô chỉ hiện, việc bấm vào làm gì do nơi dùng nối.

const SIZE := 72.0
const ICON_SIZE := 48.0
const MARK := "●"
## Món đang không dùng được thì hình xỉn đi.
const DULL := Color(0.42, 0.42, 0.46, 0.8)

var _icon := TextureRect.new()
var _number := Label.new()
var _mark := Label.new()


func _init() -> void:
	custom_minimum_size = Vector2.ONE * SIZE
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.position = Vector2.ONE * (SIZE - ICON_SIZE) * 0.5
	_icon.size = Vector2.ONE * ICON_SIZE
	add_child(_icon)
	for label: Label in [_number, _mark]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_color_override(&"font_color", Color(0.933, 0.902, 0.812))
		label.add_theme_color_override(&"font_outline_color", Color(0.122, 0.094, 0.114))
		label.add_theme_constant_override(&"outline_size", 8)
		label.size = Vector2(SIZE - 12.0, SIZE - 8.0)
		label.position = Vector2(6.0, 4.0)
		add_child(label)
	_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_number.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM


## number trống là không ghi gì; marked là đang mặc, đang lắp.
func show_item(texture: Texture2D, number := "", marked := false) -> void:
	_icon.texture = texture
	_number.text = number
	_mark.text = MARK if marked else ""


func set_usable(usable: bool) -> void:
	_icon.modulate = Color.WHITE if usable else DULL


## Để HUD tô sáng ô đang trỏ mà không cần focus.
func set_chosen(chosen: bool) -> void:
	if chosen:
		add_theme_stylebox_override(&"normal", get_theme_stylebox(&"focus"))
	else:
		remove_theme_stylebox_override(&"normal")
