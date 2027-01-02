extends RefCounted
## Gom các mảnh đơn giản (cầu, trụ, hộp, vòng, tấm vải rách gấu) theo khớp và vật liệu, rồi đóng thành một cảnh
## Outfit. Mỗi khớp mỗi vật liệu chỉ còn một mesh. Trục: mặt trước là -Z, tay trái ở -X.

const TOON := preload("res://shaders/toon.gdshader")
const STAR := preload("res://shaders/star_glow.gdshader")
const SIDES := 10

var _colors: Dictionary[StringName, Color] = {}
# "khớp/vật liệu" → mảng đỉnh, pháp tuyến, chỉ số
var _pieces: Dictionary[String, Piece] = {}
var _rng := RandomNumberGenerator.new()


class Piece:
	var points: PackedVector3Array = []
	var normals: PackedVector3Array = []
	var indices: PackedInt32Array = []


func _init(colors: Dictionary[StringName, Color], seed_value: int) -> void:
	_colors = colors
	_rng.seed = seed_value


## Cầu hoặc bầu dục; size là bề rộng, cao, sâu.
func ball(joint: String, material: StringName, at: Vector3, size: Vector3, turn := Vector3.ZERO) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = SIDES
	mesh.rings = 6
	_add(joint, material, mesh, _place(at, turn, size))


## Trụ hoặc nón cụt đứng; flat ép bề sâu. open là để hở đáy, như tay áo.
func tube(
		joint: String, material: StringName, at: Vector3, top: float, bottom: float, height: float,
		flat := 1.0, turn := Vector3.ZERO, open := false
) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = SIDES
	mesh.rings = 1
	mesh.cap_bottom = not open
	_add(joint, material, mesh, _place(at, turn, Vector3(1.0, 1.0, flat)))


func capsule(joint: String, material: StringName, at: Vector3, radius: float, height: float) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = SIDES
	mesh.rings = 3
	_add(joint, material, mesh, _place(at, Vector3.ZERO, Vector3.ONE))


func box(joint: String, material: StringName, at: Vector3, size: Vector3, turn := Vector3.ZERO) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	_add(joint, material, mesh, _place(at, turn, Vector3.ONE))


## Lăng trụ tam giác, đỉnh nhọn hướng lên: mái tóc, tai thú, túm lông.
func spike(joint: String, material: StringName, at: Vector3, size: Vector3, turn := Vector3.ZERO) -> void:
	var mesh := PrismMesh.new()
	mesh.size = size
	_add(joint, material, mesh, _place(at, turn, Vector3.ONE))


## Vòng nằm ngang: thắt lưng, cổ áo, còng. radius tính tới giữa thân vòng.
func ring(
		joint: String, material: StringName, at: Vector3, radius: float, thick: float, flat := 1.0,
		turn := Vector3.ZERO
) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - thick
	mesh.outer_radius = radius + thick
	mesh.rings = 12
	mesh.ring_segments = 6
	_add(joint, material, mesh, _place(at, turn, Vector3(1.0, 1.0, flat)))


## Nửa vòng vải treo quanh hông. front là vạt trước. top, bottom: bán kính bề ngang ở trên và ở gấu. rag: phần
## chiều dài bị xé nham nhở ở gấu.
func skirt(
		joint: String, material: StringName, front: bool, top: float, bottom: float, length: float,
		flat := 0.8, rag := 0.12, lift := 0.0
) -> void:
	var rows: Array[PackedVector3Array] = []
	const COLUMNS := 12
	for step: float in [0.0, 0.5, 1.0]:
		var row: PackedVector3Array = []
		var radius := lerpf(top, bottom, step)
		for i: int in COLUMNS + 1:
			var angle := PI * i / COLUMNS
			var side := -1.0 if front else 1.0
			var torn := _tear(i, rag) if step == 1.0 else 0.0
			row.append(Vector3(
					cos(angle) * radius, lift - length * (step - torn), side * sin(angle) * radius * flat))
		rows.append(row)
	_grid(joint, material, rows, Vector3(0.0, lift - length, 0.0))


## Tấm vải buông từ vai: áo choàng, khăn. Rộng dần từ width tới spread, phồng ra sau bulge mét.
func cloth(
		joint: String, material: StringName, at: Vector3, width: float, spread: float, length: float,
		bulge := 0.05, rag := 0.15, slant := 0.0
) -> void:
	var rows: Array[PackedVector3Array] = []
	const COLUMNS := 8
	const ROWS := 4
	for j: int in ROWS + 1:
		var step := float(j) / ROWS
		var row: PackedVector3Array = []
		for i: int in COLUMNS + 1:
			var across := 2.0 * i / COLUMNS - 1.0
			var torn := _tear(i, rag) if j == ROWS else 0.0
			row.append(at + Vector3(
					across * lerpf(width, spread, step) * 0.5 + slant * step,
					-length * (step - torn), (1.0 - across * across) * bulge + bulge * step))
		rows.append(row)
	_grid(joint, material, rows, at + Vector3(0.0, -length * 0.5, -1.0))


## Còng sắt đã đứt quanh cổ tay, cổ chân, kèm vài mắt xích còn lủng lẳng.
func shackle(joint: String, at: Vector3, radius: float, links: int, side: float) -> void:
	tube(joint, &"iron", at, radius, radius, 0.045)
	for i: int in links:
		ring(joint, &"iron", at + Vector3(side * radius * 1.1, -0.035 - i * 0.042, 0.0), 0.02, 0.007, 1.6,
				Vector3(90.0, 90.0 * (i % 2), 0.0))


## Đóng gói thành cảnh, node con đặt tên theo khớp.
func pack(title: String, height: float, joints: Dictionary[StringName, Vector3]) -> PackedScene:
	var outfit := Outfit.new()
	outfit.name = title
	outfit.height = height
	outfit.joints = joints
	for key: String in _pieces:
		var joint := key.get_slice("/", 0)
		if outfit.has_node(joint):
			continue
		var holder := Node3D.new()
		holder.name = joint
		outfit.add_child(holder)
		holder.owner = outfit
	attach(outfit)
	var scene := PackedScene.new()
	scene.pack(outfit)
	outfit.free()
	return scene


## Gắn các mảnh vào những node đã có sẵn dưới root, mỗi node trùng tên một khớp. Sau đó có thể đóng gói root.
func attach(root: Node) -> void:
	var materials: Dictionary[StringName, ShaderMaterial] = {}
	for key: String in _pieces:
		var joint := key.get_slice("/", 0)
		var material := StringName(key.get_slice("/", 1))
		if not materials.has(material):
			materials[material] = _material(material)
		var part := MeshInstance3D.new()
		part.name = String(material).to_pascal_case()
		part.mesh = _mesh(_pieces[key], "%s_%s" % [joint, material])
		part.material_override = materials[material]
		root.find_child(joint).add_child(part)
		part.owner = root


func _material(material: StringName) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.resource_name = material
	result.resource_scene_unique_id = "ShaderMaterial_" + material
	if material == &"star":
		result.shader = STAR
		return result
	# Vật liệu tên glow_…: mắt, tuyến độc phát sáng
	if material.begins_with("glow"):
		result.shader = STAR
		result.set_shader_parameter(&"color", _colors[material])
		result.set_shader_parameter(&"intensity", 1.6)
		return result
	result.shader = TOON
	result.set_shader_parameter(&"band_high", 0.45)
	result.set_shader_parameter(&"rim_strength", 0.5)
	result.set_shader_parameter(&"albedo", _colors[material])
	return result


func _mesh(piece: Piece, id: String) -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = piece.points
	arrays[Mesh.ARRAY_NORMAL] = piece.normals
	arrays[Mesh.ARRAY_INDEX] = piece.indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.resource_scene_unique_id = "ArrayMesh_" + id
	return mesh


## Phần gấu bị rách ở cột thứ i: răng cưa không đều.
func _tear(i: int, rag: float) -> float:
	return rag * (_rng.randf_range(0.45, 1.0) if i % 2 == 1 else _rng.randf_range(0.0, 0.35))


func _place(at: Vector3, turn: Vector3, size: Vector3) -> Transform3D:
	return Transform3D(Basis.from_euler(turn * (PI / 180.0)) * Basis.from_scale(size), at)


func _add(joint: String, material: StringName, mesh: PrimitiveMesh, place: Transform3D) -> void:
	var arrays := mesh.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var normal_basis := place.basis.inverse().transposed()
	for i: int in points.size():
		points[i] = place * points[i]
		normals[i] = (normal_basis * normals[i]).normalized()
	_join(joint, material, points, normals, indices)


## Lưới điểm thành mặt cong trơn; mặt ngoài là phía quay lưng lại center.
func _grid(joint: String, material: StringName, rows: Array[PackedVector3Array], center: Vector3) -> void:
	var points: PackedVector3Array = []
	var normals: PackedVector3Array = []
	var indices: PackedInt32Array = []
	var columns := rows[0].size()
	for row: PackedVector3Array in rows:
		points.append_array(row)
	for j: int in rows.size():
		for i: int in columns:
			var across := rows[j][mini(i + 1, columns - 1)] - rows[j][maxi(i - 1, 0)]
			var down := rows[mini(j + 1, rows.size() - 1)][i] - rows[maxi(j - 1, 0)][i]
			var normal := across.cross(down).normalized()
			var outward := rows[j][i] - center
			outward.y = 0.0
			normals.append(-normal if normal.dot(outward) < 0.0 else normal)
			if i < columns - 1 and j < rows.size() - 1:
				var at := j * columns + i
				indices.append_array([at, at + 1, at + columns + 1, at, at + columns + 1, at + columns])
	_join(joint, material, points, normals, indices)


## Nối vào mesh của khớp này. Mặt trước của Godot là chiều kim đồng hồ: tam giác nào ngược với pháp tuyến thì lật.
func _join(
		joint: String, material: StringName, points: PackedVector3Array, normals: PackedVector3Array,
		indices: PackedInt32Array
) -> void:
	var key := "%s/%s" % [joint, material]
	if not _pieces.has(key):
		_pieces[key] = Piece.new()
	var piece := _pieces[key]
	var base := piece.points.size()
	piece.points.append_array(points)
	piece.normals.append_array(normals)
	for i: int in range(0, indices.size(), 3):
		var a := indices[i]
		var b := indices[i + 1]
		var c := indices[i + 2]
		var face := (points[a] - points[c]).cross(points[a] - points[b])
		if face.length_squared() < 1e-14:
			continue
		var flipped := face.dot(normals[a] + normals[b] + normals[c]) < 0.0
		piece.indices.append_array([base + a, base + (c if flipped else b), base + (b if flipped else c)])
