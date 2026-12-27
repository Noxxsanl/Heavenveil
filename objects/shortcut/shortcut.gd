class_name ShortcutGate
extends Node3D
## Lối tắt: cánh cửa cài then ở một phía. Mở được từ phía có then, là phía +z của node; phía kia thì chỉ báo là cửa
## đã cài. Mở một lần rồi thông mãi (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 7).

const OPEN_DEGREES := 100.0
const OPEN_TIME := 0.7

## Dạng shortcut_<khu>_<số>, không trùng trong cả game.
@export var uid: StringName

@onready var _persistent: PersistentObject = %Persistent
## Phía có then, và phía bên kia.
@onready var _inner: Interactable = %Inner
@onready var _outer: Interactable = %Outer
@onready var _left: Node3D = %LeftLeaf
@onready var _right: Node3D = %RightLeaf
@onready var _bar: Node3D = %Bar
@onready var _door_shape: CollisionShape3D = %DoorShape
@onready var _open_sound: AudioStreamPlayer3D = %OpenSound


func _ready() -> void:
	_persistent.setup(uid)
	_persistent.changed.connect(_show)
	_inner.interacted.connect(_on_opened)
	_outer.interacted.connect(func(by: Player) -> void: by.refuse(tr("Cửa cài then từ phía bên kia")))
	_show(_persistent.is_done())


func _on_opened(_by: Player) -> void:
	# Cờ vừa bật là cửa đã thông, đi qua được ngay; hai cánh thì chạy lại từ lúc còn đóng
	_persistent.mark_done()
	_open_sound.play()
	create_tween().tween_method(_swing, 0.0, OPEN_DEGREES, OPEN_TIME).set_trans(
			Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _show(done: bool) -> void:
	_bar.visible = not done
	_inner.enabled = not done
	_outer.enabled = not done
	_door_shape.set_deferred(&"disabled", done)
	_swing(OPEN_DEGREES if done else 0.0)


## Hai cánh mở về phía không có then.
func _swing(degrees: float) -> void:
	_left.rotation.y = deg_to_rad(degrees)
	_right.rotation.y = deg_to_rad(-degrees)
