class_name Ferry
extends Node3D
## Con đò chở sang khu khác, kết thúc một đoạn truyện: bật một cờ, hiện thẻ tên ở khu mới (docs/dac-ta/mo-dau.md,
## mục 6). Đi một chiều. Chỉ đi được khi chơi trong main.tscn.

@export_file("*.tscn") var level_path: String
## Bật cờ này khi lên đò.
@export var flag: StringName
## Cần cờ này mới đi được; chưa có thì báo câu refusal.
@export var requires: StringName
@export var refusal := ""

@export_group("Thẻ tên")
@export var title := ""
@export var text := ""

@onready var _interactable: Interactable = %Interactable


func _ready() -> void:
	if level_path == "" or flag == &"":
		push_error("%s: chưa gán level_path, flag" % get_path())
	MapMark.attach(self, MapMark.EXIT, map_targets(), 1.6).leads_to = level_path
	_interactable.prompt = tr("Lên đò")
	_interactable.interacted.connect(_on_interacted)


## ID mà mục tiêu nhiệm vụ nhắm tới ở đây.
func map_targets() -> Array[StringName]:
	return [flag]


func _on_interacted(by: Player) -> void:
	if requires != &"" and not GameState.has_flag(requires):
		by.refuse(tr(refusal))
		return
	if SceneManager.is_busy:
		return
	# Tải lại rồi đi lần nữa thì không báo hết chương lần hai
	if title != "" and not GameState.has_flag(flag):
		EventBus.title_shown.emit(title, text)
	GameState.set_flag(flag)
	SceneManager.load_level(level_path)
