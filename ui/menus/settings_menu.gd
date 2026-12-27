class_name SettingsMenu
extends GameMenu
## Màn Cài đặt (docs/dac-ta/luu-game-va-cai-dat.md, mục 7): âm lượng, đồ họa, trợ năng, và lối vào màn
## Đổi phím. Mọi thay đổi có hiệu lực và được ghi ngay.

const VOLUME_STEP := 5
const LABEL_WIDTH := 330.0
const CONTROL_WIDTH := 420.0
const NUMBER_WIDTH := 72.0

# Dòng giải thích của từng ô, hiện ở dưới khi con trỏ đứng ở ô đó
var _notes: Dictionary[Control, String] = {}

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
	_add_choice("gameplay", "screen_shake", tr("Rung màn hình"), [true, false], [tr("Bật"), tr("Tắt")],
			tr("Tắt nếu màn hình rung làm bạn khó chịu."))
	_add_choice("gameplay", "heavy_attack_button", tr("Đòn nặng ở nút riêng"), [true, false],
			[tr("Bật"), tr("Tắt")], tr("Bật thì giữ nút Đòn nặng để tụ lực, không phải giữ nút Đánh."))
	_add_choice("gameplay", "radial_toggle", tr("Vòng chọn"), [false, true],
			[tr("Giữ nút"), tr("Nhấn nút")],
			tr("Nhấn nút: nhấn Pháp là mở vòng, nhấn lần nữa là dùng món đang trỏ, không phải giữ nút."))
	_keys.pressed.connect(open_child.bind(_key_menu))
	_back.pressed.connect(close)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	first_focus = _notes.keys()[0]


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
	_add_row(_game_rows, title, button, note)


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
