class_name BeastModel
extends ActorModel
## Mô hình thú đi bằng bốn chân: sói, cóc. Bàn chân đang chạm đất thì khóa vào đúng một chỗ trên mặt đất,
## góc đùi, góc gối tính ngược ra từ chỗ đó, nên chân không trượt ở mọi tốc độ. Tới lượt thì chân nhấc lên
## và đặt xuống nơi thân sắp tới. Cảnh của mô hình dựng bằng tools/art/build_beasts.gd; thân, cổ, đầu, hàm,
## đuôi là khớp để động tác đánh khóa, còn chân thì động tác chỉ điều khiển qua grip, front_reach, hind_reach.

## TROT: đi thì hai chân chéo nhau bước cùng lúc, chạy thì hai chân trước rồi hai chân sau. HOP: nhảy cóc.
enum Gait { TROT, HOP }

const LEGS: Array[String] = ["FL", "FR", "HL", "HR"]
## Mỗi chân lệch nhau bao nhiêu phần của chu kỳ bước, theo thứ tự của LEGS.
const WALK_OFFSETS: Array[float] = [0.0, 0.5, 0.5, 0.0]
const RUN_OFFSETS: Array[float] = [0.0, 0.12, 0.5, 0.62]
const HOP_OFFSETS: Array[float] = [-0.07, -0.07, 0.0, 0.0]
## Chậm hơn chừng này m/giây thì coi như đứng; đứng mà chân lệch chỗ nghỉ quá chừng này mét thì nhấc đặt lại.
const MOVING_SPEED := 0.25
const SETTLE_DISTANCE := 0.1
const SETTLE_TIME := 0.18
## Một bước lâu nhất, nhanh nhất chừng này giây, để lúc đi rất chậm hay lao rất nhanh chân vẫn nhìn thấy.
const SWING_TIME_MAX := 0.3
const SWING_TIME_MIN := 0.09
## Chân duỗi quá chừng này phần chiều dài thì phải bước, dù chưa tới lượt: đang bị đẩy lùi, đang xoay.
const REACH_LIMIT := 0.97
## Thân vừa dời xa hơn chừng này mét trong một nhịp (vào cảnh, dịch chuyển) thì đặt lại cả bốn chân.
const TELEPORT := 1.0
## Chân rời đất theo thân, hoặc bám lại mặt đất, trong chừng này giây.
const GRIP_TIME := 0.07

@export var gait := Gait.TROT
## Tốc độ mà dáng chạy hiện đủ.
@export_range(0.5, 12.0, 0.1, "suffix:m/s") var run_speed := 5.0

@export_group("Bước chân")
## Quãng đường một chu kỳ bước lúc đi chậm và lúc chạy.
@export_range(0.2, 5.0, 0.05, "suffix:m") var walk_stride := 0.9
@export_range(0.2, 5.0, 0.05, "suffix:m") var run_stride := 1.8
## Phần của chu kỳ mà một chân chạm đất, lúc đi chậm và lúc chạy.
@export_range(0.1, 0.9, 0.01) var walk_stance := 0.62
@export_range(0.1, 0.9, 0.01) var run_stance := 0.36
@export_range(0.0, 0.8, 0.01, "suffix:m") var foot_lift := 0.16
## Gối gập về phía này, theo trục của mô hình (bên trái lật lại trục X).
@export var front_bend := Vector3(0.0, 0.0, 1.0)
@export var hind_bend := Vector3(0.0, 0.0, 1.0)

@export_group("Dáng thân")
## Nhún theo bước; với HOP là độ cao của cú nhảy.
@export_range(0.0, 1.0, 0.01, "suffix:m") var bob_height := 0.05
## Thân chúc lên chúc xuống theo bước chạy.
@export_range(0.0, 45.0, 0.5, "suffix:°") var gallop_deg := 7.0
@export_range(0.0, 30.0, 0.5, "suffix:°") var bank_deg := 7.0
@export_range(0.05, 2.0, 0.05, "suffix:Hz") var breath_rate := 0.45
@export_range(0.0, 40.0, 0.5, "suffix:°") var idle_look_deg := 14.0
## Cổ vươn ra trước khi chạy đủ tốc độ.
@export_range(-60.0, 60.0, 0.5, "suffix:°") var run_neck_deg := 14.0
@export_range(0.0, 60.0, 0.5, "suffix:°") var tail_wag_deg := 9.0

## 1: chân bám đất; 0: chân theo thân (vồ, nhảy, chết). Động tác đánh khóa ba thuộc tính này, khung 0 luôn
## phải là 1 và hai số không, vì động tác bị cắt ngang thì ActionPlayer trả về khung 0.
var grip := 1.0
## Hai chân trước, hai chân sau dời khỏi chỗ nghỉ chừng này mét khi theo thân, theo trục của thân.
var front_reach := Vector3.ZERO
var hind_reach := Vector3.ZERO
## Họng phình ra: 0 là thường, 1 là phồng hết cỡ. Chỉ có tác dụng khi mô hình có khớp Throat.
var throat := 0.0
## Lưỡi phóng ra dài chừng này mét. Chỉ có tác dụng khi mô hình có khớp Tongue, TongueTip.
var tongue := 0.0

var _feet: Array[Foot] = []
# Vị trí trong chu kỳ bước, 0..1
var _phase := 0.0
var _phase_before := 0.0
# 0: dáng đứng, 1: dáng chạy
var _blend := 0.0
var _time := 0.0
var _bank := 0.0
var _grip := 1.0
var _last_origin := Vector3.INF
var _body_rest := Transform3D.IDENTITY
var _neck_rest := Vector3.ZERO
var _head_rest := Vector3.ZERO
var _tail_rest := Vector3.ZERO
var _throat_rest := Vector3.ONE
var _tail_swing := Swing.new()

@onready var _body: Node3D = %Body
@onready var _neck: Node3D = %Neck
@onready var _head: Node3D = %Head
@onready var _jaw: Node3D = %Jaw
@onready var _tail: Node3D = %Tail
@onready var _throat := get_node_or_null(^"%Throat") as Node3D
@onready var _tongue := get_node_or_null(^"%Tongue") as Node3D
@onready var _tongue_tip := get_node_or_null(^"%TongueTip") as Node3D


func _ready() -> void:
	super()
	_joints = [_body, _neck, _head, _jaw, _tail]
	_body_rest = _body.transform
	_neck_rest = _neck.rotation
	_head_rest = _head.rotation
	_tail_rest = _tail.rotation
	if _throat != null:
		_throat_rest = _throat.scale
	for i: int in LEGS.size():
		var foot := Foot.new()
		foot.hip = get_node("%%Leg%s" % LEGS[i]) as Node3D
		foot.knee = get_node("%%Knee%s" % LEGS[i]) as Node3D
		foot.sole = get_node("%%Foot%s" % LEGS[i]) as Node3D
		foot.upper = foot.knee.position.length()
		foot.lower = foot.sole.position.length()
		foot.is_front = i < 2
		foot.side = -1.0 if i % 2 == 0 else 1.0
		# Chỗ nghỉ ghi sẵn trong cảnh bằng một Marker, vì chân cóc choãi ra chứ không đứng ngay dưới hông
		foot.rest = (get_node("%%Rest%s" % LEGS[i]) as Node3D).position
		_feet.append(foot)
	_plant_all()


## Số chân đang khóa vào mặt đất.
func planted_count() -> int:
	return _feet.filter(func(foot: Foot) -> bool: return foot.planted and _grip >= 1.0).size()


## Chân thứ i (theo LEGS) đang khóa vào mặt đất.
func is_planted(i: int) -> bool:
	return _feet[i].planted and _grip >= 1.0


## Chỗ bàn chân thứ i đang hiện ra, trong thế giới.
func foot_position(i: int) -> Vector3:
	return _feet[i].sole.global_position


func _advance(local_velocity: Vector3, delta: float) -> void:
	_time += delta
	var speed := Vector2(local_velocity.x, local_velocity.z).length()
	_blend = lerpf(_blend, clampf(speed / run_speed, 0.0, 1.0), 1.0 - exp(-10.0 * delta))
	_phase_before = _phase
	if speed > MOVING_SPEED:
		_phase = fposmod(_phase + speed * delta / (_stride() * scale.y), 1.0)
	var bank_target := clampf(_yaw_rate * 0.08, -1.0, 1.0) * deg_to_rad(bank_deg) * _blend
	_bank = lerpf(_bank, bank_target, 1.0 - exp(-8.0 * delta))


func _pose() -> void:
	var idle := 1.0 - _blend
	var breath := sin(_time * TAU * breath_rate)
	var rise := breath * 0.008 * idle
	var pitch := breath * 0.01 * idle
	if gait == Gait.HOP:
		var air := _hop_arc()
		var weight := smoothstep(0.05, 0.35, _blend)
		# Trên đất thì thu mình lấy đà, trên không thì vươn dài
		rise += (air * bob_height - (1.0 - air) * bob_height * 0.16) * weight
		pitch += cos(_air_part() * PI) * deg_to_rad(gallop_deg) * weight * signf(air)
	else:
		rise += (cos(_phase * 2.0 * TAU) * 0.5 - 0.5) * bob_height * _blend
		pitch += sin((_phase - 0.2) * TAU) * deg_to_rad(gallop_deg) * smoothstep(0.35, 1.0, _blend)
	_body.transform = _body_rest
	_body.position.y += rise
	_body.rotation = _body_rest.basis.get_euler() + Vector3(pitch, 0.0, _bank)
	var look := sin(_time * TAU * 0.13) * sin(_time * TAU * 0.041) * deg_to_rad(idle_look_deg) * idle
	_neck.rotation = _neck_rest + Vector3(-deg_to_rad(run_neck_deg) * _blend - pitch * 0.5 + breath * 0.02 * idle, look * 0.5, 0.0)
	_head.rotation = _head_rest + Vector3(deg_to_rad(run_neck_deg) * 0.8 * _blend - pitch * 0.5, look * 0.5, 0.0)
	_jaw.rotation = Vector3(-deg_to_rad(4.0 + 9.0 * _blend), 0.0, 0.0)
	_tail.rotation = _tail_rest + Vector3(
			_tail_swing.angle.x, _tail_swing.angle.y + sin(_time * TAU * 0.6) * deg_to_rad(tail_wag_deg), 0.0)


## Chân tính sau cùng: thân đã đặt xong, kể cả phần của động tác đánh và phần chuyển tiếp giữa hai tư thế.
func _trail(local_velocity: Vector3, delta: float) -> void:
	_tail_swing.step(
			Vector2(-local_velocity.length() * 0.05, clampf(_yaw_rate * 0.07, -0.7, 0.7)), 50.0, 7.0, delta)
	if _throat != null:
		_throat.scale = _throat_rest * lerpf(1.0, 2.1, throat) * (1.0 + sin(_time * TAU * 1.7) * 0.03)
	if _tongue != null:
		_tongue.visible = tongue > 0.02
		_tongue_tip.visible = _tongue.visible
		_tongue.scale = Vector3(1.0, 1.0, maxf(tongue, 0.02))
		_tongue_tip.position = _tongue.position + Vector3.FORWARD * tongue
	var origin := global_position
	if origin.distance_to(_last_origin) > TELEPORT:
		_plant_all()
	_last_origin = origin
	var was_loose := _grip <= 0.0
	_grip = move_toward(_grip, 1.0 if grip >= 0.5 else 0.0, delta / GRIP_TIME)
	if was_loose and _grip > 0.0:
		_plant_all()
	var velocity := Basis(Vector3.UP, _yaw) * local_velocity
	if _grip > 0.0:
		_step_feet(velocity, delta)
	for foot: Foot in _feet:
		var on_ground := to_local(foot.spot)
		# Mặt đất dốc thì bàn chân vẫn ngang với lòng bàn chân của con vật, như mô hình người
		on_ground.y = foot.rest.y + foot.height
		var held := _body.transform * (
				_body_rest.affine_inverse() * (foot.rest + (front_reach if foot.is_front else hind_reach)))
		_reach_for(foot, held.lerp(on_ground, smoothstep(0.0, 1.0, _grip)))


## Chân nào tới lượt thì nhấc lên, chân nào đang nhấc thì đi tiếp tới chỗ đặt.
func _step_feet(velocity: Vector3, delta: float) -> void:
	var speed := Vector2(velocity.x, velocity.z).length()
	var moving := speed > MOVING_SPEED
	var stride := _stride() * scale.y
	var stance := _stance()
	var swing_time := clampf((1.0 - stance) * stride / maxf(speed, 0.01), SWING_TIME_MIN, SWING_TIME_MAX)
	# Chân đặt xuống phía trước chỗ nghỉ nửa quãng chạm đất, để lúc nhấc lên thì nó ở phía sau cũng chừng đó
	var ahead := velocity * (stance * stride * 0.5 / speed) if moving else Vector3.ZERO
	var flying := _feet.any(func(other: Foot) -> bool: return not other.planted)
	for i: int in _feet.size():
		var foot := _feet[i]
		var home := to_global(foot.rest)
		if foot.planted:
			var due := moving and _passes(fposmod(_offset(i) + stance, 1.0))
			var stretched := _stretch(foot) > REACH_LIMIT
			var astray := not moving and not flying and _flat_distance(foot.spot, home) > SETTLE_DISTANCE
			if not (due or stretched or astray):
				continue
			foot.planted = false
			foot.from = foot.spot
			foot.swing = 0.0
			foot.swing_time = swing_time if moving else SETTLE_TIME
			flying = true
		foot.swing = minf(foot.swing + delta / foot.swing_time, 1.0)
		var left := (1.0 - foot.swing) * foot.swing_time
		var goal := home + velocity * left + ahead
		var part := smoothstep(0.0, 1.0, foot.swing)
		foot.spot = foot.from.lerp(goal, part)
		foot.height = sin(foot.swing * PI) * foot_lift * lerpf(0.5, 1.0, _blend)
		if foot.swing >= 1.0:
			# Đặt ngoài tầm với thì nhịp sau thân đuổi kịp, bàn chân sẽ trượt tới chỗ đặt
			foot.spot = _within_reach(foot, foot.spot)
			foot.planted = true
			foot.height = 0.0
			# Mỗi cặp chân trước hoặc mỗi cú nhảy kêu một tiếng, bốn chân cùng kêu thì rối
			if moving and (foot.is_front if gait == Gait.TROT else i == 3):
				foot_planted.emit()


## Đặt cả bốn chân vào chỗ nghỉ ngay.
func _plant_all() -> void:
	for foot: Foot in _feet:
		foot.planted = true
		foot.spot = to_global(foot.rest)
		foot.height = 0.0


## Xoay đùi, gối cho bàn chân tới chỗ này (theo trục của mô hình). Với không tới thì duỗi thẳng về phía đó.
func _reach_for(foot: Foot, target: Vector3) -> void:
	var body := _body.transform
	var root := body * foot.hip.position
	var offset := target - root
	var reach := foot.upper + foot.lower
	var distance := clampf(offset.length(), absf(foot.upper - foot.lower) + 0.01, reach - 0.002)
	var line := offset.normalized()
	var hint := front_bend if foot.is_front else hind_bend
	hint = body.basis * Vector3(hint.x * foot.side, hint.y, hint.z)
	var out := (hint - line * hint.dot(line)).normalized()
	var along := (foot.upper * foot.upper + distance * distance - foot.lower * foot.lower) / (2.0 * distance)
	var bend := line * along + out * sqrt(maxf(foot.upper * foot.upper - along * along, 0.0))
	var first := _bone(bend, out)
	var second := _bone(line * distance - bend, out)
	foot.hip.basis = body.basis.inverse() * first
	foot.knee.basis = first.inverse() * second
	# Bàn chân nằm bằng trên đất, mũi theo hướng của thân; theo thân thì xuôi theo cẳng chân
	var flat := Basis(Vector3.UP, body.basis.get_euler().y)
	foot.sole.basis = second.inverse() * second.slerp(flat, _grip * (1.0 - clampf(foot.height / maxf(foot_lift, 0.01), 0.0, 1.0) * 0.5))


## Hướng của một đoạn xương: trục -Y chạy dọc theo nó, +Z quay về phía gối gập.
func _bone(direction: Vector3, out: Vector3) -> Basis:
	var y := -direction.normalized()
	var z := (out - y * out.dot(y)).normalized()
	return Basis(y.cross(z), y, z)


func _stretch(foot: Foot) -> float:
	var hip := _body.transform * foot.hip.position
	return hip.distance_to(to_local(foot.spot)) / (foot.upper + foot.lower)


## Chỗ gần nhất trên mặt đất mà chân này với tới, tính từ hông lúc này.
func _within_reach(foot: Foot, spot: Vector3) -> Vector3:
	var hip := _body.transform * foot.hip.position
	var at := to_local(spot)
	var longest := (foot.upper + foot.lower) * (REACH_LIMIT - 0.01)
	var flat := Vector3(at.x - hip.x, 0.0, at.z - hip.z)
	var room := sqrt(maxf(longest * longest - (at.y - hip.y) * (at.y - hip.y), 0.0))
	if flat.length() <= room:
		return spot
	flat = flat.limit_length(room)
	return to_global(Vector3(hip.x + flat.x, at.y, hip.z + flat.z))


func _stride() -> float:
	return lerpf(walk_stride, run_stride, _blend)


func _stance() -> float:
	return lerpf(walk_stance, run_stance, _blend)


func _offset(i: int) -> float:
	return HOP_OFFSETS[i] if gait == Gait.HOP else lerpf(WALK_OFFSETS[i], RUN_OFFSETS[i], smoothstep(0.4, 0.9, _blend))


## Nhịp này chu kỳ bước có đi qua chỗ này không.
func _passes(mark: float) -> bool:
	return fposmod(mark - _phase_before, 1.0) < fposmod(_phase - _phase_before, 1.0)


## Đã đi được mấy phần của lúc ở trên không, 0..1; đang chạm đất thì bằng 0.
func _air_part() -> float:
	return clampf(inverse_lerp(_stance(), 1.0, _phase), 0.0, 1.0)


func _hop_arc() -> float:
	return sin(_air_part() * PI)


static func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Một chân: ba khớp, chỗ nghỉ và chỗ đang đặt.
class Foot:
	var hip: Node3D
	var knee: Node3D
	var sole: Node3D
	var upper := 0.0
	var lower := 0.0
	var side := 1.0
	var is_front := false
	# Chỗ nghỉ, theo trục của mô hình
	var rest := Vector3.ZERO
	var planted := true
	# Chỗ đặt trên mặt đất, trong thế giới; độ cao đang nhấc lên, theo mô hình
	var spot := Vector3.ZERO
	var height := 0.0
	var from := Vector3.ZERO
	var swing := 1.0
	var swing_time := 0.2
