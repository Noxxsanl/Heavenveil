class_name DialogueBox
extends CanvasLayer
## Khung thoại (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 6): mở khi người chơi bắt chuyện với một NPC, chạy file
## .dialogue của người đó bằng addon Dialogue Manager, hết lời thì cho người chơi đi tiếp. Thế giới xung quanh
## không dừng. Nút tương tác, nút chọn của menu và chuột trái: hiện hết câu, rồi sang câu sau.

## Câu trả lời vừa hiện thì chưa nhận phím trong chừng này giây, kẻo đang bấm qua lời thoại lại chọn nhầm.
const CHOICE_LOCK := 0.3
## Tiếng chữ: cứ chừng này chữ kêu một lần.
const LETTERS_PER_TICK := 3
const LETTER_SOUND := preload("res://audio/sfx/ui_chu_thoai.wav")

@export var player: Player

## Câu đang hiện; null khi khung thoại đóng.
var line: DialogueLine

var _npc: Npc
var _choice_lock := 0.0
# Tên hiển thị → chân dung, lấy từ bảng npcs
var _portraits: Dictionary[String, Texture2D] = {}

@onready var _portrait_frame: Control = %PortraitFrame
@onready var _portrait: TextureRect = %Portrait
@onready var _name: Label = %SpeakerName
@onready var _text: DialogueLabel = %Text
@onready var _next: Label = %Next
@onready var _choices: VBoxContainer = %Choices
@onready var _choices_panel: Control = %ChoicesPanel


func _ready() -> void:
	hide()
	if player == null:
		push_error("%s: chưa gán player" % get_path())
		return
	for id: StringName in Database.ids("npc_"):
		var npc := Database.get_data(id) as NpcData
		_portraits[npc.name] = npc.icon
	player.talk_started.connect(_on_talk_started)
	player.talk_ended.connect(_on_talk_ended)
	_text.finished_typing.connect(_on_typed)
	_text.spoke.connect(_on_letter)


func _process(delta: float) -> void:
	_choice_lock = maxf(_choice_lock - delta, 0.0)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or BugReport.is_open() or not _is_next(event):
		return
	get_viewport().set_input_as_handled()
	if _text.is_typing:
		_text.skip_typing()
	elif line != null and line.responses.is_empty():
		_go_to(line.next_id)
	elif event is not InputEventMouseButton:
		_press_choice()


## Nút tương tác bấm vào câu đang chọn; nút chọn của menu và chuột thì chính nút bấm tự nhận.
func _press_choice() -> void:
	var focused := get_viewport().gui_get_focus_owner() as Button
	if focused != null and _choices.is_ancestor_of(focused):
		focused.pressed.emit()


func _is_next(event: InputEvent) -> bool:
	var click := event as InputEventMouseButton
	if click != null:
		return click.pressed and click.button_index == MOUSE_BUTTON_LEFT
	return Settings.pressed(event, &"interact") or event.is_action_pressed(&"ui_accept")


## Tới câu này; key là tên đoạn trong file thoại, hoặc next_id của câu trước. Hết lời thì thôi nói chuyện.
func _go_to(key: String) -> void:
	line = null
	_clear_choices()
	var npc := _npc
	var next := await DialogueManager.get_next_dialogue_line(npc.dialogue, key)
	# Lệnh trong thoại có thể làm người chơi thôi nói chuyện giữa chừng
	if _npc != npc:
		return
	if next == null:
		player.end_talk()
		return
	_show_line(next)


func _show_line(next: DialogueLine) -> void:
	line = next
	_name.text = tr(line.character)
	_name.visible = line.character != ""
	var portrait: Texture2D = _portraits.get(line.character)
	_portrait.texture = portrait
	_portrait_frame.visible = portrait != null
	_next.hide()
	_text.dialogue_line = line
	_text.type_out()


func _on_typed() -> void:
	if line == null:
		return
	if line.responses.is_empty():
		_next.text = InputPrompt.name_of(&"interact")
		_next.show()
		return
	_choice_lock = CHOICE_LOCK
	for response: DialogueResponse in line.responses:
		if response.is_allowed:
			_add_choice(response)
	if _choices.get_child_count() == 0:
		push_error("%s: không câu trả lời nào được phép ở \"%s\"" % [_npc.dialogue.resource_path, line.text])
		player.end_talk()
		return
	_choices_panel.show()
	UiSound.attach(_choices)
	(_choices.get_child(0) as Control).grab_focus()


func _add_choice(response: DialogueResponse) -> void:
	var button := Button.new()
	button.text = response.text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(_on_choice_pressed.bind(response.next_id))
	_choices.add_child(button)


func _on_choice_pressed(next_id: String) -> void:
	if _choice_lock > 0.0 or line == null:
		return
	_go_to(next_id)


func _clear_choices() -> void:
	_choices_panel.hide()
	for button: Node in _choices.get_children():
		_choices.remove_child(button)
		button.queue_free()


func _on_letter(letter: String, index: int, _speed: float) -> void:
	if index % LETTERS_PER_TICK == 0 and letter.strip_edges() != "":
		AudioManager.play_ui(LETTER_SOUND)


func _on_talk_started(npc: Npc) -> void:
	_npc = npc
	show()
	_go_to(npc.start_cue)


func _on_talk_ended() -> void:
	_npc = null
	line = null
	_clear_choices()
	hide()
