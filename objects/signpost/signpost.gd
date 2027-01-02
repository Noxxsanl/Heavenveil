class_name Signpost
extends Node3D
## Biển chỉ đường ở mép khu: tương tác thì sang khu khác. Chỉ có khi chơi trong main.tscn; cảnh thử chạy một mình
## thì không có chỗ nào để sang.

@export_file("*.tscn") var level_path: String
## Tên nơi biển chỉ tới, ghi trong chữ nhắc.
@export var place_name := ""
## Chỗ đứng ở khu kia: một Linh Đài hoặc một Marker3D; bỏ trống là đầu khu.
@export var spawn_id: StringName
## Lối này dẫn tới sau một lối tắt còn cài then, hay một cổng chưa mở: cờ của nó. Vẫn đi được, nhưng dấu chỉ đường của
## nhiệm vụ không chỉ vào đây tới khi cờ bật.
@export var lock: StringName
## Chỉ có trong bản debug: lối vào khu còn là khối xám.
@export var debug_only := false

@onready var _interactable: Interactable = %Interactable


func _ready() -> void:
	if not SceneManager.in_main() or (debug_only and not OS.is_debug_build()):
		queue_free()
		return
	if level_path == "":
		push_error("%s: chưa gán level_path" % get_path())
	MapMark.attach(self, MapMark.EXIT, [], 1.8).leads_to = level_path
	_interactable.prompt = tr("Tới %s") % tr(place_name)
	_interactable.interacted.connect(func(_by: Player) -> void: SceneManager.load_level(level_path, spawn_id))
