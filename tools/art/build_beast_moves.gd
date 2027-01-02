extends SceneTree
## Dựng động tác của Lau Lang, Độc Thiềm, Thủy Mãng, Thủy quỷ, chiêu riêng của Thủy tặc tinh anh và Chấp Pháp Sứ (S14). Khung bật
## vùng chém lấy từ bảng đòn, nên đổi số khung trong attacks.csv rồi nhập thì chạy lại script này. Cần có mô hình
## trước (build_beasts.gd). Từ thư mục gốc dự án:
##   <godot> --headless --path . --script tools/art/build_beast_moves.gd

const BeastKit := preload("res://tools/art/beast_kit.gd")
const ATTACKS := "res://data/attacks/%s.tres"
const FOLDER := "res://actors/enemies/"
const SFX := "res://audio/sfx/%s"
## Thân rút kiếm ra ở khung này của động tác bị Đoạt Mệnh (states/dead.gd).
const PULL_OUT_F := 33
const EXECUTED_F := 90
const STAGGER_F := 80

var _kit := BeastKit.new()
var _library: AnimationLibrary


func _initialize() -> void:
	_start(FOLDER + "lau_lang/lau_lang_model.tscn")
	_wolf_common()
	_wolf_attacks()
	_save("lau_lang/lau_lang_animations.tres")
	_start(FOLDER + "doc_thiem/doc_thiem_model.tscn")
	_toad_common()
	_toad_attacks()
	_save("doc_thiem/doc_thiem_animations.tres")
	_start(FOLDER + "thuy_mang/thuy_mang_model.tscn")
	_python_common()
	_python_attacks()
	_save("thuy_mang/thuy_mang_animations.tres")
	_start("")
	_ghoul_attacks()
	_save("thuy_quy/thuy_quy_animations.tres")
	_start("")
	_bandit_elite()
	_save("thuy_tac/thuy_tac_tinh_anh_animations.tres")
	_start("")
	_archer_elite()
	_save("linh_chap_phap/linh_chap_phap_tinh_anh_animations.tres")
	quit()


func _start(model: String) -> void:
	_library = AnimationLibrary.new()
	if model != "":
		_kit.use_model(model)


func _save(path: String) -> void:
	print("%s: %s" % [path, error_string(ResourceSaver.save(_library, FOLDER + path))])


func _sound(frames: Array[int], file: String) -> void:
	_kit.add_sounds(frames, load(SFX % file) as AudioStream)


## Động tác chung: trúng đòn, choáng, bị Đoạt Mệnh, chết.
func _common(title: String, length_f: int, keys: Array[Dictionary], loops := false) -> void:
	var animation := _kit.build_beast(length_f, keys)
	if loops:
		animation.loop_mode = Animation.LOOP_LINEAR
	_library.add_animation(StringName(title), animation)


## Một đòn của thú. trail: nghiêng, ngửa, độ cao của vệt chém; trống là đòn không có vệt.
func _beast_attack(id: String, keys: Array[Dictionary], trail: Array[float] = []) -> AttackData:
	var attack := load(ATTACKS % id) as AttackData
	_finish_attack(attack, _kit.build_beast(attack.total_f(), keys), trail)
	return attack


func _human_attack(id: String, keys: Array[Dictionary], trail: Array[float] = []) -> AttackData:
	var attack := load(ATTACKS % id) as AttackData
	_finish_attack(attack, _kit.build(attack.total_f(), keys), trail)
	return attack


func _finish_attack(attack: AttackData, animation: Animation, trail: Array[float]) -> void:
	if attack.hit_range > 0.0:
		_kit.add_hitbox(attack)
	if not trail.is_empty():
		_kit.add_trail([attack.startup_f], trail[0], trail[1], trail[2])
	_library.add_animation(StringName(String(attack.animation).get_file()), animation)


# --- Lau Lang ---


func _wolf_common() -> void:
	_common("hurt", 20, [
		{"f": 0, "ease": 0.5, "at": Vector3(0, -0.03, 0.04), "body": Vector3(4, 0, 4), "neck": Vector3(6, 10, 0)},
		{"f": 5, "ease": 0.6, "at": Vector3(0, -0.07, 0.14), "body": Vector3(8, -8, 9), "neck": Vector3(-16, 26, 0), "head": Vector3(-8, 12, 10), "jaw": Vector3(-26, 0, 0), "tail": Vector3(26, 0, 0)},
		{"f": 20, "at": Vector3.ZERO, "body": Vector3.ZERO, "neck": Vector3.ZERO, "head": Vector3.ZERO, "jaw": Vector3.ZERO, "tail": Vector3.ZERO},
	])
	_common("stagger", STAGGER_F, [
		{"f": 0, "ease": -1.6, "at": Vector3(-0.03, -0.24, 0.02), "body": Vector3(-7, 0, -5), "neck": Vector3(-44, 8, 0), "head": Vector3(-6, 0, 8), "jaw": Vector3(-20, 0, 0), "tail": Vector3(30, 0, 0)},
		{"f": 40, "ease": -1.6, "at": Vector3(0.03, -0.2, 0.02), "body": Vector3(-4, 0, 5), "neck": Vector3(-36, -8, 0), "head": Vector3(-10, 0, -8), "jaw": Vector3(-12, 0, 0)},
		{"f": STAGGER_F, "at": Vector3(-0.03, -0.24, 0.02), "body": Vector3(-7, 0, -5), "neck": Vector3(-44, 8, 0), "head": Vector3(-6, 0, 8), "jaw": Vector3(-20, 0, 0)},
	], true)
	_common("executed", EXECUTED_F, [
		{"f": 0, "ease": 0.5, "at": Vector3(0, -0.2, 0), "neck": Vector3(-30, 0, 0)},
		{"f": 10, "ease": 0.4, "at": Vector3(0, -0.04, 0.16), "body": Vector3(10, 0, 0), "neck": Vector3(26, 0, 0), "head": Vector3(24, 0, 0), "jaw": Vector3(-38, 0, 0), "tail": Vector3(-30, 0, 0)},
		{"f": PULL_OUT_F, "ease": 0.5, "at": Vector3(0, -0.08, 0.12), "neck": Vector3(18, 0, 0), "jaw": Vector3(-26, 0, 0)},
		{"f": PULL_OUT_F + 8, "ease": 0.6, "at": Vector3(0, -0.14, 0.24), "body": Vector3(4, 0, -8), "neck": Vector3(-12, 20, 0)},
		{"f": EXECUTED_F, "at": Vector3(-0.03, -0.24, 0.02), "body": Vector3(-7, 0, -5), "neck": Vector3(-44, 8, 0), "head": Vector3(-6, 0, 8), "jaw": Vector3(-20, 0, 0), "tail": Vector3(30, 0, 0)},
	])
	_common("dead", 46, [
		{"f": 0, "ease": 0.6, "at": Vector3(0, -0.06, 0.08), "body": Vector3(6, 0, 10), "neck": Vector3(10, 0, 0), "jaw": Vector3(-30, 0, 0)},
		{"f": 8, "ease": 1.8, "at": Vector3(-0.05, -0.1, 0.1), "body": Vector3(2, 0, 24), "neck": Vector3(-8, 10, 0), "grip": 0.0, "front": Vector3(0, 0.04, -0.06), "hind": Vector3(0, 0.04, 0.05)},
		{"f": 24, "ease": 0.4, "at": Vector3(-0.14, -0.47, 0.06), "body": Vector3(0, 6, 84), "neck": Vector3(-20, 8, 0), "head": Vector3(-14, 0, 0), "front": Vector3(0, 0.1, -0.22), "hind": Vector3(0, 0.12, 0.2), "tail": Vector3(-20, 0, 0)},
		{"f": 32, "ease": 0.6, "at": Vector3(-0.14, -0.44, 0.06), "body": Vector3(0, 6, 80)},
		{"f": 46, "at": Vector3(-0.14, -0.48, 0.06), "body": Vector3(0, 6, 86), "neck": Vector3(-26, 8, 0), "jaw": Vector3(-14, 0, 0)},
	])
	_sound([1], "sfx_lau_lang_chet.tres")


func _wolf_attacks() -> void:
	_beast_attack("atk_lau_lang_can", [
		{"f": 0, "ease": 0.6, "neck": Vector3(4, 0, 0)},
		{"f": 15, "ease": 1.0, "at": Vector3(0, -0.07, 0.13), "body": Vector3(-5, 0, 0), "neck": Vector3(24, 0, 0), "head": Vector3(-16, 0, 0), "jaw": Vector3(-14, 0, 0), "tail": Vector3(-24, 0, 0)},
		{"f": 25, "ease": 2.0, "at": Vector3(0, -0.09, 0.17), "neck": Vector3(28, 0, 0), "jaw": Vector3(-34, 0, 0)},
		{"f": 29, "at": Vector3(0, -0.02, -0.22), "body": Vector3(-3, 0, 0), "neck": Vector3(-26, 0, 0), "head": Vector3(14, 0, 0), "jaw": Vector3(-36, 0, 0)},
		{"f": 32, "ease": 0.5, "at": Vector3(0, -0.03, -0.26), "neck": Vector3(-32, 0, 0), "head": Vector3(8, 0, 0), "jaw": Vector3(0, 0, 0)},
		{"f": 40, "ease": 0.8, "neck": Vector3(-26, 18, 0), "head": Vector3(8, 8, 16)},
		{"f": 48, "ease": -1.6, "at": Vector3(0, -0.05, -0.14), "neck": Vector3(-24, -14, 0), "head": Vector3(6, -6, -12)},
		{"f": 67, "at": Vector3.ZERO, "body": Vector3.ZERO, "neck": Vector3.ZERO, "head": Vector3.ZERO, "tail": Vector3.ZERO},
	], [0.0, 0.0, 0.7])
	_sound([25], "sfx_lau_lang_can.wav")
	_beast_attack("atk_lau_lang_vo", _pounce(42, 103))
	_sound([38], "sfx_lau_lang_vo.wav")
	_beast_attack("atk_lau_lang_lien_vo", _pounce(42, 53))
	_sound([38], "sfx_lau_lang_vo.wav")
	_beast_attack("atk_lau_lang_lien_vo_2", _pounce(34, 103))
	_sound([30], "sfx_lau_lang_vo.wav")


## Cú vồ: rạp xuống lấy đà, rời đất ba khung trước khi trúng, đáp xuống rồi trượt một đoạn mới đứng lên.
func _pounce(hit: int, end: int) -> Array[Dictionary]:
	var keys: Array[Dictionary] = [
		{"f": 0, "ease": 0.5, "at": Vector3(0, -0.06, 0.02), "neck": Vector3(6, 0, 0), "grip": 1.0, "front": Vector3.ZERO, "hind": Vector3.ZERO},
		{"f": hit - 20, "ease": 0.8, "at": Vector3(0, -0.27, 0.16), "body": Vector3(-7, 0, 0), "neck": Vector3(4, 0, 0), "head": Vector3(6, 0, 0), "jaw": Vector3(-10, 0, 0), "tail": Vector3(14, 20, 0)},
		{"f": hit - 12, "ease": 0.8, "tail": Vector3(10, -22, 0)},
		{"f": hit - 4, "ease": 0.5, "at": Vector3(0, -0.31, 0.22), "body": Vector3(-4, 0, 0), "tail": Vector3(6, 0, 0), "grip": 1.0},
		{"f": hit - 2, "ease": 0.6, "at": Vector3(0, -0.02, 0.02), "body": Vector3(26, 0, 0), "grip": 0.0, "front": Vector3(0, 0.14, -0.3), "hind": Vector3(0, 0.02, 0.24), "jaw": Vector3(-26, 0, 0), "tail": Vector3(-10, 0, 0)},
		{"f": hit + 4, "ease": 1.5, "at": Vector3(0, 0.34, -0.04), "body": Vector3(6, 0, 0), "neck": Vector3(-8, 0, 0), "head": Vector3(10, 0, 0), "front": Vector3(0, 0.3, -0.46), "hind": Vector3(0, 0.14, 0.44), "jaw": Vector3(-40, 0, 0)},
		{"f": hit + 10, "ease": 0.5, "at": Vector3(0, -0.06, 0.0), "body": Vector3(-16, 0, 0), "neck": Vector3(-14, 0, 0), "front": Vector3(0, 0.06, -0.2), "hind": Vector3(0, 0.16, 0.12), "jaw": Vector3(-8, 0, 0), "grip": 0.0},
	]
	if end - hit < 20:
		keys.append({"f": end, "at": Vector3(0, -0.22, 0.06), "body": Vector3(-7, 0, 0), "neck": Vector3(0, 0, 0), "front": Vector3.ZERO, "hind": Vector3.ZERO, "grip": 1.0})
		return keys
	keys.append_array([
		{"f": hit + 13, "ease": 0.5, "at": Vector3(0, -0.24, 0.0), "body": Vector3(-8, 0, 0), "front": Vector3.ZERO, "hind": Vector3.ZERO, "grip": 1.0},
		{"f": hit + 24, "ease": -1.8, "at": Vector3(0, -0.28, 0.08), "body": Vector3(-5, 0, 0), "neck": Vector3(-24, 0, 0), "head": Vector3(6, 0, 0), "jaw": Vector3(-14, 0, 0), "tail": Vector3(20, 0, 0)},
		{"f": end, "at": Vector3.ZERO, "body": Vector3.ZERO, "neck": Vector3.ZERO, "head": Vector3.ZERO, "jaw": Vector3.ZERO, "tail": Vector3.ZERO},
	] as Array[Dictionary])
	return keys


# --- Độc Thiềm ---


func _toad_common() -> void:
	_common("hurt", 20, [
		{"f": 0, "ease": 0.5, "at": Vector3(0, -0.06, 0.04)},
		{"f": 5, "ease": 0.6, "at": Vector3(0, -0.13, 0.12), "body": Vector3(12, -8, 8), "head": Vector3(10, 8, 0), "jaw": Vector3(-20, 0, 0)},
		{"f": 20, "at": Vector3.ZERO, "body": Vector3.ZERO, "head": Vector3.ZERO, "jaw": Vector3.ZERO},
	])
	_common("stagger", STAGGER_F, [
		{"f": 0, "ease": -1.6, "at": Vector3(-0.03, -0.17, 0), "body": Vector3(-10, 0, -7), "head": Vector3(-8, 6, 0), "jaw": Vector3(-22, 0, 0)},
		{"f": 40, "ease": -1.6, "at": Vector3(0.03, -0.14, 0), "body": Vector3(-7, 0, 7), "head": Vector3(-6, -6, 0), "jaw": Vector3(-14, 0, 0)},
		{"f": STAGGER_F, "at": Vector3(-0.03, -0.17, 0), "body": Vector3(-10, 0, -7), "head": Vector3(-8, 6, 0), "jaw": Vector3(-22, 0, 0)},
	], true)
	_common("executed", EXECUTED_F, [
		{"f": 0, "ease": 0.5, "at": Vector3(0, -0.14, 0), "body": Vector3(-8, 0, 0)},
		{"f": 10, "ease": 0.4, "at": Vector3(0, -0.02, 0.14), "body": Vector3(16, 0, 0), "head": Vector3(14, 0, 0), "jaw": Vector3(-36, 0, 0)},
		{"f": PULL_OUT_F, "ease": 0.5, "at": Vector3(0, -0.06, 0.12), "body": Vector3(12, 0, 0), "jaw": Vector3(-26, 0, 0)},
		{"f": PULL_OUT_F + 9, "ease": 0.6, "at": Vector3(0, -0.12, 0.2), "body": Vector3(4, 0, 9)},
		{"f": EXECUTED_F, "at": Vector3(-0.03, -0.17, 0), "body": Vector3(-10, 0, -7), "head": Vector3(-8, 6, 0), "jaw": Vector3(-22, 0, 0)},
	])
	# Lật ngửa bụng, bốn chân chổng lên rồi duỗi ra
	_common("dead", 48, [
		{"f": 0, "ease": 0.6, "at": Vector3(0, 0, 0.06), "body": Vector3(10, 0, 8), "jaw": Vector3(-30, 0, 0)},
		{"f": 6, "ease": 0.7, "at": Vector3(0, 0.16, 0.1), "body": Vector3(14, 0, 50), "grip": 0.0, "front": Vector3(0, 0.1, 0), "hind": Vector3(0, 0.1, 0.1)},
		{"f": 20, "ease": 0.4, "at": Vector3(0.05, -0.12, 0.06), "body": Vector3(0, 10, 176), "front": Vector3(0, 0.05, -0.1), "hind": Vector3(0, -0.02, 0.2), "head": Vector3(8, 0, 0)},
		{"f": 27, "ease": 0.7, "at": Vector3(0.05, -0.07, 0.06), "body": Vector3(0, 10, 190)},
		{"f": 48, "at": Vector3(0.05, -0.13, 0.06), "body": Vector3(0, 10, 180), "front": Vector3(0.1, 0.16, -0.05), "hind": Vector3(0.1, 0.16, 0.22), "jaw": Vector3(-18, 0, 0)},
	])
	_sound([1], "sfx_doc_thiem_chet.wav")


func _toad_attacks() -> void:
	_beast_attack("atk_doc_thiem_phun", [
		{"f": 0, "ease": 0.7, "throat": 0.0},
		{"f": 18, "ease": 0.8, "at": Vector3(0, -0.04, 0.08), "body": Vector3(9, 0, 0), "head": Vector3(8, 0, 0), "throat": 0.55},
		{"f": 42, "ease": 1.6, "at": Vector3(0, -0.07, 0.15), "body": Vector3(16, 0, 0), "head": Vector3(14, 0, 0), "throat": 1.0},
		{"f": 47, "at": Vector3(0, 0.0, -0.02), "body": Vector3(4, 0, 0), "head": Vector3(4, 0, 0), "jaw": Vector3(-30, 0, 0), "throat": 0.6},
		{"f": 50, "ease": 0.5, "at": Vector3(0, -0.02, -0.14), "body": Vector3(-6, 0, 0), "head": Vector3(-4, 0, 0), "jaw": Vector3(-40, 0, 0), "throat": 0.0},
		{"f": 62, "ease": -1.6, "at": Vector3(0, -0.06, -0.08), "jaw": Vector3(-20, 0, 0)},
		{"f": 90, "at": Vector3.ZERO, "body": Vector3.ZERO, "head": Vector3.ZERO, "jaw": Vector3.ZERO},
	])
	_sound([6], "sfx_doc_thiem_phong.wav")
	_sound([47], "sfx_doc_thiem_phun.wav")
	_beast_attack("atk_doc_thiem_luoi", [
		{"f": 0, "ease": 0.7, "tongue": 0.0},
		{"f": 18, "ease": 1.0, "at": Vector3(0, -0.08, 0.14), "body": Vector3(6, 0, 0), "head": Vector3(8, 0, 0), "jaw": Vector3(-14, 0, 0)},
		{"f": 27, "ease": 1.8, "at": Vector3(0, -0.1, 0.18), "jaw": Vector3(-24, 0, 0), "tongue": 0.0},
		{"f": 30, "at": Vector3(0, -0.02, -0.1), "body": Vector3(-4, 0, 0), "head": Vector3(0, 0, 0), "jaw": Vector3(-36, 0, 0), "tongue": 1.5},
		{"f": 32, "tongue": 2.55},
		{"f": 37, "ease": 0.6, "tongue": 2.5},
		{"f": 46, "ease": 0.6, "at": Vector3(0, -0.05, -0.04), "jaw": Vector3(-18, 0, 0), "tongue": 0.0},
		{"f": 54, "ease": -1.6, "jaw": Vector3(0, 0, 0), "head": Vector3(-6, 0, 0)},
		{"f": 80, "at": Vector3.ZERO, "body": Vector3.ZERO, "head": Vector3.ZERO},
	])
	_sound([27], "sfx_doc_thiem_luoi.wav")
	# Nổ Độc: cả người phồng lên, run bần bật, rồi xẹp xuống
	var attack := _beast_attack("atk_doc_thiem_no_doc", [
		{"f": 0, "ease": 0.6, "throat": 0.0},
		{"f": 22, "ease": 0.8, "at": Vector3(0, -0.12, 0.02), "body": Vector3(-4, 0, 0), "head": Vector3(-6, 0, 0), "throat": 0.35},
		{"f": 40, "at": Vector3(0, 0.1, 0.02), "body": Vector3(4, 0, 4), "head": Vector3(6, 0, 0), "throat": 0.8},
		{"f": 46, "body": Vector3(4, 0, -4), "throat": 0.9},
		{"f": 52, "body": Vector3(4, 0, 5), "throat": 1.0},
		{"f": 58, "at": Vector3(0, 0.15, 0.02), "body": Vector3(5, 0, -5), "throat": 1.1},
		{"f": 64, "at": Vector3(0, 0.19, 0.02), "body": Vector3(6, 0, 3), "throat": 1.2},
		{"f": 68, "ease": 0.5, "at": Vector3(0, -0.2, 0), "body": Vector3(-8, 0, 0), "head": Vector3(-4, 0, 0), "jaw": Vector3(-40, 0, 0), "throat": 0.0},
		{"f": 88, "ease": -1.8, "at": Vector3(0, -0.18, 0), "body": Vector3(-10, 0, 3), "jaw": Vector3(-24, 0, 0)},
		{"f": 140, "at": Vector3.ZERO, "body": Vector3.ZERO, "head": Vector3.ZERO, "jaw": Vector3.ZERO},
	])
	_sound([14], "sfx_doc_thiem_phong.wav")
	_sound([attack.startup_f - 1], "sfx_doc_thiem_no.wav")


# --- Thủy Mãng ---


func _python_common() -> void:
	_common("hurt", 20, [
		{"f": 0, "ease": 0.5, "low": Vector3(8, 0, 0)},
		{"f": 5, "ease": 0.6, "at": Vector3(0, 0, 0.08), "low": Vector3(18, -12, 0), "mid": Vector3(14, 18, 0), "top": Vector3(-16, 0, 0), "head": Vector3(6, 20, 0), "jaw": Vector3(-26, 0, 0)},
		{"f": 20, "at": Vector3.ZERO, "low": Vector3.ZERO, "mid": Vector3.ZERO, "top": Vector3.ZERO, "head": Vector3.ZERO, "jaw": Vector3.ZERO},
	])
	_common("stagger", STAGGER_F, [
		{"f": 0, "ease": -1.6, "low": Vector3(-26, 12, 0), "mid": Vector3(-20, 14, 0), "top": Vector3(-14, 0, 0), "head": Vector3(18, 0, 14), "jaw": Vector3(-22, 0, 0)},
		{"f": 40, "ease": -1.6, "low": Vector3(-20, -12, 0), "mid": Vector3(-24, -14, 0), "top": Vector3(-12, 0, 0), "head": Vector3(14, 0, -14), "jaw": Vector3(-12, 0, 0)},
		{"f": STAGGER_F, "low": Vector3(-26, 12, 0), "mid": Vector3(-20, 14, 0), "top": Vector3(-14, 0, 0), "head": Vector3(18, 0, 14), "jaw": Vector3(-22, 0, 0)},
	], true)
	_common("executed", EXECUTED_F, [
		{"f": 0, "ease": 0.5, "low": Vector3(-16, 0, 0), "mid": Vector3(-14, 0, 0)},
		{"f": 10, "ease": 0.4, "at": Vector3(0, 0, 0.1), "low": Vector3(12, 0, 0), "mid": Vector3(20, 0, 0), "top": Vector3(18, 0, 0), "head": Vector3(10, 0, 0), "jaw": Vector3(-44, 0, 0)},
		{"f": PULL_OUT_F, "ease": 0.5, "low": Vector3(8, 0, 0), "mid": Vector3(16, 0, 0), "jaw": Vector3(-30, 0, 0)},
		{"f": PULL_OUT_F + 9, "ease": 0.6, "at": Vector3(0, 0, 0.14), "low": Vector3(-4, 14, 0), "mid": Vector3(0, 16, 0), "top": Vector3(-6, 0, 0)},
		{"f": EXECUTED_F, "at": Vector3.ZERO, "low": Vector3(-26, 12, 0), "mid": Vector3(-20, 14, 0), "top": Vector3(-14, 0, 0), "head": Vector3(18, 0, 14), "jaw": Vector3(-22, 0, 0)},
	])
	# Cổ vươn lên lần cuối rồi đổ xuống đất
	_common("dead", 50, [
		{"f": 0, "ease": 0.6, "low": Vector3(10, 0, 0), "jaw": Vector3(-34, 0, 0)},
		{"f": 10, "ease": 1.8, "low": Vector3(16, 10, 0), "mid": Vector3(12, 12, 0), "top": Vector3(4, 0, 0)},
		{"f": 28, "ease": 0.4, "at": Vector3(0, -0.04, 0), "low": Vector3(-56, 14, 0), "mid": Vector3(-16, 18, 0), "top": Vector3(22, 12, 0), "head": Vector3(40, 0, 30)},
		{"f": 35, "ease": 0.6, "low": Vector3(-51, 14, 0)},
		{"f": 50, "low": Vector3(-57, 16, 0), "jaw": Vector3(-20, 0, 0)},
	])
	_sound([1], "sfx_thuy_mang_chet.wav")


func _python_attacks() -> void:
	_beast_attack("atk_thuy_mang_mo", [
		{"f": 0, "ease": 0.6, "low": Vector3(4, 0, 0)},
		{"f": 18, "ease": 0.9, "at": Vector3(0, 0, 0.16), "low": Vector3(26, 0, 0), "mid": Vector3(22, 0, 0), "top": Vector3(-34, 0, 0), "head": Vector3(-14, 0, 0), "jaw": Vector3(-10, 0, 0)},
		{"f": 29, "ease": 2.0, "at": Vector3(0, 0, 0.22), "low": Vector3(31, 0, 0), "mid": Vector3(28, 0, 0), "top": Vector3(-42, 0, 0), "jaw": Vector3(-30, 0, 0)},
		{"f": 33, "at": Vector3(0, 0, -0.34), "low": Vector3(-34, 0, 0), "mid": Vector3(-16, 0, 0), "top": Vector3(18, 0, 0), "head": Vector3(28, 0, 0), "jaw": Vector3(-46, 0, 0)},
		{"f": 37, "ease": 0.5, "at": Vector3(0, 0, -0.38), "low": Vector3(-40, 0, 0), "mid": Vector3(-16, 0, 0), "top": Vector3(20, 0, 0), "head": Vector3(30, 0, 0), "jaw": Vector3(0, 0, 0)},
		{"f": 50, "ease": -1.7, "low": Vector3(-36, 0, 0)},
		{"f": 79, "at": Vector3.ZERO, "low": Vector3.ZERO, "mid": Vector3.ZERO, "top": Vector3.ZERO, "head": Vector3.ZERO},
	], [90.0, 0.0, 0.8])
	_sound([29], "sfx_thuy_mang_mo.wav")
	# Quất đuôi: đuôi cuộn sang phải lấy đà, quét qua trước mặt sang trái rồi vòng ra sau. Cổ ngửa lên nhường chỗ
	_beast_attack("atk_thuy_mang_quat", [
		{"f": 0, "ease": 0.6, "hold": 0.0, "angle": 0.0, "curl": 0.0},
		{"f": 12, "ease": 0.8, "hold": 1.0, "angle": 26.0, "curl": -24.0, "low": Vector3(8, 16, 0), "mid": Vector3(6, 14, 0)},
		{"f": 32, "ease": 1.0, "hold": 1.0, "angle": 84.0, "curl": 46.0, "low": Vector3(14, 30, 0), "mid": Vector3(10, 20, 0), "top": Vector3(-8, 0, 0), "head": Vector3(-6, -44, 0), "jaw": Vector3(-12, 0, 0)},
		{"f": 42, "ease": 1.8, "angle": 76.0, "curl": 30.0, "low": Vector3(16, 34, 0)},
		{"f": 45, "angle": 110.0, "curl": 40.0, "low": Vector3(18, 10, 0), "mid": Vector3(10, 0, 0), "head": Vector3(-6, -10, 0), "jaw": Vector3(-30, 0, 0)},
		{"f": 54, "ease": 0.5, "angle": 300.0, "curl": 50.0, "low": Vector3(14, -30, 0), "mid": Vector3(6, -20, 0), "head": Vector3(-6, 30, 0)},
		{"f": 66, "ease": -1.6, "angle": 336.0, "curl": 6.0, "low": Vector3(4, -20, 0), "jaw": Vector3(-10, 0, 0)},
		{"f": 88, "ease": 1.0, "angle": 360.0, "curl": 0.0, "low": Vector3(0, 0, 0), "mid": Vector3.ZERO, "top": Vector3.ZERO, "head": Vector3.ZERO, "jaw": Vector3.ZERO, "hold": 1.0},
		{"f": 100, "hold": 0.0},
	], [0.0, 0.0, 0.45])
	_sound([41], "sfx_thuy_mang_quat.wav")
	_beast_attack("atk_thuy_mang_han_thuy", [
		{"f": 0, "ease": 0.6, "low": Vector3(4, 0, 0)},
		{"f": 20, "ease": 0.9, "at": Vector3(0, 0, 0.1), "low": Vector3(20, 0, 0), "mid": Vector3(18, 0, 0), "top": Vector3(4, 0, 0), "head": Vector3(10, 0, 0), "jaw": Vector3(-8, 0, 0)},
		{"f": 41, "ease": 1.6, "at": Vector3(0, 0, 0.16), "low": Vector3(26, 0, 0), "mid": Vector3(24, 0, 0), "top": Vector3(2, 0, 0), "head": Vector3(8, 0, 0), "jaw": Vector3(-26, 0, 0)},
		{"f": 47, "ease": 0.6, "at": Vector3(0, 0, -0.14), "low": Vector3(-12, 0, 0), "mid": Vector3(-14, 0, 0), "top": Vector3(4, 0, 0), "head": Vector3(18, 0, 0), "jaw": Vector3(-48, 0, 0)},
		{"f": 58, "ease": -1.6, "jaw": Vector3(-36, 0, 0)},
		{"f": 90, "at": Vector3.ZERO, "low": Vector3.ZERO, "mid": Vector3.ZERO, "top": Vector3.ZERO, "head": Vector3.ZERO, "jaw": Vector3.ZERO},
	])
	_sound([12], "sfx_thuy_mang_khe.tres")
	_sound([45], "sfx_thuy_mang_phun.wav")


# --- Thủy quỷ: khung người, không cầm vũ khí ---


## Đứng còng, hai tay thõng trước gối.
const SLOUCH := {
	"hips": Vector3(0.0, 0.78, 0.02), "twist": 0.0, "lean": 0.0, "spine": Vector3(-32.0, 0.0, 0.0), "look": Vector2(-4.0, 0.0),
	"grip": Vector3(0.24, 0.66, -0.3), "aim": Vector3(0.0, -0.8, -0.6), "edge": Vector3.UP, "free": Vector3(-0.24, 0.66, -0.3),
	"left": Vector3(-0.12, 0.06, -0.06), "right": Vector3(0.12, 0.06, 0.08), "toe_l": 0.0, "toe_r": 0.0}


func _slouch(frame: int, changes := {}) -> Dictionary:
	var key := SLOUCH.duplicate()
	key.merge(changes, true)
	key["f"] = frame
	return key


func _ghoul_attacks() -> void:
	_human_attack("atk_thuy_quy_cao", [
		_slouch(0, {"ease": 0.6}),
		{"f": 18, "ease": 0.9, "hips": Vector3(0.05, 0.74, 0.1), "twist": -26.0, "spine": Vector3(-12.0, -38.0, 0.0), "look": Vector2(-4.0, 0.0),
			"grip": Vector3(0.52, 1.36, 0.1), "aim": Vector3(0.5, 0.8, 0.2), "free": Vector3(-0.2, 0.78, -0.36)},
		{"f": 27, "ease": 1.9, "hips": Vector3(0.06, 0.73, 0.12), "spine": Vector3(-9.0, -42.0, 0.0), "grip": Vector3(0.55, 1.42, 0.14)},
		{"f": 32, "hips": Vector3(0.0, 0.7, -0.08), "twist": 6.0, "spine": Vector3(-34.0, 8.0, 0.0), "grip": Vector3(0.16, 1.0, -0.6), "aim": Vector3(0.0, -0.2, -1.0),
			"right": Vector3(0.14, 0.06, -0.16), "free": Vector3(-0.36, 0.8, 0.0)},
		{"f": 37, "ease": 0.5, "hips": Vector3(-0.03, 0.66, -0.1), "twist": 24.0, "spine": Vector3(-38.0, 34.0, 0.0), "grip": Vector3(-0.3, 0.62, -0.4), "aim": Vector3(-0.7, -0.5, -0.3)},
		{"f": 48, "ease": -1.7},
		_slouch(72),
	], [28.0, 0.0, 0.95])
	_sound([27], "sfx_thuy_quy_cao.tres")
	# Chìm người xuống, hai tay chống đất, rồi cả thân vươn dài lao tới
	_human_attack("atk_thuy_quy_nhao", [
		_slouch(0, {"ease": 0.6}),
		{"f": 24, "ease": 0.8, "hips": Vector3(0.0, 0.46, 0.14), "lean": -8.0, "spine": Vector3(-46.0, 0.0, 0.0), "look": Vector2(6.0, 0.0),
			"grip": Vector3(0.28, 0.24, -0.34), "free": Vector3(-0.28, 0.24, -0.34), "left": Vector3(-0.16, 0.06, 0.0), "right": Vector3(0.16, 0.06, 0.2)},
		{"f": 43, "ease": 1.8, "hips": Vector3(0.0, 0.4, 0.2), "spine": Vector3(-44.0, 0.0, 0.0), "grip": Vector3(0.34, 0.3, -0.12), "free": Vector3(-0.34, 0.3, -0.12)},
		{"f": 48, "hips": Vector3(0.0, 0.66, -0.16), "lean": -22.0, "spine": Vector3(-36.0, 0.0, 0.0), "look": Vector2(4.0, 0.0),
			"grip": Vector3(0.14, 1.02, -0.86), "aim": Vector3(0.0, 0.0, -1.0), "free": Vector3(-0.14, 1.02, -0.86), "left": Vector3(-0.12, 0.1, 0.1), "right": Vector3(0.12, 0.2, 0.42), "toe_r": 0.0},
		{"f": 56, "ease": 0.5, "hips": Vector3(0.0, 0.56, -0.18), "lean": -24.0, "spine": Vector3(-42.0, 0.0, 0.0),
			"grip": Vector3(0.06, 0.7, -0.84), "free": Vector3(-0.06, 0.7, -0.84), "left": Vector3(-0.14, 0.06, -0.24), "right": Vector3(0.14, 0.06, 0.24)},
		{"f": 72, "ease": -1.8, "hips": Vector3(0.0, 0.5, -0.1), "grip": Vector3(0.18, 0.42, -0.6), "free": Vector3(-0.18, 0.42, -0.6)},
		_slouch(110, {"lean": 0.0}),
	], [90.0, 0.0, 0.9])
	_sound([44], "sfx_thuy_quy_nhao.wav")
	# Thổi ba nốt sáo, rồi giang tay thét
	var attack := _human_attack("atk_thuy_quy_sao", [
		_slouch(0, {"ease": 0.6}),
		{"f": 10, "ease": 1.0, "hips": Vector3(0.0, 0.8, 0.0), "spine": Vector3(-14.0, 0.0, 0.0), "look": Vector2(-8.0, 14.0),
			"grip": Vector3(0.24, 1.32, -0.24), "aim": Vector3(-1.0, 0.06, -0.1), "edge": Vector3.UP, "free": Vector3(0.02, 1.3, -0.3)},
		{"f": 32, "ease": -1.5, "spine": Vector3(-10.0, 10.0, 6.0), "look": Vector2(-4.0, 20.0), "grip": Vector3(0.24, 1.35, -0.22), "free": Vector3(0.02, 1.33, -0.28)},
		{"f": 54, "ease": -1.5, "spine": Vector3(-12.0, -10.0, -6.0), "look": Vector2(-4.0, 6.0)},
		{"f": 66, "ease": 1.8, "hips": Vector3(0.0, 0.7, 0.04), "spine": Vector3(-34.0, 0.0, 0.0), "look": Vector2(-14.0, 0.0), "grip": Vector3(0.16, 1.02, -0.3), "aim": Vector3(-0.8, 0.2, -0.5), "free": Vector3(-0.14, 1.02, -0.3)},
		{"f": 73, "ease": 0.5, "hips": Vector3(0.0, 0.86, 0.0), "spine": Vector3(20.0, 0.0, 0.0), "look": Vector2(22.0, 0.0), "grip": Vector3(0.58, 1.36, 0.04), "aim": Vector3(0.8, 0.5, 0.0), "free": Vector3(-0.58, 1.36, 0.04)},
		{"f": 88, "ease": -1.8, "spine": Vector3(15.0, 0.0, 0.0)},
		{"f": 104, "ease": -1.8, "hips": Vector3(0.0, 0.66, 0.04), "spine": Vector3(-46.0, 0.0, 0.0), "look": Vector2(-20.0, 0.0), "grip": Vector3(0.22, 0.5, -0.34), "aim": Vector3(0.0, -0.8, -0.6), "free": Vector3(-0.22, 0.5, -0.34)},
		_slouch(140),
	])
	_sound([4], "sfx_thuy_quy_sao.wav")
	_sound([attack.startup_f - 1], "sfx_thuy_quy_thet.wav")


# --- Thủy tặc tinh anh: Liên Hoàn Đao ---


func _bandit_elite() -> void:
	const GUARD := {"grip": Vector3(0.3, 0.9, -0.2), "free": Vector3(-0.28, 0.95, -0.12), "aim": Vector3(-0.05, 0.2, -0.97)}
	var start := BeastKit.REST.duplicate()
	start.merge(GUARD, true)
	_human_attack("atk_thuy_tac_lien_hoan", [
		start.merged({"f": 0, "ease": 0.6}, true),
		{"f": 18, "ease": 0.9, "hips": Vector3(0.06, 0.76, 0.08), "twist": -40.0, "spine": Vector3(0.0, -46.0, 0.0), "grip": Vector3(0.42, 1.22, 0.16),
			"aim": Vector3(0.65, 0.45, 0.6), "free": Vector3(-0.1, 1.05, -0.34), "left": Vector3(-0.16, 0.06, -0.24), "right": Vector3(0.2, 0.06, 0.26)},
		{"f": 30, "ease": 1.9, "hips": Vector3(0.07, 0.75, 0.1), "spine": Vector3(2.0, -50.0, 0.0), "grip": Vector3(0.44, 1.26, 0.2)},
		{"f": 35, "hips": Vector3(0.0, 0.75, -0.06), "twist": -6.0, "spine": Vector3(-14.0, -10.0, 0.0), "grip": Vector3(0.24, 1.08, -0.44), "aim": Vector3(0.5, 0.0, -0.86), "left": Vector3(-0.15, 0.06, -0.34)},
		{"f": 40, "hips": Vector3(-0.03, 0.74, -0.1), "twist": 26.0, "spine": Vector3(-14.0, 34.0, 0.0), "grip": Vector3(-0.2, 0.98, -0.36), "aim": Vector3(-0.9, -0.1, -0.3), "free": Vector3(-0.4, 1.0, 0.1)},
	], [10.0, 2.0, 1.1])
	_sound([30], "sfx_dich_vung.tres")
	_human_attack("atk_thuy_tac_lien_hoan_2", [
		start.merged({"f": 0, "ease": 0.6, "hips": Vector3(-0.03, 0.74, -0.1), "twist": 26.0, "spine": Vector3(-14.0, 34.0, 0.0), "grip": Vector3(-0.2, 0.98, -0.36),
			"aim": Vector3(-0.9, -0.1, -0.3), "free": Vector3(-0.4, 1.0, 0.1), "left": Vector3(-0.15, 0.06, -0.34), "right": Vector3(0.2, 0.06, 0.26)}, true),
		{"f": 14, "ease": 0.9, "hips": Vector3(-0.06, 0.75, 0.0), "twist": 42.0, "spine": Vector3(-4.0, 46.0, 0.0), "grip": Vector3(-0.28, 1.18, -0.14), "aim": Vector3(-0.7, 0.35, 0.6)},
		{"f": 24, "ease": 1.9, "spine": Vector3(-2.0, 50.0, 0.0), "grip": Vector3(-0.3, 1.2, -0.1)},
		{"f": 29, "hips": Vector3(0.0, 0.74, -0.08), "twist": 8.0, "spine": Vector3(-14.0, 8.0, 0.0), "grip": Vector3(0.06, 1.08, -0.5), "aim": Vector3(-0.4, 0.0, -0.9), "right": Vector3(0.18, 0.06, -0.14), "toe_r": -10.0},
		{"f": 34, "ease": 0.5, "hips": Vector3(0.03, 0.72, -0.12), "twist": -28.0, "spine": Vector3(-12.0, -34.0, 0.0), "grip": Vector3(0.44, 1.02, -0.28), "aim": Vector3(0.88, -0.05, -0.4), "free": Vector3(-0.34, 1.05, -0.2)},
		{"f": 50, "ease": -1.7, "spine": Vector3(-14.0, -38.0, 0.0), "grip": Vector3(0.46, 0.96, -0.14), "aim": Vector3(0.9, -0.1, 0.1)},
		start.merged({"f": 82}, true),
	], [188.0, 2.0, 1.1])
	_sound([24], "sfx_dich_vung.tres")


# --- Chấp Pháp Sứ: Tam Liên Tiễn ---


## Như phát bắn thường nhưng cung lật nằm ngang: thấy cung nằm là biết ba mũi xòe quạt.
func _archer_elite() -> void:
	const ELBOW := ^"Model/Hips/Spine/ShoulderL/ElbowL"
	## Thời điểm → cung đã lật được bao nhiêu phần
	const TURNS: Dictionary[float, float] = {0.0: 0.0, 0.16: 1.0, 0.95: 1.0, 1.25: 0.0}
	var common := load(FOLDER + "linh_chap_phap/linh_chap_phap_animations.tres") as AnimationLibrary
	var animation := common.get_animation(&"shoot").duplicate(true) as Animation
	var track := animation.find_track(ELBOW, Animation.TYPE_ROTATION_3D)
	var turn := Curve.new()
	turn.max_domain = animation.length
	for time: float in TURNS:
		turn.add_point(Vector2(minf(time, animation.length), TURNS[time]))
	# Thêm khóa ở mốc lật, rồi xoay cẳng tay quanh trục dọc của nó
	for time: float in TURNS:
		if animation.track_find_key(track, time, Animation.FIND_MODE_APPROX) < 0 and time < animation.length:
			animation.rotation_track_insert_key(track, time, animation.rotation_track_interpolate(track, time))
	for i: int in animation.track_get_key_count(track):
		var time := animation.track_get_key_time(track, i)
		var bent: Quaternion = animation.track_get_key_value(track, i)
		animation.track_set_key_value(track, i, bent * Quaternion(Vector3.UP, PI / 2.0 * turn.sample(time)))
	_library.add_animation(&"tam_tien", animation)
