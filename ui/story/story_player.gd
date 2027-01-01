class_name StoryPlayer
extends CanvasLayer
## Chiếu một cảnh truyện (StoryReel): tranh kèm lời kể, tự sang câu, bấm để sang nhanh, bỏ qua được ở bất kỳ lúc nào
## (docs/dac-ta/mo-dau.md, mục 2). Dùng ở màn hình chính và trong main.tscn. Trong lúc chiếu thì game dừng, mọi phím
## đều vào đây. Chiếu xong màn hình để đen: bên gọi lo phần sáng lên.

## Hết cảnh, vì chiếu xong hoặc vì bỏ qua.
signal finished

enum Step { IDLE, FADE_IN, TYPING, READING, FADE_OUT }

const PAUSE_ID := &"story"
const FADE_TIME := 0.6
## Chữ hiện ra nhanh chừng này mỗi giây.
const LETTERS_PER_SECOND := 42.0
## Thời gian để đọc một câu, tính từ lúc câu bắt đầu hiện.
const READ_BASE := 1.8
const READ_PER_LETTER := 0.065
## Một điểm của tranh hiện bằng chừng này điểm màn hình.
const PIXEL := 4.0

var _reel: StoryReel
var _frame := 0
var _line := 0
var _step := Step.IDLE
# Đã ở bước này, ở câu này, ở tranh này bao lâu
var _step_time := 0.0
var _line_time := 0.0
var _frame_time := 0.0

@onready var _picture: TextureRect = %Picture
@onready var _shade: ColorRect = %Shade
@onready var _text: Label = %Text
@onready var _hint: Label = %Hint
@onready var _sound: AudioStreamPlayer = %Sound


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	EventBus.input_device_changed.connect(func(_with_pad: bool) -> void: _write_hint())


## Cảnh chứa nó bị bỏ giữa chừng: đừng để game dừng mãi. Không báo finished: bên đợi cũng đang bị bỏ, báo thì họ lại
## đi mở khu kế tiếp giữa lúc game đang đóng.
func _exit_tree() -> void:
	if _step != Step.IDLE:
		_stop()


func _process(delta: float) -> void:
	# Đang viết báo lỗi thì phim đứng lại: tự hết phim là menu kế tiếp giành mất con trỏ
	if _step == Step.IDLE or BugReport.is_open():
		return
	_step_time += delta
	_line_time += delta
	_frame_time += delta
	_move_picture()
	match _step:
		Step.FADE_IN:
			_shade.color.a = 1.0 - clampf(_step_time / FADE_TIME, 0.0, 1.0)
			if _step_time >= FADE_TIME:
				_start_line(0)
		Step.TYPING:
			_text.visible_characters = int(_step_time * LETTERS_PER_SECOND)
			if _text.visible_characters >= _text.text.length():
				_show_whole_line()
		Step.READING:
			if _line_time >= reading_time(_text.text):
				_next()
		Step.FADE_OUT:
			_shade.color.a = clampf(_step_time / FADE_TIME, 0.0, 1.0)
			if _step_time >= FADE_TIME:
				_next_frame()


func _input(event: InputEvent) -> void:
	if _step == Step.IDLE or BugReport.is_open() or event is InputEventMouseMotion:
		return
	if event is InputEventKey and (event as InputEventKey).keycode >= KEY_F1:
		# Phím F8 báo lỗi và các phím debug vẫn dùng được
		if (event as InputEventKey).keycode <= KEY_F12:
			return
	Settings.read_device(event)
	get_viewport().set_input_as_handled()
	if _is_skip(event):
		_end()
	elif _is_next(event):
		_hurry()


## Chiếu cảnh này; await để biết lúc đã hết. Đang chiếu dở cảnh khác thì bỏ qua cảnh đó.
func play(reel: StoryReel) -> void:
	if reel == null or reel.frames.is_empty():
		return
	if _step != Step.IDLE:
		_end()
	_reel = reel
	TimeScale.hold_pause(PAUSE_ID, true)
	if reel.music != null:
		AudioManager.play_music(reel.music)
	_write_hint()
	show()
	_start_frame(0)
	await finished


func is_playing() -> bool:
	return _step != Step.IDLE


## Câu này cần chừng này giây để đọc.
static func reading_time(text: String) -> float:
	return READ_BASE + READ_PER_LETTER * text.length()


func _start_frame(index: int) -> void:
	_frame = index
	_frame_time = 0.0
	_text.text = ""
	_picture.texture = _reel.frames[index].image
	if _reel.frames[index].sound != null:
		_sound.stream = _reel.frames[index].sound
		_sound.play()
	_shade.color.a = 1.0
	_move_picture()
	_go(Step.FADE_IN)


func _start_line(index: int) -> void:
	_shade.color.a = 0.0
	if index >= _reel.frames[_frame].lines.size():
		_go(Step.FADE_OUT)
		return
	_line = index
	_line_time = 0.0
	_text.text = tr(_reel.frames[_frame].lines[index])
	_text.visible_characters = 0
	_go(Step.TYPING)


func _show_whole_line() -> void:
	_text.visible_characters = -1
	_go(Step.READING)


func _next() -> void:
	_start_line(_line + 1)


func _next_frame() -> void:
	if _frame + 1 < _reel.frames.size():
		_start_frame(_frame + 1)
	else:
		_end()


## Người chơi bấm sang: đang mờ dần thì hiện hẳn, đang hiện chữ thì hiện hết câu, đọc xong thì sang câu sau.
func _hurry() -> void:
	match _step:
		Step.FADE_IN:
			_start_line(0)
		Step.TYPING:
			_show_whole_line()
		Step.READING:
			_next()
		Step.FADE_OUT:
			_next_frame()


func _end() -> void:
	_stop()
	finished.emit()


func _stop() -> void:
	_step = Step.IDLE
	if _reel.music != null and AudioManager.current_music() == _reel.music:
		AudioManager.stop_music()
	_reel = null
	_sound.stop()
	hide()
	TimeScale.hold_pause(PAUSE_ID, false)


func _go(step: Step) -> void:
	_step = step
	_step_time = 0.0


## Lia chậm: tranh trôi đều trong suốt thời gian của nó, quanh chỗ chính giữa.
func _move_picture() -> void:
	var frame := _reel.frames[_frame]
	var whole := FADE_TIME * 2.0
	for line: String in frame.lines:
		whole += reading_time(tr(line))
	var part := clampf(_frame_time / whole, 0.0, 1.0) - 0.5
	var size := _picture.texture.get_size() * PIXEL if _picture.texture != null else Vector2.ZERO
	var screen := get_viewport().get_visible_rect().size
	_picture.size = size
	_picture.position = (screen - size) * 0.5 + frame.drift * PIXEL * part


func _write_hint() -> void:
	_hint.text = tr("%s: sang câu    %s: bỏ qua") % [
		InputPrompt.name_of(&"interact"), InputPrompt.name_of(&"pause"),
	]


func _is_next(event: InputEvent) -> bool:
	var click := event as InputEventMouseButton
	if click != null:
		return click.pressed and click.button_index == MOUSE_BUTTON_LEFT
	return Settings.pressed(event, &"interact") or event.is_action_pressed(&"ui_accept")


func _is_skip(event: InputEvent) -> bool:
	return Settings.pressed(event, &"pause") or event.is_action_pressed(&"ui_cancel")
