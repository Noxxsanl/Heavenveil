class_name SlashTrail
extends MeshInstance3D
## Vệt chém: dải lưỡi liềm dài rộng đúng bằng vùng chém của đòn. Nhân vật gọi prepare() lúc bắt đầu
## đòn, animation gọi play() lúc bắt đầu vung. Từ đó vệt tự chạy hết, kể cả khi đòn bị hủy bằng cú
## né: đi theo người nhưng không xoay theo. Đặt làm con của HitboxPivot.

const SEGMENTS := 24
## Mép trong của dải, so với bán kính vùng chém.
const INNER := 0.5
## Thời gian tan sau khi vung hết cung.
const FADE_TIME := 0.13
## Quét xong thì progress bằng 1, tan hết thì bằng 2.
const DONE := 2.0

## Tắt: đánh tay không thì không có vệt lưỡi.
var enabled := true

var _attack: AttackData
var _height := 1.0
var _progress := DONE
var _meshes: Dictionary[AttackData, ArrayMesh] = {}

@onready var _pivot: Node3D = get_parent() as Node3D


func _ready() -> void:
	top_level = true
	_set_progress(DONE)


func _physics_process(delta: float) -> void:
	var seconds := _swing_f() / AttackData.FRAMES_PER_SECOND if _progress < 1.0 else FADE_TIME
	global_position = _pivot.global_position + Vector3.UP * _height
	_set_progress(_progress + delta / seconds)


func prepare(attack: AttackData) -> void:
	_attack = attack


## Bắt đầu vung. roll_deg: 0 là chém ngang từ phải sang trái, 180 là từ trái sang phải, 90 là bổ từ
## trên xuống. pitch_deg: ngửa cả vệt lên chừng này. height: độ cao tâm vệt so với chân.
func play(roll_deg: float, pitch_deg: float, height: float) -> void:
	if not enabled:
		return
	if not _meshes.has(_attack):
		_meshes[_attack] = build_band(_attack.hit_range, deg_to_rad(_attack.hit_arc))
	mesh = _meshes[_attack]
	_height = height
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(pitch_deg)) * Basis(Vector3.BACK, deg_to_rad(roll_deg))
	global_transform = Transform3D(
			_pivot.global_basis * tilt, _pivot.global_position + Vector3.UP * height)
	reset_physics_interpolation()
	_set_progress(0.0)


## Vung hết cung trong chừng này khung: đòn nhiều nhát thì mỗi nhát một vệt.
func _swing_f() -> float:
	return _attack.hit_step_f if _attack.hit_step_f > 0 else _attack.active_f


## Dải nằm ngang quanh hướng -Z, từ bên phải (+x) sang bên trái. inner: mép trong so với radius.
static func build_band(
		radius: float, arc: float, inner := INNER, segments := SEGMENTS
) -> ArrayMesh:
	var vertices: PackedVector3Array = []
	var uvs: PackedVector2Array = []
	for i: int in segments + 1:
		var part := float(i) / segments
		var angle := (0.5 - part) * arc
		var direction := Vector3(sin(angle), 0.0, -cos(angle))
		vertices.append(direction * radius * inner)
		uvs.append(Vector2(part, 0.0))
		vertices.append(direction * radius)
		uvs.append(Vector2(part, 1.0))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	var built := ArrayMesh.new()
	built.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, arrays)
	return built


func _set_progress(value: float) -> void:
	_progress = minf(value, DONE)
	set_instance_shader_parameter(&"progress", _progress)
	visible = _progress < DONE
	set_physics_process(visible)
