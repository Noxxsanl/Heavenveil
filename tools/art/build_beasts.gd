extends SceneTree
## Dựng mô hình của Lau Lang, Độc Thiềm, Thủy Mãng và vẻ ngoài của Thủy quỷ (S14) từ các mảnh đơn giản. Động tác của
## chúng dựng riêng bằng tools/art/build_beast_moves.gd. Từ thư mục gốc dự án:
##   <godot> --headless --path . --script tools/art/build_beasts.gd
## Ghi đè cả bốn cảnh *_model.tscn, thuy_quy_ve_ngoai.tscn. Đổi màu tinh anh thì sửa trong scene tinh anh, không
## sửa ở đây.

const OutfitKit := preload("res://tools/art/outfit_kit.gd")
const FOLDER := "res://actors/enemies/"
const SIDES: Array[float] = [-1.0, 1.0]

var _kit: OutfitKit


func _initialize() -> void:
	_save(_wolf(), "lau_lang/lau_lang_model.tscn")
	_save(_toad(), "doc_thiem/doc_thiem_model.tscn")
	_save(_python(), "thuy_mang/thuy_mang_model.tscn")
	_save_scene(_ghoul(), "thuy_quy/thuy_quy_ve_ngoai.tscn")
	quit()


func _save(model: Node, path: String) -> void:
	var scene := PackedScene.new()
	scene.pack(model)
	model.free()
	_save_scene(scene, path)


func _save_scene(scene: PackedScene, path: String) -> void:
	DirAccess.make_dir_recursive_absolute((FOLDER + path).get_base_dir())
	print("%s: %s" % [path, error_string(ResourceSaver.save(scene, FOLDER + path))])


func _joint(parent: Node, title: String, at: Vector3, turn := Vector3.ZERO) -> Node3D:
	var joint := Node3D.new()
	joint.name = title
	parent.add_child(joint)
	joint.owner = parent if parent.owner == null else parent.owner
	joint.unique_name_in_owner = true
	joint.position = at
	joint.rotation_degrees = turn
	return joint


## Bốn chân. hip, rest: chỗ của chân trước bên phải rồi chân sau bên phải, hip theo khớp Body, rest theo mô hình.
func _legs(model: Node, body: Node3D, hips: Array[Vector3], rests: Array[Vector3], uppers: Array[float], lowers: Array[float]) -> void:
	for i: int in 4:
		var title := BeastModel.LEGS[i]
		@warning_ignore("integer_division")
		var pair := i / 2
		var side := Vector3(SIDES[i % 2], 1.0, 1.0)
		var hip := _joint(body, "Leg" + title, hips[pair] * side)
		var knee := _joint(hip, "Knee" + title, Vector3(0.0, -uppers[pair], 0.0))
		_joint(knee, "Foot" + title, Vector3(0.0, -lowers[pair], 0.0))
		_joint(model, "Rest" + title, rests[pair] * side)


## Lau Lang: sói đồng lầy, cao ngang hông người. Vai cao mông thấp, bờm dựng như bụi lau khô, mõm dài.
func _wolf() -> Node:
	var model := BeastModel.new()
	model.name = "LauLangModel"
	model.run_speed = 5.5
	model.walk_stride = 1.0
	model.run_stride = 2.1
	model.run_stance = 0.3
	model.foot_lift = 0.17
	model.bob_height = 0.07
	model.gallop_deg = 9.0
	model.turn_speed = 12.0
	_kit = OutfitKit.new({
		&"coat": Color(0.5, 0.44, 0.33), &"mane": Color(0.27, 0.24, 0.21), &"pale": Color(0.74, 0.67, 0.5),
		&"reed": Color(0.8, 0.68, 0.38), &"nose": Color(0.12, 0.1, 0.11), &"fang": Color(0.93, 0.89, 0.78),
		&"glow_eye": Color(1.0, 0.72, 0.2),
	}, 41)
	var body := _joint(model, "Body", Vector3(0.0, 0.7, 0.0))
	var neck := _joint(body, "Neck", Vector3(0.0, 0.13, -0.42), Vector3(34.0, 0.0, 0.0))
	var head := _joint(neck, "Head", Vector3(0.0, 0.04, -0.34), Vector3(-34.0, 0.0, 0.0))
	_joint(head, "Jaw", Vector3(0.0, -0.05, -0.1))
	_joint(body, "Tail", Vector3(0.0, 0.08, 0.5), Vector3(38.0, 0.0, 0.0))
	_legs(model, body, [Vector3(0.15, -0.02, -0.33), Vector3(0.14, -0.02, 0.4)],
			[Vector3(0.16, 0.05, -0.36), Vector3(0.16, 0.05, 0.42)], [0.36, 0.37], [0.36, 0.37])
	# Thân: ngực sâu, bụng thót
	_kit.ball("Body", &"coat", Vector3(0, 0.02, -0.24), Vector3(0.42, 0.5, 0.66))
	_kit.ball("Body", &"coat", Vector3(0, 0.0, 0.14), Vector3(0.33, 0.36, 0.78))
	_kit.ball("Body", &"coat", Vector3(0, 0.0, 0.42), Vector3(0.36, 0.38, 0.4))
	_kit.ball("Body", &"pale", Vector3(0, -0.12, -0.28), Vector3(0.3, 0.3, 0.46))
	_kit.ball("Body", &"mane", Vector3(0, 0.16, -0.06), Vector3(0.26, 0.22, 0.95))
	# Bờm: ba hàng cọng lau ngả ra sau, thưa dần về mông
	for i: int in 9:
		var along := -0.5 + i * 0.1
		var tall := 0.26 - absf(i - 2.0) * 0.022
		for column: int in 3:
			var x := (column - 1) * 0.085
			_kit.spike("Body", &"reed" if (i + column) % 3 == 0 else &"mane",
					Vector3(x, 0.24 + tall * 0.3 - absf(x) * 0.5, along), Vector3(0.05, tall, 0.045), Vector3(48.0, 0.0, -x * 260.0))
	# Cổ
	_kit.ball("Neck", &"coat", Vector3(0, 0, -0.14), Vector3(0.29, 0.32, 0.5))
	_kit.ball("Neck", &"pale", Vector3(0, -0.08, -0.15), Vector3(0.2, 0.2, 0.42))
	for i: int in 4:
		for side: float in [-1.0, 0.0, 1.0]:
			_kit.spike("Neck", &"reed" if (i + int(side)) % 2 == 0 else &"mane",
					Vector3(side * 0.1, 0.17 - absf(side) * 0.06, 0.02 - i * 0.1), Vector3(0.055, 0.24, 0.05), Vector3(52.0, 0.0, -side * 34.0))
	# Đầu: trán bẹt, mõm dài, tai cụp về sau
	_kit.ball("Head", &"coat", Vector3(0, 0.02, -0.05), Vector3(0.27, 0.23, 0.3))
	_kit.tube("Head", &"coat", Vector3(0, -0.005, -0.27), 0.05, 0.088, 0.28, 0.85, Vector3(-90, 0, 0))
	_kit.tube("Head", &"pale", Vector3(0, -0.032, -0.26), 0.042, 0.075, 0.28, 0.7, Vector3(-90, 0, 0))
	_kit.ball("Head", &"nose", Vector3(0, 0.012, -0.41), Vector3(0.07, 0.055, 0.06))
	for side: float in SIDES:
		_kit.spike("Head", &"mane", Vector3(side * 0.095, 0.165, 0.03), Vector3(0.09, 0.19, 0.05), Vector3(28.0, 0.0, -side * 16.0))
		_kit.ball("Head", &"glow_eye", Vector3(side * 0.088, 0.055, -0.155), Vector3(0.05, 0.035, 0.05))
		_kit.spike("Head", &"fang", Vector3(side * 0.035, -0.075, -0.36), Vector3(0.022, 0.06, 0.02), Vector3(180.0, 0.0, 0.0))
		_kit.spike("Head", &"pale", Vector3(side * 0.13, -0.03, 0.0), Vector3(0.08, 0.17, 0.06), Vector3(70.0, side * 40.0, 0.0))
	_kit.box("Jaw", &"pale", Vector3(0, -0.02, -0.14), Vector3(0.085, 0.035, 0.26))
	_kit.box("Jaw", &"nose", Vector3(0, 0.002, -0.14), Vector3(0.06, 0.012, 0.22))
	for side: float in SIDES:
		_kit.spike("Jaw", &"fang", Vector3(side * 0.03, 0.02, -0.25), Vector3(0.018, 0.05, 0.018))
	# Đuôi xù như bông lau
	_kit.tube("Tail", &"coat", Vector3(0, 0, 0.12), 0.06, 0.08, 0.26, 1.0, Vector3(90, 0, 0))
	_kit.ball("Tail", &"coat", Vector3(0, 0, 0.32), Vector3(0.17, 0.17, 0.44))
	_kit.ball("Tail", &"reed", Vector3(0, 0, 0.5), Vector3(0.12, 0.12, 0.3))
	for i: int in 2:
		var title: String = ["F", "H"][i]
		for side: String in ["L", "R"]:
			_kit.tube("Leg" + title + side, &"coat", Vector3(0, -0.16, 0), 0.1 + i * 0.025, 0.05, 0.38, 1.25)
			_kit.tube("Knee" + title + side, &"mane", Vector3(0, -0.17, 0), 0.05, 0.034, 0.37)
			_kit.ball("Foot" + title + side, &"mane", Vector3(0, -0.005, -0.04), Vector3(0.1, 0.08, 0.17))
	_kit.attach(model)
	return model


## Độc Thiềm: cóc to bằng cái vại, bè ngang, lưng đầy tuyến độc, mắt lồi trên đỉnh đầu, họng phập phồng.
func _toad() -> Node:
	var model := BeastModel.new()
	model.name = "DocThiemModel"
	model.gait = BeastModel.Gait.HOP
	model.run_speed = 3.0
	model.walk_stride = 0.95
	model.run_stride = 1.5
	model.walk_stance = 0.55
	model.run_stance = 0.42
	model.foot_lift = 0.24
	model.bob_height = 0.34
	model.gallop_deg = 14.0
	model.bank_deg = 3.0
	model.breath_rate = 0.6
	model.idle_look_deg = 6.0
	model.run_neck_deg = 0.0
	model.tail_wag_deg = 0.0
	model.front_bend = Vector3(1.0, 0.5, 0.5)
	model.hind_bend = Vector3(0.8, 1.0, -0.5)
	model.turn_speed = 9.0
	_kit = OutfitKit.new({
		&"hide": Color(0.35, 0.4, 0.22), &"hide_dark": Color(0.21, 0.25, 0.17), &"belly": Color(0.76, 0.7, 0.46),
		&"wart": Color(0.62, 0.36, 0.5), &"lip": Color(0.55, 0.3, 0.3), &"tongue": Color(0.85, 0.42, 0.44),
		&"glow_eye": Color(1.0, 0.62, 0.16), &"glow_wart": Color(0.55, 0.85, 0.2), &"pupil": Color(0.08, 0.07, 0.07),
	}, 52)
	var body := _joint(model, "Body", Vector3(0.0, 0.44, 0.05), Vector3(10.0, 0.0, 0.0))
	var neck := _joint(body, "Neck", Vector3(0.0, 0.1, -0.34), Vector3(4.0, 0.0, 0.0))
	var head := _joint(neck, "Head", Vector3(0.0, 0.0, -0.05), Vector3(-8.0, 0.0, 0.0))
	_joint(head, "Jaw", Vector3(0.0, -0.06, 0.02))
	_joint(head, "Throat", Vector3(0.0, -0.17, -0.06))
	_joint(head, "Tongue", Vector3(0.0, -0.05, -0.22))
	_joint(head, "TongueTip", Vector3(0.0, -0.05, -0.22))
	_joint(body, "Tail", Vector3(0.0, 0.0, 0.5))
	_legs(model, body, [Vector3(0.33, -0.1, -0.3), Vector3(0.36, -0.08, 0.3)],
			[Vector3(0.48, 0.045, -0.45), Vector3(0.6, 0.045, 0.28)], [0.25, 0.37], [0.25, 0.39])
	_kit.ball("Body", &"hide", Vector3(0, 0, 0.02), Vector3(0.98, 0.66, 1.1))
	_kit.ball("Body", &"belly", Vector3(0, -0.09, -0.05), Vector3(0.9, 0.52, 0.98))
	_kit.ball("Body", &"hide_dark", Vector3(0, 0.1, 0.08), Vector3(0.66, 0.52, 0.94))
	# Tuyến độc: hai dải sau mắt và những nốt lớn trên lưng
	for side: float in SIDES:
		_kit.ball("Body", &"wart", Vector3(side * 0.3, 0.24, -0.2), Vector3(0.18, 0.14, 0.36), Vector3(0, side * -14, side * -24))
		_kit.ball("Body", &"glow_wart", Vector3(side * 0.31, 0.3, -0.2), Vector3(0.07, 0.06, 0.2), Vector3(0, side * -14, side * -24))
		for spot: Vector3 in [Vector3(0.14, 0.33, 0.06), Vector3(0.3, 0.24, 0.16), Vector3(0.12, 0.29, 0.32), Vector3(0.4, 0.08, 0.06), Vector3(0.28, 0.14, 0.4)]:
			var size := 0.15 - spot.z * 0.09
			_kit.ball("Body", &"wart", Vector3(spot.x * side, spot.y, spot.z), Vector3.ONE * size)
			_kit.ball("Body", &"glow_wart", Vector3(spot.x * side, spot.y + size * 0.42, spot.z), Vector3.ONE * size * 0.42)
	# Đầu bẹt, miệng rộng hết bề ngang
	_kit.ball("Head", &"hide", Vector3(0, 0.03, -0.1), Vector3(0.8, 0.36, 0.6))
	_kit.ball("Head", &"lip", Vector3(0, -0.045, -0.13), Vector3(0.77, 0.09, 0.58))
	for side: float in SIDES:
		_kit.ball("Head", &"hide", Vector3(side * 0.24, 0.19, -0.08), Vector3(0.24, 0.24, 0.24))
		_kit.ball("Head", &"glow_eye", Vector3(side * 0.28, 0.215, -0.15), Vector3(0.15, 0.15, 0.13))
		_kit.ball("Head", &"pupil", Vector3(side * 0.3, 0.215, -0.215), Vector3(0.1, 0.035, 0.04))
		_kit.ball("Head", &"hide_dark", Vector3(side * 0.07, 0.1, -0.37), Vector3(0.04, 0.03, 0.04))
	_kit.ball("Jaw", &"belly", Vector3(0, -0.05, -0.13), Vector3(0.74, 0.17, 0.54))
	_kit.ball("Throat", &"belly", Vector3.ZERO, Vector3(0.46, 0.24, 0.36))
	_kit.tube("Tongue", &"tongue", Vector3(0, 0, -0.5), 0.045, 0.06, 1.0, 0.5, Vector3(-90, 0, 0))
	_kit.ball("TongueTip", &"tongue", Vector3.ZERO, Vector3(0.18, 0.11, 0.2))
	for side: String in ["L", "R"]:
		_kit.tube("LegF" + side, &"hide", Vector3(0, -0.11, 0), 0.1, 0.07, 0.27)
		_kit.tube("KneeF" + side, &"hide", Vector3(0, -0.11, 0), 0.07, 0.045, 0.26)
		_kit.ball("FootF" + side, &"hide_dark", Vector3(0, -0.01, -0.05), Vector3(0.2, 0.06, 0.2))
		_kit.ball("LegH" + side, &"hide", Vector3(0, -0.16, 0), Vector3(0.24, 0.46, 0.27))
		_kit.tube("KneeH" + side, &"hide_dark", Vector3(0, -0.18, 0), 0.08, 0.05, 0.4)
		_kit.ball("FootH" + side, &"hide_dark", Vector3(0, -0.01, -0.1), Vector3(0.23, 0.06, 0.34))
	_kit.attach(model)
	return model


## Thủy Mãng: trăn nước dài hơn ba mét, cổ ngóc ngang ngực người, mang xòe hai bên đầu, lưng có vệt sáng.
func _python() -> Node:
	var model := SerpentModel.new()
	model.name = "ThuyMangModel"
	model.segment_length = 0.25
	model.turn_speed = 9.0
	_kit = OutfitKit.new({
		&"scale": Color(0.16, 0.34, 0.37), &"scale_dark": Color(0.08, 0.17, 0.21), &"belly": Color(0.72, 0.74, 0.58),
		&"fin": Color(0.72, 0.36, 0.25), &"mouth": Color(0.5, 0.2, 0.22), &"fang": Color(0.93, 0.89, 0.78),
		&"glow_eye": Color(0.5, 1.0, 0.85),
	}, 63)
	const SEGMENTS := 11
	var body := _joint(model, "Body", Vector3(0.0, 0.2, 0.0))
	var low := _joint(body, "Neck1", Vector3(0.0, 0.02, -0.02), Vector3(62.0, 0.0, 0.0))
	var mid := _joint(low, "Neck2", Vector3(0.0, 0.0, -0.32), Vector3(14.0, 0.0, 0.0))
	var top := _joint(mid, "Neck3", Vector3(0.0, 0.0, -0.32), Vector3(-28.0, 0.0, 0.0))
	var head := _joint(top, "Head", Vector3(0.0, 0.0, -0.3), Vector3(-44.0, 0.0, 0.0))
	_joint(head, "Jaw", Vector3(0.0, -0.05, -0.04))
	_kit.ball("Body", &"scale", Vector3(0, 0, 0.0), Vector3(0.42, 0.4, 0.46))
	var necks: Array[Array] = [["Neck1", 0.2, 0.18, 0.36], ["Neck2", 0.18, 0.16, 0.36], ["Neck3", 0.16, 0.13, 0.34]]
	for part: Array in necks:
		var title: String = part[0]
		var from: float = part[1]
		var to: float = part[2]
		var length: float = part[3]
		_kit.ball(title, &"scale", Vector3.ZERO, Vector3.ONE * from * 2.0)
		_kit.tube(title, &"scale", Vector3(0, 0, -length * 0.5), to, from, length, 1.0, Vector3(-90, 0, 0))
		_kit.tube(title, &"belly", Vector3(0, -0.03, -length * 0.5), to * 0.9, from * 0.9, length * 0.98, 1.0, Vector3(-90, 0, 0))
		_kit.ball(title, &"scale_dark", Vector3(0, from * 0.72, -length * 0.5), Vector3(from * 1.1, from * 0.75, length * 0.95))
	# Đầu hình mũi mác, hai mang xòe
	_kit.ball("Head", &"scale", Vector3(0, 0.02, -0.06), Vector3(0.34, 0.22, 0.38))
	_kit.ball("Head", &"scale", Vector3(0, 0.005, -0.25), Vector3(0.22, 0.14, 0.34))
	_kit.ball("Head", &"scale_dark", Vector3(0, 0.1, -0.08), Vector3(0.2, 0.1, 0.36))
	_kit.ball("Head", &"mouth", Vector3(0, -0.045, -0.18), Vector3(0.23, 0.05, 0.38))
	for side: float in SIDES:
		_kit.ball("Head", &"glow_eye", Vector3(side * 0.125, 0.065, -0.19), Vector3(0.055, 0.05, 0.07))
		_kit.spike("Head", &"fang", Vector3(side * 0.06, -0.1, -0.33), Vector3(0.026, 0.11, 0.024), Vector3(180.0, 0.0, 0.0))
		for i: int in 3:
			_kit.spike("Head", &"fin", Vector3(side * (0.2 + i * 0.015), 0.07 - i * 0.07, 0.06), Vector3(0.1, 0.3 - i * 0.05, 0.02),
					Vector3(0.0, side * -28.0, side * (-58.0 - i * 26.0)))
	_kit.ball("Jaw", &"belly", Vector3(0, -0.025, -0.14), Vector3(0.24, 0.08, 0.4))
	_kit.ball("Jaw", &"mouth", Vector3(0, 0.0, -0.14), Vector3(0.18, 0.05, 0.34))
	for i: int in SEGMENTS:
		var title := "Seg%d" % (i + 1)
		var part := float(i) / (SEGMENTS - 1)
		# Phình ra ở giữa thân rồi thuôn về đuôi
		var thick := 0.2 + sin(part * PI * 0.8) * 0.045 - part * part * 0.155
		var at := _joint(model, title, Vector3(0.0, thick * 0.9, model.segment_length * (i + 1)))
		at.rotation = Vector3.ZERO
		_kit.ball(title, &"scale", Vector3.ZERO, Vector3(thick * 2.0, thick * 1.8, 0.44))
		_kit.ball(title, &"scale_dark", Vector3(0, thick * 0.5, 0), Vector3(thick * (1.25 if i % 2 == 0 else 0.7), thick, 0.34))
		if i % 2 == 1 and i < 9:
			_kit.ball(title, &"fin", Vector3(0, thick * 0.88, 0), Vector3(thick * 0.5, thick * 0.3, 0.16))
	# Chót đuôi có vây
	_kit.spike("Seg%d" % SEGMENTS, &"fin", Vector3(0, 0.02, 0.24), Vector3(0.16, 0.36, 0.03), Vector3(90.0, 0.0, 0.0))
	_kit.attach(model)
	return model


## Thủy quỷ: người chết đuối còng gập, tóc ướt phủ kín mặt tới ngực, áo tang rách dài che hết chân, móng tay dài.
func _ghoul() -> PackedScene:
	_kit = OutfitKit.new({
		&"robe": Color(0.5, 0.6, 0.57), &"robe_dark": Color(0.2, 0.31, 0.32), &"skin": Color(0.55, 0.7, 0.62),
		&"hair": Color(0.07, 0.1, 0.11), &"nail": Color(0.16, 0.14, 0.15), &"weed": Color(0.36, 0.45, 0.2),
		&"glow_eye": Color(0.45, 1.0, 0.9),
	}, 74)
	_kit.ball("Hips", &"robe_dark", Vector3(0, 0.0, 0), Vector3(0.32, 0.24, 0.26))
	_kit.tube("Spine", &"robe", Vector3(0, 0.2, 0), 0.16, 0.125, 0.42, 0.72)
	_kit.ball("Spine", &"robe", Vector3(0, 0.34, 0.03), Vector3(0.4, 0.24, 0.29))
	_kit.ball("Spine", &"robe_dark", Vector3(0, 0.36, 0.11), Vector3(0.24, 0.26, 0.17))
	_kit.tube("Spine", &"skin", Vector3(0, 0.45, -0.02), 0.05, 0.062, 0.14)
	# Áo dài quét đất, hai lớp rách
	_kit.skirt("SkirtFront", &"robe", true, 0.15, 0.27, 0.78, 0.85, 0.3)
	_kit.skirt("SkirtBack", &"robe", false, 0.15, 0.32, 0.84, 1.1, 0.3)
	_kit.skirt("SkirtFront", &"robe_dark", true, 0.14, 0.22, 0.84, 0.8, 0.2)
	_kit.skirt("SkirtBack", &"robe_dark", false, 0.14, 0.27, 0.9, 1.0, 0.2)
	_kit.cloth("Cape", &"robe_dark", Vector3(0, 0.02, 0.02), 0.26, 0.42, 0.66, 0.08, 0.45)
	for side: float in SIDES:
		var arm := "L" if side < 0.0 else "R"
		_kit.tube("Shoulder" + arm, &"robe", Vector3(0, -0.13, 0), 0.066, 0.075, 0.28)
		# Tay áo rộng rũ xuống dưới cẳng tay
		_kit.tube("Elbow" + arm, &"robe", Vector3(0, -0.08, 0.01), 0.07, 0.13, 0.2, 1.0, Vector3.ZERO, true)
		_kit.tube("Elbow" + arm, &"skin", Vector3(0, -0.15, 0), 0.036, 0.026, 0.3)
		_kit.ball("Elbow" + arm, &"skin", Vector3(0, -0.31, 0), Vector3(0.075, 0.1, 0.06))
		for i: int in 4:
			_kit.spike("Elbow" + arm, &"nail", Vector3((i - 1.5) * 0.026, -0.45 + absf(i - 1.5) * 0.02, -0.02), Vector3(0.02, 0.24, 0.018),
					Vector3(192.0, 0.0, (i - 1.5) * -6.0))
		_kit.tube("Thigh" + arm, &"robe_dark", Vector3(0, -0.2, 0), 0.07, 0.055, 0.42)
		_kit.tube("Knee" + arm, &"skin", Vector3(0, -0.19, 0), 0.045, 0.035, 0.38)
		_kit.ball("Ankle" + arm, &"skin", Vector3(0, -0.03, -0.05), Vector3(0.08, 0.06, 0.2))
	_kit.ball("Head", &"skin", Vector3(0, 0.12, 0), Vector3(0.2, 0.25, 0.21))
	_kit.ball("Head", &"hair", Vector3(0, 0.15, 0.025), Vector3(0.27, 0.27, 0.27))
	# Tóc trước mặt rẽ một khe, trong khe là một con mắt
	for i: int in 7:
		var x := -0.11 + i * 0.037
		if i == 4:
			continue
		var long := 0.44 - absf(i - 3.0) * 0.025
		_kit.tube("Head", &"hair", Vector3(x, 0.17 - long * 0.5, -0.105 + absf(x) * 0.35), 0.026, 0.009, long, 0.7, Vector3(3.0, 0.0, x * 40.0))
	_kit.ball("Head", &"glow_eye", Vector3(0.037, 0.115, -0.115), Vector3(0.04, 0.03, 0.02))
	_kit.tube("HairTail", &"hair", Vector3(0, -0.16, 0.0), 0.12, 0.1, 0.34, 0.5)
	_kit.tube("HairTail", &"hair", Vector3(0, -0.46, 0.0), 0.1, 0.02, 0.34, 0.5)
	# Rong nước vướng trên vai, trên tóc
	for spot: Vector3 in [Vector3(-0.14, 0.38, -0.08), Vector3(0.1, 0.36, -0.1), Vector3(0.17, 0.3, 0.06)]:
		_kit.box("Spine", &"weed", spot + Vector3(0, -0.1, 0), Vector3(0.028, 0.28, 0.012), Vector3(0, spot.x * 200.0, spot.x * 60.0))
	_kit.box("Head", &"weed", Vector3(-0.07, 0.2, -0.09), Vector3(0.026, 0.22, 0.012), Vector3(8, 0, 14))
	return _kit.pack("ThuyQuyVeNgoai", 1.0, {&"HairTail": Vector3(0.0, 0.2, 0.11)})
