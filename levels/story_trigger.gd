class_name StoryTrigger
extends Area3D
## Vùng xảy ra một đoạn truyện: người chơi bước vào thì có người nói, dạy một nút, hoặc bật một cờ thế giới. Mỗi vùng
## chỉ xảy ra một lần; có cờ thì nhớ cả khi tải lại game. Mask là layer player (docs/kien-truc.md, mục 2).

## Bật cờ này; đã bật sẵn thì vùng không làm gì nữa.
@export var flag: StringName
## Khi nào mới xảy ra; đang đứng trong vùng mà điều kiện vừa đúng thì cũng tính. Bỏ trống là lúc nào cũng được.
@export var appears: WorldCondition

@export_group("Lời nói")
## Tên người nói, bỏ trống là lời kể.
@export var speaker := ""
@export var lines: Array[String] = []

@export_group("Bài học")
## Một bài trong ControlHints.LESSONS; bỏ trống là không dạy gì.
@export var lesson: StringName
## Làm đúng chừng này lần thì thôi; 0 là tới khi có chỗ khác bảo thôi.
@export_range(0, 9, 1) var lesson_times := 1

var _inside := false
var _done := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if appears != null:
		appears.watch(_try)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		_inside = true
		_try()


func _on_body_exited(body: Node3D) -> void:
	if body is Player:
		_inside = false


func _try() -> void:
	if _done or not _inside or (flag != &"" and GameState.has_flag(flag)):
		return
	if appears != null and not appears.is_met():
		return
	_done = true
	for line: String in lines:
		EventBus.line_spoken.emit(speaker, line)
	if lesson != &"":
		EventBus.lesson_started.emit(lesson, lesson_times)
	if flag != &"":
		GameState.set_flag(flag)
