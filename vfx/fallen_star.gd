class_name FallenStar
extends Node3D
## Vì sao rơi trúng pháp trường ở Mở đầu (docs/dac-ta/mo-dau.md, mục 3): vệt sáng lao từ trời xuống chỗ đặt node này,
## chạm đất thì lóe rồi tắt dần. Chỉ là hình ảnh.

## Chạm đất.
signal landed

const FALL_TIME := 0.7
const GLOW_TIME := 2.4
## Bay tới từ chỗ này, so với chỗ rơi.
const FROM := Vector3(-9.0, 15.0, -11.0)
const LIGHT_ENERGY := 6.0

@onready var _streak: Node3D = %Streak
@onready var _light: OmniLight3D = %Light
@onready var _flash: MeshInstance3D = %Flash
@onready var _sound: AudioStreamPlayer3D = %Sound


func _ready() -> void:
	hide()


func fall() -> void:
	show()
	_streak.show()
	_streak.position = FROM
	_streak.look_at(global_position)
	_light.light_energy = LIGHT_ENERGY * 0.5
	_light.position = FROM
	_flash.scale = Vector3.ONE * 0.01
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(_streak, ^"position", Vector3.ZERO, FALL_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(_light, ^"position", Vector3.UP * 0.8, FALL_TIME).set_ease(Tween.EASE_IN).set_trans(
			Tween.TRANS_QUAD)
	tween.tween_callback(_land)
	tween.tween_property(_flash, ^"scale", Vector3.ONE * 3.2, 0.16)
	tween.parallel().tween_property(_light, ^"light_energy", LIGHT_ENERGY * 2.0, 0.08)
	tween.tween_property(_flash, ^"scale", Vector3(4.2, 0.02, 4.2), 0.3)
	tween.parallel().tween_property(_light, ^"light_energy", 0.0, GLOW_TIME)
	tween.tween_callback(hide)


func _land() -> void:
	_streak.hide()
	_sound.play()
	landed.emit()
