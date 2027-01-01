class_name Main
extends Node
## Scene gốc khi đang chơi (docs/kien-truc.md, mục 3): giữ người chơi, camera, HUD, các menu; khu đang chơi gắn
## vào LevelRoot. Đổi khu do autoload SceneManager làm.

## Khu mở khi chạy thẳng main.tscn từ editor.
@export_file("*.tscn") var first_level := "res://levels/test/test_systems.tscn"
@export var player: Player
@export var camera_rig: CameraRig
@export var fader: Fader
@export var debug_keys: DebugKeys
## Chiếu cảnh truyện khi đổi khu.
@export var story: StoryPlayer

## Khu đang chơi.
var level: Level

@onready var _level_root: Node3D = %LevelRoot


func _ready() -> void:
	SceneManager.enter_main(self)


func _exit_tree() -> void:
	SceneManager.leave_main(self)


func clear_level() -> void:
	if level == null:
		return
	LootDrop.claim_story(get_tree())
	player.skills.stop_shots()
	# Gỡ ra ngay, vì khu mới vào cây trong cùng nhịp này
	_level_root.remove_child(level)
	level.queue_free()
	level = null


func show_level(next: Level) -> void:
	level = next
	level.adopt(player, camera_rig, fader)
	_level_root.add_child(level)
	if is_instance_valid(debug_keys):
		debug_keys.level_look = level.look
