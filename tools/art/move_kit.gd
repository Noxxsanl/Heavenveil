extends RefCounted
## Dựng animation đòn đánh cho mô hình người từ các tư thế: tay cầm ở đâu, vũ khí chỉ hướng nào, chân đặt chỗ
## nào; góc vai, khuỷu, đùi, gối tính ngược ra. Mọi vị trí tính theo người: mét, gốc ở giữa hai bàn chân, mặt
## nhìn -Z, +X là bên phải.

const FPS := 60.0
## Giữa hai tư thế cứ chừng này khung tính lại góc khớp một lần, để hai tay không rời vũ khí khi vung.
const SAMPLE_F := 2
const UPPER_ARM := 0.27
const FOREARM := 0.25
const THIGH := 0.42
const SHIN := 0.4
const SPINE_AT := Vector3(0.0, 0.05, 0.0)
const SHOULDER := Vector3(0.175, 0.37, 0.0)
const THIGH_AT := Vector3(0.085, 0.0, 0.0)
## Khuỷu tay chúc xuống và chếch ra ngoài (bên phải; bên trái thì lật lại).
const ELBOW_HINT := Vector3(0.7, -1.0, 0.35)
const NECK_LIMIT := 75.0
const HIPS := ^"Model/Hips"
const SPINE := ^"Model/Hips/Spine"
const HEAD := ^"Model/Hips/Spine/Neck/Head"
const SHOULDER_L := ^"Model/Hips/Spine/ShoulderL"
const ELBOW_L := ^"Model/Hips/Spine/ShoulderL/ElbowL"
const SHOULDER_R := ^"Model/Hips/Spine/ShoulderR"
const ELBOW_R := ^"Model/Hips/Spine/ShoulderR/ElbowR"
const WRIST_R := ^"Model/Hips/Spine/ShoulderR/ElbowR/WristR"
const THIGH_L := ^"Model/Hips/ThighL"
const KNEE_L := ^"Model/Hips/ThighL/KneeL"
const ANKLE_L := ^"Model/Hips/ThighL/KneeL/AnkleL"
const THIGH_R := ^"Model/Hips/ThighR"
const KNEE_R := ^"Model/Hips/ThighR/KneeR"
const ANKLE_R := ^"Model/Hips/ThighR/KneeR/AnkleR"
const LEGS: Array[NodePath] = [HIPS, THIGH_L, KNEE_L, ANKLE_L, THIGH_R, KNEE_R, ANKLE_R]
const HIT_SHAPE := ^"HitboxPivot/Hitbox/CollisionShape3D:disabled"
const TRAIL := ^"HitboxPivot/SlashTrail"
const ATTACK_STATE := ^"StateMachine/Attack"
const SOUND := ^"ActionSound"

## Một tư thế: các mục không ghi thì lấy của tư thế trước.
## hips: vị trí hông; twist, lean: hông xoay ngang, chúc (độ); spine: thân xoay thêm (chúc, ngang, nghiêng).
## look: đầu (chúc, ngang) so với hướng trước mặt. grip: tay phải; aim: vũ khí chỉ hướng nào; edge: lưng lưỡi.
## off: tay trái nắm cán cách tay phải chừng này mét về phía chuôi (âm là phía mũi); free: tay trái ở chỗ này
## thay vì nắm cán. left, right: cổ chân; toe_l, toe_r: bàn chân xoay (độ). turn: cả người xoay (độ).
const REST := {
	"hips": Vector3(0.0, 0.83, 0.0), "twist": -12.0, "lean": 0.0, "spine": Vector3(-8.0, -14.0, 0.0),
	"look": Vector2(0.0, 0.0), "grip": Vector3(0.24, 0.86, -0.24), "aim": Vector3(-0.05, -0.35, -0.93),
	"edge": Vector3.UP, "off": 0.2, "free": null, "left": Vector3(-0.14, 0.06, -0.14),
	"right": Vector3(0.16, 0.06, 0.18), "toe_l": 0.0, "toe_r": -35.0, "turn": 0.0,
}

var _animation: Animation
var _tracks: Dictionary[NodePath, int] = {}
var _upper_only := false


## Dựng xong một động tác dài length_f khung. keys: các tư thế, mỗi cái có "f" là khung; "ease" là độ cong từ
## nó tới tư thế kế. upper_only: chỉ thân trên, chân vẫn đi được.
func build(length_f: int, keys: Array[Dictionary], upper_only := false) -> Animation:
	_animation = Animation.new()
	_animation.length = length_f / FPS
	_tracks.clear()
	_upper_only = upper_only
	var poses: Array[Dictionary] = []
	var last := REST.duplicate()
	for key: Dictionary in keys:
		last = last.duplicate()
		if not key.has("free") and key.has("off"):
			last["free"] = null
		last["ease"] = 1.0
		last.merge(key, true)
		poses.append(last)
	for i: int in poses.size() - 1:
		var from: int = poses[i]["f"]
		var to: int = poses[i + 1]["f"]
		for frame: int in range(from, to, SAMPLE_F):
			_insert(frame, _between(poses[i], poses[i + 1], ease(float(frame - from) / (to - from), poses[i]["ease"])))
	_insert(poses[-1]["f"], poses[-1])
	return _animation


## Bật tắt vùng chém đúng khung hiệu lực của đòn.
func add_hitbox(attack: AttackData) -> void:
	var track := _animation.add_track(Animation.TYPE_VALUE)
	_animation.track_set_path(track, HIT_SHAPE)
	_animation.value_track_set_update_mode(track, Animation.UPDATE_DISCRETE)
	_animation.track_insert_key(track, 0.0, true)
	_animation.track_insert_key(track, attack.startup_f / FPS, false)
	_animation.track_insert_key(track, (attack.startup_f + attack.active_f) / FPS, true)


## Vệt chém: xem SlashTrail.play().
func add_trail(frames: Array[int], roll: float, pitch: float, height: float) -> void:
	_add_calls(TRAIL, &"play", frames, [roll, pitch, height])


func add_combo_window(frame: int) -> void:
	_add_calls(ATTACK_STATE, &"open_combo_window", [frame], [])


func add_sounds(frames: Array[int], stream: AudioStream) -> void:
	var track := _animation.add_track(Animation.TYPE_AUDIO)
	_animation.track_set_path(track, SOUND)
	for frame: int in frames:
		_animation.audio_track_insert_key(track, frame / FPS, stream)


func _add_calls(path: NodePath, method: StringName, frames: Array[int], args: Array) -> void:
	var track := _animation.add_track(Animation.TYPE_METHOD)
	_animation.track_set_path(track, path)
	for frame: int in frames:
		_animation.track_insert_key(track, frame / FPS, {"method": method, "args": args})


func _between(from: Dictionary, to: Dictionary, part: float) -> Dictionary:
	var pose := {}
	for name: String in REST:
		var a: Variant = from[name]
		var b: Variant = to[name]
		if name == "aim" or name == "edge":
			pose[name] = (a as Vector3).normalized().slerp((b as Vector3).normalized(), part)
		elif name == "free":
			# Một đầu nắm cán, một đầu để tự do: đi thẳng từ chỗ này sang chỗ kia
			if a == null and b == null:
				pose[name] = null
			else:
				pose[name] = (_left_hand(from) as Vector3).lerp(_left_hand(to), part)
		else:
			pose[name] = lerp(a, b, part)
	return pose


func _left_hand(pose: Dictionary) -> Vector3:
	if pose["free"] != null:
		return pose["free"]
	return (pose["grip"] as Vector3) - (pose["aim"] as Vector3).normalized() * (pose["off"] as float)


func _insert(frame: int, pose: Dictionary) -> void:
	var hips_basis := Basis.from_euler(Vector3(deg_to_rad(pose["lean"]), deg_to_rad(pose["twist"]), 0.0))
	var hips := Transform3D(hips_basis, pose["hips"])
	var spine := _euler(pose["spine"])
	var chest := hips * Transform3D(spine, SPINE_AT)
	var turn := Basis(Vector3.UP, deg_to_rad(pose["turn"]))
	if not _upper_only:
		_position(frame, turn * hips.origin)
		_rotation(frame, HIPS, turn * hips.basis)
		_leg(frame, hips, pose["left"], pose["toe_l"], -1.0, [THIGH_L, KNEE_L, ANKLE_L])
		_leg(frame, hips, pose["right"], pose["toe_r"], 1.0, [THIGH_R, KNEE_R, ANKLE_R])
	_rotation(frame, SPINE, spine)
	var look: Vector2 = pose["look"]
	var head := (chest.basis.inverse() * _euler(Vector3(look.x, look.y, 0.0))).get_euler()
	head.y = clampf(head.y, -deg_to_rad(NECK_LIMIT), deg_to_rad(NECK_LIMIT))
	_rotation(frame, HEAD, Basis.from_euler(head))
	var aim := (pose["aim"] as Vector3).normalized()
	var edge: Vector3 = pose["edge"]
	if absf(aim.dot(edge.normalized())) > 0.98:
		edge = Vector3.BACK if aim.y > 0.0 else Vector3.FORWARD
	var forearm := _arm(frame, chest, pose["grip"], 1.0, [SHOULDER_R, ELBOW_R])
	_rotation(frame, WRIST_R, forearm.inverse() * Basis.looking_at(aim, edge))
	_arm(frame, chest, _left_hand(pose), -1.0, [SHOULDER_L, ELBOW_L])


## Đặt bàn tay vào chỗ này; với không tới thì duỗi thẳng về phía đó. Trả về hướng của cẳng tay.
func _arm(frame: int, chest: Transform3D, hand: Vector3, side: float, joints: Array[NodePath]) -> Basis:
	var root := chest * Vector3(SHOULDER.x * side, SHOULDER.y, SHOULDER.z)
	var hint := chest.basis * Vector3(ELBOW_HINT.x * side, ELBOW_HINT.y, ELBOW_HINT.z)
	var bent := _two_bones(root, hand, UPPER_ARM, FOREARM, hint, -1.0)
	_rotation(frame, joints[0], chest.basis.inverse() * bent[0])
	var elbow := Basis(Vector3.RIGHT, bent[1])
	_rotation(frame, joints[1], elbow)
	return (bent[0] as Basis) * elbow


func _leg(frame: int, hips: Transform3D, ankle: Vector3, toe: float, side: float, joints: Array[NodePath]) -> void:
	var foot := Basis(Vector3.UP, deg_to_rad(toe))
	var root := hips * Vector3(THIGH_AT.x * side, THIGH_AT.y, THIGH_AT.z)
	var bent := _two_bones(root, ankle, THIGH, SHIN, foot * Vector3.FORWARD, 1.0)
	_rotation(frame, joints[0], hips.basis.inverse() * bent[0])
	var knee := Basis(Vector3.RIGHT, -(bent[1] as float))
	_rotation(frame, joints[1], knee)
	_rotation(frame, joints[2], ((bent[0] as Basis) * knee).inverse() * foot)


## Hai đoạn xương nối nhau từ root tới target, khớp giữa chỉ xoay quanh trục X. Trả về [hướng đoạn trên, góc
## gập]. bend_z: đoạn dưới gập về phía -Z (tay) hay +Z (chân) của đoạn trên.
func _two_bones(
		root: Vector3, target: Vector3, upper: float, lower: float, hint: Vector3, bend_z: float
) -> Array:
	var offset := target - root
	var distance := clampf(offset.length(), absf(upper - lower) + 0.02, upper + lower - 0.002)
	var line := offset.normalized()
	var out := (hint - line * hint.dot(line)).normalized()
	var along := (upper * upper + distance * distance - lower * lower) / (2.0 * distance)
	var joint := line * along + out * sqrt(maxf(upper * upper - along * along, 0.0))
	var first := joint.normalized()
	var second := (line * distance - joint).normalized()
	var y := -first
	var z := ((second - first * second.dot(first)) * bend_z).normalized()
	var angle := acos(clampf(first.dot(second), -1.0, 1.0))
	return [Basis(y.cross(z), y, z), angle]


func _euler(degrees: Vector3) -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(degrees.x), deg_to_rad(degrees.y), deg_to_rad(degrees.z)))


func _position(frame: int, at: Vector3) -> void:
	var track := _track(NodePath("%s:position" % HIPS), Animation.TYPE_POSITION_3D, HIPS)
	_animation.position_track_insert_key(track, frame / FPS, at)


func _rotation(frame: int, joint: NodePath, basis: Basis) -> void:
	_animation.rotation_track_insert_key(
			_track(joint, Animation.TYPE_ROTATION_3D, joint), frame / FPS,
			basis.orthonormalized().get_rotation_quaternion())


func _track(key: NodePath, type: Animation.TrackType, path: NodePath) -> int:
	if not _tracks.has(key):
		_tracks[key] = _animation.add_track(type)
		_animation.track_set_path(_tracks[key], path)
	return _tracks[key]
