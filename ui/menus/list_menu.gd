class_name ListMenu
extends GameMenu
## Khung chung của các màn "danh sách bên trái, món đang xem ở giữa, việc làm với nó ở bên phải": rèn, luyện
## đan, mua bán, hồ lô, Vạn Thú Lục. Chọn một dòng rồi bấm thì con trỏ sang cột phải và danh sách khóa lại;
## nút quay lại lùi từng bước. Lớp kế thừa viết lại _list_entries(), _paint_row(), _show_entry() và _act().

var player: Player

# Món của từng dòng, và dòng đang xem; −1 là danh sách trống
var _entries: Array = []
var _index := -1
# Con trỏ đang ở cột phải
var _working := false
# Món đang xem vừa tự đổi sau một việc: cú bấm chuột kế tiếp vào nút là bấm theo đà, chưa tính
var _guarded := false
# Các phần của cột phải mà món đang xem cần tới; phần khác thì ẩn
var _offered: Array[Control] = []
# Nút việc chính đang làm việc gì
var _action_kind: StringName

@onready var _title: Label = %Title
@onready var _stones: Label = %Stones
@onready var _row_box: VBoxContainer = %Rows
@onready var _scroll: ScrollContainer = _row_box.get_parent()
@onready var _empty: Label = %Empty
@onready var _details: ItemDetails = %Details
@onready var _changes: GridContainer = %Changes
@onready var _options: VBoxContainer = %Options
@onready var _cost_title: Label = %CostTitle
@onready var _costs: GridContainer = %Costs
@onready var _action: Button = %Action
@onready var _message: Label = %Message
@onready var _back: Button = %Back


func _setup() -> void:
	_action.pressed.connect(_on_action_pressed)
	_action.focus_entered.connect(_on_work_focused.bind(_action))
	_back.pressed.connect(_go_back)


func open() -> void:
	_details.player = player
	_message.text = ""
	_entries = []
	_index = -1
	_working = false
	_guarded = false
	_fill()
	first_focus = _list_focus()
	super()


func show_title(text: String) -> void:
	_title.text = text


func _go_back() -> void:
	if not _working:
		close()
		return
	_leave_work()
	AudioManager.play_ui(UiSound.BACK)


# --- Lớp kế thừa viết lại ---


## Các món trong danh sách, theo thứ tự hiện.
func _list_entries() -> Array:
	return []


func _paint_row(_row: ItemRow, _shown: Variant) -> void:
	pass


## Điền cột giữa và cột phải cho món này. Cột phải đã được dọn trống trước đó.
func _show_entry(_shown: Variant) -> void:
	pass


## Bấm nút việc chính. Trả về câu báo vì sao không làm được; rỗng là đã làm xong.
func _act(_shown: Variant) -> String:
	return ""


## Câu hiện khi bấm vào món không có việc gì để làm.
func _why_nothing(_shown: Variant) -> String:
	return ""


## Danh sách trống thì ghi câu này.
func _empty_text() -> String:
	return tr("Chưa có gì ở đây.")


# --- Danh sách ---


func _current() -> Variant:
	return _entries[_index] if _index >= 0 else null


## Dựng lại danh sách theo trạng thái lúc này, đứng lại ở món đang xem; nó mất rồi thì ở dòng gần nhất.
func _fill() -> void:
	var shown: Variant = _current()
	_entries = _list_entries()
	var at := _entries.find(shown) if shown != null else -1
	_index = at if at >= 0 else mini(maxi(_index, 0), _entries.size() - 1)
	_clear(_row_box)
	for i: int in _entries.size():
		var row := ItemRow.new()
		_paint_row(row, _entries[i])
		row.focus_entered.connect(_on_row_focused.bind(i))
		row.pressed.connect(_on_row_pressed.bind(i))
		_row_box.add_child(row)
	# Gắn âm trước khi khóa: dòng đang khóa thì UiSound bỏ qua
	UiSound.attach(_row_box)
	_set_working(_working)
	_empty.text = _empty_text()
	_empty.visible = _entries.is_empty()
	_refresh()


## Viết lại số Linh Thạch và hai cột bên phải, không đụng tới danh sách.
func _refresh() -> void:
	_stones.text = tr("Linh Thạch: %s") % StatText.number(GameState.linh_thach)
	_clear(_changes)
	_clear(_costs)
	_offered.clear()
	if _index < 0:
		_details.show_empty("", "")
	else:
		_show_entry(_current())
	# Không ẩn rồi hiện lại: nút đang có con trỏ mà bị ẩn là mất con trỏ
	for part: Control in _options.get_children() + [_cost_title, _action]:
		part.visible = _offered.has(part)
	if _index >= 0:
		# Dòng ở cuối danh sách ngang tầm nút Trở lại, không chỉ rõ thì → rơi vào đó
		var row := _list_focus()
		var target := _work_focus()
		row.focus_neighbor_right = row.get_path_to(target if target != null else row)


func _list_focus() -> Control:
	return _back if _index < 0 else _row_box.get_child(_index) as Control


func _on_row_focused(index: int) -> void:
	_message.text = ""
	_guarded = false
	if index != _index:
		_index = index
		_refresh()


func _on_row_pressed(index: int) -> void:
	# Danh sách đang khóa mà bấm thẳng vào một dòng thì vẫn là đổi sang dòng đó
	_on_row_focused(index)
	var target := _work_focus()
	if target == null:
		if _working:
			# Nút đang có con trỏ vừa bị ẩn đi
			_leave_work()
		_message.text = _why_nothing(_current())
		AudioManager.play_ui.call_deferred(UiSound.REFUSED)
		return
	_set_working(true)
	target.grab_focus()


## Chỗ đặt con trỏ khi sang cột phải: lựa chọn đầu tiên, không có thì nút việc chính.
func _work_focus() -> Control:
	for option: Control in _options.get_children():
		if option.visible:
			return option.get_child(1) as Control
	return _action if _action.visible else null


func _set_working(on: bool) -> void:
	_working = on
	for row: ItemRow in _row_box.get_children():
		row.set_locked(on)


func _leave_work() -> void:
	_set_working(false)
	_list_focus().grab_focus()
	_scroll_to_row()


## Dòng vừa dựng lại chưa được xếp chỗ, nên lúc nhận focus danh sách cuộn về đầu. Đợi xếp xong rồi cuộn lại.
func _scroll_to_row() -> void:
	for i: int in 2:
		await get_tree().process_frame
	if visible and _index >= 0:
		_scroll.ensure_control_visible(_row_box.get_child(_index) as Control)


## Đi sang cột phải bằng nút hướng cũng là bắt đầu làm, như bấm vào dòng. Rê chuột sang thì chưa: chuột còn
## phải rê về chọn dòng khác được.
func _on_work_focused(control: BaseButton) -> void:
	if not control.is_hovered():
		_guarded = false
		_set_working(true)


func _on_action_pressed() -> void:
	if _guarded:
		_guarded = false
		_message.text = tr("Món đang xem vừa đổi. Bấm lần nữa để làm.")
		return
	var refusal := _act(_current())
	if refusal != "":
		_message.text = refusal
		AudioManager.play_ui.call_deferred(UiSound.REFUSED)
		return
	_rebuild()


## Vừa làm xong một việc: dựng lại tất cả. Món đó còn và nút vẫn là việc đó thì con trỏ ở nguyên để làm tiếp.
## Không thì về danh sách, để bấm liền tay không lỡ làm sang việc khác.
func _rebuild() -> void:
	var before: Variant = _current()
	var kind := _action_kind
	_fill()
	if _index >= 0 and _entries.find(before) == _index and _action.visible and _action_kind == kind:
		return
	var said := _message.text
	_leave_work()
	_message.text = said
	_guarded = true


# --- Cột phải ---


## Thêm một dòng lựa chọn (chất lượng, số lượng) vào cột phải; ẩn cho tới khi _show_entry() cho hiện.
func _add_option(title: String) -> ChoiceButton:
	var line := VBoxContainer.new()
	line.add_theme_constant_override(&"separation", 2)
	var label := Label.new()
	label.text = title
	label.theme_type_variation = &"NoteLabel"
	line.add_child(label)
	var choice := ChoiceButton.new()
	choice.focus_entered.connect(_on_work_focused.bind(choice))
	line.add_child(choice)
	line.hide()
	_options.add_child(line)
	return choice


## Cho chọn số lượng từ 1 tới most.
func _offer_amount(choice: ChoiceButton, most: int, current: int) -> void:
	var values: Array = range(1, most + 1)
	var names: Array[String] = []
	for value: int in values:
		names.append(str(value))
	choice.runs_on_hold = true
	_offer_choice(choice, values, names, current)


func _offer_choice(choice: ChoiceButton, values: Array, names: Array[String], current: Variant) -> void:
	choice.setup(values, names, current)
	_offered.append(choice.get_parent())


## kind: tên của việc này, khi một món có thể có hai việc khác nhau.
func _offer_action(text: String, kind: StringName = &"") -> void:
	_action.text = text
	_action_kind = kind
	_offered.append(_action)


## Nguyên liệu dạng "có / cần"; dòng nào thiếu thì tô đỏ và có dấu "!".
func _show_cost(cost: CraftCost, title: String) -> void:
	_cost_title.text = title
	_offered.append(_cost_title)
	for id: StringName in cost.inputs:
		_add_cost(tr((Database.get_data(id) as ItemData).name), GameState.spare_count_of(id), cost.inputs[id])
	if cost.linh_thach > 0:
		_add_cost(tr("Linh Thạch"), GameState.linh_thach, cost.linh_thach)


func _add_cost(title: String, owned: int, needed: int) -> void:
	var lacks := owned < needed
	_add_line(_costs, title, "%s%s / %s" % [
			"! " if lacks else "", StatText.number(owned), StatText.number(needed)],
			StatText.DOWN_COLOR if lacks else Color.TRANSPARENT)


## Một dòng "tên: trước → sau".
func _add_change(title: String, from: String, to: String) -> void:
	if from == to:
		_add_line(_changes, title, to)
	else:
		_add_line(_changes, title, "%s → %s ↑" % [from, to], StatText.UP_COLOR)


func _add_line(grid: GridContainer, title: String, text: String, color := Color.TRANSPARENT) -> void:
	var title_label := Label.new()
	title_label.text = title
	title_label.theme_type_variation = &"NoteLabel"
	grid.add_child(title_label)
	var value := Label.new()
	value.text = text
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if color.a > 0.0:
		value.add_theme_color_override(&"font_color", color)
	grid.add_child(value)


## Câu báo còn thiếu những gì; rỗng là đủ.
static func lacking(cost: CraftCost) -> String:
	var parts: PackedStringArray = []
	for id: StringName in cost.inputs:
		var short := cost.inputs[id] - GameState.spare_count_of(id)
		if short > 0:
			var item := Database.get_data(id) as ItemData
			parts.append("%s ×%d" % [TranslationServer.translate(item.name), short])
	if GameState.linh_thach < cost.linh_thach:
		parts.append(TranslationServer.translate("%s Linh Thạch")
				% StatText.number(cost.linh_thach - GameState.linh_thach))
	if parts.is_empty():
		return ""
	return TranslationServer.translate("Còn thiếu: %s") % ", ".join(parts)


## Đủ cho mấy lần như vậy; ít nhất là 1 để màn vẫn hiện được giá, nhiều nhất là craft_batch_max.
static func affordable_times(cost: CraftCost) -> int:
	var most := GameState.BALANCE.craft_batch_max
	for id: StringName in cost.inputs:
		most = mini(most, floori(float(GameState.spare_count_of(id)) / cost.inputs[id]))
	if cost.linh_thach > 0:
		most = mini(most, floori(float(GameState.linh_thach) / cost.linh_thach))
	return maxi(most, 1)


func _clear(box: Container) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()
