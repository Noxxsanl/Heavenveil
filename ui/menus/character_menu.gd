class_name CharacterMenu
extends GameMenu
## Màn tạo nhân vật (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 1 và 2), tất cả trên một trang: trái là sáu
## xuất thân, giữa là nhân vật cùng ô tên và nút Bắt đầu, phải là chỉ số và các lựa chọn còn lại. Mọi thứ đã chọn
## sẵn nên bấm Bắt đầu lúc nào cũng được; bấm rồi mới ghi vào GameState.

## Đã tạo xong nhân vật trong GameState; màn hình chính đưa vào cảnh chơi.
signal created

## Tín vật để chọn. Lệnh Bài Tán Tu và Chìa Đá Cổ chưa có tác dụng nên chưa đưa ra (QĐ-048).
const KEEPSAKES: Array[StringName] = [&"key_linh_qua_tu", &"tsm_huyet_ngoc", &"con_tui_linh_thach"]
## Chiều cao của một nút xuất thân.
const ORIGIN_HEIGHT := 64.0
## Tên của hai dáng người, theo giới tính.
const GENDER_NAMES: Dictionary[StringName, String] = {&"nam": "Nam", &"nu": "Nữ"}
## Tên gợi ý: cho tay cầm, hoặc khi bộ gõ tiếng Việt trục trặc.
const NAMES: Dictionary[StringName, Array] = {
	&"nam": ["Lý Thanh Vân", "Hàn Mặc", "Trần Tiểu Vũ", "Cố Dạ Vũ", "Diệp Vô Ưu"],
	&"nu": ["Mộ Dung Tuyết", "Diệp Vô Ưu", "Cố Dạ Vũ", "Trần Tiểu Vũ"],
}

## Câu dẫn truyện trên đầu hình nhân vật; rỗng thì không có. Gán trước khi open().
var intro := ""

var _origin: OriginData
var _gender := GameState.GENDERS[0]
var _keepsake := KEEPSAKES[0]
var _palette: PaletteData
var _difficulty := GameState.DEFAULT_DIFFICULTY
# Tên người chơi tự gõ, và ô đang hiện tên gợi ý thứ mấy; -1 là chưa hiện cái nào
var _typed_name := ""
var _name_index := -1
var _origin_buttons: Dictionary[StringName, Button] = {}

@onready var _origins: VBoxContainer = %Origins
@onready var _gender_choice: ChoiceButton = %Gender
@onready var _palette_choice: ChoiceButton = %Palette
@onready var _keepsake_choice: ChoiceButton = %Keepsake
@onready var _keepsake_note: Label = %KeepsakeNote
@onready var _difficulty_choice: ChoiceButton = %Difficulty
@onready var _difficulty_note: Label = %DifficultyNote
@onready var _stage: ModelStage = %Stage
@onready var _intro: Label = %Intro
@onready var _name_edit: LineEdit = %NameEdit
@onready var _other_name: Button = %OtherName
@onready var _back: Button = %Back
@onready var _start: Button = %Start
@onready var _origin_name: Label = %OriginName
@onready var _origin_note: Label = %OriginNote
@onready var _attributes: GridContainer = %Attributes
@onready var _derived: GridContainer = %Derived
@onready var _gear: Label = %Gear


func _setup() -> void:
	var origins := ButtonGroup.new()
	for id: StringName in Database.ids("org_"):
		var origin := Database.get_data(id) as OriginData
		_add_origin(origin, origins)
	# Đi hết danh sách thì vòng lại, không lạc sang chỗ khác
	var first := _origins.get_child(0) as Button
	var last := _origins.get_child(-1) as Button
	first.focus_neighbor_top = first.get_path_to(last)
	last.focus_neighbor_bottom = last.get_path_to(first)
	_gender_choice.chosen.connect(_pick_gender)
	_palette_choice.chosen.connect(_pick_palette)
	_keepsake_choice.chosen.connect(_pick_keepsake)
	_difficulty_choice.chosen.connect(_pick_difficulty)
	_name_edit.max_length = GameState.NAME_MAX
	_name_edit.placeholder_text = GameState.DEFAULT_NAME
	_name_edit.focus_entered.connect(_on_name_focused)
	_name_edit.text_changed.connect(_on_name_typed)
	_name_edit.text_submitted.connect(func(_text: String) -> void: _start.grab_focus())
	_name_edit.gui_input.connect(_on_name_input)
	_other_name.pressed.connect(_show_next_name)
	_start.pressed.connect(_create)
	_back.pressed.connect(_go_back)


## Mỗi lần mở là tạo lại từ đầu.
func open() -> void:
	_intro.text = tr(intro)
	_intro.visible = intro != ""
	var palettes := _sorted_palettes()
	var palette_names: Array[String] = []
	for palette: PaletteData in palettes:
		palette_names.append(tr(palette.name))
	_palette = Database.get_data(GameState.DEFAULT_PALETTE) as PaletteData
	_palette_choice.setup(palettes, palette_names, _palette)
	var keepsake_names: Array[String] = []
	for id: StringName in KEEPSAKES:
		keepsake_names.append(tr((Database.get_data(id) as ItemData).name))
	_keepsake_choice.setup(KEEPSAKES, keepsake_names, KEEPSAKES[0])
	_pick_keepsake(KEEPSAKES[0])
	_difficulty_choice.setup(StatNames.DIFFICULTIES, StatText.difficulty_names(), GameState.DEFAULT_DIFFICULTY)
	_pick_difficulty(GameState.DEFAULT_DIFFICULTY)
	_name_edit.text = ""
	_on_name_typed("")
	_gender = GameState.GENDERS[0]
	var gender_names: Array[String] = []
	for gender: StringName in GameState.GENDERS:
		gender_names.append(tr(GENDER_NAMES[gender]))
	_gender_choice.setup(GameState.GENDERS, gender_names, _gender)
	_origin_buttons[GameState.DEFAULT_ORIGIN].set_pressed_no_signal(true)
	_pick_origin(Database.get_data(GameState.DEFAULT_ORIGIN) as OriginData)
	super()
	_origin_buttons[GameState.DEFAULT_ORIGIN].grab_focus()


func _create() -> void:
	GameState.start_new(_origin.id, _keepsake, _palette.id, _name_edit.text, _difficulty, _gender)
	close()
	created.emit()


## Một nút trong danh sách xuất thân: con trỏ đi tới, hoặc bấm chuột vào, là chọn luôn. Nhấn Enter, A hay → thì
## sang Bắt đầu.
func _add_origin(origin: OriginData, group: ButtonGroup) -> void:
	var button := Button.new()
	button.text = tr(origin.name)
	button.toggle_mode = true
	button.button_group = group
	button.custom_minimum_size.y = ORIGIN_HEIGHT
	_origins.add_child(button)
	_origin_buttons[origin.id] = button
	button.focus_neighbor_right = button.get_path_to(_start)
	button.focus_entered.connect(func() -> void: button.button_pressed = true)
	button.toggled.connect(func(on: bool) -> void:
		if on:
			_pick_origin(origin))
	button.gui_input.connect(func(event: InputEvent) -> void:
		if event.is_action_pressed(&"ui_accept"):
			button.accept_event()
			AudioManager.play_ui(UiSound.ACCEPT)
			_start.grab_focus())


func _sorted_palettes() -> Array[PaletteData]:
	var result: Array[PaletteData] = []
	for id: StringName in Database.ids("pal_"):
		result.append(Database.get_data(id) as PaletteData)
	result.sort_custom(func(a: PaletteData, b: PaletteData) -> bool: return a.order < b.order)
	return result


func _pick_origin(origin: OriginData) -> void:
	_origin = origin
	# Từ giữa màn hình quay lại danh sách thì về đúng xuất thân đang chọn, chứ không lỡ chọn cái nằm ngang hàng
	for control: Control in [_back, _name_edit]:
		control.focus_neighbor_left = control.get_path_to(_origin_buttons[origin.id])
	_stage.show_look(origin.id, _gender, _palette)
	_show_origin(origin)


func _pick_gender(gender: StringName) -> void:
	_gender = gender
	_name_index = -1 if _typed_name.is_empty() else 0
	_stage.show_look(_origin.id, _gender, _palette)


func _pick_palette(palette: PaletteData) -> void:
	_palette = palette
	_stage.show_look(_origin.id, _gender, _palette)


func _pick_keepsake(id: StringName) -> void:
	_keepsake = id
	_keepsake_note.text = tr((Database.get_data(id) as ItemData).description)


func _pick_difficulty(id: StringName) -> void:
	_difficulty = id
	_difficulty_note.text = tr("%s Đổi lại được trong Cài đặt lúc đang chơi.") % StatText.difficulty_note(id)


## Gõ bằng bàn phím thì gõ được ngay, chữ mới thay tên cũ. Tay cầm không gõ được chữ.
func _on_name_focused() -> void:
	if not Settings.with_pad:
		_name_edit.edit()
		_name_edit.select_all()


func _on_name_typed(text: String) -> void:
	_typed_name = text.strip_edges()
	_name_index = -1 if _typed_name.is_empty() else 0


## Đang gõ thì ô tên giữ hết phím mũi tên; riêng mũi tên xuống thì cho đi tiếp.
func _on_name_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_down"):
		_name_edit.accept_event()
		_start.grab_focus()


## Tên tự gõ đứng đầu vòng tên gợi ý, nên lỡ bấm sang tên khác thì bấm tiếp là quay lại được.
func _show_next_name() -> void:
	var names: Array = NAMES[_gender].duplicate()
	if not _typed_name.is_empty():
		names.push_front(_typed_name)
	_name_index = (_name_index + 1) % names.size()
	_name_edit.text = names[_name_index]


func _show_origin(origin: OriginData) -> void:
	var attributes := origin.attributes()
	_origin_name.text = tr(origin.name)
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
