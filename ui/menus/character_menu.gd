class_name CharacterMenu
extends GameMenu
## Màn tạo nhân vật (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 1 và 2): xuất thân → tín vật → bộ màu →
## tên → xem lại, kèm chọn độ khó. Bước nào cũng lùi được, ở bước đầu thì là hủy. Đi hết mới ghi vào GameState.

## Đã tạo xong nhân vật trong GameState; màn hình chính đưa vào cảnh chơi.
signal created

enum Step { ORIGIN, KEEPSAKE, LOOK, NAME, REVIEW }

const TITLES: Array[String] = ["Xuất thân", "Tín vật", "Ngoại hình", "Tên", "Xem lại"]
## Tín vật để chọn (docs/thiet-ke.md), và những cái đã có tác dụng trong bản này.
const KEEPSAKES: Array[StringName] = [
	&"key_linh_qua_tu", &"tsm_huyet_ngoc", &"con_tui_linh_thach", &"key_lenh_bai_tan_tu", &"key_chia_da_co",
]
const WORKING_KEEPSAKES: Array[StringName] = [
	&"key_linh_qua_tu", &"tsm_huyet_ngoc", &"con_tui_linh_thach",
]
## Tên để chọn khi dùng tay cầm, hoặc khi bộ gõ tiếng Việt trục trặc.
const NAMES: Array[String] = [
	"Vô Danh", "Lý Thanh Vân", "Trần Tiểu Vũ", "Hàn Mặc", "Cố Dạ Vũ", "Diệp Vô Ưu", "Mộ Dung Tuyết",
]

var _step := Step.ORIGIN
var _origin: OriginData
var _keepsake: ItemData
var _palette: PaletteData
var _difficulty := GameState.DEFAULT_DIFFICULTY
# Nút của từng lựa chọn, để lùi lại thì focus về đúng cái đã chọn
var _buttons: Dictionary[Resource, Button] = {}

@onready var _title: Label = %Title
@onready var _pages: Array[Control] = [%OriginPage, %KeepsakePage, %LookPage, %NamePage, %ReviewPage]
@onready var _origins: GridContainer = %Origins
@onready var _origin_note: Label = %OriginNote
@onready var _attributes: GridContainer = %Attributes
@onready var _derived: GridContainer = %Derived
@onready var _gear: Label = %Gear
@onready var _keepsakes: VBoxContainer = %Keepsakes
@onready var _keepsake_note: Label = %KeepsakeNote
@onready var _palettes: GridContainer = %Palettes
@onready var _name_edit: LineEdit = %NameEdit
@onready var _suggestion: ChoiceButton = %Suggestion
@onready var _name_done: Button = %NameDone
@onready var _review: GridContainer = %Review
@onready var _difficulty_choice: ChoiceButton = %Difficulty
@onready var _difficulty_note: Label = %DifficultyNote
@onready var _start: Button = %Start
@onready var _back: Button = %Back
@onready var _stage: ModelStage = %Stage


func _setup() -> void:
	for id: StringName in Database.ids("org_"):
		var origin := Database.get_data(id) as OriginData
		_add_choice(_origins, origin, origin.name, _show_origin, _pick_origin)
	for id: StringName in KEEPSAKES:
		var item := Database.get_data(id) as ItemData
		_add_choice(_keepsakes, item, item.name, _show_keepsake, _pick_keepsake)
	for palette: PaletteData in _sorted_palettes():
		_add_choice(_palettes, palette, palette.name, _stage.show_palette, _pick_palette)
	_name_edit.max_length = GameState.NAME_MAX
	_name_edit.placeholder_text = GameState.DEFAULT_NAME
	_name_edit.text_submitted.connect(func(_text: String) -> void: _go_to(Step.REVIEW))
	_name_edit.text_changed.connect(_offer_names)
	_name_edit.gui_input.connect(_on_name_input)
	_suggestion.chosen.connect(func(suggested: String) -> void: _name_edit.text = suggested)
	_name_done.pressed.connect(_go_to.bind(Step.REVIEW))
	_difficulty_choice.chosen.connect(_pick_difficulty)
	_start.pressed.connect(_create)
	_back.pressed.connect(_go_back)


## Mỗi lần mở là tạo lại từ đầu.
func open() -> void:
	_origin = Database.get_data(GameState.DEFAULT_ORIGIN) as OriginData
	_keepsake = Database.get_data(KEEPSAKES[0]) as ItemData
	_palette = Database.get_data(GameState.DEFAULT_PALETTE) as PaletteData
	_difficulty_choice.setup(StatNames.DIFFICULTIES, StatText.difficulty_names(), GameState.DEFAULT_DIFFICULTY)
	_pick_difficulty(GameState.DEFAULT_DIFFICULTY)
	_name_edit.text = ""
	_offer_names("")
	_stage.show_palette(_palette)
	super()
	_go_to(Step.ORIGIN)


func _go_back() -> void:
	if _step == Step.ORIGIN:
		close()
		return
	# Đang xem thử màu khác mà lùi thì trả về màu đã chọn
	_stage.show_palette(_palette)
	AudioManager.play_ui(UiSound.BACK)
	_go_to(_step - 1)


func _go_to(step: Step) -> void:
	_step = step
	_title.text = "%s · %d/%d" % [tr(TITLES[step]), step + 1, TITLES.size()]
	for i: int in _pages.size():
		_pages[i].visible = i == step
	_back.text = tr("Hủy") if step == Step.ORIGIN else tr("Trở lại")
	match step:
		Step.ORIGIN:
			_focus_choice(_origin)
		Step.KEEPSAKE:
			_focus_choice(_keepsake)
		Step.LOOK:
			_focus_choice(_palette)
		Step.NAME:
			# Tay cầm không gõ được chữ, nên đứng sẵn ở tên gợi ý
			if Settings.with_pad:
				_suggestion.grab_focus()
			else:
				_name_edit.grab_focus()
				_name_edit.edit()
		Step.REVIEW:
			_show_review()
			_start.grab_focus()


func _create() -> void:
	GameState.start_new(_origin.id, _keepsake.id, _palette.id, _name_edit.text, _difficulty)
	close()
	created.emit()


## Một nút cho mỗi lựa chọn: đứng ở nút thì gọi show_it để xem trước, bấm thì gọi pick_it.
func _add_choice(parent: Container, data: Resource, text: String, show_it: Callable, pick_it: Callable) -> void:
	var button := Button.new()
	button.text = tr(text)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_entered.connect(show_it.bind(data))
	button.pressed.connect(pick_it.bind(data))
	parent.add_child(button)
	_buttons[data] = button


func _focus_choice(data: Resource) -> void:
	_buttons[data].grab_focus()


func _sorted_palettes() -> Array[PaletteData]:
	var result: Array[PaletteData] = []
	for id: StringName in Database.ids("pal_"):
		result.append(Database.get_data(id) as PaletteData)
	result.sort_custom(func(a: PaletteData, b: PaletteData) -> bool: return a.order < b.order)
	return result


func _pick_origin(origin: OriginData) -> void:
	_origin = origin
	_go_to(Step.KEEPSAKE)


func _pick_keepsake(item: ItemData) -> void:
	_keepsake = item
	_go_to(Step.LOOK)


func _pick_palette(palette: PaletteData) -> void:
	_palette = palette
	_go_to(Step.NAME)


func _pick_difficulty(id: StringName) -> void:
	_difficulty = id
	_difficulty_note.text = tr("%s Đổi lại được trong Cài đặt lúc đang chơi.") % StatText.difficulty_note(id)


## Tên vừa gõ đứng đầu các tên gợi ý, nên lỡ bấm sang tên khác thì vẫn quay lại được.
func _offer_names(typed: String) -> void:
	var names: Array[String] = NAMES.duplicate()
	if not typed.strip_edges().is_empty():
		names.push_front(typed)
	_suggestion.setup(names, names, names[0])


## Đang gõ thì ô tên giữ hết phím mũi tên; riêng mũi tên xuống thì cho đi tiếp.
func _on_name_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_down"):
		_name_edit.accept_event()
		_suggestion.grab_focus()


func _show_origin(origin: OriginData) -> void:
	var attributes := origin.attributes()
	_origin_note.text = tr(origin.description)
	_clear(_attributes)
	for attribute: StringName in attributes:
		var picture := TextureRect.new()
		picture.texture = StatText.ICONS[attribute]
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.custom_minimum_size = Vector2.ONE * AttributeRow.ICON_SIZE
		_attributes.add_child(picture)
		_add_pair(_attributes, StatText.ATTRIBUTES[attribute], str(attributes[attribute]))
	var stats := _starting_stats(origin)
	_clear(_derived)
	_add_pair(_derived, "Cấp", str(stats.level()))
	for stat: StringName in StatText.DERIVED:
		_add_pair(_derived, StatText.DERIVED[stat], StatText.decimal(stats.value(stat)))
	stats.free()
	var gear: PackedStringArray = []
	var carried: Array[StringName] = []
	for slot: StringName in StatNames.EQUIP_SLOTS:
		if origin.start_equipment.has(slot):
			carried.append(origin.start_equipment[slot])
	for id: StringName in carried + origin.start_spells:
		gear.append(tr((Database.get_data(id) as ItemData).name))
	_gear.text = tr("Mang theo: %s.") % ", ".join(gear)


## Chỉ số lúc bắt đầu, gồm cả đồ khởi đầu, như khi vào game.
func _starting_stats(origin: OriginData) -> StatsComponent:
	var stats := StatsComponent.new()
	stats.balance = GameState.BALANCE
	stats.setup(origin.attributes())
	for slot: StringName in origin.start_equipment:
		if Database.has_data(origin.start_equipment[slot]):
			var item := Database.get_data(origin.start_equipment[slot]) as ItemData
			stats.set_modifiers(StringName("equip:" + slot), item.equip_modifiers())
	return stats


func _show_keepsake(item: ItemData) -> void:
	var note := tr(item.description)
	if not WORKING_KEEPSAKES.has(item.id):
		note += "\n" + tr("Bản thử này chưa dùng được.")
	_keepsake_note.text = note


func _show_review() -> void:
	_clear(_review)
	_add_pair(_review, "Tên", GameState.clean_name(_name_edit.text))
	_add_pair(_review, "Xuất thân", tr(_origin.name))
	_add_pair(_review, "Tín vật", tr(_keepsake.name))
	_add_pair(_review, "Ngoại hình", tr(_palette.name))


func _add_pair(parent: Container, title: String, value: String) -> void:
	var left := Label.new()
	left.text = tr(title)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(left)
	var right := Label.new()
	right.text = value
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	parent.add_child(right)


func _clear(parent: Node) -> void:
	for child: Node in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
