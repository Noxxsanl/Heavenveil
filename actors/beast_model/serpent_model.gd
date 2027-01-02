class_name SerpentModel
extends ActorModel
## Mô hình rắn: phần cổ ngóc lên là khớp để động tác đánh khóa, phần thân là một chuỗi đốt kéo lê theo sau.
## Đốt nào cũng đi đúng vệt của đốt trước, độ uốn lượn gắn với quãng đường đã trườn chứ không theo thời gian,
## nên thân không trượt ngang và đứng yên thì nằm yên. Đòn quất đuôi khóa tail_hold, tail_angle, tail_curl.
## Cảnh của mô hình dựng bằng tools/art/build_beasts.gd; các đốt tên Seg1, Seg2… tính từ cổ xuống đuôi.

## Đốt này lệch hướng so với đốt trước nhiều nhất chừng này độ, để lùi lại hay quay gấp thì thân không gập đôi.
const MAX_BEND_DEG := 42.0
## Thân vừa dời xa hơn chừng này mét trong một nhịp thì xếp lại cả chuỗi.
const TELEPORT := 1.0
const BODY_SHAPE_STEP := 3
## Cổ lao ra trước thì chừng này đốt đầu giãn theo, để cổ không rời khỏi thân.
const STRETCH_SEGMENTS := 7
## Trườn được chừng này mét thì kêu một tiếng.
const RUSTLE_DISTANCE := 1.1

@export_range(0.5, 12.0, 0.1, "suffix:m/s") var run_speed := 3.8
@export_range(0.05, 1.0, 0.01, "suffix:m") var segment_length := 0.27
## Hình va chạm của Hurtbox đi theo thân, để chém vào khúc thân cũng trúng: cứ BODY_SHAPE_STEP đốt một hình.
@export var body_shapes: Array[CollisionShape3D] = []

@export_group("Uốn lượn")
@export_range(0.0, 1.0, 0.01, "suffix:m") var wave_width := 0.17
@export_range(0.3, 6.0, 0.05, "suffix:m") var wave_length := 1.7
@export_group("Dáng cổ")
@export_range(0.05, 2.0, 0.05, "suffix:Hz") var breath_rate := 0.35
## Cổ ngả ra trước và hạ thấp khi trườn đủ tốc độ.
@export_range(0.0, 60.0, 0.5, "suffix:°") var run_lean_deg := 20.0
@export_range(0.0, 30.0, 0.5, "suffix:°") var sway_deg := 6.0

## 1: cả thân là một chiếc roi do động tác cầm; 0: thân kéo lê theo sau. Khung 0 của động tác phải là 0.
var tail_hold := 0.0
## Roi chỉ về phía này, độ: 0 là thẳng ra sau, 90 là bên phải, 180 là trước mặt, 270 là bên trái.
var tail_angle := 0.0
## Chót đuôi trễ hơn gốc chừng này độ.
var tail_curl := 0.0

var _segments: Array[Node3D] = []
# Chỗ của từng đốt trên mặt đất, trong thế giới, chưa kể uốn lượn
var _spots: Array[Vector3] = []
var _rise: Array[float] = []
var _travel := 0.0
var _rustle_left := RUSTLE_DISTANCE
var _blend := 0.0
var _time := 0.0
var _last_origin := Vector3.INF
var _rest: Array[Transform3D] = []

@onready var _body: Node3D = %Body
@onready var _neck_low: Node3D = %Neck1
@onready var _neck_mid: Node3D = %Neck2
@onready var _neck_top: Node3D = %Neck3
@onready var _head: Node3D = %Head
@onready var _jaw: Node3D = %Jaw


func _ready() -> void:
	super()
	_joints = [_body, _neck_low, _neck_mid, _neck_top, _head, _jaw]
	for joint: Node3D in _joints:
		_rest.append(joint.transform)
	while has_node("%%Seg%d" % (_segments.size() + 1)):
		var segment := get_node("%%Seg%d" % (_segments.size() + 1)) as Node3D
		_segments.append(segment)
		_rise.append(segment.position.y)
	_lay_straight()


## Chỗ đốt thứ i đang hiện ra, trong thế giới.
func segment_position(i: int) -> Vector3:
	return _segments[i].global_position


func segment_count() -> int:
	return _segments.size()


func _advance(local_velocity: Vector3, delta: float) -> void:
	_time += delta
	var speed := Vector2(local_velocity.x, local_velocity.z).length()
	_blend = lerpf(_blend, clampf(speed / run_speed, 0.0, 1.0), 1.0 - exp(-6.0 * delta))
	# Lùi lại thì sóng cũng chạy ngược
	var step := speed * delta * (-1.0 if local_velocity.z > absf(local_velocity.x) else 1.0)
	_travel += step
	_rustle_left -= absf(step)
	if _rustle_left <= 0.0:
		_rustle_left = RUSTLE_DISTANCE
		foot_planted.emit()


func _pose() -> void:
	for i: int in _joints.size():
		_joints[i].transform = _rest[i]
	var breath := sin(_time * TAU * breath_rate)
	# Cổ đưa qua đưa lại: đứng yên thì theo nhịp thở, trườn thì ngược với sóng của thân
	var sway := (
			sin(_time * TAU * breath_rate * 0.6) * (1.0 - _blend)
			+ sin(_travel * TAU / wave_length) * _blend) * deg_to_rad(sway_deg)
	var lean := deg_to_rad(run_lean_deg) * _blend
	_body.rotation.y += sway
	_neck_low.rotation.x += -lean * 0.7 + breath * 0.015
	_neck_mid.rotation.x += -lean * 0.3 + breath * 0.02
	_neck_mid.rotation.y -= sway * 0.9
	_neck_top.rotation.x += lean * 0.5 - breath * 0.02
	_head.rotation.x += lean * 0.5 - breath * 0.015
	_head.rotation.y -= sway * 0.6
	_jaw.rotation.x -= deg_to_rad(3.0) * (1.0 + breath)


## Thân tính sau cùng, khi gốc cổ đã đặt xong.
func _trail(_local_velocity: Vector3, _delta: float) -> void:
	if global_position.distance_to(_last_origin) > TELEPORT:
		_lay_straight()
	_last_origin = global_position
	var length := segment_length * scale.x
	var back := Basis(Vector3.UP, _yaw) * Vector3.BACK
	var ahead := global_position
	var along := back
	var curl := deg_to_rad(tail_curl) / _segments.size()
	# Chỗ của đốt này nếu cả thân là chiếc roi
	var whip := global_position
	for i: int in _segments.size():
		along = _bent(along, _spots[i] - ahead)
		var spot := ahead + along * length
		if tail_hold > 0.0:
			whip += back.rotated(Vector3.UP, deg_to_rad(tail_angle) - curl * (i + 1)) * length
			spot = spot.lerp(whip, tail_hold)
			along = (spot - ahead).normalized()
		_spots[i] = spot
		ahead = spot
	_show_segments(length)


## Đặt các đốt: lệch ngang theo sóng, hướng nối về đốt trước.
func _show_segments(length: float) -> void:
	# Động tác đẩy gốc cổ đi bao xa so với chỗ đứng
	var lunge := to_local(_body.global_position) - to_local((_body.get_parent() as Node3D).to_global(_rest[0].origin))
	lunge.y = 0.0
	var shown: Array[Vector3] = [lunge]
	for i: int in _segments.size():
		var before := _spots[i - 1] if i > 0 else global_position
		var along := (_spots[i] - before).normalized()
		var side := along.cross(Vector3.UP)
		var wave := sin((_travel - (i + 1) * length) * TAU / wave_length) * wave_width * scale.x
		var weight := smoothstep(0.0, 3.0, i + 0.5) * (1.0 - tail_hold)
		var stretch := 1.0 - smoothstep(0.0, STRETCH_SEGMENTS, i + 1.0)
		shown.append(to_local(_spots[i] + side * wave * weight) + lunge * stretch)
	for i: int in _segments.size():
		var at := shown[i + 1]
		at.y = _rise[i]
		var toward := shown[i] - shown[mini(i + 2, shown.size() - 1)]
		toward.y = 0.0
		_segments[i].transform = Transform3D(Basis.looking_at(toward) if toward.length() > 0.01 else Basis.IDENTITY, at)
	for i: int in body_shapes.size():
		body_shapes[i].global_position = _segments[mini((i + 1) * BODY_SHAPE_STEP, _segments.size()) - 1].global_position


## Hướng này, nhưng không lệch khỏi hướng before quá MAX_BEND_DEG.
func _bent(before: Vector3, wanted: Vector3) -> Vector3:
	var flat := Vector3(wanted.x, 0.0, wanted.z)
	if flat.length() < 0.001:
		return before
	var angle := before.signed_angle_to(flat, Vector3.UP)
	var limit := deg_to_rad(MAX_BEND_DEG)
	return before.rotated(Vector3.UP, clampf(angle, -limit, limit))


## Cả thân duỗi thẳng ra sau: lúc vào cảnh, hồi sinh.
func _lay_straight() -> void:
	_spots.clear()
	var back := Basis(Vector3.UP, _yaw) * Vector3.BACK
	for i: int in _segments.size():
		_spots.append(global_position + back * segment_length * scale.x * (i + 1))
