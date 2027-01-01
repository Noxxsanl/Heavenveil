class_name ItemDetails
extends VBoxContainer
## Phần xem kỹ một món: hình, tên, loại, mô tả, các dòng số liệu. Dòng người chơi chưa đáp ứng thì tô đỏ và
## có dấu "!".

const ICON_SIZE := 64.0

var player: Player

var _icon := TextureRect.new()
var _name_label := Label.new()
var _kind := Label.new()
var _description := Label.new()
var _facts := GridContainer.new()


func _init() -> void:
	add_theme_constant_override(&"separation", 12)
	var head := HBoxContainer.new()
	head.add_theme_constant_override(&"separation", 16)
	add_child(head)
	_icon.custom_minimum_size = Vector2.ONE * ICON_SIZE
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	head.add_child(_icon)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_theme_constant_override(&"separation", 4)
	head.add_child(titles)
	_name_label.theme_type_variation = &"StrongLabel"
	titles.add_child(_name_label)
	_kind.theme_type_variation = &"NoteLabel"
	titles.add_child(_kind)
	for label: Label in [_name_label, _kind, _description]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_description)
	_facts.columns = 2
	_facts.add_theme_constant_override(&"h_separation", 16)
	_facts.add_theme_constant_override(&"v_separation", 6)
	add_child(_facts)


func show_item(item: ItemInstance) -> void:
	_show(item.data(), item, ItemText.title(item), item.grade)


## Món chưa có trong túi, hoặc loại đồ nói chung: phép, Bí Kỹ. quality: chất lượng của viên đan sắp luyện.
func show_data(data: ItemData, quality := 0) -> void:
	_show(data, null, tr(data.name), maxi(data.grade, quality))


## Thứ không phải món đồ, như một trang Vạn Thú Lục.
func show_facts(
		icon: Texture2D, title: String, note: String, description: String, facts: Array[ItemText.Fact]
) -> void:
	_icon.texture = icon
	_name_label.text = title
	_kind.text = note
	_describe(description)
	_list(facts)


## Ô trống: chỉ có một dòng chữ.
func show_empty(title: String, note: String, icon: Texture2D = null) -> void:
	_icon.texture = icon
	_name_label.text = title
	_kind.text = ""
	_describe(note)
	_clear()


func _show(data: ItemData, item: ItemInstance, title: String, grade: int) -> void:
	_icon.texture = data.icon
	_name_label.text = title
	_kind.text = ItemText.kind(data, grade)
	_describe(ItemText.description(data))
	_list(ItemText.facts(data, item, player, grade))


func _list(facts: Array[ItemText.Fact]) -> void:
	_clear()
	for fact: ItemText.Fact in facts:
		var name_label := Label.new()
		name_label.text = fact.title
		name_label.theme_type_variation = &"NoteLabel"
		_facts.add_child(name_label)
		var value := Label.new()
		value.text = "! " + fact.text if fact.bad else fact.text
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if fact.bad:
			value.theme_type_variation = &"StrongLabel"
		_facts.add_child(value)


func _describe(text: String) -> void:
	_description.text = text
	_description.visible = text != ""


func _clear() -> void:
	for child: Node in _facts.get_children():
		_facts.remove_child(child)
		child.queue_free()
