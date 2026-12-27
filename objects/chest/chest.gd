class_name Chest
extends Node3D
## Rương: mở một lần, đồ vào thẳng túi, từ đó về sau luôn mở (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 7).

const OPEN_DEGREES := -105.0
const OPEN_TIME := 0.45

## Dạng chest_<khu>_<số>, không trùng trong cả game.
@export var uid: StringName
## ID vật phẩm → số lượng.
@export var items: Dictionary[StringName, int] = {}
@export_range(0, 1000000, 1) var linh_thach := 0

@onready var _persistent: PersistentObject = %Persistent
@onready var _interactable: Interactable = %Interactable
@onready var _lid: Node3D = %Lid
@onready var _open_sound: AudioStreamPlayer3D = %OpenSound


func _ready() -> void:
	_persistent.setup(uid)
	_persistent.changed.connect(_show)
	_interactable.interacted.connect(_on_interacted)
	_show(_persistent.is_done())


func _on_interacted(_by: Player) -> void:
	# Cờ vừa bật là rương đã hiện như mở sẵn; nắp chạy lại từ lúc còn đóng
	_persistent.mark_done()
	_open_sound.play()
	create_tween().tween_property(_lid, ^"rotation:x", deg_to_rad(OPEN_DEGREES), OPEN_TIME).from(
			0.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	GameState.add_linh_thach(linh_thach)
	for id: StringName in items:
		GameState.give_item(id, items[id])


func _show(done: bool) -> void:
	_interactable.enabled = not done
	_lid.rotation.x = deg_to_rad(OPEN_DEGREES) if done else 0.0
