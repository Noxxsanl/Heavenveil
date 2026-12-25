extends SceneTree
## Tổng hợp SFX tạm bằng công thức (docs/am-thanh.md, mục 10 và 13): tự làm nên không vướng giấy phép.
## Ba lệnh theo thứ tự, từ thư mục gốc dự án (<godot> là bản console, docs/SETUP.md, mục 3):
##   <godot> --headless --path . --script tools/audio/build_sfx.gd -- wav
##   <godot> --headless --path . --import
##   <godot> --headless --path . --script tools/audio/build_sfx.gd -- gom
## Bước cuối gom các biến thể thành AudioStreamRandomizer và dựng bố cục bus. Chạy lại sẽ ghi đè file
## cũ. Đã thay một âm bằng bản thu thật thì xóa dòng của nó trong _write_all() trước khi chạy lại.

const SoundKit := preload("res://tools/audio/sound_kit.gd")

const FOLDER := "res://audio/sfx/"
const BUS_LAYOUT_PATH := "res://default_bus_layout.tres"
## Số biến thể của mỗi âm có nhiều file.
const VARIANTS: Dictionary[String, int] = {
	"sfx_kiem_vung": 3, "sfx_kiem_vung_nang": 2, "sfx_ne": 2, "sfx_buoc_chan_bun": 4,
	"sfx_nguoi_choi_trung": 3, "sfx_hit_thit": 3, "sfx_hit_kim_loai": 3, "sfx_hit_go": 3,
	"sfx_hit_da": 2, "sfx_hit_nuoc": 2,
}

var _failed := false


func _initialize() -> void:
	match "".join(OS.get_cmdline_user_args()):
		"wav":
			_write_all()
		"gom":
			_build_randomizers()
			_build_bus_layout()
		_:
			push_error("Thiếu tên bước: wav hoặc gom")
			_failed = true
	quit(1 if _failed else 0)


func _write_all() -> void:
	for i: int in 3:
		_save(_light_swing(i), "sfx_kiem_vung", i, 0.5)
		_save(_player_hit(i), "sfx_nguoi_choi_trung", i, 0.8, 1.4)
		_save(_flesh_hit(i), "sfx_hit_thit", i, 0.85, 1.6)
		_save(_metal_hit(i), "sfx_hit_kim_loai", i, 0.8, 1.2)
		_save(_wood_hit(i), "sfx_hit_go", i, 0.85, 1.5)
	for i: int in 2:
		_save(_heavy_swing(i), "sfx_kiem_vung_nang", i, 0.65)
		_save(_dodge(i), "sfx_ne", i, 0.45)
		_save(_stone_hit(i), "sfx_hit_da", i, 0.85, 1.4)
		_save(_water_hit(i), "sfx_hit_nuoc", i, 0.8, 1.2)
	for i: int in 4:
		_save(_mud_step(i), "sfx_buoc_chan_bun", i, 0.3)
	_report(_charge_hum().save(FOLDER + "sfx_tu_luc.wav", 0.35, 0.0, 0.0), "sfx_tu_luc")
	_report(_charge_full().save(FOLDER + "sfx_tu_luc_day.wav", 0.5), "sfx_tu_luc_day")
	_report(_out_of_stamina().save(FOLDER + "sfx_het_the_luc.wav", 0.5), "sfx_het_the_luc")


func _light_swing(i: int) -> SoundKit:
	var kit := SoundKit.new(0.24, 100 + i)
	var tone: float = [1.0, 1.12, 0.9][i]
	kit.add_whoosh(0.0, 0.24, Vector3(700, 2600, 1100) * tone, 0.55, 0.32, 1.0)
	kit.add_whoosh(0.01, 0.18, Vector3(2600, 5600, 3200) * tone, 0.4, 0.35, 0.3)
	return kit


func _heavy_swing(i: int) -> SoundKit:
	var kit := SoundKit.new(0.4, 120 + i)
	var tone: float = [1.0, 0.9][i]
	kit.add_whoosh(0.0, 0.4, Vector3(260, 1300, 380) * tone, 0.6, 0.28, 1.0)
	kit.add_whoosh(0.02, 0.26, Vector3(1200, 3400, 1500) * tone, 0.5, 0.3, 0.4)
	kit.add_thump(0.05, 120.0 * tone, 60.0, 0.07, 0.18)
	return kit


func _dodge(i: int) -> SoundKit:
	var kit := SoundKit.new(0.4, 140 + i)
	var tone: float = [1.0, 1.1][i]
	kit.add_whoosh(0.0, 0.3, Vector3(380, 1150, 420) * tone, 0.8, 0.3, 1.0)
	# Vạt áo phần phật: mấy tiếng ồn ngắn liền nhau
	for flap: int in 4:
		kit.add_burst(0.03 + flap * 0.042, 0.012, 900.0 * tone + flap * 120.0, 0.9, 0.5)
	kit.add_thump(0.2, 130.0, 70.0, 0.035, 0.3)
	return kit


func _mud_step(i: int) -> SoundKit:
	var kit := SoundKit.new(0.16, 160 + i)
	var tone: float = [1.0, 1.15, 0.88, 1.06][i]
	kit.add_thump(0.0, 170.0 * tone, 75.0, 0.028, 0.9)
	kit.add_burst(0.0, 0.016, 650.0 * tone, 1.0, 0.7)
	# Bùn nhả gót chân
	kit.add_whoosh(0.05, 0.09, Vector3(900, 420, 300) * tone, 0.5, 0.25, 0.35)
	return kit


func _player_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.42, 180 + i)
	kit.add_thump(0.0, 190.0, 62.0, 0.07, 1.0)
	kit.add_burst(0.0, 0.02, 1100.0, 1.1, 0.8)
	var pitch: Vector2 = [Vector2(215, 150), Vector2(235, 165), Vector2(200, 135)][i]
	kit.add_grunt(0.035, 0.2, pitch, 0.32)
	return kit


func _flesh_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.34, 200 + i)
	var tone: float = [1.0, 0.9, 1.1][i]
	kit.add_burst(0.0, 0.006, 3400.0, 0.9, 0.9)
	kit.add_thump(0.0, 210.0 * tone, 58.0, 0.06, 1.0)
	kit.add_burst(0.004, 0.032, 620.0 * tone, 0.9, 0.9)
	return kit


func _metal_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.75, 220 + i)
	var base: float = [1180.0, 1330.0, 1040.0][i]
	# Tỉ lệ lệch nhau không chẵn thì nghe ra kim loại
	kit.add_partials(0.0, [
		Vector3(base, 0.16, 0.8), Vector3(base * 1.506, 0.12, 0.65), Vector3(base * 2.31, 0.09, 0.5),
		Vector3(base * 3.17, 0.06, 0.42), Vector3(base * 4.52, 0.04, 0.35),
		Vector3(base * 0.52, 0.07, 0.4),
	], 0.6)
	kit.add_burst(0.0, 0.006, 5200.0, 0.8, 1.0)
	kit.add_thump(0.0, 180.0, 70.0, 0.045, 0.9)
	return kit


func _wood_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.32, 240 + i)
	var base: float = [265.0, 300.0, 238.0][i]
	kit.add_partials(0.0, [
		Vector3(base, 0.05, 1.0), Vector3(base * 2.24, 0.035, 0.7), Vector3(base * 3.9, 0.022, 0.5),
		Vector3(base * 6.1, 0.012, 0.35),
	], 0.8)
	kit.add_thump(0.0, 170.0, 66.0, 0.045, 0.8)
	kit.add_burst(0.0, 0.005, 2600.0, 0.9, 0.9)
	# Rơm sột soạt
	for crackle: int in 5:
		kit.add_burst(0.012 + crackle * 0.017, 0.006, 3600.0 + crackle * 350.0, 0.8, 0.28)
	return kit


func _stone_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.3, 260 + i)
	var base: float = [1650.0, 1900.0][i]
	kit.add_partials(0.0, [
		Vector3(base, 0.018, 1.0), Vector3(base * 1.63, 0.013, 0.8), Vector3(base * 2.4, 0.009, 0.6),
	], 0.8)
	kit.add_thump(0.0, 150.0, 60.0, 0.04, 0.9)
	kit.add_burst(0.0, 0.01, 4200.0, 1.0, 0.8)
	for chip: int in 4:
		kit.add_burst(0.045 + chip * 0.03, 0.004, 3000.0 + chip * 500.0, 0.7, 0.3)
	return kit


func _water_hit(i: int) -> SoundKit:
	var kit := SoundKit.new(0.5, 280 + i)
	kit.add_whoosh(0.0, 0.36, Vector3(900, 2100, 800), 0.9, 0.12, 1.0)
	kit.add_thump(0.0, 140.0, 60.0, 0.06, 0.8)
	# Bọt nước: mấy tiếng "tóc" cao thấp khác nhau
	for bubble: int in 5:
		var pitch := 520.0 + ((bubble * 3 + i) % 5) * 170.0
		kit.add_partials(0.06 + bubble * 0.055, [Vector3(pitch, 0.014, 0.5)], 0.6)
	return kit


func _charge_hum() -> SoundKit:
	# Độ dài lặp đúng 1 giây và tần số là số nguyên, nên các dao động tự khớp ở chỗ nối
	var kit := SoundKit.new(1.2, 300)
	for i: int in kit.samples.size():
		var time := float(i) / SoundKit.RATE
		var beat := 0.75 + 0.25 * sin(TAU * 7.0 * time)
		kit.samples[i] = beat * (
				0.6 * sin(TAU * 110.0 * time) + 0.35 * sin(TAU * 166.0 * time)
				+ 0.16 * sin(TAU * 331.0 * time) + 0.08 * sin(TAU * 662.0 * time))
	for layer: int in 6:
		kit.add_whoosh(layer * 0.2, 0.2, Vector3(1500, 2100, 1500), 0.25, 0.5, 0.12)
	kit.make_loop(0.2)
	return kit


func _charge_full() -> SoundKit:
	var kit := SoundKit.new(0.9, 310)
	kit.add_partials(0.0, [
		Vector3(1568, 0.2, 1.0), Vector3(1568 * 2.01, 0.14, 0.5), Vector3(1568 * 2.98, 0.08, 0.3),
		Vector3(784, 0.12, 0.35),
	], 1.0)
	return kit


func _out_of_stamina() -> SoundKit:
	var kit := SoundKit.new(0.34, 320)
	# Hai tiếng trầm đi xuống
	kit.add_partials(0.0, [Vector3(330, 0.045, 1.0), Vector3(660, 0.03, 0.35)], 1.0)
	kit.add_partials(0.11, [Vector3(247, 0.06, 1.0), Vector3(494, 0.035, 0.35)], 1.0)
	kit.add_burst(0.0, 0.008, 500.0, 1.0, 0.4)
	return kit


func _save(kit: SoundKit, sound: String, index: int, peak: float, drive := 0.0) -> void:
	var file := "%s_%02d.wav" % [sound, index + 1]
	_report(kit.save(FOLDER + file, peak, drive), file)


func _build_randomizers() -> void:
	for sound: String in VARIANTS:
		var randomizer := AudioStreamRandomizer.new()
		randomizer.random_pitch = 1.07
		randomizer.random_volume_offset_db = 1.5
		randomizer.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
		for i: int in VARIANTS[sound]:
			var path := "%s%s_%02d.wav" % [FOLDER, sound, i + 1]
			var stream := load(path) as AudioStream
			if stream == null:
				push_error("Chưa nhập %s: chạy bước wav rồi --import" % path)
				_failed = true
				return
			randomizer.add_stream(i, stream)
		_report(ResourceSaver.save(randomizer, FOLDER + sound + ".tres"), sound + ".tres")


## Năm bus theo docs/am-thanh.md, mục 2. Âm lượng do AudioManager đặt (S5).
func _build_bus_layout() -> void:
	AudioServer.bus_count = 5
	var names: Array[String] = ["Master", "Music", "SFX", "Ambient", "UI"]
	for i: int in range(1, names.size()):
		AudioServer.set_bus_name(i, names[i])
		AudioServer.set_bus_send(i, &"Master")
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	for bus_name: String in ["Music", "Ambient"]:
		var muffle := AudioEffectLowPassFilter.new()
		muffle.cutoff_hz = 800.0
		var bus := AudioServer.get_bus_index(bus_name)
		AudioServer.add_bus_effect(bus, muffle)
		AudioServer.set_bus_effect_enabled(bus, 0, false)
	_report(ResourceSaver.save(AudioServer.generate_bus_layout(), BUS_LAYOUT_PATH), BUS_LAYOUT_PATH)


func _report(error: Error, what: String) -> void:
	if error != OK:
		push_error("Không lưu được %s: %s" % [what, error_string(error)])
		_failed = true
		return
	print("Đã lưu ", what)
