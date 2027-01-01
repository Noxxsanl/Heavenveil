class_name TitleCard
extends CanvasLayer
## Thẻ tên: chữ lớn giữa màn hình khi sang Hồi, tới nơi mới, hết Hồi (docs/dac-ta/mo-dau.md, mục 6). Không dừng game,
## không chặn phím. Nghe EventBus.title_shown; nhiều thẻ tới cùng lúc thì hiện lần lượt.

const FADE_TIME := 0.7
const HOLD_TIME := 2.8
## Dòng nhỏ dài thì để lâu hơn, giây mỗi ký tự.
const HOLD_PER_LETTER := 0.02

var _waiting: Array[Dictionary] = []
var _tween: Tween

@onready var _card: Control = %Card
@onready var _title: Label = %Title
@onready var _text: Label = %Text


func _ready() -> void:
	_card.modulate.a = 0.0
	hide()
	EventBus.title_shown.connect(_on_title_shown)


func _process(_delta: float) -> void:
	# Đang đổi khu thì màn đen che mất: đợi sáng lên đã
	if _waiting.is_empty() or is_showing() or SceneManager.is_busy:
		return
	var next: Dictionary = _waiting.pop_front()
	_title.text = next["title"]
	_text.text = next["text"]
	_text.visible = _text.text != ""
	show()
	_tween = create_tween()
	_tween.tween_property(_card, ^"modulate:a", 1.0, FADE_TIME)
	_tween.tween_interval(HOLD_TIME + HOLD_PER_LETTER * _text.text.length())
	_tween.tween_property(_card, ^"modulate:a", 0.0, FADE_TIME)
	_tween.tween_callback(hide)


func is_showing() -> bool:
	return _tween != null and _tween.is_running()


## Chữ lớn đang hiện; rỗng là không có thẻ nào.
func current_title() -> String:
	return _title.text if is_showing() else ""


func _on_title_shown(title: String, text: String) -> void:
	_waiting.append({"title": title, "text": text})
