class_name Subtitle
extends CanvasLayer
## Lời nói dọc đường: một câu ở dưới màn hình như phụ đề, kèm tên người nói, không dừng game (docs/dac-ta/mo-dau.md,
## mục 3). Nghe EventBus.line_spoken; nhiều câu tới cùng lúc thì hiện lần lượt. Đang nói chuyện với NPC, đang nghỉ thì
## đợi: khung thoại và menu đứng đúng chỗ này.

const FADE_TIME := 0.25
## Câu chờ lâu hơn chừng này giây mà chưa tới lượt thì bỏ: chuyện nó nói đã qua rồi.
const STALE_TIME := 12.0

@export var player: Player

## Câu đang hiện; rỗng là không có.
var current := ""

var _waiting: Array[Dictionary] = []
var _left := 0.0

@onready var _line: Label = %Line


func _ready() -> void:
	_line.modulate.a = 0.0
	if player == null:
		push_error("%s: chưa gán player" % get_path())
		return
	EventBus.line_spoken.connect(_on_line_spoken)
	EventBus.area_entered.connect(_on_area_entered)


func _process(delta: float) -> void:
	visible = not _is_covered()
	if not visible:
		return
	for line: Dictionary in _waiting:
		line["age"] += delta
	_left -= delta
	var target := 1.0 if _left > FADE_TIME else 0.0
	_line.modulate.a = move_toward(_line.modulate.a, target, delta / FADE_TIME)
	if _left > 0.0:
		return
	current = ""
	while not _waiting.is_empty():
		var next: Dictionary = _waiting.pop_front()
		if next["age"] <= STALE_TIME:
			_show(next["speaker"], next["text"])
			return


## Bỏ câu đang hiện và các câu đang chờ.
func clear() -> void:
	_waiting.clear()
	_left = 0.0


func _show(speaker: String, text: String) -> void:
	current = text
	_line.text = text if speaker == "" else "%s:  %s" % [speaker, text]
	_left = StoryPlayer.reading_time(text) + FADE_TIME


func _on_line_spoken(speaker: String, text: String) -> void:
	_waiting.append({"speaker": tr(speaker), "text": tr(text), "age": 0.0})


## Sang khu khác thì câu nói dở ở khu cũ không theo sang. Vùng có tên trong khu cũng phát signal này, nên phải so ID.
func _on_area_entered(area_id: StringName) -> void:
	if Level.active != null and Level.active.area_id == area_id:
		clear()


func _is_covered() -> bool:
	var state := player.machine.current.name if player.is_node_ready() and player.machine.current != null else &""
	return state == &"Talk" or state == &"Rest"
