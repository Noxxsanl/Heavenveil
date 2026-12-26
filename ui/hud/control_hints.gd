class_name ControlHints
extends CanvasLayer
## Bảng gợi ý phím ở mép phải cho người chơi lần đầu. Làm một việc đủ USES lần thì dòng của nó mờ đi;
## làm hết thì cả bảng biến mất. Đã học ở cảnh trước thì cảnh sau không nhắc lại, tới khi thoát game.

const USES := 3
const FADE_TIME := 0.6
## Các dòng không ứng với một lần nhấn phím.
const MOVE := &"move"
const CHARGE := &"charge"
const PERFECT_DODGE := &"perfect_dodge"
## Phải giữ phím đi bao lâu mới tính một lần, giây.
const MOVE_TIME := 0.5
const ROWS: Array[StringName] = [
	MOVE, &"attack", CHARGE, &"dodge", PERFECT_DODGE, &"art", &"cast", &"flask", &"lock_on",
]

@export var player: Player

# Số lần đã làm của từng dòng, giữ qua các cảnh
static var _done: Dictionary[StringName, int] = {}

var _labels: Dictionary[StringName, Label] = {}
var _move_time := 0.0

@onready var _list: VBoxContainer = %List
@onready var _panel: Control = %Panel


func _ready() -> void:
	if player == null:
		push_error("%s: chưa gán player" % get_path())
		return
	for row: StringName in ROWS:
		if _done.get(row, 0) >= USES:
			continue
		var label := Label.new()
		_list.add_child(label)
		_labels[row] = label
	_write()
	_panel.visible = not _labels.is_empty()
	EventBus.input_device_changed.connect(func(_with_pad: bool) -> void: _write())
	EventBus.settings_changed.connect(func(_section: String, _key: String) -> void: _write())
	if not player.is_node_ready():
		await player.ready
	player.machine.state_changed.connect(_on_state_changed)
	player.hurtbox.perfect_dodged.connect(func(_info: DamageInfo) -> void: _count(PERFECT_DODGE))


func _physics_process(delta: float) -> void:
	if not _labels.has(MOVE) or player.move_direction().is_zero_approx():
		return
	_move_time += delta
	if _move_time >= MOVE_TIME:
		_move_time = 0.0
		_count(MOVE)


func _unhandled_input(event: InputEvent) -> void:
	for row: StringName in _labels.keys():
		if InputMap.has_action(row) and Settings.pressed(event, row):
			_count(row)


## Quên những gì đã học, cho người chơi thử kế tiếp trên cùng máy.
static func forget() -> void:
	_done.clear()


func _on_state_changed(_from: StringName, to: StringName) -> void:
	if to == &"Charge":
		_count(CHARGE)


func _count(row: StringName) -> void:
	_done[row] = _done.get(row, 0) + 1
	if _done[row] < USES or not _labels.has(row):
		return
	var label := _labels[row]
	_labels.erase(row)
	var tween := create_tween()
	tween.tween_property(label, ^"modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(label.queue_free)
	if _labels.is_empty():
		tween.tween_callback(_panel.hide)


func _write() -> void:
	for row: StringName in _labels:
		_labels[row].text = _text_of(row)


func _text_of(row: StringName) -> String:
	match row:
		MOVE:
			if Settings.with_pad:
				return tr("Cần trái: đi")
			var keys: Array[String] = []
			for action: StringName in [&"move_up", &"move_left", &"move_down", &"move_right"]:
				keys.append(InputPrompt.name_of(action))
			return tr("%s: đi") % " ".join(keys)
		CHARGE:
			return tr("Giữ %s: tụ lực") % InputPrompt.name_of(player.charge_action())
		PERFECT_DODGE:
			return tr("Né sát lúc trúng đòn: Né Chuẩn")
	return "%s: %s" % [InputPrompt.name_of(row), InputPrompt.action_name(row)]
