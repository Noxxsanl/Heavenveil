extends SceneTree
## Dựng vẻ ngoài của sáu xuất thân, mỗi xuất thân một bản nam, một bản nữ, vào actors/human_model/outfits/.
## Chạy: <godot> --headless --path . --script tools/art/build_outfits.gd
## Ghi đè cả mười hai cảnh. Muốn sửa tay một cảnh trong editor thì bỏ dòng của nó trong _initialize() trước.

const OutfitKit := preload("res://tools/art/outfit_kit.gd")
const SIDES: Array[float] = [-1.0, 1.0]
## Các khớp tính từ gốc: hông 0,88 m, vai 1,30 m, tâm đầu 1,53 m.
const SKULL := Vector3(0.0, 0.13, 0.0)

var _kit: OutfitKit


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(Outfit.FOLDER)
	for female: bool in [false, true]:
		_save("kiem_khach", female, _swordsman(female))
		_save("vo_phu", female, _fighter(female))
		_save("dao_si", female, _taoist(female))
		_save("tang_nhan", female, _monk(female))
		_save("tho_san_yeu", female, _hunter(female))
		_save("vo_can", female, _rootless(female))
	quit()


func _save(id: String, female: bool, scene: PackedScene) -> void:
	var path := "%s%s_%s.tscn" % [Outfit.FOLDER, id, "nu" if female else "nam"]
	var error := ResourceSaver.save(scene, path)
	print("%s: %s" % [path, error_string(error)])


## Kiếm Khách: cao, thon; trường sam trắng lam dài tới ống chân, đuôi ngựa buộc cao, dải buộc trán, nửa tấm áo
## choàng rách bên vai trái, vỏ kiếm không ở hông.
func _swordsman(female: bool) -> PackedScene:
	_start({
		&"robe": Color(0.74, 0.81, 0.87), &"robe_dark": Color(0.27, 0.36, 0.5), &"pants": Color(0.34, 0.38, 0.46),
		&"rope": Color(0.3, 0.27, 0.33), &"hair": Color(0.13, 0.11, 0.14), &"skin": Color(0.9, 0.73, 0.59),
		&"tie": Color(0.72, 0.22, 0.2), &"straw": Color(0.25, 0.22, 0.27), &"trim": Color(0.93, 0.91, 0.84),
	}, 11)
	_torso(female, 0.155, 0.118, &"robe")
	_lapels(&"trim", &"robe_dark")
	_belt(0.128 if female else 0.146, &"rope", 0.07)
	_kit.skirt("SkirtFront", &"robe", true, 0.145, 0.25 if female else 0.225, 0.68, 0.8, 0.1)
	_kit.skirt("SkirtBack", &"robe", false, 0.145, 0.26 if female else 0.235, 0.7, 0.85, 0.1)
	_kit.box("SkirtFront", &"robe_dark", Vector3(0.0, -0.2, -0.155), Vector3(0.075, 0.4, 0.012), Vector3(7, 0, 0))
	for side: float in SIDES:
		_arm(side, &"robe", 0.052 if female else 0.058, &"robe", 0.056, 0.1 if female else 0.066)
		if not female:
			_kit.tube(_elbow(side), &"robe_dark", Vector3(0, -0.16, 0), 0.066, 0.052, 0.13)
		_leg(side, 0.062, &"pants")
		_boot(side, &"straw", 0.26, 0.058)
		_kit.shackle(_elbow(side), Vector3(0, -0.235, 0), 0.05, 3 if side < 0.0 else 2, side)
	# Nửa áo choàng
	_kit.cloth("Cape", &"robe_dark", Vector3(-0.07, 0.0, 0.0), 0.24, 0.36, 0.62, 0.05, 0.25, -0.03)
	_kit.ball("Spine", &"robe_dark", Vector3(-0.15, 0.38, 0.0), Vector3(0.19, 0.1, 0.2), Vector3(0, 0, 18))
	# Vỏ kiếm
	_kit.tube("Hips", &"rope", Vector3(-0.19, -0.02, 0.12), 0.02, 0.016, 0.62, 1.0, Vector3(62, 8, 0))
	_kit.ring("Hips", &"trim", Vector3(-0.175, 0.1, -0.1), 0.02, 0.009, 1.0, Vector3(62, 8, 0))
	_head(female)
	_hair_cap()
	_side_locks(0.24 if female else 0.17, 0.02)
	_bangs(0.95)
	_kit.ring("Head", &"tie", Vector3(0, 0.175, 0.004), 0.113, 0.013, 1.02, Vector3(-6, 0, 0))
	_kit.ball("Head", &"hair", Vector3(0, 0.27, 0.06), Vector3(0.1, 0.085, 0.1))
	_kit.ring("Head", &"tie", Vector3(0, 0.285, 0.085), 0.036, 0.014, 1.0, Vector3(50, 0, 0))
	var tail := 0.68 if female else 0.54
	_kit.tube("HairTail", &"hair", Vector3(0, -tail * 0.25, 0.02), 0.045, 0.055, tail * 0.5)
	_kit.tube("HairTail", &"hair", Vector3(0, -tail * 0.72, 0.02), 0.055, 0.01, tail * 0.46)
	for side: float in SIDES:
		_kit.box("HairTail", &"tie", Vector3(side * 0.045, -0.17, 0.03), Vector3(0.022, 0.34, 0.01), Vector3(0, 0, side * 9))
	return _kit.pack("KiemKhach", 0.97 if female else 1.04, _joints(female, 0.152, 0.175, Vector3(0, 0.285, 0.105)))


## Võ Phu: to ngang, vai rộng, để trần một bên vai và hai cánh tay, giáp vai sắt, bao tay da, tóc dựng, râu quai
## nón. Bản nữ tóc tết bím dài, băng ngực.
func _fighter(female: bool) -> PackedScene:
	_start({
		&"robe": Color(0.66, 0.3, 0.2), &"robe_dark": Color(0.36, 0.17, 0.15), &"pants": Color(0.4, 0.32, 0.27),
		&"rope": Color(0.78, 0.6, 0.3), &"hair": Color(0.17, 0.11, 0.09), &"skin": Color(0.8, 0.57, 0.41),
		&"tie": Color(0.85, 0.66, 0.3), &"straw": Color(0.3, 0.22, 0.18), &"trim": Color(0.5, 0.52, 0.55),
	}, 23)
	var chest := 0.168 if female else 0.208
	var waist := 0.132 if female else 0.172
	_torso(female, chest, waist, &"skin")
	if female:
		_kit.tube("Spine", &"robe_dark", Vector3(0, 0.26, 0), 0.172, 0.158, 0.16, 0.8)
		_kit.tube("Spine", &"robe", Vector3(0, 0.07, 0), 0.142, 0.14, 0.14, 0.78)
	else:
		# Ngực nở
		for side: float in SIDES:
			_kit.ball("Spine", &"skin", Vector3(side * 0.08, 0.28, -0.1), Vector3(0.17, 0.13, 0.1))
		_kit.tube("Spine", &"robe", Vector3(0, 0.06, 0), 0.184, 0.182, 0.13, 0.76)
	# Vạt áo vắt chéo qua một bên vai
	_kit.box("Spine", &"robe", Vector3(-0.03, 0.22, -chest * 0.74 - 0.012), Vector3(0.1, 0.42, 0.03), Vector3(0, 0, -36))
	_kit.box("Spine", &"robe", Vector3(-0.03, 0.22, chest * 0.74 + 0.008), Vector3(0.12, 0.42, 0.03), Vector3(0, 0, -36))
	_belt(0.142 if female else 0.178, &"rope", 0.1)
	_kit.skirt("SkirtFront", &"robe", true, 0.15 if female else 0.178, 0.21 if female else 0.24, 0.3, 0.82, 0.2)
	_kit.skirt("SkirtBack", &"robe", false, 0.15 if female else 0.178, 0.21 if female else 0.24, 0.36, 0.82, 0.2)
	for side: float in SIDES:
		var thick := 0.056 if female else 0.076
		_arm(side, &"skin", thick, &"skin", thick * 0.92, thick * 0.66, 1.0 if female else 1.25)
		_kit.tube(_elbow(side), &"robe_dark", Vector3(0, -0.13, 0), thick * 1.04, thick * 0.84, 0.15)
		_kit.ring(_elbow(side), &"trim", Vector3(0, -0.07, 0), thick * 1.02, 0.008)
		_leg(side, 0.074 if female else 0.09, &"pants")
		_boot(side, &"straw", 0.2, 0.066 if female else 0.076)
		_kit.shackle(_elbow(side), Vector3(0, -0.225, 0), thick * 0.84, 2, side)
		_kit.shackle(_ankle(side), Vector3(0, 0.05, 0), 0.07, 2 if side > 0.0 else 0, side)
	# Giáp vai trái
	var pad := 0.2 if female else 0.26
	_kit.ball("ShoulderL", &"trim", Vector3(-0.015, 0.02, 0), Vector3(pad, 0.15, pad))
	_kit.ball("ShoulderL", &"trim", Vector3(-0.035, -0.06, 0), Vector3(pad * 0.9, 0.12, pad * 0.95))
	_kit.spike("ShoulderL", &"trim", Vector3(-0.07, 0.1, 0), Vector3(0.06, 0.1, 0.06), Vector3(0, 0, 32))
	_head(female, 1.0 if female else 1.06)
	_brows(0.016 if female else 0.026)
	_hair_cap()
	_kit.ring("Head", &"tie", Vector3(0, 0.185, 0.008), 0.116, 0.014, 1.0, Vector3(-6, 0, 0))
	if female:
		_bangs(0.8)
		_side_locks(0.14, 0.0)
		for i: int in 6:
			_kit.ball("HairTail", &"hair", Vector3(0, -0.04 - i * 0.085, 0.012), Vector3(0.1 - i * 0.008, 0.11, 0.085 - i * 0.006))
		_kit.ring("HairTail", &"tie", Vector3(0, -0.5, 0.012), 0.026, 0.014)
		_kit.spike("HairTail", &"hair", Vector3(0, -0.56, 0.012), Vector3(0.06, 0.1, 0.05), Vector3(180, 0, 0))
	else:
		# Tóc dựng như bờm
		for i: int in 5:
			var along := i / 4.0
			_kit.spike("Head", &"hair", Vector3(0, 0.3 - along * 0.13, -0.05 + along * 0.19), Vector3(0.1, 0.13, 0.07), Vector3(-20 + along * 105, 0, 0))
		for side: float in SIDES:
			_kit.spike("Head", &"hair", Vector3(side * 0.06, 0.28, 0.0), Vector3(0.08, 0.12, 0.08), Vector3(0, 0, -side * 24))
			_kit.spike("Head", &"hair", Vector3(side * 0.09, 0.24, 0.06), Vector3(0.08, 0.12, 0.08), Vector3(35, 0, -side * 50))
			_kit.box("Head", &"hair", Vector3(side * 0.088, 0.075, -0.035), Vector3(0.045, 0.13, 0.09), Vector3(0, 0, side * 10))
		# Râu quai nón
		_kit.ball("Head", &"hair", Vector3(0, 0.035, -0.05), Vector3(0.19, 0.12, 0.13))
		_kit.box("Head", &"hair", Vector3(0, 0.082, -0.112), Vector3(0.09, 0.02, 0.02))
	return _kit.pack("VoPhu", 1.01 if female else 1.06, _joints(female, 0.182, 0.232, Vector3(0, 0.16, 0.13)))


## Đạo Sĩ: gầy, đạo bào vàng nghệ viền chàm, tay áo rộng chấm gối, mũ đạo quan cài trâm, đĩa bát quái sau lưng,
## bùa giấy bên hông. Bản nam râu dài; bản nữ hai búi tóc.
func _taoist(female: bool) -> PackedScene:
	_start({
		&"robe": Color(0.9, 0.72, 0.34), &"robe_dark": Color(0.23, 0.24, 0.42), &"pants": Color(0.45, 0.43, 0.5),
		&"rope": Color(0.23, 0.24, 0.42), &"hair": Color(0.2, 0.18, 0.2) if female else Color(0.42, 0.4, 0.42),
		&"skin": Color(0.91, 0.76, 0.62), &"tie": Color(0.72, 0.2, 0.18), &"straw": Color(0.28, 0.26, 0.36),
		&"trim": Color(0.95, 0.92, 0.82),
	}, 37)
	_torso(female, 0.145, 0.124, &"robe")
	_lapels(&"robe_dark", &"robe_dark", 0.055)
	_belt(0.13 if female else 0.142, &"rope", 0.06)
	_kit.skirt("SkirtFront", &"robe", true, 0.142, 0.27, 0.76, 0.82, 0.07)
	_kit.skirt("SkirtBack", &"robe", false, 0.142, 0.28, 0.77, 0.86, 0.07)
	_kit.box("SkirtFront", &"robe_dark", Vector3(0.0, -0.33, -0.175), Vector3(0.05, 0.66, 0.012), Vector3(8.5, 0, 0))
	for side: float in SIDES:
		_kit.tube(_shoulder(side), &"robe", Vector3(0, -0.13, 0), 0.054, 0.082, 0.28)
		_kit.ball(_shoulder(side), &"robe", Vector3(0, 0.004, 0), Vector3(0.125, 0.11, 0.125))
		_kit.tube(_elbow(side), &"robe", Vector3(0, -0.15, 0.02), 0.08, 0.165, 0.32, 0.8, Vector3.ZERO, true)
		_kit.ring(_elbow(side), &"robe_dark", Vector3(0, -0.305, 0.02), 0.16, 0.014, 0.8)
		_kit.ball(_elbow(side), &"skin", Vector3(0, -0.25, -0.005), Vector3(0.07, 0.085, 0.07))
		_leg(side, 0.06, &"pants")
		_boot(side, &"straw", 0.16, 0.054)
		_kit.shackle(_elbow(side), Vector3(0, -0.215, 0), 0.045, 4, side)
		_kit.box("RopeEnd" if side < 0.0 else "SkirtFront", &"trim",
				Vector3(0.0, -0.14, -0.012) if side < 0.0 else Vector3(0.12, -0.14, -0.155), Vector3(0.06, 0.17, 0.008))
		_kit.box("RopeEnd" if side < 0.0 else "SkirtFront", &"tie",
				Vector3(0.0, -0.14, -0.02) if side < 0.0 else Vector3(0.12, -0.14, -0.163), Vector3(0.018, 0.12, 0.006))
	# Bát quái sau lưng
	_kit.tube("Spine", &"trim", Vector3(0, 0.22, 0.118), 0.095, 0.095, 0.016, 1.0, Vector3(90, 0, 0))
	_kit.ring("Spine", &"robe_dark", Vector3(0, 0.22, 0.124), 0.09, 0.012, 1.0, Vector3(90, 0, 0))
	_kit.ball("Spine", &"robe_dark", Vector3(0.0, 0.24, 0.126), Vector3(0.06, 0.07, 0.016))
	_head(female, 0.97)
	_brows(0.014)
	_hair_cap()
	# Đạo quan và trâm
	_kit.tube("Head", &"robe_dark", Vector3(0, 0.305, 0.02), 0.046, 0.066, 0.1)
	_kit.ball("Head", &"trim", Vector3(0, 0.365, 0.02), Vector3(0.05, 0.04, 0.05))
	_kit.tube("Head", &"trim", Vector3(0, 0.3, 0.02), 0.009, 0.009, 0.25, 1.0, Vector3(0, 0, 90))
	_side_locks(0.3 if female else 0.15, 0.03 if female else 0.0)
	if female:
		_bangs(1.0)
		for side: float in SIDES:
			_kit.ball("Head", &"hair", Vector3(side * 0.115, 0.25, 0.045), Vector3(0.11, 0.11, 0.11))
			_kit.ring("Head", &"tie", Vector3(side * 0.09, 0.22, 0.04), 0.04, 0.012, 1.0, Vector3(0, 0, -side * 50))
			_kit.box("Head", &"tie", Vector3(side * 0.13, 0.12, 0.05), Vector3(0.022, 0.2, 0.01), Vector3(0, 0, side * 6))
	else:
		_kit.spike("Head", &"hair", Vector3(0, -0.085, -0.115), Vector3(0.085, 0.23, 0.045), Vector3(184, 0, 0))
		for side: float in SIDES:
			_kit.spike("Head", &"hair", Vector3(side * 0.045, 0.035, -0.118), Vector3(0.026, 0.1, 0.02), Vector3(180, 0, side * 14))
	_kit.tube("HairTail", &"hair", Vector3(0, -0.12, 0), 0.05, 0.02, 0.3, 0.7)
	return _kit.pack("DaoSi", 0.95 if female else 1.01, _joints(female, 0.148, 0.162, Vector3(0, 0.1, 0.11), Vector3(-0.1, 0.03, -0.14)))


## Tăng Nhân: đậm người, áo nâu xám, cà sa đỏ vắt chéo để hở vai phải, chuỗi hạt gỗ lớn. Bản nam đầu trọc; bản nữ
## đội mũ ni.
func _monk(female: bool) -> PackedScene:
	_start({
		&"robe": Color(0.74, 0.64, 0.46), &"robe_dark": Color(0.45, 0.35, 0.26), &"pants": Color(0.52, 0.44, 0.35),
		&"rope": Color(0.45, 0.35, 0.26), &"hair": Color(0.22, 0.17, 0.15), &"skin": Color(0.86, 0.66, 0.5),
		&"tie": Color(0.55, 0.31, 0.17), &"straw": Color(0.62, 0.5, 0.31), &"trim": Color(0.79, 0.27, 0.16),
	}, 53)
	var chest := 0.152 if female else 0.188
	var waist := 0.136 if female else 0.184
	_torso(female, chest, waist, &"robe")
	_lapels(&"robe_dark", &"robe_dark", 0.04)
	_belt(0.146 if female else 0.188, &"rope", 0.06)
	var hip := 0.155 if female else 0.19
	_kit.skirt("SkirtFront", &"robe", true, hip, hip + 0.085, 0.6, 0.82, 0.1)
	_kit.skirt("SkirtBack", &"robe", false, hip, hip + 0.09, 0.62, 0.84, 0.1)
	# Cà sa: dải rộng vắt qua vai trái, tà buông trước và sau
	_kit.tube("Spine", &"trim", Vector3(-0.012, 0.2, 0.0), chest * 1.1, waist * 1.14, 0.3, 0.8, Vector3(0, 0, -24))
	_kit.skirt("SkirtFront", &"trim", true, hip + 0.012, hip + 0.06, 0.4, 0.86, 0.2, 0.05)
	_kit.skirt("SkirtBack", &"trim", false, hip + 0.012, hip + 0.06, 0.46, 0.88, 0.2, 0.05)
	_kit.ball("ShoulderL", &"trim", Vector3(0, 0.0, 0), Vector3(0.17, 0.15, 0.19) if female else Vector3(0.2, 0.17, 0.22))
	_kit.tube("ShoulderL", &"trim", Vector3(0, -0.12, 0), 0.07 if female else 0.088, 0.1 if female else 0.122, 0.2, 1.0, Vector3.ZERO, true)
	for side: float in SIDES:
		var thick := 0.055 if female else 0.07
		_arm(side, &"robe", thick, &"robe", thick * 0.95, thick * 1.35, 1.0 if female else 1.15)
		_leg(side, 0.066 if female else 0.078, &"pants")
		_sandal(side, &"robe_dark", 0.06 if female else 0.068)
		_kit.shackle(_elbow(side), Vector3(0, -0.245, 0), 0.046 if female else 0.054, 2, side)
		_kit.shackle(_ankle(side), Vector3(0, 0.045, 0), 0.066 if female else 0.074, 2 if side < 0.0 else 0, side)
	# Chuỗi hạt
	var beads := 15
	for i: int in beads:
		var angle := TAU * i / beads
		var front := -cos(angle)
		_kit.ball("Spine", &"tie", Vector3(
				sin(angle) * chest * 0.78, 0.33 - maxf(-front, 0.0) * 0.02 - maxf(-front * -1.0, 0.0) * 0.1, front * chest * 0.82),
				Vector3.ONE * (0.052 if i > 0 else 0.07))
	_head(female, 0.98 if female else 1.05)
	_brows(0.014 if female else 0.02)
	if female:
		# Mũ ni: ôm đầu, tà phủ gáy
		_kit.ball("Head", &"robe_dark", Vector3(0, 0.178, 0.022), Vector3(0.255, 0.25, 0.255))
		_kit.tube("Head", &"robe_dark", Vector3(0, 0.165, 0.014), 0.124, 0.128, 0.05, 1.0, Vector3(-8, 0, 0))
		_kit.cloth("Head", &"robe_dark", Vector3(0, 0.2, 0.05), 0.22, 0.3, 0.3, 0.08, 0.1)
	else:
		for side: float in SIDES:
			_kit.ball("Head", &"skin", Vector3(side * 0.12, 0.12, 0.01), Vector3(0.03, 0.075, 0.045))
			# Sáu chấm hương trên đỉnh đầu
			for i: int in 3:
				_kit.ball("Head", &"robe_dark", Vector3(side * 0.03, 0.262 - absf(i - 1) * 0.006, -0.045 + i * 0.035), Vector3(0.018, 0.012, 0.018))
	return _kit.pack("TangNhan", 0.95 if female else 1.03, _joints(female, 0.158, 0.196, Vector3(0, 0.12, 0.12)))


## Thợ Săn Yêu: mũ trùm lông thú có tai, khăn che nửa mặt, cổ áo lông, áo choàng ngắn rách, đai chéo đeo túi. Bản
## nữ hai bím tóc thả trước ngực.
func _hunter(female: bool) -> PackedScene:
	_start({
		&"robe": Color(0.47, 0.53, 0.3), &"robe_dark": Color(0.27, 0.3, 0.2), &"pants": Color(0.38, 0.33, 0.27),
		&"rope": Color(0.43, 0.27, 0.18), &"hair": Color(0.3, 0.17, 0.11), &"skin": Color(0.84, 0.64, 0.48),
		&"tie": Color(0.68, 0.24, 0.17), &"straw": Color(0.28, 0.2, 0.16), &"trim": Color(0.72, 0.57, 0.4),
	}, 71)
	_torso(female, 0.155 if not female else 0.142, 0.122, &"robe")
	_belt(0.13 if female else 0.15, &"rope", 0.08)
	_kit.skirt("SkirtFront", &"robe", true, 0.148, 0.19, 0.3, 0.82, 0.25)
	_kit.skirt("SkirtBack", &"robe", false, 0.148, 0.2, 0.34, 0.84, 0.25)
	# Đai chéo, túi đồ, răng thú
	_kit.box("Spine", &"rope", Vector3(0.0, 0.2, -0.125), Vector3(0.05, 0.42, 0.02), Vector3(0, 0, 38))
	_kit.box("Spine", &"rope", Vector3(0.0, 0.2, 0.125), Vector3(0.05, 0.42, 0.02), Vector3(0, 0, 38))
	for i: int in 3:
		_kit.box("Spine", &"straw", Vector3(-0.075 + i * 0.065, 0.11 + i * 0.085, -0.142), Vector3(0.045, 0.06, 0.03), Vector3(0, 0, 38))
	_kit.box("Hips", &"straw", Vector3(0.17, -0.01, 0.03), Vector3(0.07, 0.12, 0.12))
	_kit.box("Hips", &"straw", Vector3(-0.1, 0.0, 0.14), Vector3(0.12, 0.1, 0.07))
	_kit.cloth("Cape", &"robe_dark", Vector3(0, 0.0, 0.02), 0.34, 0.46, 0.46, 0.06, 0.35)
	# Cổ áo lông
	_kit.ring("Spine", &"trim", Vector3(0, 0.385, 0.0), 0.112, 0.05, 0.92)
	for i: int in 12:
		var angle := TAU * i / 12.0
		_kit.spike("Spine", &"trim", Vector3(sin(angle) * 0.155, 0.345, cos(angle) * 0.14), Vector3(0.07, 0.1, 0.045),
				Vector3(150, rad_to_deg(angle), 0))
	for side: float in SIDES:
		_arm(side, &"robe", 0.054, &"robe_dark", 0.056, 0.05)
		_kit.tube(_elbow(side), &"rope", Vector3(0, -0.13, 0), 0.062, 0.054, 0.14)
		_leg(side, 0.064, &"pants")
		_boot(side, &"straw", 0.3, 0.062)
		_kit.ring(_knee(side), &"trim", Vector3(0, -0.1, 0), 0.06, 0.022)
		_kit.shackle(_elbow(side), Vector3(0, -0.222, 0), 0.05, 3 if side > 0.0 else 1, side)
	_head(female)
	# Khăn che mặt, mũ trùm, tai thú
	_kit.tube("Head", &"tie", Vector3(0, 0.06, -0.008), 0.112, 0.09, 0.1, 0.98)
	_kit.ball("Head", &"trim", Vector3(0, 0.18, 0.045), Vector3(0.275, 0.27, 0.26))
	_kit.ball("Head", &"trim", Vector3(0, 0.07, 0.07), Vector3(0.24, 0.24, 0.2))
	_kit.ball("Head", &"trim", Vector3(0, 0.255, -0.07), Vector3(0.15, 0.07, 0.13), Vector3(-16, 0, 0))
	_kit.ball("Head", &"straw", Vector3(0, 0.243, -0.135), Vector3(0.045, 0.035, 0.03))
	for side: float in SIDES:
		_kit.spike("Head", &"trim", Vector3(side * 0.088, 0.33, 0.045), Vector3(0.09, 0.14, 0.05), Vector3(8, 0, -side * 18))
		_kit.spike("Head", &"robe_dark", Vector3(side * 0.086, 0.32, 0.022), Vector3(0.045, 0.085, 0.02), Vector3(8, 0, -side * 18))
		_kit.box("Head", &"hair", Vector3(side * 0.07, 0.2, -0.098), Vector3(0.05, 0.05, 0.02), Vector3(0, 0, side * 24))
		if female:
			for i: int in 5:
				_kit.ball("Head", &"hair", Vector3(side * (0.108 + i * 0.004), 0.05 - i * 0.07, -0.095 - i * 0.012), Vector3(0.062 - i * 0.004, 0.085, 0.06))
			_kit.ring("Head", &"tie", Vector3(side * 0.124, -0.265, -0.145), 0.022, 0.011)
	return _kit.pack("ThoSanYeu", 0.94 if female else 0.99, _joints(female, 0.15, 0.168, Vector3(0, 0.02, 0.15)))


## Vô Căn: vẫn bộ áo tử tù, rách nhất, hở tay phải; tóc xõa rối dài, băng vải quấn trán và hai cẳng tay, gông sắt
## đứt xích còn trên cổ.
func _rootless(female: bool) -> PackedScene:
	_start({
		&"robe": Color(0.78, 0.73, 0.61), &"robe_dark": Color(0.5, 0.45, 0.37), &"pants": Color(0.46, 0.42, 0.37),
		&"rope": Color(0.72, 0.6, 0.38), &"hair": Color(0.16, 0.12, 0.12), &"skin": Color(0.87, 0.68, 0.53),
		&"tie": Color(0.56, 0.24, 0.2), &"straw": Color(0.67, 0.56, 0.34), &"trim": Color(0.9, 0.87, 0.78),
	}, 89)
	_torso(female, 0.148, 0.126, &"robe")
	_kit.box("Spine", &"skin", Vector3(0.0, 0.33, -0.108), Vector3(0.09, 0.12, 0.012), Vector3(0, 0, 45))
	_lapels(&"robe_dark", &"robe_dark")
	_belt(0.132 if female else 0.148, &"rope", 0.035)
	_kit.skirt("SkirtFront", &"robe", true, 0.146, 0.22, 0.5, 0.8, 0.38)
	_kit.skirt("SkirtBack", &"robe", false, 0.146, 0.23, 0.54, 0.84, 0.38)
	_kit.tube("RopeEnd", &"rope", Vector3(0, -0.12, 0), 0.013, 0.01, 0.25)
	_kit.ball("RopeEnd", &"rope", Vector3(0, -0.25, 0), Vector3(0.035, 0.05, 0.035))
	for side: float in SIDES:
		if side < 0.0:
			_arm(side, &"robe", 0.056, &"robe", 0.062, 0.098)
		else:
			_arm(side, &"skin", 0.046, &"skin", 0.045, 0.036)
			_kit.tube(_shoulder(side), &"robe", Vector3(0, -0.035, 0), 0.062, 0.078, 0.09, 1.0, Vector3.ZERO, true)
		_kit.tube(_elbow(side), &"trim", Vector3(0, -0.17, 0), 0.05, 0.045, 0.11)
		_leg(side, 0.06, &"pants")
		_kit.tube(_knee(side), &"trim", Vector3(0, -0.31, 0), 0.056, 0.054, 0.13)
		_sandal(side, &"robe_dark", 0.0)
		_kit.shackle(_elbow(side), Vector3(0, -0.232, 0), 0.046, 4 if side > 0.0 else 2, side)
		_kit.shackle(_ankle(side), Vector3(0, 0.04, 0), 0.06, 3 if side < 0.0 else 0, side)
	# Gông cổ
	_kit.tube("Spine", &"iron", Vector3(0, 0.415, 0), 0.085, 0.095, 0.05)
	for i: int in 5:
		_kit.ring("Spine", &"iron", Vector3(0.03, 0.375 - i * 0.04, -0.118 - i * 0.003), 0.021, 0.008, 1.6, Vector3(90, 90 * (i % 2), 0))
	_head(female)
	_brows(0.016)
	_hair_cap()
	_bangs(1.25)
	_side_locks(0.36 if female else 0.24, 0.02)
	_kit.ring("Head", &"trim", Vector3(0, 0.185, 0.006), 0.115, 0.017, 1.02, Vector3(-4, 0, 7))
	# Tóc xõa
	_kit.cloth("HairTail", &"hair", Vector3(0, 0.08, -0.03), 0.2, 0.3 if female else 0.27, 0.62 if female else 0.44, 0.07, 0.35)
	for side: float in SIDES:
		_kit.spike("HairTail", &"hair", Vector3(side * 0.1, -0.1, 0.0), Vector3(0.09, 0.34, 0.05), Vector3(180, 0, side * 8))
	for turn: Vector3 in [Vector3(-10, 0, 22), Vector3(30, 0, -28), Vector3(50, 0, 10)]:
		_kit.spike("Head", &"hair", Vector3(-turn.z * 0.0022, 0.285, 0.03 + turn.x * 0.001), Vector3(0.07, 0.07, 0.05), turn)
	return _kit.pack("VoCan", 0.95 if female else 1.0, _joints(female, 0.15, 0.168, Vector3(0, 0.13, 0.12)))


# --- Phần chung ---


func _start(colors: Dictionary[StringName, Color], seed_value: int) -> void:
	colors[&"eye"] = Color(0.1, 0.07, 0.07)
	colors[&"iron"] = Color(0.36, 0.36, 0.4)
	_kit = OutfitKit.new(colors, seed_value)


func _joints(
		female: bool, narrow: float, wide: float, hair: Vector3, rope := Vector3(-0.07, 0.045, -0.15)
) -> Dictionary[StringName, Vector3]:
	var half := narrow if female else wide
	return {
		&"ShoulderL": Vector3(-half, 0.37, 0.0), &"ShoulderR": Vector3(half, 0.37, 0.0), &"HairTail": hair,
		&"RopeEnd": rope,
	}


func _shoulder(side: float) -> String:
	return "ShoulderL" if side < 0.0 else "ShoulderR"


func _elbow(side: float) -> String:
	return "ElbowL" if side < 0.0 else "ElbowR"


func _knee(side: float) -> String:
	return "KneeL" if side < 0.0 else "KneeR"


func _ankle(side: float) -> String:
	return "AnkleL" if side < 0.0 else "AnkleR"


## Thân và hông. chest, waist: bán kính bề ngang ở ngực và eo. Bản nữ hông rộng hơn eo.
func _torso(female: bool, chest: float, waist: float, material: StringName) -> void:
	if female:
		chest = minf(chest, 0.17)
		waist = minf(waist, 0.134) * 0.9
		_kit.tube("Spine", material, Vector3(0, 0.3, 0), chest * 0.92, chest * 0.9, 0.2, 0.72)
		_kit.tube("Spine", material, Vector3(0, 0.1, 0), chest * 0.9, waist, 0.2, 0.76)
		_kit.ball("Spine", material, Vector3(0, 0.27, -0.045), Vector3(chest * 1.55, 0.15, 0.17))
		_kit.tube("Hips", &"pants", Vector3.ZERO, waist * 1.08, 0.15, 0.13, 0.8)
	else:
		_kit.tube("Spine", material, Vector3(0, 0.2, 0), chest, waist, 0.4, 0.74)
		_kit.tube("Hips", &"pants", Vector3.ZERO, waist * 1.04, maxf(waist * 1.1, 0.15), 0.13, 0.78)
	_kit.tube("Spine", &"skin", Vector3(0, 0.44, 0), 0.04 if female else 0.05, 0.046 if female else 0.058, 0.1)
	_kit.ball("Spine", &"star", Vector3(-0.055, 0.27, -chest * 0.74 - 0.018), Vector3.ONE * 0.056)


## Hai vạt cổ áo bắt chéo và vòng cổ.
func _lapels(material: StringName, collar: StringName, width := 0.036) -> void:
	_kit.box("Spine", material, Vector3(0.022, 0.25, -0.118), Vector3(width, 0.3, 0.014), Vector3(0, 0, -30))
	_kit.box("Spine", material, Vector3(-0.05, 0.33, -0.113), Vector3(width, 0.13, 0.014), Vector3(0, 0, 30))
	_kit.ring("Spine", collar, Vector3(0, 0.41, 0), 0.061, 0.014, 0.85)


func _belt(radius: float, material: StringName, height: float) -> void:
	_kit.tube("Hips", material, Vector3(0, 0.06, 0), radius, radius * 1.03, height, 0.82)
	_kit.ball("Hips", material, Vector3(-0.07, 0.055, -radius * 0.82 - 0.004), Vector3(0.055, 0.055, 0.05))


## Một cánh tay. upper, lower: vật liệu của bắp tay và cẳng tay; cuff là bán kính ở miệng tay áo.
func _arm(
		side: float, upper: StringName, thick: float, lower: StringName, forearm: float, cuff: float, hand := 1.0
) -> void:
	_kit.tube(_shoulder(side), upper, Vector3(0, -0.13, 0), thick, thick * 1.08, 0.28)
	_kit.ball(_shoulder(side), upper, Vector3(0, 0.004, 0), Vector3(thick * 2.3, thick * 2.1, thick * 2.3))
	_kit.tube(_elbow(side), lower, Vector3(0, -0.115, 0), forearm, cuff, 0.25, 1.0, Vector3.ZERO, cuff > forearm)
	_kit.ball(_elbow(side), lower, Vector3.ZERO, Vector3.ONE * forearm * 2.0)
	_kit.ball(_elbow(side), &"skin", Vector3(0, -0.25, -0.005), Vector3(0.074, 0.088, 0.074) * hand)


func _leg(side: float, thick: float, material: StringName) -> void:
	var thigh := "ThighL" if side < 0.0 else "ThighR"
	_kit.capsule(thigh, material, Vector3(0, -0.21, 0), thick, 0.46)
	_kit.capsule(_knee(side), material, Vector3(0, -0.2, 0), thick * 0.8, 0.43)


## Ủng cao height tính từ cổ chân lên.
func _boot(side: float, material: StringName, height: float, radius: float) -> void:
	_kit.tube(_knee(side), material, Vector3(0, -0.4 + height * 0.5, 0), radius * 1.08, radius * 0.88, height)
	_kit.ball(_ankle(side), material, Vector3(0, -0.005, 0), Vector3(radius * 1.9, 0.09, radius * 2.0))
	_kit.box(_ankle(side), material, Vector3(0, -0.033, -0.035), Vector3(0.084, 0.056, 0.2))


## Chân trần đi dép rơm; cloth là bán kính vải quấn ống chân, 0 là không quấn.
func _sandal(side: float, material: StringName, cloth: float) -> void:
	if cloth > 0.0:
		_kit.tube(_knee(side), material, Vector3(0, -0.3, 0), cloth, cloth * 0.94, 0.16)
	_kit.box(_ankle(side), &"skin", Vector3(0, -0.033, -0.035), Vector3(0.075, 0.05, 0.19))
	_kit.box(_ankle(side), &"straw", Vector3(0, -0.051, -0.035), Vector3(0.088, 0.018, 0.212))
	_kit.box(_ankle(side), &"straw", Vector3(0, -0.01, -0.07), Vector3(0.082, 0.014, 0.024))


func _head(female: bool, size := 1.0) -> void:
	_kit.ball("Head", &"skin", SKULL, Vector3(0.23, 0.26 if not female else 0.25, 0.218) * size)
	if not female:
		_kit.ball("Head", &"skin", Vector3(0, 0.055, -0.03), Vector3(0.155, 0.1, 0.15) * size)
	for side: float in SIDES:
		_kit.box("Head", &"eye", Vector3(side * 0.045, 0.143, -0.106 * size), Vector3(0.028 if female else 0.026, 0.048 if female else 0.04, 0.012))
		if female:
			_kit.box("Head", &"eye", Vector3(side * 0.056, 0.168, -0.102 * size), Vector3(0.036, 0.011, 0.012), Vector3(0, 0, side * 14))


func _brows(thick: float) -> void:
	for side: float in SIDES:
		_kit.box("Head", &"hair", Vector3(side * 0.047, 0.185, -0.106), Vector3(0.052, thick, 0.014), Vector3(0, 0, side * 10))


func _hair_cap() -> void:
	_kit.ball("Head", &"hair", Vector3(0, 0.17, 0.04), Vector3(0.24, 0.245, 0.238))
	_kit.ball("Head", &"hair", Vector3(0, 0.1, 0.055), Vector3(0.2, 0.25, 0.16))


## Tóc mái: ba túm rủ xuống trán.
func _bangs(size: float) -> void:
	_kit.spike("Head", &"hair", Vector3(-0.05, 0.214, -0.094), Vector3(0.088, 0.085 * size, 0.026), Vector3(31, 0, 166))
	_kit.spike("Head", &"hair", Vector3(0.056, 0.214, -0.092), Vector3(0.088, 0.085 * size, 0.026), Vector3(31, 0, 198))
	_kit.spike("Head", &"hair", Vector3(0.002, 0.222, -0.096), Vector3(0.05, 0.062 * size, 0.024), Vector3(31, 0, 172))


## Hai lọn tóc bên má.
func _side_locks(length: float, forward: float) -> void:
	for side: float in SIDES:
		_kit.box("Head", &"hair", Vector3(side * 0.11, 0.19 - length * 0.5, -0.04 - forward), Vector3(0.03, length, 0.046), Vector3(0, 0, side * 5))
