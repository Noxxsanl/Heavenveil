class_name FlagGate
extends Node3D
## Cổng đóng tới khi một cờ thế giới bật, rồi mở mãi; không có tương tác. Cánh mở về phía −z. Đừng cho vào nhóm
## navmesh_source: cổng mở ra thì quái phải đi qua được.

const OPEN_DEGREES := 100.0
const OPEN_TIME := 0.9

@export var flag: StringName

@onready var _left: Node3D = %LeftLeaf
@onready var _right: Node3D = %RightLeaf
@onready var _door_shape: CollisionShape3D = %DoorShape
@onready var _open_sound: AudioStreamPlayer3D = %OpenSound


func _ready() -> void:
	if flag == &"":
		push_error("%s: chưa gán flag" % get_path())
	EventBus.flag_changed.connect(_on_flag_changed)
	_show(is_open())


func is_open() -> bool:
	return GameState.has_flag(flag)


func _on_flag_changed(id: StringName, _value: Variant) -> void:
	if id != flag:
		return
	_show(is_open())
	if is_open():
		_open_sound.play()
		create_tween().tween_method(_swing, 0.0, OPEN_DEGREES, OPEN_TIME).set_trans(Tween.TRANS_QUAD).set_ease(
				Tween.EASE_OUT)


func _show(open: bool) -> void:
	_door_shape.set_deferred(&"disabled", open)
	_swing(OPEN_DEGREES if open else 0.0)


func _swing(degrees: float) -> void:
	_left.rotation.y = deg_to_rad(degrees)
	_right.rotation.y = deg_to_rad(-degrees)
