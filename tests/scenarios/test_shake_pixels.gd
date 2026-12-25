extends "kit.gd"
## Đo ảnh thật dời đi bao nhiêu khi rung: so một mảng nền đá đứng yên với ảnh trước khi đánh.
## Cần card đồ họa và cửa sổ 1920×1080: chạy không có --headless.

const CROP := Rect2i(760, 640, 160, 120)
const REACH := 9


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
	var target := dummy("BuNhinRom")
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
		var from := Time.get_ticks_msec()
		while Time.get_ticks_msec() - from < 320:
			frames.append(await grab())
			times.append(Time.get_ticks_msec() - from)
		var out := PackedStringArray()
		var peak := 0.0
		for i: int in frames.size():
			var move := shift_between(base, frames[i])
			peak = maxf(peak, Vector2(move).length())
			out.append("%d ms (%d,%d)" % [times[i], move.x, move.y])
		player.shaken.disconnect(count)
		print("  %s: %s" % [pair[0], "  ".join(out)])
		var want := attack.shake * rig.shake_distance * 96.0
		check(peak >= want * 0.6 and peak <= want * 1.6, "%s: ảnh 1080p dời nhiều nhất %.1f px (tính %.1f)" % [pair[0], peak, want])
		await wait_state(["Idle"])
