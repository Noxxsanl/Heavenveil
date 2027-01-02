class_name StatusGauges
extends Control
## Các thanh tích hiệu ứng trạng thái (docs/dac-ta/chien-dau.md, mục 16): mỗi hiệu ứng một biểu tượng và một
## vạch màu. Đang tích thì mờ, vạch dài dần; phát tác thì biểu tượng nảy lên, vạch sáng và cạn theo giờ còn lại.
## Dùng trên đầu kẻ địch, cạnh thanh boss, và ở góc trái HUD. Nơi đặt gọi setup().

const BACK_COLOR := Color(0.122, 0.094, 0.114, 0.85)
const OUTLINE := 8
## Viền tối quanh vạch, và khoảng cách từ biểu tượng tới vạch, tới chữ.
const BORDER := 2.0
const SPACE := 4.0
## Đang tích thì mờ chừng này.
const WAITING_ALPHA := 0.7
## Vừa phát tác thì biểu tượng to thêm chừng này phần rồi về cỡ cũ. Hiệu ứng xảy ra rồi hết ngay thì chỉ hiện
## trong chừng này giây.
const POP_TIME := 0.8
const POP_GROWTH := 0.5

@export var icon_size := 16.0
@export var bar_size := Vector2(30.0, 8.0)
@export var gap := 8.0
## Xếp từ trên xuống, mỗi hiệu ứng một dòng, có ghi tên lúc phát tác; không thì xếp thành một hàng ngang.
@export var stacked := false
## Hàng ngang nằm giữa chỗ của nó.
@export var centered := false

var _statuses: StatusEffectComponent
# Hiệu ứng vừa phát tác → còn nảy bao lâu
var _pops: Dictionary[StatusData, float] = {}


func _ready() -> void:
	visible = false


func _process(delta: float) -> void:
	for status: StatusData in _pops.keys():
		_pops[status] -= delta
		if _pops[status] <= 0.0:
			_pops.erase(status)
	var count := shown().size()
	visible = count > 0
	if count > 0:
		var cell := Vector2(icon_size + SPACE + bar_size.x, icon_size)
		if stacked:
			custom_minimum_size = Vector2(cell.x, count * (cell.y + gap) - gap)
		else:
			custom_minimum_size = Vector2(count * (cell.x + gap) - gap, cell.y)
		queue_redraw()


func _draw() -> void:
	var step := Vector2(0.0, icon_size + gap) if stacked else Vector2(icon_size + SPACE + bar_size.x + gap, 0.0)
	var at := Vector2.ZERO
	if centered:
		at.x = roundf((size.x - custom_minimum_size.x) * 0.5)
	for status: StatusData in shown():
		_draw_gauge(status, at)
		at += step


## Vẽ thanh của nhân vật này; null là thôi.
func setup(statuses: StatusEffectComponent) -> void:
	if is_instance_valid(_statuses):
		_statuses.status_triggered.disconnect(_on_status_triggered)
	_statuses = statuses
	_pops.clear()
	if statuses != null:
		statuses.status_triggered.connect(_on_status_triggered)


## Các hiệu ứng đang hiện: có thanh, hoặc vừa phát tác.
func shown() -> Array[StatusData]:
	var result: Array[StatusData] = []
	if is_instance_valid(_statuses):
		for gauge: StatusEffectComponent.Gauge in _statuses.gauges():
			result.append(gauge.status)
	for status: StatusData in _pops:
		if not result.has(status):
			result.append(status)
	return result


func _draw_gauge(status: StatusData, at: Vector2) -> void:
	var gauge := _statuses.gauge_of(status.id) if is_instance_valid(_statuses) else null
	# Không còn thanh mà vẫn hiện là hiệu ứng vừa xảy ra rồi hết ngay
	var active := gauge == null or gauge.is_active()
	var alpha := 1.0 if active else WAITING_ALPHA
	var pop: float = _pops.get(status, 0.0) / POP_TIME
	var picture := Rect2(at, Vector2.ONE * icon_size).grow(icon_size * POP_GROWTH * 0.5 * pop)
	draw_texture_rect(status.icon, picture, false, Color(1.0, 1.0, 1.0, alpha))
	var bar := Rect2(at + Vector2(icon_size + SPACE, (icon_size - bar_size.y) * 0.5), bar_size)
	draw_rect(bar, BACK_COLOR)
	var inside := bar.grow(-BORDER)
	inside.size.x *= 0.0 if gauge == null else gauge.part()
	draw_rect(inside, Color(status.color, alpha))
	if stacked and active:
		var font := get_theme_default_font()
		var font_size := get_theme_default_font_size()
		var line := Vector2(
				bar.end.x + SPACE * 2.0, at.y + (icon_size + font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5)
		draw_string_outline(font, line, tr(status.name), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, OUTLINE, BACK_COLOR)
		draw_string(font, line, tr(status.name), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)


func _on_status_triggered(status: StatusData) -> void:
	_pops[status] = POP_TIME
