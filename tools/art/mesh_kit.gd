extends RefCounted
## Dựng mesh từ các mảnh đơn giản: tấm, hộp, ống, thân ghép từ nhiều mặt cắt, lá cây. Gọi
## start() với vật liệu, thêm mảnh, gọi start() lần nữa nếu cần vật liệu khác, rồi finish().
## Màu truyền vào theo sRGB và lưu ở màu đỉnh; shader tự đổi.

const FLAT := 0xFFFFFFFF

var _mesh := ArrayMesh.new()
var _tool: SurfaceTool
var _material: Material
var _is_foliage := false
var _surface_name := ""


## Mở một bề mặt mới. is_foliage: mesh cho shaders/foliage.gdshader, chỉ thêm bằng blade().
func start(material: Material, surface_name: String, is_foliage: bool = false) -> void:
	_close_surface()
	_tool = SurfaceTool.new()
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_material = material
	_surface_name = surface_name
	_is_foliage = is_foliage


## Mesh hoàn chỉnh. id đặt cố định để lần chạy sau ghi ra đúng file cũ, Git không báo đổi.
func finish(id: String) -> ArrayMesh:
	_close_surface()
	_mesh.resource_name = id
	_mesh.resource_scene_unique_id = "ArrayMesh_" + id
	return _mesh


## Tấm bốn góc, theo chiều kim đồng hồ khi nhìn từ mặt trước.
func quad(
		a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color = Color.WHITE,
		uv: Rect2 = Rect2(0, 0, 1, 1), group: int = FLAT
) -> void:
	var uvs: PackedVector2Array = [
		uv.position, Vector2(uv.end.x, uv.position.y), uv.end, Vector2(uv.position.x, uv.end.y)]
	triangle(a, b, c, color, [uvs[0], uvs[1], uvs[2]], group)
	triangle(a, c, d, color, [uvs[0], uvs[2], uvs[3]], group)


## group khác FLAT: các mặt cùng group chung cạnh thì pháp tuyến nối mềm.
func triangle(
		a: Vector3, b: Vector3, c: Vector3, color: Color = Color.WHITE,
		uvs: PackedVector2Array = [], group: int = FLAT
) -> void:
	var points: PackedVector3Array = [a, b, c]
	for i: int in 3:
		_tool.set_smooth_group(group)
		_tool.set_color(color)
		_tool.set_uv(uvs[i] if uvs.size() == 3 else Vector2.ZERO)
		_tool.add_vertex(points[i])


## Hộp đặt tâm tại gốc của xform. taper: tỉ lệ thu nhỏ của mặt trên.
func box(xform: Transform3D, size: Vector3, color: Color, taper: float = 1.0) -> void:
	var h: Vector3 = size * 0.5
	var t: float = taper
	var p: PackedVector3Array = [
		Vector3(-h.x, -h.y, -h.z), Vector3(h.x, -h.y, -h.z),
		Vector3(h.x, -h.y, h.z), Vector3(-h.x, -h.y, h.z),
		Vector3(-h.x * t, h.y, -h.z * t), Vector3(h.x * t, h.y, -h.z * t),
		Vector3(h.x * t, h.y, h.z * t), Vector3(-h.x * t, h.y, h.z * t)]
	for i: int in p.size():
		p[i] = xform * p[i]
	quad(p[4], p[5], p[6], p[7], color)
	quad(p[7], p[6], p[2], p[3], color)
	quad(p[6], p[5], p[1], p[2], color)
	quad(p[5], p[4], p[0], p[1], color)
	quad(p[4], p[7], p[3], p[0], color)
	quad(p[3], p[2], p[1], p[0], color)


## Nối các vòng điểm liền nhau thành vỏ. Mỗi vòng cùng số điểm; closed: vòng khép kín.
## colors: một màu cho mỗi vòng, hoặc một màu cho tất cả. smooth_group như ở triangle().
func shell(
		rings: Array[PackedVector3Array], colors: PackedColorArray, closed: bool = true,
		smooth_group: int = 1, uv_size: Vector2 = Vector2.ONE, uv_start: Vector2 = Vector2.ZERO
) -> void:
	for i: int in rings.size() - 1:
		var color: Color = colors[mini(i, colors.size() - 1)]
		var count: int = rings[i].size()
		var spans: int = count if closed else count - 1
		for j: int in spans:
			var k: int = (j + 1) % count
			var from := uv_start + uv_size * Vector2(float(j) / spans, float(i) / rings.size())
			var span := uv_size * Vector2(1.0 / spans, 1.0 / rings.size())
			quad(rings[i][j], rings[i][k], rings[i + 1][k], rings[i + 1][j], color,
					Rect2(from, span), smooth_group)


## Bịt một vòng điểm bằng quạt tam giác quanh tâm của nó.
func cap(points: PackedVector3Array, color: Color, flip: bool = false, uv: Rect2 = Rect2()) -> void:
	var center := Vector3.ZERO
	for p: Vector3 in points:
		center += p / points.size()
	for i: int in points.size():
		var j: int = (i + 1) % points.size()
		var uvs: PackedVector2Array = [uv.get_center()]
		for k: int in ([j, i] if flip else [i, j]):
			var angle: float = TAU * k / points.size()
			uvs.append(uv.get_center() + Vector2(cos(angle), sin(angle)) * uv.size * 0.5)
		if flip:
			triangle(center, points[j], points[i], color, uvs)
		else:
			triangle(center, points[i], points[j], color, uvs)


## Vòng tròn sides điểm quanh trục đi qua center theo hướng axis.
static func ring(
		center: Vector3, axis: Vector3, radius: float, sides: int, twist: float = 0.0
) -> PackedVector3Array:
	var up := axis.normalized()
	var side := Vector3.RIGHT if absf(up.dot(Vector3.RIGHT)) < 0.9 else Vector3.BACK
	var x := side.cross(up).normalized()
	var z := up.cross(x)
	var points: PackedVector3Array = []
	for i: int in sides:
		var angle: float = TAU * i / sides + twist
		points.append(center + (x * cos(angle) + z * sin(angle)) * radius)
	return points


## Ống đi theo các điểm của path, bán kính riêng tại mỗi điểm, hai đầu bịt kín.
func tube(
		path: PackedVector3Array, radii: PackedFloat32Array, sides: int, colors: PackedColorArray,
		smooth_group: int = 1
) -> void:
	var rings: Array[PackedVector3Array] = []
	for i: int in path.size():
		var before: Vector3 = path[maxi(i - 1, 0)]
		var after: Vector3 = path[mini(i + 1, path.size() - 1)]
		rings.append(ring(path[i], before - after, radii[mini(i, radii.size() - 1)], sides))
	shell(rings, colors, true, smooth_group)
	cap(rings[0], colors[0], true)
	cap(rings[-1], colors[colors.size() - 1])


## Một chiếc lá cho shaders/foliage.gdshader, đi theo path. widths: bề rộng tại mỗi điểm, mét.
## colors: màu tại mỗi điểm. sways: độ lay tại mỗi điểm. root: gốc cây (x, z).
func blade(
		path: PackedVector3Array, widths: PackedFloat32Array, colors: PackedColorArray,
		sways: PackedFloat32Array, root: Vector2
) -> void:
	for i: int in path.size() - 1:
		for corner: Vector2i in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(1, 1),
				Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1)]:
			var k: int = i + corner.x
			var before: Vector3 = path[maxi(k - 1, 0)]
			var after: Vector3 = path[mini(k + 1, path.size() - 1)]
			_tool.set_normal((after - before).normalized())
			_tool.set_color(colors[mini(k, colors.size() - 1)])
			_tool.set_uv(Vector2(widths[k] * 0.5 * corner.y, sways[k]))
			_tool.set_uv2(root)
			_tool.add_vertex(path[k])


func _close_surface() -> void:
	if _tool == null:
		return
	if not _is_foliage:
		_tool.generate_normals()
	_tool.index()
	_tool.set_material(_material)
	_tool.commit(_mesh)
	_mesh.surface_set_name(_mesh.get_surface_count() - 1, _surface_name)
	_tool = null
