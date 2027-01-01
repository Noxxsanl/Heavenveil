extends RefCounted
## Dựng mesh của vật trang trí ở Mở đầu (S12C-04, S12C-06): bệ chém, còng, giá tang vật, cáo thị, bàn rượu, sổ trảm,
## cột lửa, lan can, hòm gỗ, quan tài. Scene đặt vào cảnh chỉ trỏ tới mesh, nên dựng lại không mất chỗ sửa trong scene.
## Gốc của mesh ở mặt đất, trừ nắp quan tài: gốc ở bản lề, mép trái (−z) của nắp.

const ArtPalette := preload("res://tools/art/art_palette.gd")
const MeshKit := preload("res://tools/art/mesh_kit.gd")
const TOON: Shader = preload("res://shaders/toon.gdshader")

## Cỡ ngoài của quan tài: dài theo x, rộng theo z.
const COFFIN := Vector3(2.3, 0.62, 0.92)

var _palette: ArtPalette


func _init(palette: ArtPalette) -> void:
	_palette = palette


## Tên file (không đuôi) → mesh.
func build_all() -> Dictionary[String, ArrayMesh]:
	return {
		"be_chem_01": _block(),
		"cong_01": _shackles(),
		"gia_tang_vat_01": _rack(),
		"cao_thi_01": _notice_board(),
		"ban_ruou_01": _wine_table(),
		"ho_lo_01": _gourd(),
		"so_tram_01": _ledger(),
		"cot_lua_01": _brazier(),
		"lua_01": _fire(),
		"lan_can_01": _railing(),
		"hom_go_01": _crates(),
		"quan_tai_01": _coffin(),
		"nap_quan_tai_01": _coffin_lid(),
	}


## Thớt gỗ trên bệ đá, vết chém chồng nhau, hai vòng sắt để xích tử tù.
func _block() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("da"), "be")
	kit.box(_at(0, 0.09, 0), Vector3(2.6, 0.18, 2.0), _palette.color("da_2"), 0.97)
	kit.box(_at(0, 0.24, 0), Vector3(2.1, 0.14, 1.5), _palette.color("da_3"), 0.97)
	kit.start(_solid_material("go"), "thot")
	kit.box(_at(0, 0.5, 0), Vector3(0.95, 0.4, 0.52), _palette.color("go_2"), 0.94)
	kit.box(_at(0, 0.705, 0), Vector3(0.9, 0.02, 0.48), _palette.color("go_4"))
	for i: int in 4:
		kit.box(_at(-0.26 + i * 0.17, 0.716, 0.0, i * 0.35 - 0.5), Vector3(0.03, 0.012, 0.36), _palette.color("son_1"))
	kit.box(_at(0, 0.72, 0.2), Vector3(0.34, 0.012, 0.1), _palette.color("son_1"))
	kit.start(_solid_material("sat"), "xich")
	for side: int in [-1, 1]:
		_hoop(kit, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(side * 0.78, 0.36, 0.0)), 0.09)
		for i: int in 4:
			kit.box(_at(side * (0.84 + i * 0.07), 0.32 - i * 0.005, 0.03 * (i % 2), 0.4 * i), Vector3(0.07, 0.03, 0.04),
					_palette.color("da_1"))
	return kit.finish("be_chem_01")


## Còng gỗ đã đứt làm hai mảnh, mẩu xích văng quanh.
func _shackles() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("go"), "cong")
	kit.box(_at(-0.3, 0.05, 0.05, 0.5), Vector3(0.44, 0.09, 0.3), _palette.color("go_3"), 0.96)
	kit.box(_at(0.32, 0.05, -0.1, -0.35), Vector3(0.4, 0.09, 0.3), _palette.color("go_3"), 0.96)
	kit.box(_at(-0.28, 0.1, 0.05, 0.5), Vector3(0.14, 0.02, 0.14), _palette.color("toc_1"))
	kit.box(_at(0.3, 0.1, -0.1, -0.35), Vector3(0.14, 0.02, 0.14), _palette.color("toc_1"))
	kit.start(_solid_material("sat"), "xich")
	for i: int in 6:
		kit.box(_at(-0.05 + sin(i * 1.7) * 0.2, 0.02, 0.28 + cos(i * 2.3) * 0.16, i * 0.9), Vector3(0.09, 0.03, 0.05),
				_palette.color("da_3" if i % 2 == 0 else "da_2"))
	return kit.finish("cong_01")


## Giá gỗ ba chân có hai thanh ngang để gác vũ khí, thẻ tre treo lủng lẳng.
func _rack() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("go"), "gia")
	for side: int in [-1, 1]:
		kit.tube([Vector3(side * 1.05, 0, 0.18), Vector3(side * 1.0, 1.35, -0.06)], [0.05, 0.042], 7, _colors(["go_2"]))
		kit.tube([Vector3(side * 1.05, 0, -0.4), Vector3(side * 1.0, 1.1, -0.06)], [0.045, 0.04], 7, _colors(["go_1"]))
	kit.tube([Vector3(-1.2, 1.18, 0), Vector3(1.2, 1.2, 0)], [0.04, 0.04], 7, _colors(["go_3"]))
	kit.tube([Vector3(-1.15, 0.62, 0.08), Vector3(1.15, 0.6, 0.08)], [0.038, 0.038], 7, _colors(["go_3"]))
	for i: int in 5:
		var x := -0.9 + i * 0.42
		kit.box(_at(x, 1.03, 0.05, 0.0, 0.08 * (i - 2)), Vector3(0.09, 0.24, 0.015),
				_palette.color("lau_3" if i % 2 == 0 else "lau_2"))
		kit.box(_at(x, 1.05, 0.06, 0.0, 0.08 * (i - 2)), Vector3(0.02, 0.15, 0.01), _palette.color("toc_1"))
	return kit.finish("gia_tang_vat_01")


## Bảng cáo thị có mái, hai tờ giấy dán chồng.
func _notice_board() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("go"), "bang")
	for side: int in [-1, 1]:
		kit.tube([Vector3(side * 0.72, -0.05, 0), Vector3(side * 0.72, 1.95, 0)], [0.055, 0.05], 7, _colors(["go_1"]))
	kit.box(_at(0, 1.2, 0), Vector3(1.4, 0.95, 0.06), _palette.color("go_2"))
	for side: int in [-1, 1]:
		kit.box(Transform3D(Basis(Vector3.RIGHT, side * 0.5), Vector3(0, 1.93, side * 0.13)), Vector3(1.8, 0.05, 0.36),
				_palette.color("da_2"))
	kit.start(_solid_material("giay"), "giay")
	kit.box(_at(-0.22, 1.22, 0.04, 0.0, 0.03), Vector3(0.62, 0.78, 0.012), _palette.color("vai_4"))
	kit.box(_at(0.4, 1.16, 0.045, 0.0, -0.05), Vector3(0.42, 0.56, 0.012), _palette.color("lau_4"))
	for column: int in 5:
		kit.box(_at(-0.44 + column * 0.11, 1.26, 0.05, 0.0, 0.03), Vector3(0.03, 0.5 - 0.06 * (column % 3), 0.01),
				_palette.color("toc_1"))
	for column: int in 3:
		kit.box(_at(0.3 + column * 0.1, 1.2, 0.055, 0.0, -0.05), Vector3(0.028, 0.34, 0.01), _palette.color("toc_2"))
	kit.box(_at(-0.06, 0.95, 0.052, 0.0, 0.03), Vector3(0.13, 0.13, 0.01), _palette.color("son_2"))
	return kit.finish("cao_thi_01")


## Bàn thấp bày mười bảy chén, một vò rượu: mười sáu chén cạn, một chén đầy.
func _wine_table() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("go"), "ban")
	kit.box(_at(0, 0.56, 0), Vector3(1.9, 0.07, 0.85), _palette.color("go_3"))
	for x: int in [-1, 1]:
		for z: int in [-1, 1]:
			kit.box(_at(x * 0.82, 0.27, z * 0.32), Vector3(0.09, 0.54, 0.09), _palette.color("go_2"))
	kit.box(_at(0, 0.22, 0), Vector3(1.6, 0.05, 0.06), _palette.color("go_1"))
	kit.start(_solid_material("gom"), "chen")
	for i: int in 17:
		@warning_ignore("integer_division")
		var row := i / 6
		var at := Vector3(-0.82 + (i % 6) * 0.19, 0.595, -0.24 + row * 0.2)
		kit.tube([at, at + Vector3(0, 0.05, 0)], [0.035, 0.055], 8, _colors(["vai_3"]))
		kit.box(Transform3D(Basis.IDENTITY, at + Vector3(0, 0.053, 0)), Vector3(0.06, 0.004, 0.06),
				_palette.color("den_2" if i == 16 else "toc_2"))
	kit.tube([Vector3(0.62, 0.59, -0.14), Vector3(0.62, 0.72, -0.14), Vector3(0.62, 0.9, -0.14), Vector3(0.62, 0.98, -0.14)],
			[0.1, 0.17, 0.12, 0.07], 12, _colors(["go_1", "son_1", "go_1", "son_1"]))
	kit.tube([Vector3(0.62, 0.98, -0.14), Vector3(0.62, 1.03, -0.14)], [0.085, 0.06], 10, _colors(["son_2"]))
	return kit.finish("ban_ruou_01")


## Hồ lô buộc dây đỏ, đáy ở gốc.
func _gourd() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("vo"), "ho_lo")
	kit.tube([Vector3.ZERO, Vector3(0, 0.05, 0), Vector3(0, 0.12, 0), Vector3(0, 0.19, 0), Vector3(0, 0.23, 0),
			Vector3(0, 0.29, 0), Vector3(0, 0.34, 0), Vector3(0, 0.38, 0)],
			[0.06, 0.105, 0.115, 0.07, 0.045, 0.07, 0.05, 0.022], 12, _colors(["den_1", "den_2", "den_2", "den_1"]))
	kit.tube([Vector3(0, 0.38, 0), Vector3(0, 0.43, 0)], [0.02, 0.016], 6, _colors(["go_2"]))
	kit.tube([Vector3(0, 0.215, 0), Vector3(0, 0.245, 0)], [0.052, 0.052], 10, _colors(["son_2"]))
	kit.tube([Vector3(0.05, 0.23, 0.02), Vector3(0.1, 0.16, 0.04), Vector3(0.11, 0.08, 0.05)], [0.01, 0.012, 0.018], 5,
			_colors(["son_2"]))
	return kit.finish("ho_lo_01")


## Giá sách chân cao, cuốn sổ mở, bút gác bên cạnh.
func _ledger() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("go"), "gia")
	kit.box(_at(0, 0.04, 0), Vector3(0.6, 0.08, 0.5), _palette.color("go_1"))
	kit.tube([Vector3(0, 0.08, 0), Vector3(0, 0.95, 0)], [0.06, 0.05], 8, _colors(["go_2"]))
	var tilt := Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 1.0, 0))
	kit.box(tilt, Vector3(0.86, 0.05, 0.56), _palette.color("go_3"))
	kit.start(_solid_material("giay"), "so")
	for side: int in [-1, 1]:
		kit.box(tilt * _at(side * 0.19, 0.045, 0, 0.0, side * 0.06), Vector3(0.37, 0.04, 0.46), _palette.color("vai_4"))
		for column: int in 5:
			kit.box(tilt * _at(side * 0.19 + (column - 2) * 0.062, 0.068, 0.0, 0.0, side * 0.06),
					Vector3(0.02, 0.006, 0.37 if side < 0 or column > 0 else 0.09), _palette.color("toc_1"))
	kit.start(_solid_material("but"), "but")
	kit.tube([tilt * Vector3(0.4, 0.05, -0.18), tilt * Vector3(0.42, 0.05, 0.16)], [0.014, 0.01], 6, _colors(["son_2"]))
	return kit.finish("so_tram_01")


## Cột đá chạm, trên đỉnh là chậu lửa; lửa là mesh riêng.
func _brazier() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("da"), "cot")
	kit.box(_at(0, 0.13, 0), Vector3(0.66, 0.26, 0.66), _palette.color("da_2"), 0.9)
	kit.tube([Vector3(0, 0.26, 0), Vector3(0, 1.35, 0)], [0.2, 0.17], 8, _colors(["da_3"]))
	kit.box(_at(0, 1.4, 0), Vector3(0.52, 0.12, 0.52), _palette.color("da_2"), 1.1)
	kit.start(_solid_material("sat"), "chau")
	kit.tube([Vector3(0, 1.46, 0), Vector3(0, 1.56, 0), Vector3(0, 1.68, 0)], [0.14, 0.25, 0.3], 10, _colors(["go_1", "toc_2"]))
	return kit.finish("cot_lua_01")


## Ngọn lửa ba lưỡi, phát sáng. Gốc ở đáy lửa.
func _fire() -> ArrayMesh:
	var kit := MeshKit.new()
	var flame := _solid_material("lua")
	flame.set_shader_parameter("emission", _palette.color("den_2"))
	flame.set_shader_parameter("emission_energy", 2.2)
	flame.set_shader_parameter("outline", false)
	kit.start(flame, "lua")
	for i: int in 3:
		var angle := TAU * i / 3.0
		var out := Vector3(cos(angle), 0, sin(angle)) * 0.09
		var tall: float = [0.42, 0.34, 0.5][i]
		kit.tube([out * 0.6, out + Vector3(0, tall * 0.35, 0), out * 0.7 + Vector3(0, tall * 0.7, 0),
				out * 0.3 + Vector3(0, tall, 0)], [0.09, 0.11, 0.06, 0.008], 7, _colors(["den_1", "den_2", "den_2"]))
	return kit.finish("lua_01")


## Lan can đá thấp, dài 2 m theo trục x.
func _railing() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("da"), "lan_can")
	for side: int in [-1, 1]:
		kit.box(_at(side * 0.9, 0.34, 0), Vector3(0.2, 0.68, 0.2), _palette.color("da_3"), 0.92)
		kit.box(_at(side * 0.9, 0.72, 0), Vector3(0.26, 0.09, 0.26), _palette.color("da_4"), 0.8)
	kit.box(_at(0, 0.5, 0), Vector3(1.64, 0.1, 0.13), _palette.color("da_3"))
	kit.box(_at(0, 0.16, 0), Vector3(1.64, 0.14, 0.11), _palette.color("da_2"))
	for i: int in 3:
		kit.box(_at(-0.45 + i * 0.45, 0.33, 0), Vector3(0.09, 0.24, 0.09), _palette.color("da_2"))
	return kit.finish("lan_can_01")


## Ba hòm gỗ niêm phong chồng nhau.
func _crates() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("go"), "hom")
	_crate(kit, _at(-0.42, 0.3, 0.02, 0.08), Vector3(0.8, 0.6, 0.62), "go_3")
	_crate(kit, _at(0.46, 0.26, -0.05, -0.12), Vector3(0.74, 0.52, 0.6), "go_2")
	_crate(kit, _at(-0.3, 0.8, 0.0, -0.22), Vector3(0.62, 0.4, 0.48), "go_2")
	return kit.finish("hom_go_01")


func _crate(kit: MeshKit, at: Transform3D, size: Vector3, tone: String) -> void:
	kit.box(at, size, _palette.color(tone))
	for side: int in [-1, 1]:
		kit.box(at * _at(side * size.x * 0.32, 0, 0), Vector3(0.07, size.y + 0.02, size.z + 0.02), _palette.color("go_1"))
	# Dải giấy niêm
	kit.box(at * _at(0, 0.02, size.z * 0.5 + 0.005), Vector3(0.1, size.y * 0.8, 0.01), _palette.color("vai_4"))
	kit.box(at * _at(0, 0.02, size.z * 0.5 + 0.011), Vector3(0.05, 0.06, 0.005), _palette.color("son_2"))


## Quan tài mở: đáy và bốn thành, đầu rộng hơn chân (−x là đầu). Nắp là mesh riêng.
func _coffin() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("go"), "quan_tai")
	var size := COFFIN
	kit.box(_at(0, 0.05, 0), Vector3(size.x - 0.06, 0.1, size.z - 0.1), _palette.color("go_1"))
	kit.box(_at(0, 0.105, 0), Vector3(size.x - 0.2, 0.01, size.z - 0.22), _palette.color("toc_2"))
	for side: int in [-1, 1]:
		kit.box(_at(0, size.y * 0.5, side * (size.z * 0.5 - 0.05), side * -0.02), Vector3(size.x, size.y, 0.1), _palette.color("go_2"))
		kit.box(_at(0, size.y * 0.72, side * (size.z * 0.5 + 0.005), side * -0.02), Vector3(size.x, 0.05, 0.02), _palette.color("son_1"))
	kit.box(_at(-size.x * 0.5 + 0.05, size.y * 0.5 + 0.03, 0), Vector3(0.1, size.y + 0.06, size.z), _palette.color("go_3"))
	kit.box(_at(size.x * 0.5 - 0.05, size.y * 0.5, 0), Vector3(0.1, size.y, size.z - 0.08), _palette.color("go_3"))
	return kit.finish("quan_tai_01")


## Nắp quan tài, mặt cong thấp, số khắc ở phía đầu. Gốc ở bản lề phía −z, nắp trải về +z.
func _coffin_lid() -> ArrayMesh:
	var kit := MeshKit.new()
	kit.start(_solid_material("go"), "nap")
	var size := COFFIN
	var middle := size.z * 0.5
	kit.box(_at(0, 0.04, middle), Vector3(size.x + 0.08, 0.08, size.z + 0.06), _palette.color("go_2"))
	kit.box(_at(0, 0.11, middle), Vector3(size.x + 0.02, 0.08, size.z * 0.62), _palette.color("go_3"), 0.94)
	kit.box(_at(-0.72, 0.155, middle), Vector3(0.34, 0.012, 0.3), _palette.color("go_1"))
	# Số mười bảy, khắc thành mười bảy vạch
	for i: int in 17:
		@warning_ignore("integer_division")
		var at := Vector3(-0.79 + (i / 9) * 0.14, 0.164, middle - 0.11 + (i % 9) * 0.027)
		kit.box(Transform3D(Basis.IDENTITY, at), Vector3(0.09, 0.008, 0.011), _palette.color("son_2"))
	return kit.finish("nap_quan_tai_01")


## Vòng sắt nằm trong mặt phẳng xz của xform.
func _hoop(kit: MeshKit, xform: Transform3D, radius: float) -> void:
	var count := 8
	for i: int in count:
		var a := TAU * i / count
		var b := TAU * (i + 1) / count
		kit.tube([xform * (Vector3(cos(a), 0, sin(a)) * radius), xform * (Vector3(cos(b), 0, sin(b)) * radius)],
				[0.018, 0.018], 5, _colors(["da_2"]))


## Chỗ đặt một mảnh: vị trí, xoay quanh trục đứng, rồi nghiêng trong mặt phẳng xy.
func _at(x: float, y: float, z: float, turn := 0.0, roll := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, turn) * Basis(Vector3.BACK, roll), Vector3(x, y, z))


func _colors(names: Array[String]) -> PackedColorArray:
	var colors: PackedColorArray = []
	for color_name: String in names:
		colors.append(_palette.color(color_name))
	return colors


func _solid_material(id: String) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = TOON
	material.resource_name = id
	material.resource_scene_unique_id = "ShaderMaterial_" + id
	material.set_shader_parameter("vertex_color", true)
	return material
