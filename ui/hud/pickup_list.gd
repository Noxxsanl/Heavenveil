class_name PickupList
extends VBoxContainer
## Các món vừa nhặt, dưới số Linh Thạch: hình, tên, số lượng (docs/dac-ta/trang-bi-va-che-tao.md, mục 10).
## Nhặt thêm món đang hiện thì cộng vào dòng của nó. Món nhận trong menu (luyện, mua) thì menu tự báo.

const MAX_LINES := 3
const HOLD_TIME := 2.5
const FADE_TIME := 0.5
const ICON_SIZE := 32.0
const OUTLINE := Color(0.122, 0.094, 0.114)

# Đang nói chuyện: đồ nhận được gom lại, nói xong mới hiện. ID → số lượng
var _is_waiting := false
var _waiting: Dictionary[StringName, int] = {}


## Một dòng đang hiện.
class Line:
	extends HBoxContainer
	var id: StringName
	var count := 0
	var label := Label.new()
	var tween: Tween


func _ready() -> void:
	EventBus.item_collected.connect(_on_item_collected)


## Gom đồ lại chưa hiện; HUD gọi khi bắt đầu và khi thôi nói chuyện.
func wait(on: bool) -> void:
	_is_waiting = on
	if on:
		return
	for id: StringName in _waiting:
		_show_item(id, _waiting[id])
	_waiting.clear()


func _on_item_collected(id: StringName, count: int) -> void:
	if _is_waiting:
		_waiting[id] = _waiting.get(id, 0) + count
	elif not get_tree().paused and is_visible_in_tree():
		_show_item(id, count)


func _show_item(id: StringName, count: int) -> void:
	var line := _line_of(id)
	if line == null:
		if get_child_count() >= MAX_LINES:
			_drop(get_child(0) as Line)
		line = _new_line(Database.get_data(id) as ItemData)
	line.count += count
	line.label.text = "%s ×%d" % [tr((Database.get_data(id) as ItemData).name), line.count]
	line.modulate.a = 1.0
	if line.tween != null:
		line.tween.kill()
	line.tween = line.create_tween()
	line.tween.tween_interval(HOLD_TIME)
	line.tween.tween_property(line, ^"modulate:a", 0.0, FADE_TIME)
	line.tween.tween_callback(_drop.bind(line))


func _line_of(id: StringName) -> Line:
	for line: Line in get_children():
		if line.id == id:
			return line
	return null


func _new_line(item: ItemData) -> Line:
	var line := Line.new()
	line.id = item.id
	line.alignment = BoxContainer.ALIGNMENT_END
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override(&"separation", 10)
	line.label.add_theme_constant_override(&"outline_size", 8)
	line.label.add_theme_color_override(&"font_outline_color", OUTLINE)
	line.add_child(line.label)
	var picture := TextureRect.new()
	picture.texture = item.icon
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.custom_minimum_size = Vector2.ONE * ICON_SIZE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(picture)
	add_child(line)
	return line


func _drop(line: Line) -> void:
	remove_child(line)
	line.queue_free()
