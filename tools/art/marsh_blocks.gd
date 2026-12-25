extends RefCounted
## Dựng MeshLibrary của đầm (S1-09, S2-07) từ ảnh khối và bảng màu. Danh sách khối, ID và cách đặt:
## docs/phong-cach-art.md, mục 5. ID là số GridMap ghi vào cảnh: không đổi ID của khối đã có.
##
## Mỗi ô 1 m, gốc ở tâm ô. Ô nền nằm ở tầng y = -1 nên mặt đất là y = 0,5 của khối.

const ArtPalette := preload("res://tools/art/art_palette.gd")
const MeshKit := preload("res://tools/art/mesh_kit.gd")
const TOON: Shader = preload("res://shaders/toon.gdshader")
const FOLIAGE: Shader = preload("res://shaders/foliage.gdshader")

## Mặt đất, mặt nước (thấp hơn đất 0,35 m) và đáy nước, theo trục của khối nền.
const GROUND := 0.5
const WATER := 0.15
const BED := -0.4
## Nước chặn người đi bằng khối va chạm vô hình cao tới đây.
const BLOCK_TOP := 1.5
## Bờ nước nằm cách mép ô chừng này, để hai ô bờ cạnh nhau nối liền.
const BANK := 0.25
## Độ cao mặt nước so với gốc của khối cây nước, đặt ở tầng y = 0.
const PLANT_WATER := -0.85
## Độ mạnh mảng sáng tối của đất và cỏ.
const MACRO := 0.24
## Bề rộng trung bình của viền cỏ.
const FRINGE := 0.13

const GROUP_GROUND := "Nền"
const GROUP_WATER := "Nước"
const GROUP_BUILT := "Công trình"
const GROUP_PLANT := "Cây"

var _palette: ArtPalette
var _textures: Dictionary[String, Texture2D]
var _water: Material
var _library := MeshLibrary.new()
var _materials: Dictionary[String, ShaderMaterial] = {}
var _shapes: Dictionary[String, Shape3D] = {}
var _rng := RandomNumberGenerator.new()


func _init(
		palette: ArtPalette, textures: Dictionary[String, Texture2D], water: Material
) -> void:
	_palette = palette
	_textures = textures
	_water = water


func build() -> MeshLibrary:
	_cube(0, "dat_01", MACRO)
	_cube(1, "bun_01", 0.08)
	_water_block()
	_shore_block(3, "mep_nuoc_01", _straight_bank())
	_cube(4, "lau_01", 0.1)
	_deck_block(5, "van_go_01", false)
	_cube(6, "da_01", 0.0)
	_ramp_block()
	_shore_block(8, "mep_nuoc_02", _convex_bank())
	_shore_block(9, "mep_nuoc_03", _concave_bank())
	_cube(10, "da_lat_01", 0.06)
	_steps_block()
	_deck_block(12, "van_go_02", true)
	_palisade_block()
	_grass_block(14, "co_01", 11, Vector2(0.1, 0.2), false)
	_grass_block(15, "co_02", 9, Vector2(0.18, 0.36), true)
	_lotus_block(16, "sen_01", 5, false)
	_lotus_block(17, "sen_02", 4, true)
	_fringe_block(18, "co_vien_01", [Vector2(0.5, 0.5), Vector2(-0.5, 0.5)])
	_fringe_block(19, "co_vien_02",
			[Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)])
	_fringe_block(20, "co_vien_03", [Vector2(0.5, 0.5)])
	return _library


# --- Khối nền ---


func _cube(id: int, block_name: String, macro: float) -> void:
	var kit := MeshKit.new()
	kit.start(_block_material(block_name, macro), block_name)
	_textured_box(kit, Vector3.ZERO, Vector3.ONE)
	_add(id, block_name, kit, GROUP_GROUND, [_box_shape(Vector3.ONE), Transform3D.IDENTITY])


func _ramp_block() -> void:
	var kit := MeshKit.new()
	kit.start(_block_material("dat_01", MACRO), "dat_01")
	var h := 0.5
	var slope: PackedVector3Array = [
		Vector3(-h, h, -h), Vector3(h, h, -h), Vector3(h, -h, h), Vector3(-h, -h, h)]
	kit.quad(slope[0], slope[1], slope[2], slope[3], Color.WHITE, Rect2(0, 0, 1, 0.5))
	var low := Vector2(0, 1)
	kit.triangle(slope[1], Vector3(h, -h, -h), slope[2], Color.WHITE,
			[Vector2(1, 0.5), Vector2(1, 1), low])
	kit.triangle(slope[0], slope[3], Vector3(-h, -h, -h), Color.WHITE,
			[Vector2(0, 0.5), Vector2(1, 1), low])
	kit.quad(slope[1], slope[0], Vector3(-h, -h, -h), Vector3(h, -h, -h), Color.WHITE,
			Rect2(0, 0.5, 1, 0.5))
	_add(7, "dat_doc_01", kit, GROUP_GROUND, [_ramp_shape(), Transform3D.IDENTITY])


# --- Nước và bờ ---


func _water_block() -> void:
	var kit := MeshKit.new()
	_water_surface(kit)
	var size := Vector3(1, BLOCK_TOP + 0.5, 1)
	_add(2, "nuoc_01", kit, GROUP_WATER, [
		_box_shape(size), Transform3D(Basis.IDENTITY, Vector3(0, size.y * 0.5 - 0.5, 0))])


## Mặt nước và đáy của một ô.
func _water_surface(kit: MeshKit) -> void:
	var h := 0.5
	kit.start(_water, "nuoc")
	kit.quad(Vector3(-h, WATER, -h), Vector3(h, WATER, -h), Vector3(h, WATER, h),
			Vector3(-h, WATER, h))
	kit.start(_color_material("day_nuoc", BED + 0.1), "day_nuoc")
	kit.quad(Vector3(-h, BED, -h), Vector3(h, BED, -h), Vector3(h, BED, h),
			Vector3(-h, BED, h), _palette.color("bun_1"))


## Đường mép bờ nhìn từ trên (x, z), đi từ trái sang phải khi đứng trên đất nhìn ra nước.
## x, y: điểm trên mép; z, w: hướng ra nước.
func _straight_bank() -> PackedVector4Array:
	var line: PackedVector4Array = []
	for i: int in 9:
		var t: float = i / 8.0
		# Lượn nhẹ, về 0 ở hai đầu để nối được với ô bên cạnh
		var wobble: float = sin(t * TAU) * 0.045 + sin(t * TAU * 2.0) * 0.02
		line.append(Vector4(0.5 - t, BANK + wobble, 0, 1))
	return line


## Góc lồi: đất ở góc (-x, -z), nước ở hai cạnh +x và +z.
func _convex_bank() -> PackedVector4Array:
	var line: PackedVector4Array = [Vector4(BANK, -0.5, 1, 0)]
	var center := Vector2(-0.22, -0.22)
	for i: int in 9:
		var direction := Vector2.from_angle(PI * 0.5 * i / 8.0)
		var point: Vector2 = center + direction * (BANK - center.x)
		line.append(Vector4(point.x, point.y, direction.x, direction.y))
	line.append(Vector4(-0.5, BANK, 0, 1))
	return line


## Góc lõm: đất gần kín ô, nước chỉ ở góc (+x, +z).
func _concave_bank() -> PackedVector4Array:
	var line: PackedVector4Array = []
	for i: int in 7:
		var direction := Vector2.from_angle(-PI * 0.5 - PI * 0.5 * i / 6.0)
		var point: Vector2 = Vector2(0.5, 0.5) + direction * BANK
		line.append(Vector4(point.x, point.y, -direction.x, -direction.y))
	return line


func _shore_block(id: int, block_name: String, line: PackedVector4Array) -> void:
	var kit := MeshKit.new()
	kit.start(_block_material("mep_nuoc_01", MACRO, WATER), "mep_nuoc_01")
	# Mặt đất: bờ thẳng nối về cạnh sau của ô, hai loại góc nối về góc (-x, -z)
	var straight: bool = id == 3
	for i: int in line.size() - 1:
		var a := Vector3(line[i].x, GROUND, line[i].y)
		var b := Vector3(line[i + 1].x, GROUND, line[i + 1].y)
		if straight:
			kit.quad(Vector3(b.x, GROUND, -0.5), Vector3(a.x, GROUND, -0.5), a, b)
		else:
			kit.triangle(Vector3(-0.5, GROUND, -0.5), a, b)
	if id == 9:
		kit.triangle(Vector3(-0.5, GROUND, -0.5), Vector3(0.5, GROUND, -0.5),
				Vector3(line[0].x, GROUND, line[0].y))
		var last: Vector4 = line[line.size() - 1]
		kit.triangle(Vector3(-0.5, GROUND, -0.5), Vector3(last.x, GROUND, last.y),
				Vector3(-0.5, GROUND, 0.5))
	# Vách bờ dốc dần ra nước. x: khoảng ra khỏi mép, y: độ cao
	var profile: PackedVector2Array = [
		Vector2(0, GROUND), Vector2(0.03, 0.4), Vector2(0.07, 0.22), Vector2(0.12, 0.08),
		Vector2(0.18, -0.1), Vector2(BANK, BED)]
	var rings: Array[PackedVector3Array] = []
	for step: Vector2 in profile:
		var ring: PackedVector3Array = []
		for p: Vector4 in line:
			ring.append(Vector3(p.x + p.z * step.x, step.y, p.y + p.w * step.x))
		rings.append(ring)
	for i: int in rings.size() - 1:
		var from: float = 0.5 + (GROUND - profile[i].y) * 0.5
		var to: float = 0.5 + (GROUND - profile[i + 1].y) * 0.5
		for j: int in line.size() - 1:
			var u: float = float(j) / (line.size() - 1)
			kit.quad(rings[i][j + 1], rings[i][j], rings[i + 1][j], rings[i + 1][j + 1],
					Color.WHITE, Rect2(u, from, 1.0 / (line.size() - 1), to - from), 1)
	_water_surface(kit)
	_add(id, block_name, kit, GROUP_WATER, _shore_shapes(id))


## Sàn cho phần đất, khối chặn cao cho phần nước.
func _shore_shapes(id: int) -> Array:
	var land: float = 0.5 + BANK
	var height: float = BLOCK_TOP + 0.5
	var y: float = height * 0.5 - 0.5
	var middle: float = (BANK - 0.5) * 0.5
	var edge: float = (BANK + 0.5) * 0.5
	var shapes: Array = [_box_shape(Vector3.ONE), Transform3D.IDENTITY]
	if id == 3 or id == 8:
		shapes.append_array([_box_shape(Vector3(1, height, BANK)), _at(0, y, edge)])
	if id == 8:
		shapes.append_array([_box_shape(Vector3(BANK, height, land)), _at(edge, y, middle)])
	if id == 9:
		shapes.append_array([_box_shape(Vector3(BANK, height, BANK)), _at(edge, y, edge)])
	return shapes


# --- Công trình ---


## Sàn ván trên nước, ván dài theo trục x. with_posts: thêm cọc ở đầu ván phía +x.
func _deck_block(id: int, block_name: String, with_posts: bool) -> void:
	_rng.seed = 40 + id
	var kit := MeshKit.new()
	kit.start(_block_material("van_go_01", 0.0, WATER), "van_go_01")
	for i: int in 4:
		var drop: float = _rng.randf_range(0.0, 0.018)
		var size := Vector3(1.0 + _rng.randf_range(0.0, 0.07), 0.07, 0.232)
		var center := Vector3(
				_rng.randf_range(-0.015, 0.015), GROUND - 0.035 - drop, (i - 1.5) * 0.25)
		_textured_box(kit, center, size, Rect2(0, i * 0.125, 1, 0.125), Rect2(0, 0.5, 1, 0.045))
	for x: float in [-0.3, 0.3]:
		_textured_box(kit, Vector3(x, GROUND - 0.14, 0), Vector3(0.1, 0.13, 1.0),
				Rect2(0, 0.42, 1, 0.05), Rect2(0, 0.62, 1, 0.06))
	if with_posts:
		kit.start(_block_material("coc_go_01", 0.0, WATER, "coc_go_ngam"), "coc_go_01")
		_log(kit, Vector2(0.45, 0.0), BED, GROUND + 0.28, 0.07)
	_water_surface(kit)
	_add(id, block_name, kit, GROUP_BUILT, [_box_shape(Vector3.ONE), Transform3D.IDENTITY])


## Bốn bậc đá cao 1 m, đi lên về phía -z; va chạm là mặt dốc như dat_doc_01.
func _steps_block() -> void:
	var kit := MeshKit.new()
	kit.start(_block_material("da_bac_01", 0.0), "da_bac_01")
	for i: int in 4:
		var top: float = -0.5 + (i + 1) * 0.25
		var center := Vector3(0, top - 0.5, 0.375 - i * 0.25)
		var size := Vector3(1.0, 1.0, 0.25)
		if i < 3:
			size.z += 0.02
		_textured_box(kit, center, size, Rect2(0, i * 0.125, 1, 0.125),
				Rect2(0, 0.5, 1, 0.5))
	_add(11, "da_bac_01", kit, GROUP_BUILT, [_ramp_shape(), Transform3D.IDENTITY])


## Hàng cọc rào, đặt ở tầng y = 0, dài theo trục x.
func _palisade_block() -> void:
	_rng.seed = 53
	var kit := MeshKit.new()
	kit.start(_block_material("coc_go_01", 0.0), "coc_go_01")
	for i: int in 4:
		var at := Vector2((i - 1.5) * 0.25, _rng.randf_range(-0.03, 0.03))
		_log(kit, at, -0.5, _rng.randf_range(0.42, 0.72), _rng.randf_range(0.115, 0.13))
	var size := Vector3(1, 1.3, 0.28)
	_add(13, "coc_go_01", kit, GROUP_BUILT, [_box_shape(size), _at(0, size.y * 0.5 - 0.5, 0)])


## Cọc tròn: vỏ dùng mặt bên của ảnh, đầu cọc dùng vòng tuổi ở mặt trên.
func _log(kit: MeshKit, at: Vector2, bottom: float, top: float, radius: float) -> void:
	var sides := 10
	var low: PackedVector3Array = MeshKit.ring(Vector3(at.x, bottom, at.y), Vector3.UP, radius,
			sides)
	var high: PackedVector3Array = MeshKit.ring(Vector3(at.x, top, at.y), Vector3.UP,
			radius * 0.94, sides)
	for i: int in sides:
		var j: int = (i + 1) % sides
		var u: float = float(i) / sides + at.x
		kit.quad(high[i], high[j], low[j], low[i], Color.WHITE,
				Rect2(u, 0.5, 1.0 / sides, minf(top - bottom, 1.0) * 0.5), 1)
	kit.cap(high, Color.WHITE, false, Rect2(0.08, 0.04, 0.84, 0.42))


# --- Cây ---


func _grass_block(id: int, block_name: String, tufts: int, height: Vector2, tall: bool) -> void:
	_rng.seed = 70 + id
	var kit := MeshKit.new()
	kit.start(_foliage_material("co", -0.5, 1.0), block_name, true)
	for i: int in tufts:
		var root := Vector2(_rng.randf_range(-0.48, 0.48), _rng.randf_range(-0.48, 0.48))
		_tuft(kit, root, _rng.randf_range(height.x, height.y), tall and i % 3 == 0)
	if tall:
		for i: int in 3:
			_wildflower(kit, "lau_4" if i > 0 else "sen_2")
	_add(id, block_name, kit, GROUP_PLANT, [], false)


## Hoa dại nhỏ: một cọng mảnh, bông rộng hai ba pixel.
func _wildflower(kit: MeshKit, color_name: String) -> void:
	var root := Vector2(_rng.randf_range(-0.45, 0.45), _rng.randf_range(-0.45, 0.45))
	var top: float = -0.5 + _rng.randf_range(0.16, 0.26)
	kit.blade([Vector3(root.x, -0.5, root.y), Vector3(root.x, top, root.y)], [0.02, 0.02],
			[_palette.color("reu_3"), _palette.color("reu_4")], [0.0, 0.2], root)
	var petal: Color = _palette.color(color_name)
	kit.blade([Vector3(root.x, top, root.y), Vector3(root.x, top + 0.045, root.y)],
			[0.06, 0.055], [petal, petal], [0.2, 0.22], root)


## Một túm vài lá cỏ mọc từ một gốc. dry: cỏ úa màu rơm.
func _tuft(kit: MeshKit, root: Vector2, height: float, dry: bool) -> void:
	for i: int in _rng.randi_range(4, 6):
		var lean := Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.02, 0.09)
		var h: float = height * _rng.randf_range(0.65, 1.0)
		var base := root + lean * 0.4
		var path: PackedVector3Array = [
			Vector3(base.x, -0.5, base.y),
			Vector3(base.x + lean.x * 0.3, -0.5 + h * 0.55, base.y + lean.y * 0.3),
			Vector3(base.x + lean.x, -0.5 + h, base.y + lean.y)]
		var tip: String = "lau_3" if dry else ("reu_5" if i % 3 > 0 else "reu_4")
		var colors: PackedColorArray = [
			_palette.color("reu_3"), _palette.color("lau_2" if dry else "reu_4"),
			_palette.color(tip)]
		kit.blade(path, [0.045, 0.036, 0.022], colors, [0.0, h * 0.45, h * 1.4], root)


## Viền cỏ: phủ mép ô đường, bùn, thảm lau nằm cạnh đất cỏ để ranh giới không còn là đường thẳng.
## corners: các góc ô nối thành cạnh giáp cỏ (một cạnh, hai cạnh kề); một điểm là chỉ giáp ở góc.
func _fringe_block(id: int, block_name: String, corners: PackedVector2Array) -> void:
	_rng.seed = 110 + id
	var kit := MeshKit.new()
	var y := -0.494
	var inner: PackedVector2Array = []
	var outer: PackedVector2Array = []
	if corners.size() == 1:
		for i: int in 7:
			var direction := Vector2.from_angle(PI + PI * 0.5 * i / 6.0)
			outer.append(corners[0])
			inner.append(corners[0] + direction * FRINGE)
	for i: int in corners.size() - 1:
		var along: Vector2 = corners[i + 1] - corners[i]
		var inward := Vector2(-along.y, along.x)
		if inward.dot(-corners[i] - along * 0.5) < 0.0:
			inward = -inward
		var steps := 12
		for k: int in steps + 1:
			var t: float = float(k) / steps
			var fixed: bool = k == 0 or k == steps
			var depth: float = FRINGE if fixed else FRINGE * _rng.randf_range(0.45, 1.75)
			var point: Vector2 = corners[i] + along * t
			outer.append(point)
			inner.append(point + inward * depth)
	kit.start(_block_material("dat_01", MACRO), "dat_01")
	for i: int in inner.size() - 1:
		kit.quad(Vector3(outer[i].x, y, outer[i].y), Vector3(outer[i + 1].x, y, outer[i + 1].y),
				Vector3(inner[i + 1].x, y, inner[i + 1].y), Vector3(inner[i].x, y, inner[i].y))
	kit.start(_foliage_material("co", -0.5, 1.0), block_name, true)
	for i: int in inner.size():
		if i % 2 == 1 or corners.size() == 1:
			var root: Vector2 = outer[i].lerp(inner[i], _rng.randf_range(0.5, 1.0))
			_tuft(kit, root, _rng.randf_range(0.09, 0.18), false)
	_add(id, block_name, kit, GROUP_PLANT, [], false)


## Lá sen nổi và lá sen vươn; with_flower: thêm một bông và một nụ.
func _lotus_block(id: int, block_name: String, pads: int, with_flower: bool) -> void:
	_rng.seed = 90 + id
	var kit := MeshKit.new()
	kit.start(_color_material("sen", PLANT_WATER + 0.015), block_name)
	for i: int in pads:
		var angle: float = TAU * i / pads + _rng.randf_range(-0.4, 0.4)
		var at := Vector2.from_angle(angle) * _rng.randf_range(0.2, 0.36)
		var raised: bool = i % 3 == 2
		var y: float = PLANT_WATER + (_rng.randf_range(0.16, 0.3) if raised else 0.02)
		_pad(kit, Vector3(at.x, y, at.y), _rng.randf_range(0.14, 0.24), raised)
	if with_flower:
		_flower(kit, Vector3(0.02, PLANT_WATER + 0.36, 0.05), 0.13, 1.0)
		_flower(kit, Vector3(-0.3, PLANT_WATER + 0.26, 0.3), 0.08, 0.35)
	_add(id, block_name, kit, GROUP_PLANT, [])


func _pad(kit: MeshKit, center: Vector3, radius: float, raised: bool) -> void:
	var notch: float = _rng.randf() * TAU
	var tilt := Vector2.from_angle(_rng.randf() * TAU) * (0.25 if raised else 0.0)
	var light: Color = _palette.color("reu_5" if raised else "reu_4")
	var dark: Color = _palette.color("reu_4" if raised else "reu_3")
	var sides := 11
	for i: int in sides - 1:
		var points: PackedVector3Array = [center + Vector3(0, -0.02 if raised else 0.0, 0)]
		for k: int in 2:
			var direction := Vector2.from_angle(notch + 0.25 + (TAU - 0.5) * (i + k) / (sides - 1.0))
			var rim: Vector2 = direction * radius
			points.append(center + Vector3(rim.x, 0.02 + rim.dot(tilt), rim.y))
		kit.triangle(points[0], points[1], points[2], light if i % 2 == 0 else dark)
	if raised:
		var foot := Vector3(center.x * 0.85, PLANT_WATER - 0.4, center.z * 0.85)
		kit.tube([foot, center], [0.012, 0.01], 4, [_palette.color("reu_3")])


## openness: 1 là nở, gần 0 là nụ.
func _flower(kit: MeshKit, center: Vector3, size: float, openness: float) -> void:
	for layer: int in 2:
		var count: int = 6 if layer == 0 else 5
		var spread: float = openness * (0.95 if layer == 0 else 0.55)
		for i: int in count:
			var angle: float = TAU * (i + layer * 0.5) / count
			var out := Vector3(cos(angle), 0, sin(angle))
			var side := Vector3(-out.z, 0, out.x)
			var middle: Vector3 = center + (out * spread * 0.75 + Vector3.UP * 0.5) * size
			var tip: Vector3 = center + (out * spread * 1.15 + Vector3.UP * 1.15) * size
			var width: float = size * lerpf(0.3, 0.42, openness)
			var base: Color = _palette.color("sen_2")
			kit.triangle(center, middle - side * width, middle + side * width, base)
			kit.triangle(middle - side * width, tip, middle + side * width,
					_palette.color("sen_1"))
	if openness > 0.6:
		kit.tube([center + Vector3.UP * size * 0.2, center + Vector3.UP * size * 0.65],
				[size * 0.2, size * 0.26], 6, [_palette.color("lau_3")])
	kit.tube([Vector3(center.x * 0.9, PLANT_WATER - 0.4, center.z * 0.9), center], [0.014, 0.012],
			4, [_palette.color("reu_3")])


# --- Dùng chung ---


## shapes: hình va chạm và vị trí xen kẽ nhau, đúng dạng của MeshLibrary.set_item_shapes().
func _add(
		id: int, block_name: String, kit: MeshKit, group: String, shapes: Array,
		casts_shadow: bool = true
) -> void:
	_library.create_item(id)
	_library.set_item_name(id, block_name)
	_library.set_item_mesh(id, kit.finish(block_name))
	_library.set_item_shapes(id, shapes)
	_library.set_item_category(id, group)
	if not casts_shadow:
		_library.set_item_mesh_cast_shadow(id, RenderingServer.SHADOW_CASTING_SETTING_OFF)


## Hộp dùng ảnh khối. top_uv, side_uv: vùng ảnh của mặt trên và của bốn mặt bên.
func _textured_box(
		kit: MeshKit, center: Vector3, size: Vector3, top_uv: Rect2 = Rect2(0, 0, 1, 0.5),
		side_uv: Rect2 = Rect2(0, 0.5, 1, 0.5)
) -> void:
	var a: Vector3 = center - size * 0.5
	var b: Vector3 = center + size * 0.5
	kit.quad(Vector3(a.x, b.y, a.z), Vector3(b.x, b.y, a.z), b, Vector3(a.x, b.y, b.z),
			Color.WHITE, top_uv)
	kit.quad(Vector3(a.x, b.y, b.z), b, Vector3(b.x, a.y, b.z), Vector3(a.x, a.y, b.z),
			Color.WHITE, side_uv)
	kit.quad(b, Vector3(b.x, b.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z),
			Color.WHITE, side_uv)
	kit.quad(Vector3(b.x, b.y, a.z), Vector3(a.x, b.y, a.z), a, Vector3(b.x, a.y, a.z),
			Color.WHITE, side_uv)
	kit.quad(Vector3(a.x, b.y, a.z), Vector3(a.x, b.y, b.z), Vector3(a.x, a.y, b.z), a,
			Color.WHITE, side_uv)
	kit.quad(Vector3(a.x, a.y, b.z), Vector3(b.x, a.y, b.z), Vector3(b.x, a.y, a.z), a,
			Color.WHITE, side_uv)


func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis.IDENTITY, Vector3(x, y, z))


func _box_shape(size: Vector3) -> BoxShape3D:
	var id: String = "%d_%d_%d" % [roundi(size.x * 100), roundi(size.y * 100), roundi(size.z * 100)]
	if not _shapes.has(id):
		var shape := BoxShape3D.new()
		shape.size = size
		shape.resource_scene_unique_id = "BoxShape3D_" + id
		_shapes[id] = shape
	return _shapes[id] as BoxShape3D


func _ramp_shape() -> ConvexPolygonShape3D:
	if not _shapes.has("doc"):
		var shape := ConvexPolygonShape3D.new()
		shape.points = [
			Vector3(-0.5, -0.5, -0.5), Vector3(0.5, -0.5, -0.5), Vector3(-0.5, -0.5, 0.5),
			Vector3(0.5, -0.5, 0.5), Vector3(-0.5, 0.5, -0.5), Vector3(0.5, 0.5, -0.5)]
		shape.resource_scene_unique_id = "ConvexPolygonShape3D_doc"
		_shapes["doc"] = shape
	return _shapes["doc"] as ConvexPolygonShape3D


## Vật liệu toon dùng ảnh khối texture_name. id: tên riêng khi một ảnh cần hai vật liệu.
func _block_material(
		texture_name: String, macro: float, waterline: float = -1000.0, id: String = ""
) -> ShaderMaterial:
	var material: ShaderMaterial = _material(texture_name if id.is_empty() else id, TOON)
	material.set_shader_parameter("albedo_texture", _textures[texture_name])
	material.set_shader_parameter("ground_uv", not texture_name.contains("go_01"))
	material.set_shader_parameter("macro_variation", macro)
	material.set_shader_parameter("waterline", waterline)
	return material


## Vật liệu toon lấy màu từ màu đỉnh.
func _color_material(id: String, waterline: float) -> ShaderMaterial:
	var material: ShaderMaterial = _material(id, TOON)
	material.set_shader_parameter("vertex_color", true)
	material.set_shader_parameter("waterline", waterline)
	return material


func _foliage_material(id: String, root_height: float, root_light: float) -> ShaderMaterial:
	var material: ShaderMaterial = _material(id, FOLIAGE)
	material.set_shader_parameter("root_height", root_height)
	material.set_shader_parameter("root_light", root_light)
	material.set_shader_parameter("macro_variation", MACRO)
	return material


func _material(id: String, shader: Shader) -> ShaderMaterial:
	if not _materials.has(id):
		var material := ShaderMaterial.new()
		material.shader = shader
		material.resource_name = id
		material.resource_scene_unique_id = "ShaderMaterial_" + id
		_materials[id] = material
	return _materials[id]
