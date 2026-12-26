extends SceneTree
## Tổng hợp âm nền và nhạc tạm bằng công thức (docs/am-thanh.md, mục 11 và 13), ghi ra OGG. Cần có
## ffmpeg trong PATH để nén. Chạy từ thư mục gốc dự án, không có tên thì dựng hết, có tên thì chỉ dựng
## những bản đó:
##     <godot> --headless --path . --script tools/audio/build_music.gd -- mus_boss_ha_ba amb_dam_sang
##     <godot> --headless --path . --import
## Bản mới thêm phải đặt loop=true trong file .import của nó rồi nhập lại (trừ hai đoạn mus_sting).
## Hạt ngẫu nhiên cố định nên dựng lại vẫn ra bản cũ.

const SoundKit := preload("res://tools/audio/sound_kit.gd")

## Nhịp của bản nhạc boss: 16 ô nhịp 4/4, 108 phách một phút.
const BEAT := 60.0 / 108.0
const BARS := 16
## Âm giai ngũ cung Rê thứ: Rê, Pha, Sol, La, Đô.
const SCALE: Array[float] = [73.42, 87.31, 98.0, 110.0, 130.81]

var _failed := false


func _initialize() -> void:
	var names := OS.get_cmdline_user_args()
	var makers: Dictionary[String, Callable] = {
		"amb_dam_sang": _marsh_morning, "amb_linh_dai": _shrine_hum, "amb_dau_truong_nuoc": _deep_pool,
		"mus_boss_ha_ba": _boss_strings, "mus_boss_ha_ba_trong": _boss_drums,
		"mus_sting_chet": _death_sting, "mus_sting_thang": _victory_sting,
	}
	for id: String in makers:
		if names.is_empty() or id in names:
			var kit: SoundKit = makers[id].call()
			_write(kit, id)
	quit(1 if _failed else 0)


## Đầm lầy buổi sáng: nước vỗ bờ, gió qua lau, vài tiếng chim xa. Lặp 24 giây.
func _marsh_morning() -> SoundKit:
	var kit := SoundKit.new(26.0, 700)
	kit.add_bed(420.0, 1.1, 7, 0.75, 0.5)
	kit.add_bed(900.0, 0.9, 11, 0.85, 0.22)
	kit.add_bed(3600.0, 1.2, 4, 0.9, 0.2)
	for lap: int in 16:
		var at := 0.6 + lap * 1.55
		kit.add_partials(at, [Vector3(310.0 + (lap * 7 % 5) * 60.0, 0.02, 0.10)], 1.0)
	# Chim: mỗi lượt vài tiếng vuốt lên, cao độ và khoảng cách lệch nhau
	for bird: Vector3 in [
		Vector3(2.4, 2350, 3), Vector3(7.9, 2900, 2), Vector3(9.1, 2350, 4), Vector3(14.6, 3300, 3),
		Vector3(19.8, 2600, 2), Vector3(21.2, 2350, 3),
	]:
		for chirp: int in int(bird.z):
			kit.add_thump(bird.x + chirp * 0.17, bird.y, bird.y * 1.32, 0.03, 0.055)
	kit.make_loop(2.0)
	return kit


## Quanh Linh Đài: một hợp âm rất nhẹ, chuông gió thưa. Lặp 12 giây.
func _shrine_hum() -> SoundKit:
	var kit := SoundKit.new(15.0, 710)
	for start: float in [0.0, 6.0]:
		kit.add_tone(start, 196.0, 7.5, [0.5, 0.2, 0.08], 0.002, 0.2)
		kit.add_tone(start + 0.4, 294.0, 7.0, [0.4, 0.12], 0.002, 0.14)
	var chimes: Array[Vector2] = [
		Vector2(0.8, 1175), Vector2(1.15, 1568), Vector2(3.9, 1319), Vector2(6.3, 1760),
		Vector2(6.75, 1175), Vector2(7.2, 2093), Vector2(10.1, 1568),
	]
	for chime: Vector2 in chimes:
		kit.add_partials(chime.x, [
			Vector3(chime.y, 0.4, 0.5), Vector3(chime.y * 2.76, 0.14, 0.18),
		], 0.32)
	kit.add_room(1.8, 0.8)
	kit.fold_loop(12.0)
	return kit


## Đấu trường nước trước trận: nước sâu ù trầm, bọt khí nổi lên. Lặp 14 giây.
func _deep_pool() -> SoundKit:
	var kit := SoundKit.new(16.0, 720)
	kit.add_bed(130.0, 0.8, 3, 0.6, 1.2)
	kit.add_bed(380.0, 1.0, 5, 0.8, 0.5)
	for i: int in 18:
		var at := 0.4 + i * 0.83 + (i * 5 % 7) * 0.05
		var pitch := 190.0 + (i * 7 % 6) * 44.0
		kit.add_thump(at, pitch, pitch * 1.7, 0.05, 0.4)
		kit.add_thump(at + 0.11, pitch * 1.2, pitch * 1.9, 0.035, 0.25)
	kit.add_room(1.2, 0.6)
	kit.make_loop(2.0)
	return kit


## Lớp chính của nhạc trận Hà Bá: nền trầm, đàn tranh chạy liên tục, nhị kéo, trống thưa.
func _boss_strings() -> SoundKit:
	var length := BARS * 4 * BEAT
	var kit := SoundKit.new(length + 3.0, 730)
	var roots: Array[int] = [0, 0, 2, 0, 0, 1, 2, 3, 0, 0, 2, 0, 3, 2, 1, 0]
	for bar: int in BARS:
		var at := bar * 4 * BEAT
		var base := SCALE[roots[bar]]
		kit.add_tone(at, base, 4.6 * BEAT, [0.8, 0.5, 0.35, 0.22, 0.14, 0.08], 0.003, 0.17)
		kit.add_thump(at, 105.0, 46.0, 0.22, 1.1)
		kit.add_burst(at, 0.012, 420.0, 1.0, 0.35)
		kit.add_thump(at + 2.5 * BEAT, 105.0, 50.0, 0.16, 0.65)
		# Đàn tranh: móc đơn, nhấn lệch phách
		var walk: Array[int] = [0, 2, 3, 2, 4, 3, 2, 1]
		if bar % 2 == 1:
			walk = [0, 3, 2, 4, 3, 5, 4, 2]
		for step: int in walk.size():
			var degree := roots[bar] + walk[step]
			var pitch := SCALE[degree % 5] * pow(2.0, floorf(degree / 5.0) + 2.0)
			var accent := 0.5 if step in [0, 3, 6] else 0.3
			kit.add_pluck(at + step * 0.5 * BEAT, pitch, 0.75, 0.55, accent)
	# Nhị: hai câu, câu sau lên cao rồi tụt về nốt chủ
	for note: Vector3 in [
		Vector3(16, 3, 3), Vector3(19, 4, 1), Vector3(20, 2, 4), Vector3(24, 1, 2), Vector3(26, 2, 2),
		Vector3(28, 0, 4), Vector3(48, 3, 2), Vector3(50, 4, 2), Vector3(52, 5, 3), Vector3(55, 4, 1),
		Vector3(56, 3, 2), Vector3(58, 2, 2), Vector3(60, 0, 4),
	]:
		var degree := int(note.y)
		var pitch := SCALE[degree % 5] * pow(2.0, floorf(degree / 5.0) + 3.0)
		kit.add_tone(
				note.x * BEAT, pitch, note.z * BEAT * 1.08,
				[0.6, 0.5, 0.42, 0.3, 0.2, 0.14, 0.08], 0.007, 0.14)
	kit.add_room(1.4, 0.55)
	kit.fold_loop(length)
	return kit


## Lớp trống trận, chồng thêm khi Hà Bá sang phase 2. Cùng độ dài với lớp chính.
func _boss_drums() -> SoundKit:
	var length := BARS * 4 * BEAT
	var kit := SoundKit.new(length + 3.0, 740)
	var hits: Array[float] = [1.0, 0.0, 0.0, 0.45, 0.0, 0.0, 0.75, 0.0, 0.9, 0.0, 0.4, 0.0, 0.7, 0.0, 0.55, 0.6]
	for bar: int in BARS:
		var at := bar * 4 * BEAT
		for step: int in hits.size():
			if hits[step] > 0.0:
				kit.add_thump(at + step * 0.25 * BEAT, 128.0, 56.0, 0.13, hits[step])
				kit.add_burst(at + step * 0.25 * BEAT, 0.008, 900.0, 1.0, hits[step] * 0.45)
		# Vành trống gõ móc đơn
		for tick: int in 8:
			kit.add_partials(
					at + (tick + 0.5) * 0.5 * BEAT, [Vector3(740, 0.012, 0.5), Vector3(1610, 0.008, 0.3)], 0.3)
		if bar % 4 == 3:
			for roll: int in 8:
				kit.add_thump(at + (3.0 + roll * 0.125) * BEAT, 165.0, 80.0, 0.06, 0.3 + roll * 0.08)
		if bar % 4 == 0:
			kit.add_partials(at, [
				Vector3(146, 0.7, 0.6), Vector3(223, 0.55, 0.5), Vector3(391, 0.42, 0.4),
				Vector3(628, 0.3, 0.3), Vector3(1040, 0.2, 0.2),
			], 0.45)
	kit.add_room(0.9, 0.5)
	kit.fold_loop(length)
	return kit


## Người chơi chết: cồng trầm, ba nốt đàn rơi xuống.
func _death_sting() -> SoundKit:
	var kit := SoundKit.new(4.2, 750)
	kit.add_partials(0.0, [
		Vector3(73, 0.6, 1.0), Vector3(111, 0.5, 0.7), Vector3(196, 0.35, 0.5), Vector3(314, 0.24, 0.35),
	], 0.7)
	kit.add_thump(0.0, 120.0, 40.0, 0.25, 1.0)
	for i: int in 3:
		kit.add_pluck(0.35 + i * 0.42, [349.2, 293.7, 220.0][i], 1.8, 0.35, 0.55)
	kit.add_tone(0.9, 110.0, 3.0, [0.6, 0.35, 0.2, 0.1], 0.004, 0.22)
	kit.add_room(1.6, 0.7)
	return kit


## Hạ boss: đàn tranh rải lên, cồng sáng, nhị ngân.
func _victory_sting() -> SoundKit:
	var kit := SoundKit.new(5.2, 760)
	var notes: Array[float] = [293.7, 349.2, 392.0, 440.0, 523.3, 587.3, 698.5, 880.0]
	for i: int in notes.size():
		kit.add_pluck(0.05 + i * 0.09, notes[i], 1.8, 0.7, 0.45)
	kit.add_pluck(0.95, 293.7, 3.0, 0.6, 0.55)
	kit.add_pluck(0.95, 440.0, 3.0, 0.6, 0.45)
	kit.add_thump(0.9, 120.0, 46.0, 0.25, 1.0)
	kit.add_partials(0.9, [
		Vector3(146, 0.8, 0.6), Vector3(223, 0.6, 0.45), Vector3(391, 0.45, 0.35), Vector3(880, 0.4, 0.2),
	], 0.6)
	kit.add_tone(1.0, 587.3, 3.2, [0.6, 0.4, 0.3, 0.2, 0.1], 0.006, 0.16)
	kit.add_room(1.8, 0.7)
	return kit


func _write(kit: SoundKit, id: String) -> void:
	var is_loop := not id.begins_with("mus_sting")
	var peak := 0.5 if id.begins_with("amb") else 0.8
	var raw := OS.get_temp_dir().path_join(id + ".wav")
	var error := kit.save(raw, peak, 0.0 if is_loop else 0.6, 0.0 if is_loop else 0.6)
	if error != OK:
		push_error("Không ghi được %s: %s" % [raw, error_string(error)])
		_failed = true
		return
	var folder := "res://audio/ambient/" if id.begins_with("amb") else "res://audio/music/"
	var output: Array = []
	# bitexact và serial cố định: dựng lại ra đúng từng byte, Git không báo đổi
	var code := OS.execute("ffmpeg", [
		"-y", "-loglevel", "error", "-i", raw, "-c:a", "libvorbis", "-q:a", "4", "-map_metadata", "-1",
		"-fflags", "+bitexact", "-flags:a", "+bitexact", "-serial_offset", "1",
		ProjectSettings.globalize_path(folder + id + ".ogg"),
	], output, true)
	DirAccess.remove_absolute(raw)
	if code != 0:
		push_error("ffmpeg báo lỗi với %s: %s" % [id, "".join(output)])
		_failed = true
		return
	print("Đã lưu ", id)
