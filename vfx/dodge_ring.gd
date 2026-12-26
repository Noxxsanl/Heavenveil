class_name DodgeRing
extends MeshInstance3D
## Vệt sáng quét một vòng quanh người khi Né Chuẩn (docs/dac-ta/chien-dau.md, mục 12), cùng kiểu với
## SlashTrail. Đếm theo thời gian game nên kéo dài suốt lúc thời gian chậm lại. Vòng đứng ở chỗ vừa
## né được đòn, không đi theo người.

const RADIUS := 1.05
const ARC_DEG := 345.0
## Mép trong của dải, so với bán kính.
const INNER := 0.62
const HEIGHT := 0.75
## Quét hết vòng rồi tan, giây thời gian game: cộng lại vừa bằng lúc chậm (0,3 × 0,5 giây thực).
const SWEEP_TIME := 0.06
const FADE_TIME := 0.09
## Quét xong thì progress bằng 1, tan hết thì bằng 2.
const DONE := 2.0

var _progress := DONE

@onready var _actor: Node3D = get_parent() as Node3D


func _ready() -> void:
	top_level = true
	mesh = SlashTrail.build_band(RADIUS, deg_to_rad(ARC_DEG), INNER, 40)
	_set_progress(DONE)


func _process(delta: float) -> void:
	_set_progress(_progress + delta / (SWEEP_TIME if _progress < 1.0 else FADE_TIME))


func play() -> void:
	# Hơi nghiêng và mỗi lần xoay một hướng, để không lần nào giống lần nào
	var tilt := Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.RIGHT, deg_to_rad(12.0))
	global_transform = Transform3D(tilt, _actor.global_position + Vector3.UP * HEIGHT)
	reset_physics_interpolation()
	_set_progress(0.0)


func _set_progress(value: float) -> void:
	_progress = minf(value, DONE)
	set_instance_shader_parameter(&"progress", _progress)
	visible = _progress < DONE
	set_process(visible)
