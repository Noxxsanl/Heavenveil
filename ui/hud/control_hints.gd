class_name ControlHints
extends CanvasLayer
## Bảng gợi ý phím ở mép trái cho người chơi lần đầu. Làm một việc đủ USES lần thì dòng của nó mờ đi;
## làm hết thì cả bảng biến mất. Đã học ở cảnh trước thì cảnh sau không nhắc lại, tới khi thoát game. Tắt "Gợi ý
## nút" trong Cài đặt thì cả bảng ẩn đi.
## Khu dạy từng nút (Level.teaches_controls) thì không có bảng này: mỗi lúc một bài học, hiện lớn ở giữa dưới, làm
## đúng đủ số lần thì tắt (docs/dac-ta/mo-dau.md, mục 3).

const USES := 3
const FADE_TIME := 0.6
## Các dòng không ứng với một lần nhấn phím.
const MOVE := &"move"
const CHARGE := &"charge"
const PERFECT_DODGE := &"perfect_dodge"
const RADIAL := &"radial"
## Bài học ở Phù Quan Trạch, dùng nút Tương tác; khu đó tự bỏ bài khi nắp đã mở.
const LID := &"lid"
## Phải giữ phím đi bao lâu mới tính một lần, giây.
const MOVE_TIME := 0.5
const ROWS: Array[StringName] = [
	MOVE, &"attack", CHARGE, &"dodge", PERFECT_DODGE, &"art", &"cast", RADIAL, &"flask", &"swap_weapon",
	&"lock_on",
]
## Bài học → câu nhắc; %s là tên nút.
const LESSONS: Dictionary[StringName, String] = {
	MOVE: "%s: đi", &"interact": "%s: tương tác",
	&"attack": "%s: đánh. Bấm liền tay để ra cả chuỗi đòn",
	&"dodge": "%s: né. Lăn đi đúng lúc tên bay tới",
	&"flask": "%s: uống hồ lô, hồi Khí Huyết", LID: "%s: đẩy nắp quan tài",
}

@export var player: Player

# Số lần đã làm của từng dòng, giữ qua các cảnh
static var _done: Dictionary[StringName, int] = {}

var _labels: Dictionary[StringName, Label] = {}
var _move_time := 0.0
# Bài học đang hiện, rỗng là không có; còn phải làm mấy lần, 0 là đợi lời gọi khác
var _lesson: StringName = &""
var _lesson_left := 0
var _lesson_tween: Tween

@onready var _list: VBoxContainer = %List
@onready var _panel: Control = %Panel
@onready var _lesson_panel: Control = %LessonPanel
@onready var _lesson_text: Label = %LessonText


func _ready() -> void:
	if player == null:
		push_error("%s: chưa gán player" % get_path())
		return
	for row: StringName in ROWS:
		if row != &"swap_weapon" or _has_two_weapons():
			_add_row(row)
	_write()
	_show_panel()
	EventBus.equipment_changed.connect(_on_equipment_changed)
	EventBus.input_device_changed.connect(func(_with_pad: bool) -> void: _write())
	EventBus.settings_changed.connect(_on_settings_changed)
	EventBus.lesson_started.connect(teach)
	EventBus.area_entered.connect(_on_area_entered)
	if not player.is_node_ready():
		await player.ready
	player.machine.state_changed.connect(_on_state_changed)
	player.radial.opened.connect(_count.bind(RADIAL))
	player.hurtbox.perfect_dodged.connect(func(_info: DamageInfo) -> void: _count(PERFECT_DODGE))


func _physics_process(delta: float) -> void:
	if (not _labels.has(MOVE) and _lesson != MOVE) or player.move_direction().is_zero_approx():
		return
	_move_time += delta
	if _move_time >= MOVE_TIME:
		_move_time = 0.0
		_count(MOVE)


func _unhandled_input(event: InputEvent) -> void:
	for row: StringName in _labels.keys():
		if InputMap.has_action(row) and Settings.pressed(event, row):
			_count(row)
	# Đã thuộc từ trước thì bảng không còn dòng đó, nhưng bài học vẫn phải tính
	if not _labels.has(_lesson) and InputMap.has_action(_lesson) and Settings.pressed(event, _lesson):
		_learn(_lesson)


## Dạy nút này tới khi làm đúng times lần; 0 là tới khi có lời gọi khác. Rỗng là thôi dạy.
func teach(row: StringName, times: int) -> void:
	if row != &"" and not LESSONS.has(row):
		push_error("Không có bài học %s" % row)
		return
	if row == &"" and _lesson == &"":
		return
	_lesson = row
	_lesson_left = times
	_fade_lesson(row != &"")
	_write()


## Bài học đang hiện; rỗng là không có.
func current_lesson() -> StringName:
	return _lesson


## Quên những gì đã học, cho người chơi thử kế tiếp trên cùng máy.
static func forget() -> void:
	_done.clear()


## Đã học rồi thì không thêm nữa.
func _add_row(row: StringName) -> void:
	if _done.get(row, 0) >= USES or _labels.has(row):
		return
	var label := Label.new()
	_list.add_child(label)
	# Vào sau thì vẫn đứng đúng thứ tự của ROWS
	for next: StringName in ROWS.slice(ROWS.find(row) + 1):
		if _labels.has(next):
			_list.move_child(label, _labels[next].get_index())
			break
	_labels[row] = label


## Vừa mang thêm vũ khí thứ hai thì mới nhắc nút đổi.
func _on_equipment_changed() -> void:
	if _has_two_weapons():
		_add_row(&"swap_weapon")
		_write()
		_show_panel()


## Chưa mang vũ khí thứ hai thì chưa cần nhắc tới nút đổi.
func _has_two_weapons() -> bool:
	return GameState.equipped(GameState.other_weapon_slot()) != null


func _on_state_changed(_from: StringName, to: StringName) -> void:
	if to == &"Charge":
		_count(CHARGE)


func _learn(row: StringName) -> void:
	if row != _lesson or _lesson_left <= 0:
		return
	_lesson_left -= 1
	if _lesson_left == 0:
		teach(&"", 0)


func _fade_lesson(on: bool) -> void:
	if _lesson_tween != null:
		_lesson_tween.kill()
	if on:
		_show_panel()
	_lesson_tween = create_tween()
	_lesson_tween.tween_property(_lesson_panel, ^"modulate:a", 1.0 if on else 0.0, FADE_TIME)
	if not on:
		_lesson_tween.tween_callback(_lesson_panel.hide)


func _count(row: StringName) -> void:
	_learn(row)
	_done[row] = _done.get(row, 0) + 1
	if _done[row] < USES or not _labels.has(row):
		return
	var label := _labels[row]
	_labels.erase(row)
	var tween := create_tween()
	tween.tween_property(label, ^"modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(label.queue_free)
	if _labels.is_empty():
		tween.tween_callback(_show_panel)


func _on_settings_changed(_section: String, _key: String) -> void:
	_write()
	_show_panel()


## Sang khu không dạy từng nút thì bỏ bài học dở, bảng dài hiện lại.
func _on_area_entered(_area_id: StringName) -> void:
	if not _is_teaching():
		teach(&"", 0)
	_show_panel()


func _is_teaching() -> bool:
	return Level.active != null and Level.active.teaches_controls


func _show_panel() -> void:
	var wanted: bool = Settings.is_on("gameplay", "button_prompts")
	_panel.visible = wanted and not _labels.is_empty() and not _is_teaching()
	# Bài vừa học xong còn đang mờ dần thì để nó mờ cho hết
	_lesson_panel.visible = wanted and (_lesson != &"" or _lesson_panel.visible)


func _write() -> void:
	for row: StringName in _labels:
		_labels[row].text = _text_of(row)
	if _lesson != &"":
		_lesson_text.text = tr(LESSONS[_lesson]) % (
				_move_keys() if _lesson == MOVE else InputPrompt.name_of(&"interact" if _lesson == LID else _lesson))


func _move_keys() -> String:
	if Settings.with_pad:
		return tr("Cần trái")
	var keys: Array[String] = []
	for action: StringName in [&"move_up", &"move_left", &"move_down", &"move_right"]:
		keys.append(InputPrompt.name_of(action))
	return " ".join(keys)


func _text_of(row: StringName) -> String:
	match row:
		MOVE:
			return tr("%s: đi") % _move_keys()
		CHARGE:
			return tr("Giữ %s: tụ lực") % InputPrompt.name_of(player.charge_action())
		RADIAL:
			var way := tr("Nhấn %s: vòng chọn") if RadialSelector.by_press() else tr("Giữ %s: vòng chọn")
			return way % InputPrompt.name_of(&"cast")
		PERFECT_DODGE:
			return tr("Né sát lúc trúng đòn: Né Chuẩn")
	return "%s: %s" % [InputPrompt.name_of(row), InputPrompt.action_name(row)]
