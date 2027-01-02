extends "res://tools/art/move_kit.gd"
## Dựng động tác cho mô hình thú: BeastModel và SerpentModel. Mỗi tư thế ghi góc từng khớp so với dáng nghỉ, tính
## bằng độ, và chỗ của thân tính bằng mét; mục không ghi thì lấy của tư thế trước. Chân do BeastModel tự đặt: động
## tác chỉ nói chân bám đất (grip 1) hay theo thân (grip 0), và duỗi về đâu (front, hind).

const PARTS: Dictionary[String, NodePath] = {
	"neck": ^"Model/Body/Neck", "head": ^"Model/Body/Neck/Head", "jaw": ^"Model/Body/Neck/Head/Jaw", "tail": ^"Model/Body/Tail",
}
const SERPENT_PARTS: Dictionary[String, NodePath] = {
	"low": ^"Model/Body/Neck1", "mid": ^"Model/Body/Neck1/Neck2", "top": ^"Model/Body/Neck1/Neck2/Neck3",
	"head": ^"Model/Body/Neck1/Neck2/Neck3/Head", "jaw": ^"Model/Body/Neck1/Neck2/Neck3/Head/Jaw",
}
const BODY := ^"Model/Body"
## Thuộc tính của mô hình mà động tác khóa: tên trong tư thế → thuộc tính. Khung 0 luôn là giá trị lúc thường, vì
## động tác bị cắt ngang thì ActionPlayer trả về khung 0.
const BEAST_PROPS: Dictionary[String, StringName] = {
	"grip": &"grip", "front": &"front_reach", "hind": &"hind_reach", "throat": &"throat", "tongue": &"tongue"}
const SERPENT_PROPS: Dictionary[String, StringName] = {"hold": &"tail_hold", "angle": &"tail_angle", "curl": &"tail_curl"}
const NORMAL := {
	"grip": 1.0, "front": Vector3.ZERO, "hind": Vector3.ZERO, "throat": 0.0, "tongue": 0.0, "hold": 0.0, "angle": 0.0, "curl": 0.0}

var _parts: Dictionary[String, NodePath] = {}
var _props: Dictionary[String, StringName] = {}
# Khớp → dáng nghỉ trong cảnh của mô hình
var _rests: Dictionary[NodePath, Transform3D] = {}
var _used: Dictionary[String, bool] = {}


## Đọc dáng nghỉ từ cảnh mô hình; các động tác dựng sau đó là của con này.
func use_model(path: String) -> void:
	var model := (load(path) as PackedScene).instantiate() as ActorModel
	_parts = SERPENT_PARTS if model is SerpentModel else PARTS
	_props = SERPENT_PROPS if model is SerpentModel else BEAST_PROPS
	_rests.clear()
	for joint: NodePath in [BODY] + _parts.values():
		_rests[joint] = (model.get_node(NodePath(String(joint).trim_prefix("Model/"))) as Node3D).transform
	model.free()


## keys: các tư thế, mỗi cái có "f" là khung, "ease" là độ cong từ nó tới tư thế kế. "body": thân xoay (chúc, ngang,
## nghiêng), "at": thân dời đi; tên trong PARTS, SERPENT_PARTS: khớp đó xoay; tên trong *_PROPS: thuộc tính.
func build_beast(length_f: int, keys: Array[Dictionary]) -> Animation:
	_animation = Animation.new()
	_animation.length = length_f / FPS
	_tracks.clear()
	_used.clear()
	var last := NORMAL.duplicate()
	for part: String in ["body", "at"] + _parts.keys():
		last[part] = Vector3.ZERO
	var poses: Array[Dictionary] = []
	for key: Dictionary in keys:
		for name: String in key:
			_used[name] = true
		last = last.duplicate()
		last["ease"] = 1.0
		last.merge(key, true)
		poses.append(last)
	for name: String in _props:
		if _used.has(name):
			assert(poses[0][name] == NORMAL[name], "Khung 0 phải để %s như lúc thường" % name)
	for i: int in poses.size() - 1:
		var from: int = poses[i]["f"]
		var to: int = poses[i + 1]["f"]
		for frame: int in range(from, to, SAMPLE_F):
			_insert_beast(frame, poses[i], poses[i + 1], ease(float(frame - from) / (to - from), poses[i]["ease"]))
	_insert_beast(poses[-1]["f"], poses[-1], poses[-1], 0.0)
	return _animation


func _insert_beast(frame: int, from: Dictionary, to: Dictionary, part: float) -> void:
	var at: Vector3 = (from["at"] as Vector3).lerp(to["at"], part)
	var track := _track(NodePath("%s:position" % BODY), Animation.TYPE_POSITION_3D, BODY)
	_animation.position_track_insert_key(track, frame / FPS, _rests[BODY].origin + at)
	_turn(frame, BODY, (from["body"] as Vector3).lerp(to["body"], part))
	for name: String in _parts:
		_turn(frame, _parts[name], (from[name] as Vector3).lerp(to[name], part))
	for name: String in _props:
		if not _used.has(name):
			continue
		var path := NodePath("Model:%s" % _props[name])
		var value_track := _track(path, Animation.TYPE_VALUE, path)
		_animation.track_insert_key(value_track, frame / FPS, lerp(from[name], to[name], part))


## Xoay thêm so với dáng nghỉ: dương X là ngẩng lên, dương Y là quay sang trái, dương Z là nghiêng sang trái.
func _turn(frame: int, joint: NodePath, degrees: Vector3) -> void:
	_rotation(frame, joint, _rests[joint].basis * _euler(degrees))
