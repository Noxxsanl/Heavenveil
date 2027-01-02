extends "kit.gd"
## Mô hình thú (S14-01): bàn chân sói, cóc không trượt ở mọi tốc độ, kể cả lúc rẽ, đi ngang, đi lùi, bị đẩy; thân rắn
## không trượt ngang; các loài không trùng dáng, tinh anh nhìn khác con thường. Chạy thêm --fixed-fps 60.

const STEP := 1.0 / 60.0
const FOLDER := "res://actors/enemies/%s/%s.tscn"
const WALKERS: Array[String] = ["lau_lang", "doc_thiem"]
const SPECIES: Array[String] = ["thuy_tac", "linh_chap_phap", "lau_lang", "doc_thiem", "thuy_mang", "thuy_quy"]
## Bàn chân đang chạm đất mà dời hơn chừng này mét trong một nhịp thì mắt thấy trượt.
const SLIP := 0.002


func run() -> void:
	for id: String in WALKERS:
		await _check_feet(id, "")
		await _check_feet(id, "_tinh_anh")
		await _check_shove(id)
	for suffix: String in ["", "_tinh_anh"]:
		await _check_serpent(suffix)
	await _check_shapes()


func _model(id: String, suffix := "") -> ActorModel:
	var actor := (load(FOLDER % [id, id + suffix]) as PackedScene).instantiate() as EnemyBase
	actor.process_mode = Node.PROCESS_MODE_DISABLED
	actor.position = Vector3(0.0, 0.0, 30.0)
	actor.add_to_group(SPAWNED)
	arena.add_child(actor)
	return actor.get_node("Model") as ActorModel


func _check_feet(id: String, suffix: String) -> void:
	print("Bàn chân %s%s" % [id, suffix])
	var model := _model(id, suffix) as BeastModel
	await physics_frame
	# Nhịp đầu đặt cả bốn chân vào chỗ
	_walk(model, func(_i: int) -> Vector3: return Vector3.ZERO, func(_i: int) -> Vector3: return Vector3.BACK, 5)
	var speeds: Array[float] = [0.3, 0.8, 1.6, model.run_speed * 0.6, model.run_speed, model.run_speed * 1.5]
	for speed: float in speeds:
		var gone := _walk(model, func(_i: int) -> Vector3: return Vector3.BACK * speed, func(_i: int) -> Vector3: return Vector3.BACK, 300)
		check(gone[0] <= SLIP and gone[1] >= 4 and gone[2] > 0.0,
				"%.1f m/giây: chân chạm đất dời nhiều nhất %.4f m, bước %d lần, %.0f%% thời gian có chân chạm đất" % [speed, gone[0], gone[1], gone[2] * 100.0])
	# Rẽ vòng tròn bán kính 2 m, đi ngang, đi lùi
	var fast := model.run_speed * 0.7
	var curve := func(i: int) -> Vector3: return Vector3.BACK.rotated(Vector3.UP, i * STEP * fast / 2.0)
	var turning := _walk(model, func(i: int) -> Vector3: return curve.call(i) * fast, curve, 300)
	check(turning[0] <= SLIP and turning[1] >= 4, "chạy vòng tròn: dời nhiều nhất %.4f m" % turning[0])
	for side: Vector3 in [Vector3.RIGHT, Vector3.FORWARD] as Array[Vector3]:
		var odd := _walk(model, func(_i: int) -> Vector3: return side * 1.8, func(_i: int) -> Vector3: return Vector3.BACK, 200)
		check(odd[0] <= SLIP and odd[1] >= 4, "%s: dời nhiều nhất %.4f m" % ["đi ngang" if side == Vector3.RIGHT else "đi lùi", odd[0]])
	# Dừng lại thì chân về chỗ nghỉ rồi đứng yên hẳn
	_walk(model, func(_i: int) -> Vector3: return Vector3.ZERO, func(_i: int) -> Vector3: return Vector3.BACK, 90)
	var still := _walk(model, func(_i: int) -> Vector3: return Vector3.ZERO, func(_i: int) -> Vector3: return Vector3.BACK, 120)
	check(still[1] == 0 and model.planted_count() == 4, "đứng: bốn chân chạm đất, không dậm")
	await clear_enemies()


## Trúng đòn nặng: thân bị đẩy lùi nhanh, chân bước theo chứ không bị kéo lê.
func _check_shove(id: String) -> void:
	var model := _model(id) as BeastModel
	await physics_frame
	_walk(model, func(_i: int) -> Vector3: return Vector3.ZERO, func(_i: int) -> Vector3: return Vector3.BACK, 30)
	var pushed := _walk(model, func(i: int) -> Vector3: return Vector3.FORWARD * maxf(7.0 - i * 0.5, 0.0), func(_i: int) -> Vector3: return Vector3.BACK, 60)
	check(pushed[0] <= SLIP * 2.0, "bị đẩy lùi 7 m/giây: dời nhiều nhất %.4f m" % pushed[0])
	await clear_enemies()


## Cho mô hình đi ticks nhịp: [quãng dời lớn nhất của một bàn chân đang khóa, số lần nhấc chân, phần thời gian có chân
## chạm đất].
func _walk(model: BeastModel, velocity: Callable, facing: Callable, count: int) -> Array[float]:
	var body := model.get_parent() as Node3D
	var worst := 0.0
	var lifts := 0
	var grounded := 0
	var before: Array[Vector3] = []
	var held: Array[bool] = []
	for leg: int in 4:
		before.append(model.foot_position(leg))
		held.append(model.is_planted(leg))
	for i: int in count:
		var speed: Vector3 = velocity.call(i)
		body.position += speed * STEP
		model.update_motion(speed, facing.call(i), STEP)
		for leg: int in 4:
			var now := model.foot_position(leg)
			var planted := model.is_planted(leg)
			if planted and held[leg]:
				worst = maxf(worst, Vector2(now.x - before[leg].x, now.z - before[leg].z).length())
			elif held[leg]:
				lifts += 1
			before[leg] = now
			held[leg] = planted
		if model.planted_count() > 0:
			grounded += 1
	return [worst, lifts, float(grounded) / count]


func _check_serpent(suffix: String) -> void:
	print("Thân rắn%s" % suffix)
	var model := _model("thuy_mang", suffix) as SerpentModel
	await physics_frame
	var body := model.get_parent() as Node3D
	for speed: float in [0.6, 2.0, model.run_speed] as Array[float]:
		var along := 0.0
		var across := 0.0
		# Trườn hết chiều dài thân trước đã, để thân nằm trên đường lượn
		var lead := ceili(4.0 / (speed * STEP))
		for i: int in lead + 300:
			# Đường lượn bán kính chừng 1,4 m, như lúc vòng quanh người chơi
			var heading := Vector3.BACK.rotated(Vector3.UP, sin(i * STEP * speed * 0.8) * 0.9)
			var before: Array[Vector3] = []
			for part: int in model.segment_count():
				before.append(model.segment_position(part))
			body.position += heading * speed * STEP
			model.update_motion(heading * speed, heading, STEP)
			if i < lead:
				continue
			for part: int in range(2, model.segment_count() - 1):
				# Trục của đốt là đường nối hai đốt kề nó
				var axis := model.segment_position(part - 1) - model.segment_position(part + 1)
				axis.y = 0.0
				axis = axis.normalized()
				var moved := model.segment_position(part) - before[part]
				along += absf(moved.dot(axis))
				across += absf(moved.dot(axis.cross(Vector3.UP)))
		check(across / along < 0.2, "%.1f m/giây: trườn dọc thân, lệch ngang %.0f%%" % [speed, across / along * 100.0])
	var rest: Array[Vector3] = []
	for part: int in model.segment_count():
		rest.append(model.segment_position(part))
	for i: int in 120:
		model.update_motion(Vector3.ZERO, Vector3.BACK, STEP)
	var crept := 0.0
	for part: int in model.segment_count():
		crept = maxf(crept, rest[part].distance_to(model.segment_position(part)))
	check(crept < 0.05, "đứng yên: thân dời %.3f m trong 2 giây" % crept)
	# Các đốt nối liền nhau, không đốt nào rời ra hay chồng hẳn lên nhau
	var gaps: Array[float] = []
	for part: int in range(1, model.segment_count()):
		gaps.append(model.segment_position(part).distance_to(model.segment_position(part - 1)) / (model.segment_length * model.scale.x))
	check(gaps.min() > 0.7 and gaps.max() < 1.35, "các đốt cách nhau %.2f đến %.2f lần cỡ gốc" % [gaps.min(), gaps.max()])
	await clear_enemies()


func _check_shapes() -> void:
	print("Dáng và màu")
	var looks: Dictionary[String, String] = {}
	for id: String in SPECIES:
		var plain := _model(id)
		var elite := _model(id, "_tinh_anh")
		await physics_frame
		var size := _bounds(plain)
		looks["%.1f × %.1f × %.1f" % [size.x, size.y, size.z]] = id
		var grown := elite.scale.y / plain.scale.y
		check(grown >= 1.08 and grown <= 1.25, "%s: tinh anh to gấp %.2f" % [id, grown])
		var apart := _color_gap(plain, elite)
		check(apart >= 0.15, "%s: màu tinh anh lệch trung bình %.2f" % [id, apart])
		await clear_enemies()
	check(looks.size() == SPECIES.size(), "sáu loài, sáu cỡ khác nhau: %s" % ", ".join(looks.keys()))


func _bounds(model: ActorModel) -> Vector3:
	var box := AABB()
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		if part.is_visible_in_tree() and part.mesh != null:
			box = part.global_transform * part.get_aabb() if box.size == Vector3.ZERO else box.merge(part.global_transform * part.get_aabb())
	return box.size


## Trung bình độ lệch màu giữa các mảnh cùng chỗ của hai mô hình, tính theo diện tích hộp của mảnh.
func _color_gap(plain: ActorModel, elite: ActorModel) -> float:
	var total := 0.0
	var gap := 0.0
	for node: Node in plain.find_children("*", "MeshInstance3D", true, false):
		var twin := elite.get_node_or_null(plain.get_path_to(node)) as MeshInstance3D
		var a := _albedo(node as MeshInstance3D)
		if twin == null or a == Color.TRANSPARENT:
			continue
		var b := _albedo(twin)
		var size := (node as MeshInstance3D).get_aabb().size
		var area := size.x * size.y + size.y * size.z + size.x * size.z
		total += area
		gap += area * Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()
	return gap / maxf(total, 0.001)


func _albedo(part: MeshInstance3D) -> Color:
	var material := part.material_override as ShaderMaterial
	var color: Variant = material.get_shader_parameter(&"albedo") if material != null else null
	return color if color != null else Color.TRANSPARENT
