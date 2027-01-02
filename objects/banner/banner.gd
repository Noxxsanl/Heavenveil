class_name Banner
extends Node3D
## Cột cờ: dựng cờ lên thì bật một cờ thế giới, để nhiệm vụ và người trong khu biết chỗ này đã về tay mình
## (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 11).

const RAISE_TIME := 1.2
## Lá cờ nằm ở chân cột, rồi lên tới đỉnh.
const LOW := 0.9
const HIGH := 2.75

## Cờ thế giới được bật.
@export var flag: StringName
## Khi nào dựng được; bỏ trống là lúc nào cũng được.
@export var allowed: WorldCondition

var _mark: MapMark

@onready var _interactable: Interactable = %Interactable
@onready var _cloth: Node3D = %Cloth
@onready var _raise_sound: AudioStreamPlayer3D = %RaiseSound


func _ready() -> void:
	if flag == &"":
		push_error("%s: chưa gán flag" % get_path())
	_interactable.interacted.connect(_on_interacted)
	_mark = MapMark.attach(self, MapMark.HIDDEN, map_targets(), HIGH)
	if allowed != null:
		allowed.watch(_refresh)
	EventBus.flag_changed.connect(_on_flag_changed)
	_refresh()


## ID mà mục tiêu nhiệm vụ nhắm tới ở đây.
func map_targets() -> Array[StringName]:
	return [flag]


func _on_interacted(_by: Player) -> void:
	# Cờ vừa bật là lá cờ đã ở trên đỉnh; kéo lại từ chân cột
	GameState.set_flag(flag)
	_raise_sound.play()
	create_tween().tween_property(_cloth, ^"position:y", HIGH, RAISE_TIME).from(LOW).set_trans(
			Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _on_flag_changed(flag_id: StringName, _value: Variant) -> void:
	if flag_id == flag:
		_refresh()


func _refresh() -> void:
	var raised := GameState.has_flag(flag)
	_interactable.enabled = not raised and (allowed == null or allowed.is_met())
	_mark.active = not raised
	_cloth.visible = raised
	_cloth.position.y = HIGH
