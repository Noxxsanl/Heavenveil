class_name WarningRing
extends MeshInstance3D
## Vòng báo vùng gây đòn trên mặt đất của chiêu boss (docs/dac-ta/chien-dau.md, mục 13), vẽ bằng
## shaders/ground_ring.gdshader. Lưới của vòng ôm theo mặt đất và mặt nước, nên không bị sườn dốc che.
## Đặt trong node nào cũng được, tọa độ tính theo thế giới.

const CELLS := 18
## Nổi trên mặt đất chừng này mét để không lẫn vào nó.
const LIFT := 0.05
## Chiêu nào cần vòng báo cũng là đòn chớp đỏ.
const RED := Color(1.0, 0.13, 0.08, 0.95)

var _arrays: Array = []


func _ready() -> void:
	top_level = true
	visible = false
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
	visible = true


## fill: vòng đầy tới đâu; warn: đang chớp báo; strike: vừa đánh, tan dần về 0.
func show_progress(fill: float, warn: bool, strike: float) -> void:
	set_instance_shader_parameter(&"fill", fill)
	set_instance_shader_parameter(&"warn", 1.0 if warn else 0.0)
	set_instance_shader_parameter(&"strike", strike)
