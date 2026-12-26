extends "kit.gd"
## Đo ảnh thật dời đi bao nhiêu khi rung: so một mảng nền đá đứng yên với ảnh trước khi đánh.
## Cần card đồ họa và cửa sổ 1920×1080: chạy không có --headless. Cửa sổ thật giành bàn phím lúc mở ra,
## nên trạng thái của người chơi không nghe phím trong bài này.

const CROP := Rect2i(760, 640, 160, 120)
const REACH := 9
## Một mét ở mặt phẳng người chơi là chừng này điểm ảnh ở 1080p.
const PIXELS_PER_METER := 96.0


func grab() -> PackedByteArray:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image = image.get_region(Rect2i(CROP.position - Vector2i(REACH, REACH), CROP.size + Vector2i(REACH, REACH) * 2))
	image.convert(Image.FORMAT_L8)
	return image.get_data()


func shift_between(base: PackedByteArray, now: PackedByteArray) -> Vector2i:
	var width := CROP.size.x + REACH * 2
	var best := Vector2i.ZERO
	var best_cost := INF
	for dy: int in range(-REACH, REACH + 1):
		for dx: int in range(-REACH, REACH + 1):
			var cost := 0
			for y: int in range(REACH, REACH + CROP.size.y, 7):
				for x: int in range(REACH, REACH + CROP.size.x, 5):
					cost += absi(base[y * width + x] - now[(y + dy) * width + x + dx])
			if cost < best_cost:
				best_cost = cost
				best = Vector2i(dx, dy)
	return best


func run() -> void:
	var rig := arena.get_node("CameraRig") as CameraRig
	var camera := rig.get_node("%Camera3D") as Camera3D
	var target := dummy("BuNhinRom")
	player.machine.set_process_unhandled_input(false)
	for pair: Array in [["Chém 1", "atk_kiem_1"], ["Tụ lực", "atk_kiem_tu_luc"]]:
		var attack := load("res://data/attacks/%s.tres" % pair[1]) as AttackData
		await reset_player(target.global_position + Vector3(1.1, 0, 1.1), Vector3(-1, 0, -1))
		(target.get_node("%Health") as HealthComponent).setup(450.0)
		rig.target = player
		await ticks(60)
		# Camera thôi bám, để chỉ còn rung làm ảnh dời
		rig.target = null
		await ticks(5)
		var base := await grab()
		var hits := [0]
		var count := func(_a: float) -> void: hits[0] += 1
		player.shaken.connect(count)
		player.machine.transition_to(&"Attack", {"attack": attack, "charge": 0.0})
		for i: int in 200:
			if hits[0] > 0:
				break
			await physics_frame
		var frames: Array[PackedByteArray] = []
		var times: Array[int] = []
		# Camera đang lệch bao nhiêu ở đúng khung hình vừa chụp
		var offsets: Array[Vector2] = []
		var from := Time.get_ticks_msec()
		while Time.get_ticks_msec() - from < 320:
			frames.append(await grab())
			times.append(Time.get_ticks_msec() - from)
			offsets.append(Vector2(-camera.h_offset, camera.v_offset) * PIXELS_PER_METER)
		var out := PackedStringArray()
		var peak := 0.0
		var wrong := 0.0
		for i: int in frames.size():
			var move := shift_between(base, frames[i])
			peak = maxf(peak, offsets[i].length())
			var error := (Vector2(move) - offsets[i]).abs()
			wrong = maxf(wrong, maxf(error.x, error.y))
			out.append("%d ms (%d,%d)" % [times[i], move.x, move.y])
		player.shaken.disconnect(count)
		print("  %s: %s" % [pair[0], "  ".join(out)])
		# Chụp mỗi khung mất hơn 20 ms, khung đầu có thể đã qua lúc rung mạnh nhất
		var want := attack.shake * rig.shake_distance * PIXELS_PER_METER
		check(hits[0] == 1 and peak > want * 0.4 and peak <= want + 0.01, "%s: camera lệch nhiều nhất %.1f px lúc chụp (tính %.1f)" % [pair[0], peak, want])
		check(wrong <= 1.0, "%s: ảnh dời đúng theo camera, sai nhiều nhất %.1f px" % [pair[0], wrong])
		await wait_state(["Idle"])
