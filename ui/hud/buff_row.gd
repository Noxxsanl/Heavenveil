class_name BuffRow
extends HBoxContainer
## Hàng hiệu ứng đang có trên người chơi: hình món đã dùng và số giây còn lại (docs/dac-ta/
## trang-bi-va-che-tao.md, mục 13). HUD gọi setup().

const ICON_SIZE := 32.0

var _effects: EffectsComponent
# Hiệu ứng → chữ số giây của nó
var _times: Dictionary[EffectsComponent.ActiveEffect, Label] = {}


func _process(_delta: float) -> void:
	for running: EffectsComponent.ActiveEffect in _times:
		_times[running].text = str(ceili(running.time_left))


func setup(effects: EffectsComponent) -> void:
	_effects = effects
	effects.changed.connect(_rebuild)
	_rebuild()


func _rebuild() -> void:
	_times.clear()
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	for running: EffectsComponent.ActiveEffect in _effects.active():
		var picture := TextureRect.new()
		picture.texture = running.source.icon
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.custom_minimum_size = Vector2.ONE * ICON_SIZE
		picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(picture)
		var time := Label.new()
		time.add_theme_constant_override(&"outline_size", 8)
		time.add_theme_color_override(&"font_outline_color", Color(0.122, 0.094, 0.114))
		add_child(time)
		_times[running] = time
