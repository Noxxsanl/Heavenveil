class_name SettingsMenu
extends GameMenu
## Màn Cài đặt (docs/dac-ta/luu-game-va-cai-dat.md, mục 7): cột trái là âm thanh, hình ảnh; cột phải là độ khó,
## trợ năng; cuối cùng là lối vào màn Đổi phím. Mọi thay đổi có hiệu lực và được ghi ngay. Độ khó là của nhân
## vật, nằm trong ô lưu, nên chỉ hiện khi đang chơi trong main.tscn.

const VOLUME_STEP := 5
const LABEL_WIDTH := 300.0
const CONTROL_WIDTH := 360.0
const NUMBER_WIDTH := 72.0

# Dòng giải thích của từng ô, hiện ở dưới khi con trỏ đứng ở ô đó. Thứ tự là thứ tự con trỏ đi
var _notes: Dictionary[Control, String] = {}
var _difficulty: ChoiceButton

@onready var _sound_rows: VBoxContainer = %SoundRows
@onready var _game_rows: VBoxContainer = %GameRows
@onready var _note: Label = %Note
@onready var _keys: Button = %Keys
@onready var _back: Button = %Back
@onready var _key_menu: KeyBindMenu = %KeyBindMenu


func _setup() -> void:
	_add_volume("master", tr("Âm lượng chung"))
	_add_volume("music", tr("Nhạc"))
	_add_volume("sfx", tr("Hiệu ứng"))
	_add_volume("ambient", tr("Môi trường"))
	_add_volume("ui", tr("Giao diện"))
	_add_choice("video", "preset", tr("Đồ họa"), ["thap", "chuan"], [tr("Thấp"), tr("Chuẩn")],
			tr("Máy chạy giật thì chọn Thấp."))
	_add_choice("video", "window_mode", tr("Cửa sổ"), ["fullscreen", "windowed"],
			[tr("Toàn màn hình"), tr("Cửa sổ")], "")
	_add_switch("video", "vsync", tr("Đồng bộ dọc"), tr("Tắt thì điều khiển nhạy hơn một chút, nhưng hình có thể bị xé."))
	_add_switch("video", "show_fps", tr("Hiện FPS"), "")
	_add_difficulty()
	var speeds: Array = Settings.CHOICES["game_speed"]
	var speed_names: Array[String] = []
	for speed: int in speeds:
		speed_names.append("%d%%" % speed)
	_add_choice("gameplay", "game_speed", tr("Tốc độ game"), speeds, speed_names,
			tr("Chậm lại thì có nhiều thời gian nhìn đòn của địch hơn."))
	_add_switch("gameplay", "screen_shake", tr("Rung màn hình"), tr("Tắt nếu màn hình rung làm bạn khó chịu."))
	_add_switch("gameplay", "controller_rumble", tr("Rung tay cầm"), "")
	_add_switch("gameplay", "button_prompts", tr("Gợi ý nút"),
			tr("Tắt thì ẩn bảng gợi ý ở mép phải và tên phím trên các ô ở góc màn hình."))
	_add_switch("gameplay", "heavy_attack_button", tr("Đòn nặng ở nút riêng"),
			tr("Bật thì giữ nút Đòn nặng để tụ lực, không phải giữ nút Đánh."))
	_add_switch("gameplay", "art_2_button", tr("Chiêu 2 ở nút riêng"),
			tr("Bật thì nhấn nút Chiêu 2 để ra Bí Kỹ thứ hai của vũ khí, không phải giữ nút Bí Kỹ."))
	_add_choice("gameplay", "radial_toggle", tr("Vòng chọn"), [false, true],
			[tr("Giữ nút"), tr("Nhấn nút")],
			tr("Nhấn nút: nhấn Pháp là mở vòng, nhấn lần nữa là dùng món đang trỏ, không phải giữ nút."))
	_keys.pressed.connect(open_child.bind(_key_menu))
	_back.pressed.connect(close)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	first_focus = _notes.keys()[0]


func open() -> void:
	var playing := SceneManager.in_main()
	(_difficulty.get_parent() as Control).visible = playing
	if playing:
		_difficulty.show_value(GameState.difficulty)
		_notes[_difficulty] = StatText.difficulty_note(GameState.difficulty)
	_link_rows()
	super()


func _exit_tree() -> void:
	get_viewport().gui_focus_changed.disconnect(_on_focus_changed)


func is_key_menu_open() -> bool:
	return _key_menu.visible


func _add_volume(key: String, title: String) -> void:
	var slider := HSlider.new()
	slider.max_value = 100
	slider.step = VOLUME_STEP
	slider.value = Settings.value("audio", key)
	slider.custom_minimum_size.x = CONTROL_WIDTH - NUMBER_WIDTH
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var number := Label.new()
	number.text = "%d" % slider.value
	number.custom_minimum_size.x = NUMBER_WIDTH
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	slider.value_changed.connect(func(value: float) -> void:
		number.text = "%d" % value
		Settings.change("audio", key, int(value))
		# Kéo thanh nào cũng nghe được mức mới
		AudioManager.play_ui(UiSound.MOVE))
	var row := _add_row(_sound_rows, title, slider, "")
	row.add_child(number)


func _add_choice(
		section: String, key: String, title: String, values: Array, names: Array[String], note: String
) -> void:
	var button := ChoiceButton.new()
	button.custom_minimum_size.x = CONTROL_WIDTH
	button.setup(values, names, Settings.value(section, key))
	button.chosen.connect(func(value: Variant) -> void: Settings.change(section, key, value))
	_add_row(_sound_rows if section == "video" else _game_rows, title, button, note)


func _add_switch(section: String, key: String, title: String, note: String) -> void:
	_add_choice(section, key, title, [true, false], [tr("Bật"), tr("Tắt")], note)


func _add_difficulty() -> void:
	_difficulty = ChoiceButton.new()
	_difficulty.custom_minimum_size.x = CONTROL_WIDTH
	_difficulty.setup(StatNames.DIFFICULTIES, StatText.difficulty_names(), GameState.difficulty)
	_difficulty.chosen.connect(func(id: StringName) -> void:
		GameState.set_difficulty(id)
		_notes[_difficulty] = StatText.difficulty_note(id)
		_note.text = _notes[_difficulty])
	_add_row(_game_rows, tr("Độ khó"), _difficulty, "")


## Trái phải là để đổi giá trị, nên con trỏ đi lên xuống hết cột trái thì sang cột phải, rồi tới hàng nút dưới.
func _link_rows() -> void:
	var cells: Array[Control] = []
	for control: Control in _notes:
		if (control.get_parent() as Control).visible:
			cells.append(control)
	cells.append(_keys)
	for i: int in cells.size():
		cells[i].focus_neighbor_top = cells[i].get_path_to(cells[maxi(i - 1, 0)])
		if i < cells.size() - 1:
			cells[i].focus_neighbor_bottom = cells[i].get_path_to(cells[i + 1])
	_back.focus_neighbor_top = _back.get_path_to(cells[-2])


func _add_row(parent: VBoxContainer, title: String, control: Control, note: String) -> HBoxContainer:
	var label := Label.new()
	label.text = title
	label.custom_minimum_size.x = LABEL_WIDTH
	var row := HBoxContainer.new()
	row.add_child(label)
	row.add_child(control)
	parent.add_child(row)
	_notes[control] = note
	return row


func _on_focus_changed(control: Control) -> void:
	_note.text = _notes.get(control, "")
