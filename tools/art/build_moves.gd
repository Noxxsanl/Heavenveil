extends SceneTree
## Dựng động tác của bộ đòn đại đao, côn, sáu Bí Kỹ và hai phép mới (S12B) và ghi vào thư viện animation của người chơi. Khung bật vùng
## chém, mở cửa sổ nối đòn lấy từ bảng đòn, nên đổi số trong attacks.csv rồi nhập thì chạy lại script này.
## Chạy: <godot> --headless --path . --script tools/art/build_moves.gd
## Chỉ ghi đè các động tác có tên trong script; động tác khác của thư viện giữ nguyên.

const MoveKit := preload("res://tools/art/move_kit.gd")
const LIBRARY := "res://actors/player/player_animations.tres"
const ATTACKS := "res://data/attacks/%s.tres"
const DAO_SWING := "res://audio/sfx/sfx_dai_dao_vung.tres"
const CON_SWING := "res://audio/sfx/sfx_con_vung.tres"
const SWORD_SWING := "res://audio/sfx/sfx_kiem_vung.tres"
const SWORD_QI := "res://audio/sfx/sfx_kiem_khi.wav"
const CRACK := "res://audio/sfx/sfx_dat_nut.wav"
## Tư thế về lúc hết đòn.
const DAO_GUARD := {"ease": 1.0}
const CON_GUARD := {
	"hips": Vector3(0.0, 0.83, 0.0), "twist": -12.0, "lean": 0.0, "spine": Vector3(-8.0, -14.0, 0.0),
	"look": Vector2.ZERO, "grip": Vector3(0.22, 0.95, -0.3), "aim": Vector3(0.3, 0.1, -0.95), "off": 0.4,
	"left": Vector3(-0.14, 0.06, -0.14), "right": Vector3(0.16, 0.06, 0.18), "toe_l": 0.0, "toe_r": -35.0,
}

var _kit := MoveKit.new()
var _library: AnimationLibrary


func _initialize() -> void:
	_library = load(LIBRARY) as AnimationLibrary
	_build_dao()
	_build_con()
	_build_arts()
	_build_spells()
	_change_sound(&"ba_dao_tram", DAO_SWING)
	print("%s: %s" % [LIBRARY, error_string(ResourceSaver.save(_library, LIBRARY))])
	quit()


func _attack(id: String) -> AttackData:
	return load(ATTACKS % id) as AttackData


func _put(id: StringName, animation: Animation) -> void:
	if _library.has_animation(id):
		_library.remove_animation(id)
	_library.add_animation(id, animation)


## Động tác của một đòn vung: tư thế, vùng chém, vệt chém, tiếng vung, cửa sổ nối đòn.
func _strike(id: String, keys: Array[Dictionary], roll: float, pitch: float, height: float, sound := DAO_SWING) -> void:
	var attack := _attack(id)
	var animation := _kit.build(attack.total_f(), keys)
	_kit.add_hitbox(attack)
	_kit.add_trail([attack.startup_f], roll, pitch, height)
	if attack.combo_from_f > 0:
		_kit.add_combo_window(attack.combo_from_f)
	_kit.add_sounds([attack.startup_f - 3], load(sound) as AudioStream)
	_put(attack.animation, animation)


## Động tác không dựng ở đây: chỉ thay mọi tiếng trong đó bằng tiếng này.
func _change_sound(id: StringName, sound: String) -> void:
	var animation := _library.get_animation(id)
	for track: int in animation.get_track_count():
		if animation.track_get_type(track) == Animation.TYPE_AUDIO:
			for key: int in animation.track_get_key_count(track):
				animation.audio_track_set_key_stream(track, key, load(sound) as AudioStream)


func _end(frame: int, guard: Dictionary) -> Dictionary:
	var key := MoveKit.REST.duplicate()
	key.merge(guard, true)
	key["f"] = frame
	return key


# --- Đại đao: lấy đà dài, cả người xoay theo lưỡi đao ---


func _build_dao() -> void:
	_strike("atk_dao_1", [
		{"f": 0, "ease": 0.6, "twist": -24.0, "spine": Vector3(-4.0, -24.0, 0.0), "grip": Vector3(0.32, 0.95, -0.12), "aim": Vector3(0.5, -0.2, -0.6)},
		{"f": 9, "ease": 1.8, "hips": Vector3(0.05, 0.76, 0.08), "twist": -46.0, "spine": Vector3(2.0, -46.0, 0.0),
			"grip": Vector3(0.38, 1.12, 0.12), "aim": Vector3(0.75, 0.3, 0.6), "left": Vector3(-0.16, 0.06, -0.22), "right": Vector3(0.2, 0.06, 0.26)},
		{"f": 14, "hips": Vector3(0.0, 0.74, -0.04), "twist": -14.0, "spine": Vector3(-12.0, -18.0, 0.0),
			"grip": Vector3(0.3, 1.06, -0.3), "aim": Vector3(0.85, 0.06, -0.5), "left": Vector3(-0.16, 0.06, -0.32)},
		{"f": 16, "twist": 8.0, "spine": Vector3(-16.0, 8.0, 0.0), "grip": Vector3(0.05, 1.0, -0.46), "aim": Vector3(0.1, -0.02, -1.0)},
		{"f": 19, "ease": 0.5, "hips": Vector3(-0.03, 0.73, -0.1), "twist": 30.0, "spine": Vector3(-16.0, 34.0, 0.0),
			"grip": Vector3(-0.2, 0.96, -0.34), "aim": Vector3(-0.88, -0.1, -0.4)},
		{"f": 25, "ease": -1.6, "twist": 38.0, "spine": Vector3(-12.0, 44.0, 0.0), "grip": Vector3(-0.28, 0.94, -0.18), "aim": Vector3(-0.85, -0.12, 0.45)},
		_end(39, DAO_GUARD),
	], 12.0, 3.0, 1.05)
	_strike("atk_dao_2", [
		{"f": 0, "ease": 0.6, "hips": Vector3(-0.03, 0.74, -0.08), "twist": 34.0, "spine": Vector3(-12.0, 40.0, 0.0),
			"grip": Vector3(-0.26, 0.94, -0.2), "aim": Vector3(-0.85, -0.12, 0.3), "left": Vector3(-0.16, 0.06, -0.3), "right": Vector3(0.2, 0.06, 0.24)},
		{"f": 10, "ease": 1.8, "hips": Vector3(-0.06, 0.76, 0.02), "twist": 46.0, "spine": Vector3(-6.0, 46.0, 0.0),
			"grip": Vector3(-0.24, 1.08, -0.1), "aim": Vector3(-0.7, 0.3, 0.65)},
		{"f": 15, "hips": Vector3(0.0, 0.73, -0.06), "twist": 18.0, "spine": Vector3(-14.0, 22.0, 0.0),
			"grip": Vector3(-0.14, 1.04, -0.38), "aim": Vector3(-0.85, 0.06, -0.5), "right": Vector3(0.16, 0.06, -0.06), "toe_r": -10.0},
		{"f": 17, "twist": -6.0, "spine": Vector3(-14.0, -6.0, 0.0), "grip": Vector3(0.12, 1.02, -0.46), "aim": Vector3(0.0, 0.0, -1.0)},
		{"f": 20, "ease": 0.5, "hips": Vector3(0.03, 0.73, -0.1), "twist": -30.0, "spine": Vector3(-10.0, -32.0, 0.0),
			"grip": Vector3(0.36, 1.02, -0.28), "aim": Vector3(0.88, 0.04, -0.4)},
		{"f": 27, "ease": -1.6, "twist": -38.0, "spine": Vector3(-6.0, -42.0, 0.0), "grip": Vector3(0.4, 1.02, -0.1), "aim": Vector3(0.8, 0.05, 0.55)},
		_end(42, DAO_GUARD),
	], 190.0, 3.0, 1.05)
	_strike("atk_dao_3", _overhead(6, 17, 22, 28, 44, 60), 78.0, 14.0, 1.15)
	_put(&"dao_charge", _looping(_kit.build(8, [
		{"f": 0, "spine": Vector3(-4.0, -40.0, 0.0), "grip": Vector3(0.34, 1.2, 0.02), "aim": Vector3(0.3, 0.4, 0.85), "off": 0.18},
		{"f": 4, "grip": Vector3(0.34, 1.215, 0.02), "aim": Vector3(0.3, 0.42, 0.85)},
		{"f": 8, "grip": Vector3(0.34, 1.2, 0.02), "aim": Vector3(0.3, 0.4, 0.85)},
	], true)))
	_strike("atk_dao_tu_luc", [
		{"f": 0, "ease": 1.0, "hips": Vector3(0.04, 0.74, 0.1), "twist": -34.0, "spine": Vector3(-4.0, -42.0, 0.0), "grip": Vector3(0.34, 1.2, 0.02),
			"aim": Vector3(0.3, 0.4, 0.85), "off": 0.18, "left": Vector3(-0.16, 0.06, -0.24), "right": Vector3(0.22, 0.06, 0.28)},
		{"f": 7, "ease": 1.8, "hips": Vector3(0.05, 0.7, 0.12), "twist": -48.0, "spine": Vector3(4.0, -50.0, 0.0), "grip": Vector3(0.38, 1.28, 0.1), "aim": Vector3(0.6, 0.55, 0.6)},
		{"f": 12, "hips": Vector3(0.0, 0.68, -0.06), "twist": -16.0, "spine": Vector3(-14.0, -20.0, 0.0), "grip": Vector3(0.32, 1.2, -0.28), "aim": Vector3(0.8, 0.35, -0.5), "left": Vector3(-0.16, 0.06, -0.4)},
		{"f": 15, "twist": 12.0, "spine": Vector3(-20.0, 12.0, 0.0), "grip": Vector3(0.04, 0.98, -0.48), "aim": Vector3(0.0, -0.05, -1.0)},
		{"f": 18, "ease": 0.5, "hips": Vector3(-0.04, 0.64, -0.14), "twist": 36.0, "spine": Vector3(-22.0, 40.0, 0.0), "grip": Vector3(-0.22, 0.82, -0.32), "aim": Vector3(-0.85, -0.3, -0.4)},
		{"f": 25, "twist": 44.0, "spine": Vector3(-18.0, 50.0, 0.0), "grip": Vector3(-0.3, 0.8, -0.14), "aim": Vector3(-0.8, -0.3, 0.5)},
		{"f": 34, "ease": -1.6},
		_end(52, DAO_GUARD),
	], 22.0, 3.0, 1.05)
	_strike("atk_dao_phan_kich", [
		{"f": 0, "ease": 1.4, "hips": Vector3(-0.04, 0.62, 0.04), "twist": 34.0, "spine": Vector3(-20.0, 40.0, 0.0), "grip": Vector3(-0.24, 0.74, -0.16),
			"aim": Vector3(-0.75, -0.4, 0.4), "left": Vector3(-0.2, 0.06, -0.2), "right": Vector3(0.22, 0.06, 0.2)},
		{"f": 5, "ease": 1.8},
		{"f": 8, "hips": Vector3(0.0, 0.68, -0.08), "twist": 14.0, "spine": Vector3(-16.0, 18.0, 0.0), "grip": Vector3(-0.14, 0.86, -0.4), "aim": Vector3(-0.8, -0.3, -0.5)},
		{"f": 11, "hips": Vector3(0.0, 0.76, -0.12), "twist": -8.0, "spine": Vector3(-6.0, -8.0, 0.0), "grip": Vector3(0.14, 1.2, -0.46), "aim": Vector3(0.05, 0.25, -1.0)},
		{"f": 14, "ease": 0.5, "hips": Vector3(0.03, 0.82, -0.1), "twist": -28.0, "spine": Vector3(4.0, -30.0, 0.0), "grip": Vector3(0.36, 1.42, -0.22), "aim": Vector3(0.7, 0.7, -0.15)},
		{"f": 20, "ease": -1.6, "twist": -34.0, "spine": Vector3(6.0, -38.0, 0.0), "grip": Vector3(0.38, 1.44, -0.1), "aim": Vector3(0.6, 0.75, 0.3)},
		_end(40, DAO_GUARD),
	], 212.0, 6.0, 1.1)
	_strike("atk_dao_doat_menh", _overhead(3, 8, 12, 16, 30, 54), 84.0, 10.0, 1.1)


## Giơ quá đầu rồi bổ xuống. Các khung: lấy đà, giơ cao nhất, bắt đầu bổ, chạm đất, rút đao, hết đòn.
func _overhead(dip: int, top: int, start: int, down: int, lift: int, end: int) -> Array[Dictionary]:
	return [
		{"f": 0, "ease": 0.7, "hips": Vector3(0.02, 0.78, -0.04), "twist": -28.0, "spine": Vector3(-4.0, -36.0, 0.0), "grip": Vector3(0.34, 0.98, -0.08), "aim": Vector3(0.75, 0.0, 0.3)},
		{"f": dip, "ease": 0.6, "hips": Vector3(0.02, 0.68, 0.04), "twist": -22.0, "spine": Vector3(-14.0, -24.0, 0.0), "grip": Vector3(0.3, 1.0, 0.0), "aim": Vector3(0.45, 0.25, 0.85),
			"left": Vector3(-0.16, 0.06, -0.18), "right": Vector3(0.18, 0.06, 0.24)},
		{"f": top, "ease": 1.6, "hips": Vector3(0.0, 0.88, 0.0), "twist": -4.0, "lean": 4.0, "spine": Vector3(14.0, -4.0, 0.0), "grip": Vector3(0.05, 1.68, 0.04), "aim": Vector3(0.05, 0.45, 0.9)},
		{"f": start, "hips": Vector3(0.0, 0.84, -0.06), "twist": 0.0, "lean": 0.0, "spine": Vector3(2.0, 0.0, 0.0), "grip": Vector3(0.04, 1.6, -0.28), "aim": Vector3(0.02, 0.85, -0.55),
			"left": Vector3(-0.14, 0.06, -0.34)},
		{"f": start + 2, "hips": Vector3(0.0, 0.74, -0.1), "lean": -6.0, "spine": Vector3(-20.0, 0.0, 0.0), "grip": Vector3(0.03, 1.2, -0.52), "aim": Vector3(0.0, 0.1, -1.0)},
		{"f": start + 4, "ease": 0.4, "hips": Vector3(0.0, 0.6, -0.1), "lean": -10.0, "spine": Vector3(-30.0, 0.0, 0.0), "grip": Vector3(0.03, 0.78, -0.52), "aim": Vector3(0.0, -0.55, -0.84), "look": Vector2(-10.0, 0.0)},
		{"f": down, "hips": Vector3(0.0, 0.58, -0.1), "spine": Vector3(-32.0, 0.0, 0.0), "grip": Vector3(0.03, 0.74, -0.5), "aim": Vector3(0.0, -0.58, -0.81)},
		{"f": lift, "ease": -1.8},
		_end(end, DAO_GUARD),
	]


# --- Côn: hai tay, quét rộng, xoay người ---


func _build_con() -> void:
	_strike("atk_con_1", [
		{"f": 0, "ease": 0.6, "twist": -20.0, "spine": Vector3(-6.0, -20.0, 0.0), "grip": Vector3(0.28, 1.0, -0.22), "aim": Vector3(0.6, 0.1, -0.8), "off": 0.4},
		{"f": 6, "ease": 1.6, "hips": Vector3(0.04, 0.78, 0.05), "twist": -40.0, "spine": Vector3(0.0, -36.0, 0.0), "grip": Vector3(0.36, 1.08, 0.04), "aim": Vector3(0.9, 0.12, 0.4), "off": 0.42},
		{"f": 10, "hips": Vector3(0.0, 0.76, -0.03), "twist": -12.0, "spine": Vector3(-10.0, -14.0, 0.0), "grip": Vector3(0.28, 1.08, -0.34), "aim": Vector3(0.9, 0.05, -0.42), "left": Vector3(-0.16, 0.06, -0.26)},
		{"f": 12, "twist": 10.0, "spine": Vector3(-12.0, 12.0, 0.0), "grip": Vector3(0.06, 1.05, -0.46), "aim": Vector3(0.1, 0.0, -1.0)},
		{"f": 14, "ease": 0.5, "hips": Vector3(-0.02, 0.76, -0.07), "twist": 28.0, "spine": Vector3(-12.0, 32.0, 0.0), "grip": Vector3(-0.14, 1.03, -0.4), "aim": Vector3(-0.9, -0.03, -0.42)},
		{"f": 19, "ease": -1.6, "twist": 34.0, "spine": Vector3(-10.0, 40.0, 0.0), "grip": Vector3(-0.2, 1.02, -0.3), "aim": Vector3(-0.98, -0.04, 0.1)},
		_end(30, CON_GUARD),
	], 6.0, 2.0, 1.08, CON_SWING)
	_strike("atk_con_2", [
		{"f": 0, "ease": 0.6, "hips": Vector3(-0.02, 0.77, -0.05), "twist": 32.0, "spine": Vector3(-10.0, 36.0, 0.0), "grip": Vector3(-0.18, 1.03, -0.32), "aim": Vector3(-0.98, -0.02, 0.0), "off": 0.4,
			"left": Vector3(-0.16, 0.06, -0.24)},
		{"f": 5, "ease": 1.6, "twist": 42.0, "spine": Vector3(-6.0, 42.0, 0.0), "grip": Vector3(-0.2, 1.1, -0.22), "aim": Vector3(-0.9, 0.1, 0.35)},
		{"f": 9, "hips": Vector3(0.0, 0.76, -0.05), "twist": 16.0, "spine": Vector3(-10.0, 18.0, 0.0), "grip": Vector3(-0.1, 1.08, -0.42), "aim": Vector3(-0.9, 0.06, -0.42), "right": Vector3(0.16, 0.06, 0.02), "toe_r": -15.0},
		{"f": 11, "twist": -6.0, "spine": Vector3(-10.0, -6.0, 0.0), "grip": Vector3(0.12, 1.08, -0.46), "aim": Vector3(0.0, 0.03, -1.0)},
		{"f": 13, "ease": 0.5, "hips": Vector3(0.02, 0.76, -0.07), "twist": -24.0, "spine": Vector3(-6.0, -28.0, 0.0), "grip": Vector3(0.32, 1.08, -0.32), "aim": Vector3(0.9, 0.04, -0.42)},
		{"f": 18, "ease": -1.6, "twist": -30.0, "spine": Vector3(-4.0, -36.0, 0.0), "grip": Vector3(0.38, 1.08, -0.18), "aim": Vector3(0.98, 0.04, 0.15)},
		_end(29, CON_GUARD),
	], 186.0, 2.0, 1.1, CON_SWING)
	# Quét tròn: cả người xoay đúng một vòng trong khung hiệu lực
	_strike("atk_con_3", [
		{"f": 0, "ease": 0.7, "hips": Vector3(0.0, 0.76, 0.0), "twist": -26.0, "spine": Vector3(-6.0, -30.0, 0.0), "grip": Vector3(0.34, 1.05, -0.2), "aim": Vector3(0.95, 0.0, 0.0), "off": 0.4},
		{"f": 10, "ease": 1.5, "hips": Vector3(0.02, 0.64, 0.04), "twist": -34.0, "spine": Vector3(-14.0, -36.0, 0.0), "grip": Vector3(0.36, 0.92, 0.02), "aim": Vector3(0.9, 0.0, 0.5), "turn": -20.0,
			"left": Vector3(-0.2, 0.06, -0.14), "right": Vector3(0.22, 0.06, 0.16)},
		{"f": 15, "hips": Vector3(0.0, 0.7, 0.0), "twist": 0.0, "spine": Vector3(-10.0, 0.0, 0.0), "grip": Vector3(0.2, 1.05, -0.44), "aim": Vector3(0.5, 0.0, -0.9), "turn": 30.0},
		{"f": 23, "ease": 0.6, "hips": Vector3(0.0, 0.72, 0.0), "twist": 8.0, "spine": Vector3(-10.0, 10.0, 0.0), "turn": 340.0},
		{"f": 29, "ease": -1.6, "twist": 14.0, "spine": Vector3(-10.0, 16.0, 0.0), "grip": Vector3(0.1, 1.02, -0.44), "aim": Vector3(-0.2, 0.0, -1.0), "turn": 360.0},
		_end(47, CON_GUARD.merged({"turn": 360.0})),
	], 0.0, 0.0, 1.05, CON_SWING)
	_put(&"con_charge", _looping(_kit.build(8, [
		{"f": 0, "spine": Vector3(-6.0, -40.0, 0.0), "grip": Vector3(0.3, 1.02, 0.16), "aim": Vector3(-0.1, 0.1, -1.0), "off": -0.34},
		{"f": 4, "grip": Vector3(0.3, 1.02, 0.175)},
		{"f": 8, "grip": Vector3(0.3, 1.02, 0.16)},
	], true)))
	_strike("atk_con_tu_luc", [
		{"f": 0, "ease": 0.8, "hips": Vector3(0.03, 0.74, 0.08), "twist": -36.0, "spine": Vector3(-6.0, -36.0, 0.0), "grip": Vector3(0.3, 1.02, 0.14), "aim": Vector3(-0.1, 0.1, -1.0), "off": -0.34,
			"left": Vector3(-0.14, 0.06, -0.2), "right": Vector3(0.2, 0.06, 0.28)},
		{"f": 5, "ease": 1.8, "hips": Vector3(0.03, 0.7, 0.12), "twist": -44.0, "spine": Vector3(-4.0, -42.0, 0.0), "grip": Vector3(0.32, 1.0, 0.2)},
		{"f": 9, "hips": Vector3(0.0, 0.66, -0.12), "twist": -8.0, "spine": Vector3(-14.0, -6.0, 0.0), "grip": Vector3(0.16, 1.08, -0.34), "aim": Vector3(0.0, 0.02, -1.0), "off": 0.2, "left": Vector3(-0.14, 0.06, -0.46)},
		{"f": 11, "ease": 0.4, "hips": Vector3(0.0, 0.64, -0.2), "twist": 18.0, "spine": Vector3(-20.0, 22.0, 0.0), "grip": Vector3(0.08, 1.06, -0.66), "off": 0.38},
		{"f": 22, "ease": -1.6},
		_end(42, CON_GUARD),
	], 90.0, 0.0, 1.1, CON_SWING)
	_strike("atk_con_phan_kich", [
		{"f": 0, "ease": 1.4, "hips": Vector3(-0.03, 0.64, 0.03), "twist": 30.0, "spine": Vector3(-18.0, 34.0, 0.0), "grip": Vector3(-0.16, 0.8, -0.26), "aim": Vector3(-0.85, -0.35, 0.2), "off": 0.36,
			"left": Vector3(-0.2, 0.06, -0.2), "right": Vector3(0.22, 0.06, 0.2)},
		{"f": 3, "ease": 1.8},
		{"f": 6, "hips": Vector3(0.0, 0.7, -0.08), "twist": 10.0, "spine": Vector3(-12.0, 14.0, 0.0), "grip": Vector3(-0.06, 0.95, -0.44), "aim": Vector3(-0.8, -0.2, -0.55)},
		{"f": 9, "hips": Vector3(0.0, 0.78, -0.12), "twist": -10.0, "spine": Vector3(-4.0, -10.0, 0.0), "grip": Vector3(0.16, 1.2, -0.44), "aim": Vector3(0.1, 0.2, -1.0)},
		{"f": 12, "ease": 0.5, "hips": Vector3(0.02, 0.82, -0.1), "twist": -28.0, "spine": Vector3(2.0, -30.0, 0.0), "grip": Vector3(0.36, 1.34, -0.24), "aim": Vector3(0.85, 0.5, -0.1)},
		{"f": 18, "ease": -1.6},
		_end(34, CON_GUARD),
	], 204.0, 5.0, 1.1, CON_SWING)
	var smash := _overhead(3, 8, 12, 16, 30, 54)
	for key: Dictionary in smash:
		if key.has("grip"):
			key["off"] = 0.34
	smash[-1] = _end(54, CON_GUARD)
	_strike("atk_con_doat_menh", smash, 84.0, 10.0, 1.1, CON_SWING)


# --- Sáu Bí Kỹ mới ---


func _build_arts() -> void:
	_build_parry()
	_build_sword_qi()
	_build_crack()
	_build_whirl()
	_build_leap()
	_build_spin_guard()


## Động tác không có vùng chém riêng: thế đỡ, bắn đạn, thêm hiệu ứng.
func _pose_art(id: String, keys: Array[Dictionary], sound_f := -1, sound := "") -> void:
	var attack := _attack(id)
	var animation := _kit.build(attack.total_f(), keys)
	if sound_f >= 0:
		_kit.add_sounds([sound_f], load(sound) as AudioStream)
	_put(attack.animation, animation)


## Nghịch Triều Kiếm: kiếm chắn chéo trước ngực, chân xuống tấn; rồi nhát chém trả từ phải sang trái.
func _build_parry() -> void:
	_pose_art("atk_nghich_trieu_kiem", [
		{"f": 0, "ease": 0.4},
		{"f": 4, "hips": Vector3(0.0, 0.72, 0.03), "twist": -6.0, "spine": Vector3(-8.0, -6.0, 0.0), "grip": Vector3(0.2, 0.98, -0.38), "aim": Vector3(-0.72, 0.68, -0.12),
			"free": Vector3(-0.13, 1.24, -0.38), "left": Vector3(-0.2, 0.06, -0.24), "right": Vector3(0.22, 0.06, 0.24)},
		{"f": 18, "hips": Vector3(0.0, 0.71, 0.04), "grip": Vector3(0.2, 0.97, -0.37), "free": Vector3(-0.13, 1.23, -0.37)},
		{"f": 34, "ease": -1.6, "hips": Vector3(0.0, 0.72, 0.03), "grip": Vector3(0.2, 0.98, -0.38), "free": Vector3(-0.13, 1.24, -0.38)},
		_end(48, DAO_GUARD),
	])
	_strike("atk_nghich_trieu_tra", [
		{"f": 0, "ease": 0.5, "hips": Vector3(0.02, 0.72, 0.05), "twist": -24.0, "spine": Vector3(-4.0, -26.0, 0.0), "grip": Vector3(0.3, 1.08, -0.26), "aim": Vector3(0.2, 0.9, 0.1), "off": 0.14,
			"left": Vector3(-0.2, 0.06, -0.24), "right": Vector3(0.22, 0.06, 0.24)},
		{"f": 3, "ease": 1.6, "twist": -40.0, "spine": Vector3(0.0, -38.0, 0.0), "grip": Vector3(0.38, 1.1, -0.06), "aim": Vector3(0.85, 0.35, 0.3)},
		{"f": 5, "hips": Vector3(0.0, 0.7, -0.08), "twist": -10.0, "spine": Vector3(-12.0, -14.0, 0.0), "grip": Vector3(0.28, 1.06, -0.36), "aim": Vector3(0.85, 0.1, -0.5), "left": Vector3(-0.16, 0.06, -0.42)},
		{"f": 8, "twist": 12.0, "spine": Vector3(-16.0, 14.0, 0.0), "grip": Vector3(0.02, 1.0, -0.5), "aim": Vector3(0.0, 0.0, -1.0)},
		{"f": 11, "ease": 0.5, "hips": Vector3(-0.03, 0.69, -0.14), "twist": 34.0, "spine": Vector3(-16.0, 38.0, 0.0), "grip": Vector3(-0.24, 0.94, -0.34), "aim": Vector3(-0.9, -0.12, -0.35)},
		{"f": 18, "ease": -1.6, "twist": 40.0, "spine": Vector3(-12.0, 44.0, 0.0), "grip": Vector3(-0.3, 0.92, -0.2), "aim": Vector3(-0.88, -0.12, 0.35)},
		_end(32, DAO_GUARD),
	], 14.0, 4.0, 1.05, SWORD_SWING)


## Xuất Phong: dựng kiếm trước mặt, hai ngón tay trái vuốt dọc lưỡi rồi hất kiếm sang bên.
func _build_sword_qi() -> void:
	_pose_art("atk_xuat_phong", [
		{"f": 0, "ease": 0.5, "free": Vector3(-0.1, 0.95, -0.3)},
		{"f": 5, "hips": Vector3(0.0, 0.79, 0.0), "twist": -8.0, "spine": Vector3(-4.0, -8.0, 0.0), "grip": Vector3(0.1, 1.06, -0.36), "aim": Vector3(-0.05, 1.0, -0.12), "free": Vector3(0.02, 1.2, -0.38)},
		{"f": 12, "ease": 1.5, "hips": Vector3(0.0, 0.81, 0.0), "grip": Vector3(0.1, 1.08, -0.36), "free": Vector3(0.0, 1.58, -0.38), "look": Vector2(8.0, 0.0)},
		{"f": 17, "ease": 0.5, "hips": Vector3(0.0, 0.75, -0.05), "twist": -22.0, "spine": Vector3(-10.0, -24.0, 0.0), "grip": Vector3(0.42, 0.95, -0.2), "aim": Vector3(0.62, -0.25, -0.74),
			"free": Vector3(-0.3, 1.2, -0.34), "look": Vector2.ZERO, "left": Vector3(-0.18, 0.06, -0.26)},
		_end(28, DAO_GUARD),
	], 10, SWORD_QI)


## Liệt Địa Trảm: bổ đao xuống đất đúng khung vết nứt chạy ra.
func _build_crack() -> void:
	_pose_art("atk_liet_dia_tram", _overhead(5, 12, 16, 27, 38, 50), 19, CRACK)


## Quyển Lãng Đao: mỗi nhát một vòng quanh người.
func _build_whirl() -> void:
	var attack := _attack("atk_quyen_lang_dao")
	var start := attack.startup_f
	var turns := roundi(float(attack.active_f) / attack.hit_step_f)
	var keys: Array[Dictionary] = [
		{"f": 0, "ease": 0.6, "twist": -24.0, "spine": Vector3(-6.0, -28.0, 0.0), "grip": Vector3(0.34, 0.98, -0.14), "aim": Vector3(0.9, 0.0, 0.0)},
		{"f": start - 3, "ease": 1.6, "hips": Vector3(0.03, 0.66, 0.03), "twist": -36.0, "spine": Vector3(-12.0, -38.0, 0.0), "grip": Vector3(0.36, 0.98, 0.04), "aim": Vector3(0.85, 0.0, 0.5), "turn": -24.0,
			"left": Vector3(-0.2, 0.06, -0.14), "right": Vector3(0.22, 0.06, 0.16)},
		{"f": start, "ease": 1.0, "hips": Vector3(0.0, 0.7, 0.0), "twist": 0.0, "spine": Vector3(-14.0, 4.0, 0.0), "grip": Vector3(0.14, 1.02, -0.46), "aim": Vector3(0.35, 0.0, -0.94), "turn": 0.0},
	]
	var frames: Array[int] = []
	var sounds: Array[int] = []
	for i: int in turns:
		frames.append(start + i * attack.hit_step_f)
		sounds.append(start + i * attack.hit_step_f - 1)
		keys.append({"f": start + roundi((i + 0.5) * attack.hit_step_f), "hips": Vector3(0.0, 0.73, 0.0), "turn": i * 360.0 + 180.0})
		keys.append({"f": start + (i + 1) * attack.hit_step_f, "hips": Vector3(0.0, 0.7, 0.0), "turn": (i + 1) * 360.0})
	var end: int = keys[-1]["f"]
	keys.append({"f": end + 7, "ease": -1.6, "hips": Vector3(-0.02, 0.68, -0.06), "twist": 24.0, "spine": Vector3(-14.0, 30.0, 0.0), "grip": Vector3(-0.16, 0.96, -0.4), "aim": Vector3(-0.85, -0.1, -0.5)})
	keys.append(_end(attack.total_f(), DAO_GUARD.merged({"turn": turns * 360.0})))
	var animation := _kit.build(attack.total_f(), keys)
	_kit.add_hitbox(attack)
	_kit.add_trail(frames, 0.0, 0.0, 1.0)
	_kit.add_sounds(sounds, load(DAO_SWING) as AudioStream)
	_put(attack.animation, animation)


## Lạc Nham Côn: nhún, bật lên co chân, giơ côn quá đầu rồi nện cả người xuống.
func _build_leap() -> void:
	_strike("atk_lac_nham_con", [
		{"f": 0, "ease": 0.5, "twist": -20.0, "spine": Vector3(-8.0, -20.0, 0.0), "grip": Vector3(0.28, 1.0, -0.2), "aim": Vector3(0.6, 0.2, 0.3), "off": 0.34},
		{"f": 7, "ease": 1.4, "hips": Vector3(0.0, 0.52, 0.04), "lean": -14.0, "twist": -12.0, "spine": Vector3(-24.0, -14.0, 0.0), "grip": Vector3(0.26, 0.8, -0.1), "aim": Vector3(0.3, 0.2, 0.9),
			"left": Vector3(-0.16, 0.06, -0.12), "right": Vector3(0.18, 0.06, 0.18)},
		{"f": 12, "ease": 0.6, "hips": Vector3(0.0, 1.35, 0.0), "lean": 0.0, "twist": 0.0, "spine": Vector3(8.0, 0.0, 0.0), "grip": Vector3(0.06, 2.06, -0.06), "aim": Vector3(0.05, 0.4, 0.92),
			"left": Vector3(-0.14, 0.78, -0.16), "right": Vector3(0.16, 0.6, 0.3), "toe_l": 0.0, "toe_r": 0.0},
		{"f": 18, "ease": 1.6, "hips": Vector3(0.0, 1.62, 0.0), "lean": 4.0, "spine": Vector3(14.0, 0.0, 0.0), "grip": Vector3(0.05, 2.42, 0.02), "aim": Vector3(0.05, 0.3, 0.95),
			"left": Vector3(-0.14, 1.1, -0.14), "right": Vector3(0.16, 0.98, 0.3)},
		{"f": 23, "ease": 1.0, "hips": Vector3(0.0, 1.15, -0.04), "lean": -6.0, "spine": Vector3(-10.0, 0.0, 0.0), "grip": Vector3(0.04, 1.75, -0.5), "aim": Vector3(0.0, 0.55, -0.83),
			"left": Vector3(-0.18, 0.5, -0.3), "right": Vector3(0.2, 0.42, 0.16)},
		{"f": 26, "ease": 0.4, "hips": Vector3(0.0, 0.52, -0.08), "lean": -12.0, "spine": Vector3(-34.0, 0.0, 0.0), "grip": Vector3(0.03, 0.6, -0.54), "aim": Vector3(0.0, -0.45, -0.9), "look": Vector2(-10.0, 0.0),
			"left": Vector3(-0.2, 0.06, -0.3), "right": Vector3(0.22, 0.06, 0.2), "toe_r": -35.0},
		{"f": 32, "hips": Vector3(0.0, 0.5, -0.08), "spine": Vector3(-36.0, 0.0, 0.0), "grip": Vector3(0.03, 0.57, -0.52)},
		{"f": 40, "ease": -1.8},
		_end(57, CON_GUARD),
	], 0.0, 0.0, 0.25, CON_SWING)
	_kit.add_sounds([25], load(CRACK) as AudioStream)


## Bát Phương Côn: côn quay tròn trước mặt như cánh quạt, mỗi nhát một vòng.
func _build_spin_guard() -> void:
	var attack := _attack("atk_bat_phuong_con")
	var start := attack.startup_f
	var spins := roundi(float(attack.active_f) / attack.hit_step_f)
	var centre := Vector3(0.05, 1.12, -0.44)
	var keys: Array[Dictionary] = [
		{"f": 0, "ease": 0.6, "twist": -18.0, "spine": Vector3(-6.0, -16.0, 0.0), "grip": Vector3(0.24, 1.0, -0.3), "aim": Vector3(0.8, 0.1, -0.5), "off": 0.3},
		{"f": start, "ease": 1.0, "hips": Vector3(0.0, 0.74, -0.02), "twist": -6.0, "spine": Vector3(-8.0, -4.0, 0.0), "grip": centre, "aim": Vector3(1.0, 0.05, -0.25), "off": 0.16,
			"left": Vector3(-0.2, 0.06, -0.24), "right": Vector3(0.2, 0.06, 0.2)},
	]
	var frames: Array[int] = []
	for i: int in spins:
		var from := start + i * attack.hit_step_f
		frames.append(from)
		var sway := 7.0 if i % 2 == 0 else -7.0
		keys.append({"f": from + 4, "aim": Vector3(0.05, 1.0, -0.25), "grip": centre + Vector3(0.05, 0.05, 0.0), "spine": Vector3(-8.0, sway, 0.0)})
		keys.append({"f": from + 9, "aim": Vector3(-1.0, -0.05, -0.25), "grip": centre + Vector3(-0.04, 0.03, 0.0), "hips": Vector3(0.0, 0.72, -0.04)})
		keys.append({"f": from + 13, "aim": Vector3(-0.05, -1.0, -0.25), "grip": centre + Vector3(-0.02, -0.04, 0.0), "spine": Vector3(-8.0, -sway * 0.5, 0.0)})
		keys.append({"f": from + 18, "aim": Vector3(1.0, 0.05, -0.25), "grip": centre, "hips": Vector3(0.0, 0.74, -0.02)})
	keys[-1]["ease"] = -1.4
	keys.append(_end(attack.total_f(), CON_GUARD))
	var animation := _kit.build(attack.total_f(), keys)
	_kit.add_hitbox(attack)
	_kit.add_trail(frames, 180.0, 24.0, 1.15)
	_kit.add_sounds(frames, load(CON_SWING) as AudioStream)
	_put(attack.animation, animation)


# --- Hai phép có động tác riêng ---


func _build_spells() -> void:
	# Độn Thổ: chắp tay, xoay người chìm hẳn xuống đất; rồi vọt lên
	_pose_art("atk_don_tho", [
		{"f": 0, "ease": 0.5, "free": Vector3(-0.14, 0.9, -0.28)},
		{"f": 5, "ease": 1.6, "hips": Vector3(0.0, 0.58, 0.0), "lean": -8.0, "twist": 0.0, "spine": Vector3(-14.0, 0.0, 0.0), "grip": Vector3(0.1, 0.92, -0.34), "aim": Vector3(0.0, -0.9, -0.4), "free": Vector3(0.0, 1.0, -0.36),
			"look": Vector2(-12.0, 0.0), "left": Vector3(-0.16, 0.06, -0.16), "right": Vector3(0.18, 0.06, 0.2), "turn": 0.0},
		_sunk(12, 200.0), _sunk(36, 360.0),
		{"f": 42, "ease": 0.6, "hips": Vector3(0.0, 1.02, 0.0), "lean": 0.0, "spine": Vector3(4.0, 0.0, 0.0), "grip": Vector3(0.3, 1.3, -0.24), "aim": Vector3(0.4, 0.7, -0.5), "free": Vector3(-0.3, 1.3, -0.24), "look": Vector2.ZERO,
			"left": Vector3(-0.16, 0.3, -0.14), "right": Vector3(0.18, 0.2, 0.16)},
		_end(52, {"turn": 360.0}),
	])
	# Phục Địa Phù: quỳ một gối, tay trái ấn lá bùa xuống đất
	_pose_art("atk_phuc_dia_phu", [
		{"f": 0, "ease": 0.6, "free": Vector3(-0.2, 1.1, -0.3)},
		{"f": 7, "ease": 1.4, "hips": Vector3(0.0, 0.6, 0.0), "lean": -16.0, "spine": Vector3(-20.0, -8.0, 0.0), "grip": Vector3(0.34, 0.72, -0.02), "aim": Vector3(0.5, -0.1, 0.8), "free": Vector3(-0.1, 0.8, -0.44)},
		{"f": 14, "ease": 1.0, "hips": Vector3(0.0, 0.44, -0.02), "lean": -24.0, "spine": Vector3(-38.0, -10.0, 0.0), "grip": Vector3(0.36, 0.6, 0.04), "free": Vector3(-0.04, 0.16, -0.42), "look": Vector2(-18.0, 0.0),
			"left": Vector3(-0.16, 0.06, -0.3), "right": Vector3(0.18, 0.06, 0.26)},
		{"f": 18, "ease": -1.6},
		_end(32, DAO_GUARD),
	])


## Cả người ở dưới mặt đất.
func _sunk(frame: int, turn: float) -> Dictionary:
	return {"f": frame, "hips": Vector3(0.0, -1.3, 0.0), "grip": Vector3(0.1, -0.95, -0.34), "free": Vector3(0.0, -0.87, -0.36), "left": Vector3(-0.1, -1.95, -0.08), "right": Vector3(0.1, -1.95, 0.08), "turn": turn}


func _looping(animation: Animation) -> Animation:
	animation.loop_mode = Animation.LOOP_LINEAR
	return animation
