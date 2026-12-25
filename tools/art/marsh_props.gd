extends RefCounted
## Dựng mesh của vật trang trí ở đầm (S2-07): bụi lau, đèn lồng, thuyền, cây liễu. Scene đặt vào cảnh
## (bui_lau_01.tscn…) viết tay và chỉ trỏ tới mesh, nên dựng lại không mất chỗ sửa trong scene.
## Gốc của mesh: bụi lau, cây liễu và cột đèn ở mặt đất, thân đèn ở chỗ treo, thuyền ở mặt nước.

const ArtPalette := preload("res://tools/art/art_palette.gd")
const MeshKit := preload("res://tools/art/mesh_kit.gd")
const TOON: Shader = preload("res://shaders/toon.gdshader")
const FOLIAGE: Shader = preload("res://shaders/foliage.gdshader")

## Độ cao chỗ treo đèn trên cột.
const LANTERN_HOOK := Vector3(0.42, 1.98, 0.0)

var _palette: ArtPalette
var _rng := RandomNumberGenerator.new()


func _init(palette: ArtPalette) -> void:
	_palette = palette


## Tên file (không đuôi) → mesh.
func build_all() -> Dictionary[String, ArrayMesh]:
	return {
		"bui_lau_01": _reeds("bui_lau_01", 31, 36, 6, 1.0),
		"bui_lau_02": _reeds("bui_lau_02", 32, 24, 3, 0.72),
		"den_long_cot": _lantern_post(),
		"den_long_01": _lantern(),
		"thuyen_01": _boat(),
		"lieu_01": _willow(),
	}


# --- Bụi lau ---


## leaves lá dài uốn cong, plumes thân có bông. scale: chiều cao so với bụi lớn.
func _reeds(id: String, seed_value: int, leaves: int, plumes: int, scale: float) -> ArrayMesh:
	_rng.seed = seed_value
	var kit := MeshKit.new()
	kit.start(_foliage_material("lau"), id, true)
	for i: int in leaves:
		var root: Vector2 = _disc(0.24)
		var height: float = _rng.randf_range(0.55, 1.35) * scale
		var bend: Vector2 = root.normalized() * _rng.randf_range(0.1, 0.42) + Vector2(0.06, 0.02)
		var droop: float = _rng.randf_range(0.0, 0.16)
		var path: PackedVector3Array = []
		var sways: PackedFloat32Array = []
		for k: int in 6:
			var t: float = k / 5.0
			var out: Vector2 = root + bend * t * t * height
			var y: float = height * (t - droop * t * t * t)
			path.append(Vector3(out.x, y, out.y))
			sways.append(y * y * 1.1)
		var tone: Array = [
			["reu_1", "reu_2", "reu_3", "reu_4", "reu_5"],
			["reu_1", "reu_2", "reu_3", "reu_3", "reu_4"],
			["reu_2", "reu_3", "reu_4", "lau_2", "lau_3"]][i % 3]
		kit.blade(path, [0.03, 0.05, 0.05, 0.042, 0.03, 0.015], _colors(tone), sways, root)
	for i: int in plumes:
		_plume(kit, _disc(0.17), _rng.randf_range(1.25, 1.75) * scale)
	return kit.finish(id)


## Thân lau thẳng, trên cùng là bông nghiêng theo gió, xòe thành nhiều sợi.
func _plume(kit: MeshKit, root: Vector2, height: float) -> void:
	var lean: Vector2 = _disc(0.14) + Vector2(0.12, -0.05)
	var path: PackedVector3Array = []
	var sways: PackedFloat32Array = []
	for k: int in 5:
		var t: float = k / 4.0
		var out: Vector2 = root + lean * t * t
		path.append(Vector3(out.x, height * t, out.y))
		sways.append(height * height * t * t)
	kit.blade(path, [0.03, 0.027, 0.025, 0.023, 0.021],
			_colors(["reu_2", "reu_3", "lau_2", "lau_2", "lau_3"]), sways, root)
	# Bông: vài sợi mềm cùng ngả theo gió, sợi sau tối hơn
	var neck: Vector3 = path[4]
	var sway: float = sways[4]
	for strand: int in 4:
		var length: float = _rng.randf_range(0.3, 0.4) * (1.0 - strand * 0.14)
		var fall: float = 0.1 + strand * 0.09
		var plume: PackedVector3Array = []
		var plume_sways: PackedFloat32Array = []
		for k: int in 6:
			var t: float = k / 5.0
			plume.append(neck + Vector3(
					lean.x * t + fall * t * t, length * (t - fall * 1.6 * t * t) - 0.06,
					lean.y * t + (strand - 1.5) * 0.03 * t))
			plume_sways.append(sway * (1.0 + 0.35 * t))
		var tones: Array = ["lau_2", "lau_3", "lau_4", "lau_4", "lau_4", "lau_3"]
		if strand >= 2:
			tones = ["lau_2", "lau_2", "lau_3", "lau_3", "lau_4", "lau_3"]
		kit.blade(plume, [0.02, 0.036, 0.05, 0.046, 0.032, 0.014], _colors(tones), plume_sways,
				root)


# --- Cây liễu ---


## Cây liễu cao khoảng 4,5 m: thân và cành chính là ống, nhành rủ là lá mảnh lay theo gió.
func _willow() -> ArrayMesh:
	_rng.seed = 23
	var kit := MeshKit.new()
	kit.start(_solid_material("than_lieu"), "than")
	var trunk: PackedVector3Array = [
		Vector3(0, -0.2, 0), Vector3(0.03, 0.5, 0.02), Vector3(-0.08, 1.2, 0.05),
		Vector3(-0.05, 1.9, -0.02), Vector3(0.1, 2.5, -0.04)]
	kit.tube(trunk, [0.3, 0.21, 0.18, 0.16, 0.12], 9, _colors(["go_1", "go_2", "go_2", "go_3"]))
	for i: int in 5:
		var angle: float = TAU * i / 5.0 + 0.3
		var foot := Vector3(cos(angle) * 0.34, -0.08, sin(angle) * 0.34)
		kit.tube([foot, foot * 0.55 + Vector3.UP * 0.16, Vector3(0, 0.42, 0)],
				[0.05, 0.075, 0.08], 5, _colors(["go_1", "go_2"]))
	var limbs: Array[PackedVector3Array] = []
	for i: int in 7:
		var angle: float = TAU * i / 7.0 + _rng.randf_range(-0.25, 0.25)
		var out := Vector3(cos(angle), 0, sin(angle))
		var start: Vector3 = trunk[3].lerp(trunk[4], _rng.randf())
		var reach: float = _rng.randf_range(0.75, 1.25)
		var limb: PackedVector3Array = [
			start, start + out * reach * 0.35 + Vector3.UP * _rng.randf_range(0.55, 0.8),
			start + out * reach * 0.8 + Vector3.UP * _rng.randf_range(0.95, 1.35),
			start + out * reach * 1.2 + Vector3.UP * _rng.randf_range(0.95, 1.3)]
		kit.tube(limb, [0.09, 0.065, 0.04, 0.02], 6, _colors(["go_2", "go_2", "go_3"]))
		limbs.append(limb)
	var crown: PackedVector3Array = [trunk[4], trunk[4] + Vector3(0.05, 0.7, 0.0),
			trunk[4] + Vector3(-0.1, 1.35, 0.1), trunk[4] + Vector3(-0.2, 1.6, 0.15)]
	kit.tube(crown, [0.1, 0.07, 0.04, 0.02], 6, _colors(["go_2", "go_3"]))
	limbs.append(crown)
	kit.start(_foliage_material("la_lieu"), "la", true)
	for i: int in 340:
		_willow_strand(kit, limbs[i % limbs.size()], i)
	return kit.finish("lieu_01")


## Nhành mọc từ một chỗ trên cành, vồng ra ngoài rồi rủ gần thẳng đứng. Nhành sát thân tối hơn.
func _willow_strand(kit: MeshKit, limb: PackedVector3Array, index: int) -> void:
	# Một phần tư số nhành phủ ngắn trên đỉnh tán, che cành trần
	var is_cap: bool = index % 4 == 3
	var along: float = _rng.randf_range(0.5 if is_cap else 0.9, 2.99)
	var step: int = floori(along)
	var start: Vector3 = limb[step].lerp(limb[mini(step + 1, 3)], along - step)
	start.y += 0.12 if is_cap else 0.03
	var angle: float = _rng.randf() * TAU
	var out := Vector3(start.x, 0, start.z).normalized() * 0.7 + Vector3(cos(angle), 0, sin(angle))
	out = out.normalized() * _rng.randf_range(0.18, 0.62)
	var length: float = _rng.randf_range(1.0, 2.1)
	length = minf(length, start.y - _rng.randf_range(0.7, 1.5)) * (0.45 if is_cap else 1.0)
	var path: PackedVector3Array = []
	var sways: PackedFloat32Array = []
	for k: int in 8:
		var t: float = k / 7.0
		var spread: float = 1.0 - pow(1.0 - t, 2.2)
		path.append(start + out * spread + Vector3(0, 0.22 * sin(minf(t * 3.0, PI)) - length * t * t, 0)
				+ Vector3(0, -length * 0.25 * t, 0))
		sways.append(1.0 + 3.2 * t * t)
	var outer: bool = Vector2(start.x + out.x, start.z + out.z).length() > 1.0
	var tones: Array = ["reu_2", "reu_3", "reu_3", "reu_4", "reu_4", "reu_5", "reu_5", "reu_5"]
	if not outer or index % 4 == 0:
		tones = ["reu_1", "reu_2", "reu_2", "reu_3", "reu_3", "reu_3", "reu_4", "reu_4"]
	kit.blade(path, [0.03, 0.06, 0.075, 0.08, 0.075, 0.065, 0.05, 0.025], _colors(tones), sways,
			Vector2(start.x, start.z))


# --- Đèn lồng ---


func _lantern_post() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("go"), "cot")
	var wood: PackedColorArray = _colors(["go_2", "go_3", "go_3", "go_3"])
	kit.tube([Vector3(0, -0.1, 0), Vector3(0.01, 0.7, 0), Vector3(-0.01, 1.5, 0),
			Vector3(0.0, 2.2, 0)], [0.05, 0.045, 0.042, 0.038], 8, wood)
	# Tay đòn và thanh chống
	kit.tube([Vector3(-0.12, 2.08, 0), Vector3(0.2, 2.1, 0), Vector3(0.48, 2.06, 0)],
			[0.028, 0.026, 0.022], 6, _colors(["go_3"]))
	kit.tube([Vector3(0.02, 1.76, 0), Vector3(0.24, 2.07, 0)], [0.02, 0.018], 5, _colors(["go_2"]))
	# Dây buộc ở chỗ giao và đá chèn chân cột
	kit.tube([Vector3(0, 2.02, 0), Vector3(0, 2.15, 0)], [0.053, 0.053], 8, _colors(["lau_2"]))
	_rng.seed = 5
	for i: int in 5:
		var angle: float = TAU * i / 5.0 + 0.4
		var size: float = _rng.randf_range(0.11, 0.17)
		var basis := Basis.from_euler(Vector3(0.2 * i, angle, 0.15 * i))
		var tone: String = "da_3" if i % 2 == 0 else "da_2"
		kit.box(Transform3D(basis, Vector3(cos(angle), 0.0, sin(angle)) * 0.11
				+ Vector3(0, size * 0.25, 0)), Vector3(size, size * 0.8, size), _palette.color(tone),
				0.72)
	return kit.finish("den_long_cot")


## Thân đèn giấy hình trống, có nan tre, chụp gỗ hai đầu và tua. Gốc ở chỗ treo.
func _lantern() -> ArrayMesh:
	var kit := MeshKit.new()
	var paper: ShaderMaterial = _solid_material("giay_den")
	paper.set_shader_parameter("emission", _palette.color("den_1"))
	paper.set_shader_parameter("emission_energy", 0.75)
	kit.start(paper, "giay")
	var top := -0.17
	var height := 0.4
	var sides := 12
	var rings: Array[PackedVector3Array] = []
	var tones: PackedColorArray = []
	for i: int in 9:
		var t: float = i / 8.0
		var bulge: float = sqrt(maxf(1.0 - pow(t * 2.0 - 1.0, 2.0) * 0.72, 0.0))
		var groove: float = 0.985 if i % 2 == 0 else 1.0
		rings.append(MeshKit.ring(Vector3(0, top - height * t, 0), Vector3.UP,
				0.185 * bulge * groove, sides))
		tones.append(_palette.color("den_2" if i > 1 and i < 6 else "den_1"))
	kit.shell(rings, tones)
	kit.start(_solid_material("go"), "khung")
	var rim: PackedColorArray = _colors(["son_1"])
	kit.tube([Vector3(0, top + 0.035, 0), Vector3(0, top - 0.015, 0)], [0.1, 0.115], sides, rim)
	kit.tube([Vector3(0, top - height + 0.015, 0), Vector3(0, top - height - 0.035, 0)],
			[0.115, 0.095], sides, rim)
	kit.tube([Vector3.ZERO, Vector3(0, top + 0.03, 0)], [0.012, 0.012], 4, _colors(["go_1"]))
	kit.tube([Vector3(0, top - height - 0.03, 0), Vector3(0, top - height - 0.1, 0),
			Vector3(0, top - height - 0.24, 0)], [0.012, 0.026, 0.02], 5,
			_colors(["den_1", "son_2", "son_2"]))
	return kit.finish("den_long_01")


# --- Thuyền ---


## Thuyền nan dài 4,4 m, mũi hướng +x, mui cong lợp cót ở giữa. y = 0 là mặt nước.
func _boat() -> ArrayMesh:
	_rng.seed = 77
	var kit := MeshKit.new()
	kit.start(_solid_material("thuyen", 0.02), "thuyen")
	var outer: Array[PackedVector3Array] = []
	var inner: Array[PackedVector3Array] = []
	var stations := 14
	for i: int in stations + 1:
		var t: float = float(i) / stations * 2.0 - 1.0
		outer.append(_hull_section(t, 0.0))
		inner.append(_hull_section(t, 0.045))
	_hull_side(kit, outer, ["go_3", "go_2", "go_2", "go_1"])
	_hull_side(kit, inner, ["go_4", "go_4", "go_3", "go_3"])
	# Mép mạn thuyền
	for side: int in [0, outer[0].size() - 1]:
		for i: int in stations:
			var lift := Vector3(0, 0.03, 0)
			kit.quad(outer[i][side] + lift, outer[i + 1][side] + lift, inner[i + 1][side] + lift,
					inner[i][side] + lift, _palette.color("go_5"))
			kit.quad(outer[i][side] + lift, outer[i + 1][side] + lift, outer[i + 1][side],
					outer[i][side], _palette.color("go_4"))
			kit.quad(inner[i][side] + lift, inner[i + 1][side] + lift, inner[i + 1][side],
					inner[i][side], _palette.color("go_3"))
	# Sàn thuyền và ván ngồi
	for x: float in [-1.35, 1.3]:
		kit.box(Transform3D(Basis.IDENTITY, Vector3(x, 0.2, 0)), Vector3(0.24, 0.035, 0.76),
				_palette.color("go_4"))
	for i: int in 9:
		kit.box(Transform3D(Basis.IDENTITY, Vector3(-1.2 + i * 0.3, 0.03, 0)),
				Vector3(0.27, 0.03, 0.6), _palette.color("go_3" if i % 2 == 0 else "go_4"))
	_canopy(kit)
	# Sào chống gác dọc thuyền
	kit.tube([Vector3(-1.9, 0.5, 0.34), Vector3(1.95, 0.46, 0.4)], [0.022, 0.018], 5,
			_colors(["lau_2"]))
	return kit.finish("thuyen_01")


## Mặt cắt ngang của vỏ tại t (-1 đuôi, 1 mũi), từ mạn trái qua đáy sang mạn phải.
func _hull_section(t: float, inset: float) -> PackedVector3Array:
	var taper: float = 1.0 - pow(absf(t), 2.6)
	var half_width: float = maxf(0.5 * pow(taper, 0.62), 0.05) - inset
	var rise: float = pow(absf(t), 2.4)
	var gunwale: float = 0.27 + 0.36 * rise
	var bottom: float = -0.2 + 0.5 * pow(absf(t), 3.2) + inset
	var points: PackedVector3Array = []
	for angle: float in [0.0, 0.2, 0.42, 0.72, 1.0]:
		points.append(Vector3(t * 2.2, lerpf(gunwale, bottom, pow(sin(angle * PI * 0.5), 1.25)),
				-half_width * cos(angle * PI * 0.5) * (1.0 - 0.12 * angle)))
	for i: int in range(3, -1, -1):
		points.append(points[i] * Vector3(1, 1, -1))
	return points


func _hull_side(kit: MeshKit, sections: Array[PackedVector3Array], tones: Array) -> void:
	for i: int in sections.size() - 1:
		for j: int in sections[i].size() - 1:
			var strake: int = mini(j, sections[i].size() - 2 - j)
			kit.quad(sections[i][j], sections[i + 1][j], sections[i + 1][j + 1], sections[i][j + 1],
					_palette.color(tones[strake]), Rect2(), 2 + strake)


## Mui vòm bằng cót: các dải đan sáng tối xen kẽ, nẹp tre ở hai mép và ở giữa.
func _canopy(kit: MeshKit) -> void:
	var from := -0.95
	var to := 0.85
	var strips := 18
	var arc := 14
	for layer: float in [0.0, 0.03]:
		for i: int in strips:
			for j: int in arc:
				var x0: float = lerpf(from, to, float(i) / strips)
				var x1: float = lerpf(from, to, float(i + 1) / strips)
				var tone: Color = _palette.color("lau_1")
				if layer == 0.0:
					tone = _palette.mix("lau_2", "lau_3", 0.45 if (i + j) % 2 == 0 else 0.15)
				kit.quad(_arch(x0, j, arc, layer), _arch(x1, j, arc, layer),
						_arch(x1, j + 1, arc, layer), _arch(x0, j + 1, arc, layer), tone,
						Rect2(), 9)
	for x: float in [from, (from + to) * 0.5, to]:
		var rib: PackedVector3Array = []
		for j: int in arc + 1:
			rib.append(_arch(x, j, arc, -0.018))
		kit.tube(rib, [0.026], 5, _colors(["go_3"]))


func _arch(x: float, step: int, steps: int, inset: float) -> Vector3:
	var angle: float = PI * step / steps
	return Vector3(x, 0.26 + (0.62 - inset) * sin(angle), -(0.49 - inset) * cos(angle))


# --- Dùng chung ---


func _disc(radius: float) -> Vector2:
	return Vector2.from_angle(_rng.randf() * TAU) * radius * sqrt(_rng.randf())


func _colors(names: Array) -> PackedColorArray:
	var result: PackedColorArray = []
	for color_name: String in names:
		result.append(_palette.color(color_name))
	return result


func _solid_material(id: String, waterline: float = -1000.0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = TOON
	material.resource_name = id
	material.resource_scene_unique_id = "ShaderMaterial_" + id
	material.set_shader_parameter("vertex_color", true)
	material.set_shader_parameter("waterline", waterline)
	return material


func _foliage_material(id: String) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = FOLIAGE
	material.resource_name = id
	material.resource_scene_unique_id = "ShaderMaterial_" + id
	material.set_shader_parameter("root_light", 0.0)
	return material
