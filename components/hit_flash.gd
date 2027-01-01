class_name HitFlash
extends Node
## Chớp trắng khi trúng đòn (docs/dac-ta/chien-dau.md, mục 12): đổi màu mọi mesh dưới root bằng tham
## số riêng từng vật của shaders/toon.gdshader, nên không đụng tới vật liệu dùng chung. Đếm theo thời
## gian game: lúc khựng hình thì chớp đứng lại cùng nhân vật.

const PARAMETER := &"flash"

@export var root: Node3D
@export_range(0.0, 1.0, 0.01, "suffix:s") var duration := 0.08

## Ánh màu giữ lâu, hiện khi không chớp; alpha là độ đậm. Phím F2 dùng để hiện khung bất tử.
var tint := Color.TRANSPARENT:
	set(value):
		if tint == value:
			return
		tint = value
		if _time_left <= 0.0:
			_apply(tint)

var _time_left := 0.0
var _meshes: Array[GeometryInstance3D] = []


func _ready() -> void:
	_collect()
	if root is HumanModel:
		(root as HumanModel).parts_changed.connect(_collect)


func _process(delta: float) -> void:
	if _time_left <= 0.0:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		_apply(tint)


func flash(color := Color.WHITE) -> void:
	_time_left = duration
	_apply(color)


func _collect() -> void:
	_meshes.clear()
	for node: Node in root.find_children("*", "GeometryInstance3D", true, false):
		_meshes.append(node as GeometryInstance3D)


func _apply(color: Color) -> void:
	for mesh: GeometryInstance3D in _meshes:
		if is_instance_valid(mesh):
			mesh.set_instance_shader_parameter(PARAMETER, color)
