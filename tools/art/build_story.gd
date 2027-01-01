extends SceneTree
## Dựng tranh tạm của Mở đầu (S12C-03) thành PNG trong art/story/, bằng màu của art/palette/main.gpl: sáu tranh phim
## mở đầu, ba tranh cảnh sao rơi (docs/dac-ta/mo-dau.md, mục 2 và 4). Mỗi tranh 528 × 298, hiện ×4, rộng hơn
## khung hình để có chỗ lia. Có tranh thật thì chép đè PNG cùng tên, cùng cỡ và đừng chạy lại script này. Từ thư mục
## gốc dự án, thêm tên tranh ở cuối thì chỉ dựng tranh đó:
##   <godot> --headless --path . --script tools/art/build_story.gd [-- mo_dau_1]

@warning_ignore_start("integer_division")

const ArtPalette := preload("res://tools/art/art_palette.gd")
const StoryCanvas := preload("res://tools/art/story_canvas.gd")
const PALETTE_PATH := "res://art/palette/main.gpl"
const FOLDER := "res://art/story/"
const SIZE := Vector2i(528, 298)

var _palette := ArtPalette.new()
var _art: StoryCanvas


func _initialize() -> void:
	if not _palette.load_gpl(PALETTE_PATH):
		quit(1)
		return
	var pictures: Dictionary[String, Callable] = {
		"mo_dau_1": _veil, "mo_dau_2": _brothers, "mo_dau_3": _surrender, "mo_dau_4": _stele,
		"mo_dau_5": _prisoners, "mo_dau_6": _crack, "roi_dai_1": _falling_star, "roi_dai_2": _fall,
		"roi_dai_3": _coffins,
	}
	var wanted := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(FOLDER)
	for id: String in pictures:
		if not wanted.is_empty() and not wanted.has(id):
			continue
		_art = StoryCanvas.new(_palette, SIZE, hash(id))
		pictures[id].call()
		var error := _art.to_image().save_png("%stranh_%s.png" % [FOLDER, id])
		if error != OK:
			push_error("Không ghi được tranh_%s.png: %s" % [id, error_string(error)])
	print("Đã dựng tranh vào %s" % FOLDER)
	quit()


## Núi sông dưới màn mây xám: trên màn thì sáng, dưới màn thì tối.
func _veil() -> void:
	_art.gradient(["den_2", "lau_3", "da_4"], 0, 70)
	_art.gradient(["da_2", "da_1", "nuoc_1"], 70, 200)
	# Ánh sáng lọt qua các chỗ màn mỏng
	for i: int in 4:
		var x := 70 + i * 125 + _art.rng.randi_range(-18, 18)
		for y: int in range(70, 190):
			var half := 7 + y / 12
			for dx: int in range(-half, half):
				var at := Vector2i(x + dx + (y - 70) / 4, y)
				var amount := (1.0 - absf(dx) / half) * (1.0 - (y - 70) / 120.0) * 0.8
				if amount > (StoryCanvas.BAYER[(y % 4) * 4 + posmod(at.x, 4)] + 0.5) / 16.0:
					_art.put(at.x, at.y, "da_3")
	_art.land(_art.ridge(150, 26), ["da_2", "da_1"], 70)
	_art.land(_art.ridge(178, 22), ["da_1", "nuoc_1"], 60)
	# Ba lớp mây, lớp dưới tối hơn
	_art.ceiling(_art.ridge(92, 12, 0.6, 64), ["da_2", "da_3", "da_4", "da_4"], 46)
	_art.ceiling(_art.ridge(70, 10, 0.6, 64), ["da_3", "da_4", "da_5"], 34)
	_art.ceiling(_art.ridge(40, 9, 0.6, 64), ["da_4", "da_5", "vai_4"], 30)
	_art.land(_art.ridge(214, 14), ["reu_1", "nuoc_1", "toc_1"], 90)
	# Sông uốn từ chân núi ra trước mặt
	for y: int in range(206, SIZE.y):
		var near := float(y - 206) / (SIZE.y - 206)
		var middle := 300.0 + sin(near * 5.2) * 60.0 * (1.0 - near * 0.3) - near * 60.0
		var half := lerpf(3.0, 64.0, near * near)
		for x: int in range(roundi(middle - half), roundi(middle + half)):
			_art.shade(x, y, ["nuoc_1", "nuoc_2", "nuoc_3"], 0.25 + 0.5 * (1.0 - absf(x - middle) / half)
					+ (0.2 if (y * 7 + x / 9) % 11 == 0 else 0.0))
	# Làng ven sông, thuyền nhỏ
	for spot: Vector2i in [Vector2i(196, 226), Vector2i(208, 223), Vector2i(222, 227), Vector2i(392, 232),
			Vector2i(406, 229)]:
		_art.polygon([Vector2(spot.x - 7, spot.y), Vector2(spot.x, spot.y - 6), Vector2(spot.x + 7, spot.y)], "toc_1")
		_art.rect(spot.x - 5, spot.y, 10, 5, "dat_1")
		_art.rect(spot.x - 1, spot.y + 1, 2, 2, "den_1")
	_art.polygon([Vector2(244, 254), Vector2(276, 254), Vector2(270, 261), Vector2(249, 261)], "toc_1")
	_person(Vector2(266, 255), 11.0, "toc_1")
	_art.line(Vector2(270, 236), Vector2(280, 263), "toc_1")
	_reeds(SIZE.y, 46, ["toc_1", "reu_1"])


## Một trăm lẻ tám người trên đỉnh núi, mỗi người một vì sao.
func _brothers() -> void:
	_art.gradient(["toc_1", "nuoc_1", "nuoc_2"], 0, 230)
	_art.stars(90, 150, ["da_3", "nuoc_3", "da_2"])
	_art.glow(Vector2(264, 190), 150, ["nuoc_2", "nuoc_3", "nuoc_4"], 0.55)
	_art.land(_art.ridge(228, 14), ["nuoc_1", "toc_1"], 40)
	# Đỉnh núi: cao ở giữa, thoải hai bên
	var peak := _art.ridge(0, 3, 0.5, 32)
	for x: int in SIZE.x:
		peak[x] += 176 + pow(absf(x - 264) / 264.0, 1.3) * 108
	_art.land(peak, ["da_1", "toc_1"], 50)
	# Cờ lớn giữa đỉnh
	var top := Vector2(264, peak[264])
	_art.line(top, top + Vector2(0, -74), "go_1", 3)
	_art.polygon([top + Vector2(2, -74), top + Vector2(62, -66), top + Vector2(54, -52), top + Vector2(64, -38),
		top + Vector2(2, -42)], "son_1")
	_art.line(top + Vector2(3, -73), top + Vector2(60, -65), "son_2", 2)
	# Cùng dấu với cờ Tụ Nghĩa trong game
	var sign_at := top + Vector2(25, -56)
	_art.line(sign_at + Vector2(-9, -6), sign_at + Vector2(9, -5), "den_2", 2)
	_art.line(sign_at + Vector2(0, -6), sign_at + Vector2(0, 1), "den_2", 2)
	_art.line(sign_at + Vector2(0, 0), sign_at + Vector2(-8, 9), "den_2", 2)
	_art.line(sign_at + Vector2(0, 0), sign_at + Vector2(8, 10), "den_2", 2)
	var count := 0
	for i: int in 108:
		var side := 1 if i % 2 == 0 else -1
		var x := 264 + side * (10 + (i / 2) * 4.55)
		var ground := peak[clampi(roundi(x), 0, SIZE.x - 1)] + 2
		_person(Vector2(x, ground), 13.0 + (i / 2) % 3 * 3.0, "toc_1", 0.19)
		var high := 26 + _art.rng.randi_range(0, 104) + absf(x - 264) * 0.12
		var at := Vector2i(roundi(x) + _art.rng.randi_range(-3, 3), roundi(high))
		# Sợi sáng nối người với sao
		for y: int in range(at.y + 5, roundi(ground) - 14, 6):
			_art.put(at.x, y, "nuoc_3")
		_art.star(at, 1 + i % 3, "nuoc_5", "nuoc_4")
		count += 1
	assert(count == 108)


## Người cầm cờ quỳ nhận chiếu, cờ nằm dưới đất.
func _surrender() -> void:
	_art.gradient(["da_1", "bun_1", "da_1", "da_2"], 0, 244)
	_art.ceiling(_art.ridge(52, 12, 0.6, 64), ["da_1", "da_2", "da_3"], 40)
	# Cột sáng rọi từ màn trời xuống chỗ quỳ
	for y: int in range(30, 246):
		var half := 26 + y / 5
		for x: int in range(300 - half, 300 + half):
			var edge := 1.0 - absf(x - 300.0) / half
			if edge * 0.8 > (StoryCanvas.BAYER[(y % 4) * 4 + x % 4] + 0.5) / 16.0:
				_art.put(x, y, "da_3" if edge < 0.6 or y > 200 else "lau_3")
	_art.glow(Vector2(300, 44), 70, ["da_4", "lau_3", "lau_4"], 0.9)
	_art.land(_art.ridge(238, 4, 0.5, 64), ["bun_2", "bun_1", "toc_1"], 50)
	# Những người phía sau, đứng lặng
	for i: int in 34:
		var x := 18 + i * 6 + _art.rng.randi_range(-1, 1)
		_person(Vector2(x, 244), 17.0 + (i * 7) % 4 * 3, "toc_1")
	for i: int in 20:
		_person(Vector2(412 + i * 6, 244), 17.0 + (i * 7) % 4 * 3, "toc_1")
	# Tờ chiếu buông từ trên xuống, chữ thành vệt
	_art.polygon([Vector2(318, 96), Vector2(352, 90), Vector2(348, 186), Vector2(322, 190)], "lau_4")
	_art.polygon([Vector2(344, 91), Vector2(352, 90), Vector2(348, 186), Vector2(343, 187)], "lau_3")
	_art.rect(314, 90, 42, 5, "son_1")
	_art.rect(318, 187, 34, 5, "son_1")
	for column: int in 4:
		for row: int in 13:
			if (column * 5 + row * 3) % 7 != 0:
				_art.rect(324 + column * 5, 102 + row * 6, 2, 4, "go_2")
	_art.rect(325, 176, 8, 8, "son_2")
	_kneeling(Vector2(276, 246), 54.0, 1, "toc_1", "da_4")
	# Cán cờ gãy khúc, lá cờ trải trên đất
	_art.line(Vector2(128, 262), Vector2(262, 268), "go_2", 3)
	_art.polygon([Vector2(132, 263), Vector2(120, 282), Vector2(150, 276), Vector2(176, 288), Vector2(204, 279),
		Vector2(214, 266)], "son_1")
	_art.line(Vector2(134, 265), Vector2(212, 268), "son_2", 2)
	_art.line(Vector2(160, 270), Vector2(168, 282), "toc_2", 2)
	_art.line(Vector2(190, 270), Vector2(194, 280), "toc_2", 2)


## Bia đá khổng lồ dưới vực, một cái tên bị đục bỏ.
func _stele() -> void:
	_art.gradient(["bun_1", "nuoc_1", "toc_1"], 0, SIZE.y)
	_art.glow(Vector2(264, 40), 190, ["nuoc_1", "nuoc_2", "nuoc_3"], 0.5)
	# Hai vách vực
	for side: int in 2:
		var wall := _art.ridge(0, 20, 0.6, 64)
		for y: int in SIZE.y:
			var wide := roundi(66 + absf(wall[y]) + absf(y - 120) * 0.22)
			for x: int in wide:
				_art.shade(SIZE.x - 1 - x if side == 1 else x, y, ["toc_1", "toc_1", "bun_1", "da_1"],
						float(x) / wide * (1.0 if (x + y * 3) % 13 > 2 else 0.6))
	# Người dưới đáy: một trăm lẻ bảy đốm sao mờ
	for i: int in 107:
		var x := 96 + (i * 37) % 336
		var y := 262 + (i * 23) % 32
		_art.put(x, y, "nuoc_4" if i % 3 == 0 else "nuoc_3")
		_art.put(x, y + 1, "nuoc_2")
	_slab(false)
	# Xích khóa bia vào hai vách
	for i: int in 3:
		_chain(Vector2(188, 92 + i * 62), Vector2(64, 50 + i * 74))
		_chain(Vector2(340, 92 + i * 62), Vector2(464, 50 + i * 74))
	# Người tí hon nhìn lên, để thấy bia lớn cỡ nào
	_person(Vector2(264, 272), 10.0, "toc_1")


## Hàng tử tù đeo còng trên đài, đao phủ đợi ở cuối.
func _prisoners() -> void:
	_art.gradient(["toc_1", "toc_2", "son_1"], 0, 220)
	_art.ceiling(_art.ridge(46, 12, 0.6, 64), ["toc_2", "bun_1", "toc_1"], 40)
	_art.glow(Vector2(396, 96), 66, ["son_1", "son_2", "den_1"], 0.8)
	_art.disc(Vector2(396, 96), 27, "den_2")
	_art.land(_art.ridge(206, 12), ["toc_2", "toc_1"], 40)
	# Mặt đài và bậc
	_art.rect(0, 232, SIZE.x, 66, "bun_1")
	_art.rect(0, 232, SIZE.x, 3, "da_2")
	for i: int in 12:
		_art.rect(i * 46 + 12, 236, 1, 60, "toc_1")
	for i: int in 3:
		_art.rect(0, 252 + i * 15, SIZE.x, 1, "toc_1")
	# Cột treo đèn, cờ hiệu
	for x: int in [44, 176, 308, 500]:
		_art.rect(x, 110, 4, 124, "toc_1")
		_art.rect(x - 12, 112, 24, 3, "toc_1")
		_art.glow(Vector2(x - 9, 126), 22, ["son_1", "son_2", "den_1"], 0.75)
		_art.rect(x - 12, 121, 7, 10, "den_1")
		_art.rect(x - 11, 123, 5, 6, "den_2")
	for i: int in 7:
		_prisoner(Vector2(66 + i * 42, 238 + i % 2), 46.0 + i % 3 * 2)
	# Xích nối từ cổ người này sang cổ người kia
	for i: int in 6:
		_chain(Vector2(70 + i * 42, 204), Vector2(106 + i * 42, 204), 5.0)
	_executioner(Vector2(414, 238), 84.0)


## Bia nứt, sao rơi.
func _crack() -> void:
	_art.gradient(["toc_1", "bun_1", "nuoc_1"], 0, SIZE.y)
	_art.glow(Vector2(264, 150), 200, ["nuoc_1", "nuoc_2", "nuoc_3", "nuoc_4"], 0.75)
	for side: int in 2:
		var wall := _art.ridge(0, 20, 0.6, 64)
		for y: int in SIZE.y:
			var wide := roundi(54 + absf(wall[y]) + absf(y - 120) * 0.22)
			for x: int in wide:
				_art.shade(SIZE.x - 1 - x if side == 1 else x, y, ["toc_1", "toc_1", "bun_1", "nuoc_2"], float(x) / wide)
	_slab(true)
	# Sao thoát ra, bay lên, rồi rơi thành vệt
	for i: int in 26:
		var at := Vector2(_art.rng.randf_range(70, 458), _art.rng.randf_range(14, 200))
		if absf(at.x - 264) < 84:
			at.x += 96 if at.x > 264 else -96
		_art.comet(at, Vector2(_art.rng.randf_range(14, 30), -_art.rng.randf_range(26, 64)),
				["nuoc_2", "nuoc_3", "nuoc_4", "nuoc_5"], 1 + i % 3)
		_art.star(Vector2i(at), 1 + i % 3, "nuoc_5", "nuoc_5")
	# Một vệt lớn nhất, màu lửa
	_art.comet(Vector2(150, 226), Vector2(96, -190), ["son_1", "son_2", "den_1", "den_2"], 5)
	_art.star(Vector2i(150, 226), 7, "vai_4", "den_2")
	for i: int in 16:
		var at := Vector2(_art.rng.randf_range(206, 322), _art.rng.randf_range(240, 286))
		_art.polygon([at, at + Vector2(7, -3), at + Vector2(10, 4), at + Vector2(3, 7)], "da_2" if i % 2 == 0 else "da_1")


## Sao lao xuống, đao gãy đôi.
func _falling_star() -> void:
	_art.gradient(["toc_1", "toc_2", "bun_1"], 0, SIZE.y)
	_art.glow(Vector2(252, 172), 190, ["son_1", "son_2", "den_1", "den_2", "vai_4"], 0.95)
	_art.comet(Vector2(252, 172), Vector2(190, -176), ["son_1", "son_2", "den_1", "den_2", "vai_4"], 15)
	# Tia sáng bắn ra từ chỗ chạm
	for i: int in 18:
		var way := Vector2.from_angle(i * TAU / 18.0 + 0.1)
		_art.line(Vector2(252, 172) + way * 26, Vector2(252, 172) + way * _art.rng.randf_range(54, 128),
				"den_2" if i % 2 == 0 else "den_1", 1 + i % 2)
	# Nửa đao còn cán, và nửa lưỡi văng ra
	_blade(Vector2(150, 268), Vector2(0.62, -0.78), 112.0, true)
	_blade(Vector2(300, 142), Vector2(0.92, -0.38), 96.0, false)
	_art.disc(Vector2(252, 172), 13, "vai_4")
	_art.star(Vector2i(252, 172), 30, "vai_4", "vai_4")
	# Mặt đài nứt
	_art.land(_art.ridge(262, 5, 0.5, 32), ["bun_1", "toc_1"], 30)
	for i: int in 9:
		var from := Vector2(252, 264)
		var to := from + Vector2((i - 4) * 58, 34 - absi(i - 4) * 5)
		_art.line(from, from.lerp(to, 0.5) + Vector2(0, 5), "den_1", 2)
		_art.line(from.lerp(to, 0.5) + Vector2(0, 5), to, "son_2")
	for i: int in 26:
		var at := Vector2(_art.rng.randf_range(60, 470), _art.rng.randf_range(150, 258))
		_art.polygon([at, at + Vector2(6, -4), at + Vector2(11, 2), at + Vector2(4, 7)], "toc_1")


## Rơi khỏi đài, trong ngực có lửa.
func _fall() -> void:
	_art.gradient(["nuoc_2", "nuoc_1", "toc_1", "toc_1"], 0, SIZE.y)
	_art.glow(Vector2(270, 4), 130, ["nuoc_2", "nuoc_3", "nuoc_4"], 0.6)
	for side: int in 2:
		var wall := _art.ridge(0, 16, 0.6, 32)
		for y: int in SIZE.y:
			var wide := roundi(96 + absf(wall[y]) - y * 0.16)
			for x: int in wide:
				_art.shade(SIZE.x - 1 - x if side == 1 else x, y, ["toc_1", "toc_1", "bun_1"], float(x) / wide)
	# Gió: vệt dọc dài
	for i: int in 54:
		var x := _art.rng.randi_range(100, 428)
		var y := _art.rng.randi_range(-20, 250)
		_art.line(Vector2(x, y), Vector2(x, y + _art.rng.randi_range(18, 70)), "nuoc_2" if i % 3 > 0 else "nuoc_3")
	for i: int in 20:
		var at := Vector2(_art.rng.randf_range(110, 420), _art.rng.randf_range(10, 280))
		var big := _art.rng.randf_range(3, 10)
		_art.polygon([at, at + Vector2(big, -big * 0.6), at + Vector2(big * 1.7, big * 0.4), at + Vector2(big * 0.6, big)],
				"toc_1" if i % 2 == 0 else "bun_1")
	_art.glow(Vector2(262, 160), 62, ["son_1", "son_2", "den_1"], 0.7)
	# Người rơi ngửa, tay chân buông lên trên
	var chest := Vector2(262, 160)
	# Vạt áo phần phật phía sau
	_art.polygon([chest + Vector2(20, 2), chest + Vector2(50, 14), chest + Vector2(104, -34), chest + Vector2(84, -38),
		chest + Vector2(90, -62), chest + Vector2(58, -36)], "toc_2")
	# Hai tay buông ngược lên, ống tay xòe
	_art.polygon([chest + Vector2(-22, -8), chest + Vector2(-8, -14), chest + Vector2(-22, -50), chest + Vector2(-44, -44)], "toc_1")
	_art.line(chest + Vector2(-32, -46), chest + Vector2(-38, -62), "toc_1", 6)
	_art.polygon([chest + Vector2(0, -10), chest + Vector2(14, -8), chest + Vector2(34, -50), chest + Vector2(12, -52)], "toc_1")
	_art.line(chest + Vector2(24, -50), chest + Vector2(24, -66), "toc_1", 6)
	# Hai chân gập gối
	_limb(chest + Vector2(42, 8), chest + Vector2(74, -12), chest + Vector2(84, -44), 15)
	_limb(chest + Vector2(40, 10), chest + Vector2(78, 6), chest + Vector2(106, -18), 15)
	_art.polygon([chest + Vector2(-28, -8), chest + Vector2(4, -15), chest + Vector2(46, -4), chest + Vector2(50, 15),
		chest + Vector2(6, 20), chest + Vector2(-24, 13)], "toc_1")
	# Đầu ngửa ra sau, tóc bay ngược
	_art.disc(chest + Vector2(-38, 9), 12, "toc_1")
	for i: int in 9:
		_art.line(chest + Vector2(-44, 2 + i), chest + Vector2(-74 - i % 3 * 7, -34 + i * 5), "toc_1", 3)
	_art.disc(chest + Vector2(-6, 1), 5, "den_1")
	_art.star(Vector2i(chest) + Vector2i(-6, 1), 9, "vai_4", "den_2")


## Quan tài trôi giữa đầm lau, xa xa có ánh đèn.
func _coffins() -> void:
	_art.gradient(["toc_1", "nuoc_1", "nuoc_2"], 0, 142)
	_art.stars(60, 90, ["da_3", "nuoc_3", "da_2"])
	_art.glow(Vector2(392, 52), 74, ["nuoc_2", "nuoc_3", "nuoc_4"], 0.7)
	_art.disc(Vector2(392, 52), 18, "nuoc_5")
	_art.disc(Vector2(387, 48), 4, "nuoc_4")
	_art.disc(Vector2(397, 59), 3, "nuoc_4")
	_art.land(_art.ridge(132, 9), ["nuoc_1", "toc_1"], 18)
	_art.gradient(["nuoc_1", "nuoc_1", "toc_1"], 142, SIZE.y)
	# Trăng trên nước
	for y: int in range(144, SIZE.y):
		var half := 9 + (y - 144) / 5
		for i: int in 3:
			var x := 392 + _art.rng.randi_range(-half, half)
			_art.rect(x, y, _art.rng.randi_range(2, 9), 1, "nuoc_3" if i > 0 else "nuoc_4")
	for i: int in 70:
		_art.rect(_art.rng.randi_range(0, 520), _art.rng.randi_range(146, 290), _art.rng.randi_range(6, 24), 1, "nuoc_2")
	# Người cầm đèn đứng xa
	_art.glow(Vector2(92, 132), 40, ["go_2", "son_2", "den_1"], 0.5)
	_person(Vector2(84, 146), 20.0, "toc_1")
	_art.rect(90, 129, 4, 6, "den_2")
	_coffin(Vector2(186, 168), 34.0, false)
	_coffin(Vector2(322, 176), 40.0, false)
	_coffin(Vector2(454, 192), 52.0, false)
	_coffin(Vector2(70, 204), 56.0, false)
	_art.glow(Vector2(266, 228), 78, ["nuoc_2", "son_1", "son_2"], 0.45)
	_coffin(Vector2(266, 232), 104.0, true)
	_reeds(SIZE.y + 6, 92, ["toc_1", "toc_1", "bun_1"])


# --- Hình dùng lại ---


## Người đứng nhìn từ xa, chỉ là bóng; at là chỗ bàn chân.
func _person(at: Vector2, tall: float, color_name: String, slim := 0.3) -> void:
	var wide := tall * slim
	_art.polygon([at + Vector2(-wide * 0.55, 0), at + Vector2(-wide * 0.5, -tall * 0.7), at + Vector2(wide * 0.5, -tall * 0.7),
		at + Vector2(wide * 0.55, 0)], color_name)
	_art.disc(at + Vector2(0, -tall * 0.84), maxf(tall * 0.13, 1.0), color_name)


func _limb(from: Vector2, joint: Vector2, to: Vector2, thick: int) -> void:
	_art.line(from, joint, "toc_1", thick)
	_art.line(joint, to, "toc_1", maxi(thick - 2, 2))


## Người quỳ nhìn ngang, hai tay dâng lên phía trước; side 1 là quay sang phải.
func _kneeling(at: Vector2, tall: float, side: int, color_name: String, rim: String) -> void:
	var s := Vector2(side, 1) * tall
	_art.polygon([at + Vector2(-0.34, 0) * s, at + Vector2(-0.36, -0.16) * s, at + Vector2(-0.1, -0.34) * s,
		at + Vector2(0.2, -0.3) * s, at + Vector2(0.24, 0) * s], color_name)
	_art.polygon([at + Vector2(-0.14, -0.28) * s, at + Vector2(-0.1, -0.72) * s, at + Vector2(0.12, -0.78) * s,
		at + Vector2(0.2, -0.3) * s], color_name)
	_art.disc(at + Vector2(0.11, -0.87) * s, tall * 0.11, color_name)
	_art.line(at + Vector2(0.04, -0.98) * s, at + Vector2(0.0, -1.05) * s, color_name, 5)
	_art.line(at + Vector2(0.08, -0.68) * s, at + Vector2(0.34, -0.62) * s, color_name, 6)
	_art.line(at + Vector2(0.34, -0.62) * s, at + Vector2(0.52, -0.74) * s, color_name, 5)
	# Viền sáng phía cột sáng
	_art.line(at + Vector2(0.14, -0.76) * s, at + Vector2(0.21, -0.32) * s, rim)
	_art.line(at + Vector2(0.2, -0.95) * s, at + Vector2(0.22, -0.84) * s, rim)
	_art.line(at + Vector2(0.36, -0.67) * s, at + Vector2(0.52, -0.79) * s, rim)


## Tử tù: cúi đầu, cổ đeo gông gỗ, hai tay xích trước bụng.
func _prisoner(at: Vector2, tall: float) -> void:
	_art.polygon([at + Vector2(-tall * 0.15, 0), at + Vector2(-tall * 0.13, -tall * 0.68), at + Vector2(tall * 0.13, -tall * 0.68),
		at + Vector2(tall * 0.16, 0)], "vai_1")
	_art.polygon([at + Vector2(tall * 0.02, 0), at + Vector2(tall * 0.03, -tall * 0.68), at + Vector2(tall * 0.13, -tall * 0.68),
		at + Vector2(tall * 0.16, 0)], "bun_3")
	_art.rect(roundi(at.x - tall * 0.1), roundi(at.y - tall * 0.05), roundi(tall * 0.09), roundi(tall * 0.07), "nguoi_1")
	_art.rect(roundi(at.x + tall * 0.03), roundi(at.y - tall * 0.05), roundi(tall * 0.09), roundi(tall * 0.07), "nguoi_1")
	_art.disc(at + Vector2(tall * 0.04, -tall * 0.82), tall * 0.1, "nguoi_1")
	_art.polygon([at + Vector2(-tall * 0.1, -tall * 0.76), at + Vector2(-tall * 0.06, -tall * 0.95),
		at + Vector2(tall * 0.12, -tall * 0.95), at + Vector2(tall * 0.16, -tall * 0.82),
		at + Vector2(tall * 0.02, -tall * 0.84), at + Vector2(-tall * 0.02, -tall * 0.62)], "toc_1")
	# Gông
	_art.rect(roundi(at.x - tall * 0.25), roundi(at.y - tall * 0.72), roundi(tall * 0.5), 4, "go_3")
	_art.rect(roundi(at.x - tall * 0.25), roundi(at.y - tall * 0.72) + 3, roundi(tall * 0.5), 2, "go_1")
	_art.rect(roundi(at.x - tall * 0.1), roundi(at.y - tall * 0.42), roundi(tall * 0.2), 3, "da_3")


## Đao phủ: to gấp rưỡi người, chít khăn đỏ, chống đại đao.
func _executioner(at: Vector2, tall: float) -> void:
	_art.polygon([at + Vector2(-tall * 0.2, 0), at + Vector2(-tall * 0.25, -tall * 0.6), at + Vector2(-tall * 0.17, -tall * 0.8),
		at + Vector2(tall * 0.17, -tall * 0.8), at + Vector2(tall * 0.25, -tall * 0.6), at + Vector2(tall * 0.2, 0)], "toc_1")
	_art.disc(at + Vector2(0, -tall * 0.88), tall * 0.1, "nguoi_1")
	_art.polygon([at + Vector2(-tall * 0.1, -tall * 0.84), at + Vector2(-tall * 0.03, -tall * 0.68),
		at + Vector2(tall * 0.05, -tall * 0.68), at + Vector2(tall * 0.1, -tall * 0.84)], "toc_1")
	_art.disc(at + Vector2(0, -tall * 1.0), tall * 0.045, "toc_1")
	_art.rect(roundi(at.x - tall * 0.1), roundi(at.y - tall * 0.97), roundi(tall * 0.2), 4, "son_2")
	_art.line(at + Vector2(-tall * 0.1, -tall * 0.94), at + Vector2(-tall * 0.2, -tall * 0.84), "son_2", 3)
	_art.rect(roundi(at.x - tall * 0.2), roundi(at.y - tall * 0.42), roundi(tall * 0.4), 5, "son_1")
	# Viền trăng
	_art.line(at + Vector2(-tall * 0.25, -tall * 0.6), at + Vector2(-tall * 0.17, -tall * 0.8), "son_2")
	_art.line(at + Vector2(-tall * 0.25, -tall * 0.6), at + Vector2(-tall * 0.2, 0), "son_2")
	# Đao cắm mũi xuống đất, cán ngang ngực
	var foot := at + Vector2(tall * 0.42, 0)
	_art.line(foot + Vector2(0, -tall * 0.62), foot + Vector2(0, -tall * 0.92), "go_2", 4)
	_art.rect(roundi(foot.x - 8), roundi(foot.y - tall * 0.63), 17, 4, "den_1")
	_art.polygon([foot + Vector2(-7, -tall * 0.6), foot + Vector2(8, -tall * 0.6), foot + Vector2(12, -tall * 0.14),
		foot + Vector2(2, 2), foot + Vector2(-7, -tall * 0.1)], "da_4")
	_art.polygon([foot + Vector2(-7, -tall * 0.6), foot + Vector2(-3, -tall * 0.6), foot + Vector2(-3, -tall * 0.08),
		foot + Vector2(-7, -tall * 0.1)], "da_2")
	_art.line(at + Vector2(tall * 0.2, -tall * 0.66), foot + Vector2(0, -tall * 0.76), "toc_1", 8)


## Bia đá giữa vực: hàng tên thành vệt, một ô bị đục bỏ. broken: một vết nứt sáng chạy dọc.
func _slab(broken: bool) -> void:
	var left := 186
	var right := 342
	_art.polygon([Vector2(left, 268), Vector2(left + 8, 44), Vector2(left + 30, 22), Vector2(right - 30, 22),
		Vector2(right - 8, 44), Vector2(right, 268)], "da_2")
	_art.polygon([Vector2(right - 22, 30), Vector2(right - 8, 44), Vector2(right, 268), Vector2(right - 14, 268)], "da_1")
	_art.polygon([Vector2(left, 268), Vector2(left + 8, 44), Vector2(left + 13, 40), Vector2(left + 6, 268)], "da_3")
	_art.line(Vector2(left + 30, 22), Vector2(right - 30, 22), "da_4", 2)
	_art.rect(left - 18, 266, right - left + 36, 14, "da_1")
	_art.rect(left - 18, 266, right - left + 36, 2, "da_3")
	var index := 0
	for row: int in 12:
		for column: int in 9:
			var at := Vector2i(left + 24 + column * 13, 54 + row * 17)
			if index == 40:
				# Chỗ bị đục: lõm, sần, sâu hơn hẳn
				_art.rect(at.x - 3, at.y - 2, 12, 15, "toc_1")
				_art.rect(at.x - 2, at.y + 11, 10, 2, "da_3")
				_art.line(Vector2(at.x - 1, at.y), Vector2(at.x + 6, at.y + 9), "bun_1", 2)
			else:
				_art.rect(at.x, at.y, 5, 2, "nuoc_3" if not broken else "nuoc_4")
				_art.rect(at.x + 2, at.y + 3, 2, 6, "nuoc_3" if not broken else "nuoc_4")
				_art.rect(at.x, at.y + 5 + index % 3, 6, 1, "nuoc_2")
			index += 1
	if not broken:
		return
	var crack := Vector2(276, 20)
	while crack.y < 268:
		var next := crack + Vector2(_art.rng.randf_range(-16, 16), _art.rng.randf_range(12, 24))
		next.x = clampf(next.x, 236, 300)
		_art.line(crack, next, "nuoc_4", 7)
		_art.line(crack, next, "nuoc_5", 3)
		if _art.rng.randf() < 0.75:
			var side := next + Vector2(_art.rng.randf_range(24, 60) * (1 if _art.rng.randf() < 0.5 else -1),
					_art.rng.randf_range(-6, 20))
			_art.line(next, side, "nuoc_5", 1)
		crack = next


func _chain(from: Vector2, to: Vector2, sag := 16.0) -> void:
	var count := ceili(from.distance_to(to) / 6.0)
	for i: int in count + 1:
		var part := float(i) / count
		var at := from.lerp(to, part) + Vector2(0, sin(part * PI) * sag)
		_art.rect(roundi(at.x) - 2, roundi(at.y) - 1, 4, 3, "da_3" if i % 2 == 0 else "da_1")


## Đại đao theo hướng along; with_grip: nửa có cán, không thì là nửa mũi đao.
func _blade(at: Vector2, along: Vector2, length: float, with_grip: bool) -> void:
	along = along.normalized()
	var side := along.orthogonal()
	if with_grip:
		_art.line(at - along * 44, at, "go_2", 7)
		_art.line(at - side * 13, at + side * 13, "den_1", 6)
	var tip := at + along * length
	# Chỗ gãy răng cưa
	_art.polygon([at - side * 10, at + side * 13, tip + side * 17, tip + side * 5 + along * 9, tip - side * 2 - along * 6,
		tip - side * 10 + along * 5], "da_4")
	_art.polygon([at - side * 10, at - side * 4, tip - side * 4, tip - side * 10 + along * 5], "da_2")
	_art.line(at + side * 13, tip + side * 17, "vai_4", 2)


func _coffin(at: Vector2, long: float, is_near: bool) -> void:
	var high := long * 0.24
	_art.polygon([at + Vector2(-long * 0.5, -high * 0.2), at + Vector2(long * 0.46, -high * 0.5), at + Vector2(long * 0.5, high * 0.3),
		at + Vector2(-long * 0.48, high * 0.6)], "go_1" if not is_near else "go_2")
	_art.polygon([at + Vector2(-long * 0.52, -high * 0.3), at + Vector2(-long * 0.38, -high), at + Vector2(long * 0.44, -high * 1.25),
		at + Vector2(long * 0.49, -high * 0.5)], "toc_2" if not is_near else "go_3")
	_art.line(at + Vector2(-long * 0.38, -high), at + Vector2(long * 0.44, -high * 1.25), "nuoc_3" if not is_near else "go_5")
	_art.rect(roundi(at.x - long * 0.55), roundi(at.y + high * 0.55), roundi(long * 1.1), 1, "nuoc_3")
	if not is_near:
		return
	# Ánh lửa lọt qua khe nắp
	_art.line(at + Vector2(-long * 0.5, -high * 0.24), at + Vector2(long * 0.47, -high * 0.5), "den_1", 2)
	_art.line(at + Vector2(-long * 0.2, -high * 0.33), at + Vector2(long * 0.2, -high * 0.44), "den_2", 2)
	for i: int in 3:
		_art.rect(roundi(at.x - long * 0.3 + i * long * 0.28), roundi(at.y - high * 1.02 - i * 2), 3, 3, "da_3")


## Lau ở mép dưới, che bớt tiền cảnh.
func _reeds(ground: int, tall: int, names: Array[String]) -> void:
	for i: int in 150:
		var x := _art.rng.randi_range(0, SIZE.x)
		# Hai bên rậm và cao, giữa thấp
		var edge := absf(x - SIZE.x * 0.5) / (SIZE.x * 0.5)
		var high := tall * (0.25 + 0.75 * edge * edge) * _art.rng.randf_range(0.7, 1.0)
		var lean := _art.rng.randf_range(-0.16, 0.22) * high
		var color_name := names[i % names.size()]
		_art.line(Vector2(x, ground), Vector2(x + lean * 0.4, ground - high * 0.6), color_name, 2)
		_art.line(Vector2(x + lean * 0.4, ground - high * 0.6), Vector2(x + lean, ground - high), color_name)
		if i % 4 == 0:
			_art.line(Vector2(x + lean, ground - high), Vector2(x + lean * 1.3, ground - high + 9), color_name, 3)
