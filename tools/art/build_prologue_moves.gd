extends SceneTree
## Dựng động tác của Ngục Tốt và Đao Phủ Thiên Lao (S12C) thành hai thư viện animation. Khung bật vùng chém lấy từ
## bảng đòn, nên đổi số khung trong attacks.csv rồi nhập thì chạy lại script này. Từ thư mục gốc dự án:
##   <godot> --headless --path . --script tools/art/build_prologue_moves.gd

const MoveKit := preload("res://tools/art/move_kit.gd")
const ATTACKS := "res://data/attacks/%s.tres"
const SOLDIER := "res://actors/enemies/nguc_tot/nguc_tot_animations.tres"
const HEADSMAN := "res://actors/enemies/dao_phu/dao_phu_animations.tres"
const HEAVY_SWING := "res://audio/sfx/sfx_kiem_vung_nang.tres"
const SWING := "res://audio/sfx/sfx_dich_vung.tres"
const CRACK := "res://audio/sfx/sfx_dat_nut.wav"
## Tư thế lúc hết đòn: côn chếch trước ngực; đao trễ xuống bên phải.
const STAFF_GUARD := {"grip": Vector3(0.22, 0.95, -0.3), "aim": Vector3(0.3, 0.1, -0.95), "off": 0.4}
const DAO_GUARD := {}

var _kit := MoveKit.new()
var _library: AnimationLibrary


func _initialize() -> void:
	_library = AnimationLibrary.new()
	_build_soldier()
	_save(SOLDIER)
	_library = AnimationLibrary.new()
	_build_roar()
	_build_sweeps()
	_build_chop()
	_build_spin()
	_build_leap()
	_save(HEADSMAN)
	quit()


func _save(path: String) -> void:
	print("%s: %s" % [path, error_string(ResourceSaver.save(_library, path))])


func _attack(id: String) -> AttackData:
	return load(ATTACKS % id) as AttackData


func _put(id: String, animation: Animation) -> void:
	_library.add_animation(StringName(id), animation)


## Một đòn vung: tư thế, vùng chém, vệt chém, tiếng vung.
func _strike(id: String, keys: Array[Dictionary], roll: float, pitch: float, height: float, sound := HEAVY_SWING) -> void:
	var attack := _attack(id)
	var animation := _kit.build(attack.total_f(), keys)
	_kit.add_hitbox(attack)
	_kit.add_trail([attack.startup_f], roll, pitch, height)
	_kit.add_sounds([attack.startup_f - 3], load(sound) as AudioStream)
	_put(String(attack.animation).get_file(), animation)


func _end(frame: int, guard: Dictionary) -> Dictionary:
	var key := MoveKit.REST.duplicate()
	key.merge(guard, true)
	key["f"] = frame
	return key


## Ngục Tốt: giơ côn quá đầu, khựng lại một nhịp cho người mới kịp thấy, rồi bổ xuống.
func _build_soldier() -> void:
	_strike("atk_nguc_tot_bo", _overhead(8, 24, 38, 42, 46, 66, 96, STAFF_GUARD, 0.4), 78.0, 14.0, 1.1, SWING)


## Giơ quá đầu, giữ, rồi bổ xuống. Các khung: lấy đà, giơ cao nhất, hết giữ, lưỡi đi qua ngang đầu, chạm đất, rút lên,
## hết đòn.
func _overhead(
		dip: int, top: int, hold: int, start: int, down: int, lift: int, end: int, guard: Dictionary, off: float
) -> Array[Dictionary]:
	return [
		{"f": 0, "ease": 0.7, "hips": Vector3(0.02, 0.78, -0.02), "twist": -24.0, "spine": Vector3(-4.0, -28.0, 0.0),
			"grip": Vector3(0.32, 0.98, -0.1), "aim": Vector3(0.7, 0.0, -0.3), "off": off},
		{"f": dip, "ease": 0.6, "hips": Vector3(0.02, 0.69, 0.05), "twist": -22.0, "spine": Vector3(-14.0, -22.0, 0.0),
			"grip": Vector3(0.3, 1.0, 0.0), "aim": Vector3(0.45, 0.25, 0.85), "left": Vector3(-0.16, 0.06, -0.18),
			"right": Vector3(0.18, 0.06, 0.26)},
		{"f": top, "hips": Vector3(0.0, 0.86, 0.03), "twist": -4.0, "lean": 5.0, "spine": Vector3(16.0, -4.0, 0.0),
			"grip": Vector3(0.05, 1.66, 0.06), "aim": Vector3(0.05, 0.4, 0.92)},
		{"f": hold, "ease": 1.8, "hips": Vector3(0.0, 0.88, 0.04), "spine": Vector3(18.0, -4.0, 0.0), "grip": Vector3(0.05, 1.69, 0.08)},
		{"f": start, "hips": Vector3(0.0, 0.84, -0.06), "twist": 0.0, "lean": 0.0, "spine": Vector3(2.0, 0.0, 0.0),
			"grip": Vector3(0.04, 1.6, -0.28), "aim": Vector3(0.02, 0.85, -0.55), "left": Vector3(-0.14, 0.06, -0.38)},
		{"f": start + 2, "hips": Vector3(0.0, 0.74, -0.1), "lean": -6.0, "spine": Vector3(-20.0, 0.0, 0.0),
			"grip": Vector3(0.03, 1.2, -0.52), "aim": Vector3(0.0, 0.1, -1.0)},
		{"f": down, "ease": 0.4, "hips": Vector3(0.0, 0.6, -0.1), "lean": -10.0, "spine": Vector3(-30.0, 0.0, 0.0),
			"grip": Vector3(0.03, 0.78, -0.52), "aim": Vector3(0.0, -0.55, -0.84), "look": Vector2(-10.0, 0.0)},
		{"f": lift, "ease": -1.8, "hips": Vector3(0.0, 0.58, -0.1), "spine": Vector3(-32.0, 0.0, 0.0),
			"grip": Vector3(0.03, 0.74, -0.5), "aim": Vector3(0.0, -0.58, -0.81)},
		_end(end, guard),
	]


## Mở trận: chống đao xuống đất, rồi vung lên vai và quát; khung 26 là lúc quát (boss_roar.gd).
func _build_roar() -> void:
	var animation := _kit.build(110, [
		{"f": 0, "ease": 0.6, "grip": Vector3(0.24, 0.98, -0.36), "aim": Vector3(0.0, -1.0, -0.05), "edge": Vector3.FORWARD, "off": 0.12},
		{"f": 14, "ease": 1.6, "hips": Vector3(0.0, 0.7, 0.04), "spine": Vector3(-16.0, -10.0, 0.0), "grip": Vector3(0.2, 0.9, -0.34),
			"look": Vector2(-14.0, 0.0), "left": Vector3(-0.22, 0.06, -0.16), "right": Vector3(0.24, 0.06, 0.18)},
		{"f": 28, "ease": 0.5, "hips": Vector3(0.0, 0.82, -0.02), "spine": Vector3(16.0, 0.0, 0.0), "look": Vector2(14.0, 0.0),
			"grip": Vector3(0.44, 1.5, 0.0), "aim": Vector3(0.5, 0.8, 0.35), "free": Vector3(-0.5, 1.2, -0.12)},
		{"f": 74, "ease": -1.8, "hips": Vector3(0.0, 0.8, -0.02), "spine": Vector3(13.0, 0.0, 0.0), "grip": Vector3(0.46, 1.46, 0.0)},
		_end(110, DAO_GUARD),
	])
	_kit.add_sounds([26], load(HEAVY_SWING) as AudioStream)
	_put("roar", animation)


## Quét Ngang từ phải sang trái, rồi Quét Ngược từ trái về phải.
func _build_sweeps() -> void:
	_strike("atk_dao_phu_quet", [
		{"f": 0, "ease": 0.6, "twist": -24.0, "spine": Vector3(-4.0, -24.0, 0.0), "grip": Vector3(0.32, 0.95, -0.12), "aim": Vector3(0.5, -0.2, -0.6)},
		{"f": 22, "ease": 1.0, "hips": Vector3(0.06, 0.74, 0.1), "twist": -48.0, "spine": Vector3(2.0, -50.0, 0.0), "look": Vector2(0.0, 0.0),
			"grip": Vector3(0.38, 1.12, 0.14), "aim": Vector3(0.7, 0.3, 0.65), "left": Vector3(-0.18, 0.06, -0.24), "right": Vector3(0.22, 0.06, 0.28)},
		{"f": 35, "ease": 1.8, "hips": Vector3(0.07, 0.72, 0.12), "twist": -52.0, "spine": Vector3(4.0, -54.0, 0.0)},
		{"f": 42, "hips": Vector3(0.0, 0.72, -0.04), "twist": -14.0, "spine": Vector3(-12.0, -18.0, 0.0),
			"grip": Vector3(0.3, 1.06, -0.3), "aim": Vector3(0.85, 0.04, -0.5), "left": Vector3(-0.16, 0.06, -0.36)},
		{"f": 45, "twist": 10.0, "spine": Vector3(-16.0, 10.0, 0.0), "grip": Vector3(0.04, 1.0, -0.46), "aim": Vector3(0.05, -0.04, -1.0)},
		{"f": 50, "hips": Vector3(-0.03, 0.72, -0.1), "twist": 34.0, "spine": Vector3(-16.0, 38.0, 0.0), "grip": Vector3(-0.22, 0.96, -0.32),
			"aim": Vector3(-0.88, -0.1, -0.3)},
	], 12.0, 3.0, 1.3)
	_strike("atk_dao_phu_quet_nguoc", [
		{"f": 0, "ease": 0.5, "hips": Vector3(-0.03, 0.72, -0.1), "twist": 34.0, "spine": Vector3(-16.0, 38.0, 0.0), "grip": Vector3(-0.22, 0.96, -0.32),
			"aim": Vector3(-0.88, -0.1, -0.3), "left": Vector3(-0.16, 0.06, -0.36), "right": Vector3(0.22, 0.06, 0.28)},
		{"f": 18, "ease": 1.0, "hips": Vector3(-0.07, 0.73, 0.02), "twist": 50.0, "spine": Vector3(-4.0, 50.0, 0.0), "grip": Vector3(-0.26, 1.1, -0.08), "aim": Vector3(-0.7, 0.3, 0.65)},
		{"f": 26, "ease": 1.8, "hips": Vector3(-0.08, 0.72, 0.03), "twist": 54.0, "spine": Vector3(-2.0, 54.0, 0.0)},
		{"f": 32, "hips": Vector3(0.0, 0.72, -0.06), "twist": 18.0, "spine": Vector3(-14.0, 22.0, 0.0), "grip": Vector3(-0.14, 1.04, -0.38),
			"aim": Vector3(-0.85, 0.06, -0.5), "right": Vector3(0.18, 0.06, -0.1), "toe_r": -10.0},
		{"f": 35, "twist": -8.0, "spine": Vector3(-14.0, -8.0, 0.0), "grip": Vector3(0.12, 1.02, -0.46), "aim": Vector3(0.0, 0.0, -1.0)},
		{"f": 40, "ease": 0.5, "hips": Vector3(0.03, 0.72, -0.1), "twist": -32.0, "spine": Vector3(-10.0, -34.0, 0.0), "grip": Vector3(0.36, 1.02, -0.28), "aim": Vector3(0.88, 0.04, -0.4)},
		{"f": 52, "ease": -1.4, "twist": -40.0, "spine": Vector3(-8.0, -44.0, 0.0), "grip": Vector3(0.4, 1.0, -0.08), "aim": Vector3(0.8, 0.0, 0.55)},
		{"f": 66, "ease": -1.6, "hips": Vector3(0.03, 0.7, -0.08)},
		_end(96, DAO_GUARD),
	], 190.0, 3.0, 1.3)


## Bổ Đầu: giơ lâu, bổ mạnh, đao cắm xuống đất gần một giây.
func _build_chop() -> void:
	_strike("atk_dao_phu_bo", _overhead(10, 28, 44, 50, 55, 112, 142, DAO_GUARD, 0.2), 78.0, 14.0, 1.4)
	_kit.add_sounds([55], load(CRACK) as AudioStream)


## Xoay Đao: thu mình, xoay hai vòng; vòng đầu là lấy đà, vòng sau mới trúng.
func _build_spin() -> void:
	var attack := _attack("atk_dao_phu_xoay")
	var hit := attack.startup_f
	var animation := _kit.build(attack.total_f(), [
		{"f": 0, "ease": 0.6, "twist": -24.0, "spine": Vector3(-6.0, -28.0, 0.0), "grip": Vector3(0.34, 0.98, -0.14), "aim": Vector3(0.9, 0.0, 0.0)},
		{"f": 26, "ease": 1.0, "hips": Vector3(0.03, 0.62, 0.04), "twist": -44.0, "spine": Vector3(-14.0, -46.0, 0.0), "grip": Vector3(0.36, 0.94, 0.08),
			"aim": Vector3(0.8, -0.05, 0.6), "turn": -40.0, "left": Vector3(-0.22, 0.06, -0.14), "right": Vector3(0.24, 0.06, 0.18)},
		{"f": 52, "ease": 1.8, "hips": Vector3(0.03, 0.6, 0.05), "turn": -52.0},
		{"f": 66, "hips": Vector3(0.0, 0.68, 0.0), "twist": 0.0, "spine": Vector3(-14.0, 4.0, 0.0), "grip": Vector3(0.14, 1.02, -0.46), "aim": Vector3(0.35, 0.0, -0.94), "turn": 130.0},
		{"f": hit, "turn": 360.0},
		{"f": hit + 8, "hips": Vector3(0.0, 0.72, 0.0), "turn": 560.0},
		{"f": hit + 16, "ease": 0.5, "hips": Vector3(0.0, 0.66, 0.0), "turn": 720.0},
		{"f": hit + 28, "ease": -1.4, "hips": Vector3(-0.02, 0.64, -0.06), "twist": 24.0, "spine": Vector3(-20.0, 30.0, 0.0), "grip": Vector3(-0.16, 0.92, -0.4), "aim": Vector3(-0.85, -0.2, -0.5), "turn": 744.0},
		{"f": hit + 52, "ease": -1.6},
		_end(attack.total_f(), {"turn": 720.0}),
	])
	_kit.add_trail([66, hit, hit + 8], 0.0, 0.0, 1.2)
	_kit.add_sounds([62, hit - 2, hit + 8], load(HEAVY_SWING) as AudioStream)
	_put("xoay", animation)


## Nhảy Chém: nhún lâu, bật cao, giơ đao trên không rồi bổ xuống. Khung 26 rời đất, khung đầu hiệu lực chạm đất.
func _build_leap() -> void:
	var attack := _attack("atk_dao_phu_nhay")
	var land := attack.startup_f
	var animation := _kit.build(attack.total_f(), [
		{"f": 0, "ease": 0.5, "twist": -20.0, "spine": Vector3(-8.0, -20.0, 0.0), "grip": Vector3(0.28, 1.0, -0.2), "aim": Vector3(0.6, 0.1, 0.3)},
		{"f": 18, "ease": 1.4, "hips": Vector3(0.0, 0.5, 0.04), "lean": -14.0, "twist": -12.0, "spine": Vector3(-26.0, -14.0, 0.0), "grip": Vector3(0.28, 0.78, -0.06),
			"aim": Vector3(0.3, 0.1, 0.95), "left": Vector3(-0.18, 0.06, -0.14), "right": Vector3(0.2, 0.06, 0.2)},
		{"f": 32, "ease": 0.6, "hips": Vector3(0.0, 1.55, 0.0), "lean": 0.0, "twist": 0.0, "spine": Vector3(8.0, 0.0, 0.0), "grip": Vector3(0.06, 2.26, -0.06), "aim": Vector3(0.05, 0.4, 0.92),
			"left": Vector3(-0.14, 0.96, -0.16), "right": Vector3(0.16, 0.8, 0.3), "toe_r": 0.0},
		{"f": 48, "ease": 1.6, "hips": Vector3(0.0, 2.0, 0.0), "lean": 4.0, "spine": Vector3(16.0, 0.0, 0.0), "grip": Vector3(0.05, 2.8, 0.04), "aim": Vector3(0.05, 0.3, 0.95),
			"left": Vector3(-0.14, 1.46, -0.14), "right": Vector3(0.16, 1.34, 0.3)},
		{"f": land - 4, "hips": Vector3(0.0, 1.25, -0.04), "lean": -6.0, "spine": Vector3(-10.0, 0.0, 0.0), "grip": Vector3(0.04, 1.85, -0.5), "aim": Vector3(0.0, 0.55, -0.83),
			"left": Vector3(-0.18, 0.6, -0.3), "right": Vector3(0.2, 0.5, 0.16)},
		{"f": land, "ease": 0.4, "hips": Vector3(0.0, 0.52, -0.08), "lean": -12.0, "spine": Vector3(-34.0, 0.0, 0.0), "grip": Vector3(0.03, 0.6, -0.54), "aim": Vector3(0.0, -0.45, -0.9),
			"look": Vector2(-10.0, 0.0), "left": Vector3(-0.22, 0.06, -0.3), "right": Vector3(0.24, 0.06, 0.2), "toe_r": -35.0},
		{"f": land + 10, "hips": Vector3(0.0, 0.5, -0.08), "spine": Vector3(-36.0, 0.0, 0.0), "grip": Vector3(0.03, 0.57, -0.52)},
		{"f": land + 36, "ease": -1.8},
		_end(attack.total_f(), DAO_GUARD),
	])
	_kit.add_trail([land - 4], 84.0, 10.0, 1.3)
	_kit.add_sounds([24, land - 4], load(HEAVY_SWING) as AudioStream)
	_put("nhay", animation)
