class_name StoryNote
extends Node3D
## Chữ đọc được trong khu: cáo thị, sổ sách, chữ khắc. Tương tác thì từng câu hiện ở dưới màn hình, không dừng game
## (docs/dac-ta/mo-dau.md, mục 3). Đọc lại bao nhiêu lần cũng được. Chỉ là vùng tương tác, hình là vật khác.

@export var prompt := "Đọc"
@export var lines: Array[String] = []
## Đọc được từ khi điều này đúng; bỏ trống là lúc nào cũng được.
@export var allowed: WorldCondition

@onready var _interactable: Interactable = %Interactable


func _ready() -> void:
	if lines.is_empty():
		push_error("%s: chưa có lines" % get_path())
	_interactable.prompt = prompt
	_interactable.interacted.connect(_on_interacted)
	if allowed != null:
		allowed.watch(_refresh)
		_refresh()


func _on_interacted(_by: Player) -> void:
	for line: String in lines:
		EventBus.line_spoken.emit("", line)


func _refresh() -> void:
	_interactable.enabled = allowed.is_met()
