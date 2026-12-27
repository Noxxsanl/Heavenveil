class_name StarRing
extends Control
## Vòng tinh bàn của Tinh Đồ: tám thuộc tính là tám ngôi sao xếp vòng tròn theo chiều kim đồng hồ, bắt đầu
## từ đỉnh. Chỉ để nhìn, và để chuột bấm chọn; việc cộng điểm nằm ở các dòng AttributeRow. Màn hình hẹp
## (4:3, 16:10) thì đĩa thu lại cho vừa chỗ còn trống cạnh bảng.

## Người chơi bấm chuột vào ngôi sao này.
signal picked(attribute: StringName)

const DISC := preload("res://art/ui/tinh_ban.png")
## Cạnh của đĩa khi đủ chỗ: ảnh phóng 2 lần.
const DISC_SIZE := 800.0
## Bán kính vòng sao so với cạnh đĩa; theo STAR_RADIUS trong tools/art/build_star_chart.gd.
const RADIUS_PART := 270.0 / DISC_SIZE
## Vòng sao nhỏ hơn mức này thì dùng icon nhỏ, để chữ của sao trên không đè sao dưới.
const SMALL_RADIUS := 190.0
const ICON_SIZE := 64.0
const SMALL_ICON_SIZE := 48.0
const PICK_RADIUS := 58.0
## Khung tám cạnh quanh sao đang chọn, tính từ mép icon.
const FRAME_GAP := 16.0
const FRAME_WIDTH := 4.0
## Chân của dòng tên và dòng điểm, tính từ mép dưới icon.
const NAME_OFFSET := 36.0
const POINTS_OFFSET := 63.0
const OUTLINE := 8
const TEXT_COLOR := Color(0.933, 0.902, 0.812)
const CHOSEN_COLOR := Color(1.0, 0.878, 0.627)
const RAISED_COLOR := Color(0.969, 0.643, 0.29)
const OUTLINE_COLOR := Color(0.122, 0.094, 0.114)

var _from: Dictionary[StringName, int] = {}
var _to: Dictionary[StringName, int] = {}
var _chosen: StringName = &""


func _draw() -> void:
	var side := Vector2.ONE * disc_size()
	draw_texture_rect(DISC, Rect2((size - side) * 0.5, side), false)
	if _to.is_empty():
		return
	var icon := SMALL_ICON_SIZE if radius() < SMALL_RADIUS else ICON_SIZE
	for attribute: StringName in StatNames.ATTRIBUTES:
		var at := star_position(attribute)
		draw_texture_rect(
				StatText.ICONS[attribute],
				Rect2(at - Vector2.ONE * icon * 0.5, Vector2.ONE * icon), false)
		if attribute == _chosen:
			_draw_frame(at, icon * 0.5 + FRAME_GAP)
		var raised := _to[attribute] != _from[attribute]
		var points := str(_to[attribute])
		if raised:
			points = "%d → %d" % [_from[attribute], _to[attribute]]
		var foot := at + Vector2.DOWN * icon * 0.5
		_draw_text(foot + Vector2.DOWN * NAME_OFFSET, tr(StatText.ATTRIBUTES[attribute]),
				CHOSEN_COLOR if attribute == _chosen else TEXT_COLOR)
		_draw_text(foot + Vector2.DOWN * POINTS_OFFSET, points, RAISED_COLOR if raised else TEXT_COLOR)


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	for attribute: StringName in StatNames.ATTRIBUTES:
		if click.position.distance_to(star_position(attribute)) <= minf(PICK_RADIUS, radius() * 0.38):
			accept_event()
			picked.emit(attribute)
			return


func disc_size() -> float:
	return minf(minf(size.x, size.y), DISC_SIZE)


func radius() -> float:
	return disc_size() * RADIUS_PART


func star_position(attribute: StringName) -> Vector2:
	var turn := TAU * StatNames.ATTRIBUTES.find(attribute) / StatNames.ATTRIBUTES.size()
	return size * 0.5 + Vector2.UP.rotated(turn) * radius()


## from là điểm đang có, to là điểm sau khi xác nhận.
func show_points(from: Dictionary[StringName, int], to: Dictionary[StringName, int]) -> void:
	_from = from.duplicate()
	_to = to.duplicate()
	queue_redraw()


func choose(attribute: StringName) -> void:
	_chosen = attribute
	queue_redraw()


func _draw_frame(at: Vector2, frame_radius: float) -> void:
	var corners := PackedVector2Array()
	for i: int in 9:
		corners.append(at + Vector2.UP.rotated(TAU * (i + 0.5) / 8.0) * frame_radius)
	draw_polyline(corners, CHOSEN_COLOR, FRAME_WIDTH)


## Một dòng chữ có viền tối, giữa dòng nằm ở at.
func _draw_text(at: Vector2, text: String, color: Color) -> void:
	var font := get_theme_font(&"font", &"Label")
	var font_size := get_theme_font_size(&"font_size", &"Label")
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var start := (at - Vector2(width * 0.5, 0.0)).round()
	draw_string_outline(font, start, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, OUTLINE, OUTLINE_COLOR)
	draw_string(font, start, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
