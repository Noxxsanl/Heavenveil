class_name WarningRing
extends MeshInstance3D
## Vòng báo vùng gây đòn trên mặt đất của chiêu boss và tinh anh (docs/dac-ta/chien-dau.md, mục 13), vẽ bằng
## shaders/ground_ring.gdshader. Lưới của vòng ôm theo mặt đất và mặt nước, nên không bị sườn dốc che.
## Đặt trong node nào cũng được, tọa độ tính theo thế giới.

const CELLS := 18
## Nổi trên mặt đất chừng này mét để không lẫn vào nó.
const LIFT := 0.05
## Chiêu nào cần vòng báo cũng là đòn chớp đỏ.
const RED := Color(1.0, 0.13, 0.08, 0.95)
## Đánh xong thì vòng tan trong chừng này giây.
const FADE_TIME := 0.24

var _arrays: Array = []
# Còn tan bao lâu; 0 là không phải đang tan
var _fade_left := 0.0


func _ready() -> void:
	top_level = true
	visible = false
	set_process(false)
	set_instance_shader_parameter(&"warn_color", RED)
	mesh = ArrayMesh.new()
	_arrays.resize(Mesh.ARRAY_MAX)
	var uvs: PackedVector2Array = []
	var indices: PackedInt32Array = []
	for row: int in CELLS + 1:
		for column: int in CELLS + 1:
			uvs.append(Vector2(column, row) / CELLS)
	for row: int in CELLS:
		for column: int in CELLS:
			var i := row * (CELLS + 1) + column
			indices.append_array([i, i + 1, i + CELLS + 1, i + 1, i + CELLS + 2, i + CELLS + 1])
	_arrays[Mesh.ARRAY_TEX_UV] = uvs
	_arrays[Mesh.ARRAY_INDEX] = indices


func _process(delta: float) -> void:
	_fade_left = maxf(_fade_left - delta, 0.0)
	show_progress(0.0, false, _fade_left / FADE_TIME)
	if _fade_left <= 0.0:
		visible = false
		set_process(false)


## Đòn vừa đánh: vòng lóe lên rồi tự tan. Gọi lại trong lúc đang tan thì không làm gì.
func strike() -> void:
	if not visible or is_striking():
		return
	_fade_left = FADE_TIME
	show_progress(0.0, false, 1.0)
	set_process(true)


func is_striking() -> bool:
	return _fade_left > 0.0


## Hiện vòng quanh center. height_at: hàm nhận một điểm, trả về độ cao mặt đất ở đó.
func place(center: Vector3, radius: float, height_at: Callable) -> void:
	var vertices: PackedVector3Array = []
	for uv: Vector2 in _arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array:
		var offset := Vector3(uv.x * 2.0 - 1.0, 0.0, uv.y * 2.0 - 1.0) * radius
		var height: float = height_at.call(center + offset)
		vertices.append(Vector3(offset.x, height - center.y + LIFT, offset.z))
	_arrays[Mesh.ARRAY_VERTEX] = vertices
	var built := mesh as ArrayMesh
	built.clear_surfaces()
	built.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _arrays)
	global_transform = Transform3D(Basis.IDENTITY, center)
	reset_physics_interpolation()
	_fade_left = 0.0
	set_process(false)
	visible = true


## fill: vòng đầy tới đâu; warn: đang chớp báo; struck: vừa đánh, tan dần về 0.
func show_progress(fill: float, warn: bool, struck: float) -> void:
	set_instance_shader_parameter(&"fill", fill)
	set_instance_shader_parameter(&"warn", 1.0 if warn else 0.0)
	set_instance_shader_parameter(&"strike", struck)
