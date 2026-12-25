class_name HumanModel
extends Node3D
## Mô hình người dựng từ khối cơ bản, tô toon (QĐ-019); mặt trước là trục -Z, gốc ở lòng bàn chân.
## Animation tính bằng code: đứng thở và đảo mắt nhìn quanh; đi và chạy có nhịp bước theo quãng
## đường, bàn chân chạm đất đứng yên một chỗ, người đổ về trước, tay vung, nghiêng khi rẽ; tóc, vạt
## áo, đầu dây lưng đung đưa có quán tính.
## Node cha (Player, sau này NPC và quái hình người) gọi update_motion() mỗi nhịp vật lý. Chỉ là
## hình ảnh: không có va chạm, không ảnh hưởng gameplay. Animation đòn đánh: CQ-09 trong
## docs/quyet-dinh.md.

## Quãng đường đi hết một chu kỳ (hai bước) khi chạy đủ tốc độ.
@export_range(0.5, 5.0, 0.05, "suffix:m") var stride_length := 2.4
## Tốc độ ứng với dáng chạy đầy đủ; chậm hơn thì pha với dáng đi bộ rồi dáng đứng.
@export_range(0.5, 10.0, 0.1, "suffix:m/s") var run_speed := 5.0
## Tốc độ quay người theo hướng đi.
@export_range(1.0, 40.0, 0.5, "suffix:rad/s") var turn_speed := 14.0

@export_group("Dáng chạy")
## Quãng đường của một chu kỳ khi đi thật chậm.
@export_range(0.5, 3.0, 0.05, "suffix:m") var walk_stride := 1.3
## Quãng bàn chân lùi từ trước ra sau người trong lúc chạm đất, và phần nằm phía trước hông.
@export_range(0.2, 1.0, 0.01, "suffix:m") var foot_travel := 0.7
@export_range(0.0, 0.6, 0.01, "suffix:m") var foot_reach := 0.28
## Độ cao gót khi co chân lên phía sau.
@export_range(0.0, 0.7, 0.01, "suffix:m") var foot_lift := 0.36
@export_range(0.0, 80.0, 1.0, "suffix:°") var arm_swing_deg := 34.0
@export_range(0.0, 120.0, 1.0, "suffix:°") var elbow_bend_deg := 65.0
## Người đổ về trước khi chạy đủ tốc độ.
@export_range(0.0, 30.0, 0.5, "suffix:°") var lean_deg := 11.0
## Độ nhún lên xuống khi chạy, và phần hông hạ thấp hơn lúc đứng để chân với tới đất.
@export_range(0.0, 0.2, 0.005, "suffix:m") var bob_height := 0.035
@export_range(0.0, 0.3, 0.005, "suffix:m") var run_crouch := 0.055
## Nghiêng người vào phía trong khi rẽ gấp.
@export_range(0.0, 30.0, 0.5, "suffix:°") var bank_deg := 8.0

@export_group("Dáng đứng")
## Số nhịp thở mỗi giây.
@export_range(0.05, 2.0, 0.05, "suffix:Hz") var breath_rate := 0.3
## Góc đảo đầu nhìn hai bên khi đứng yên.
@export_range(0.0, 30.0, 0.5, "suffix:°") var idle_look_deg := 8.0

@export_group("Quán tính")
## Lò xo của tóc, vạt áo, đầu dây: càng cứng càng ít lắc; càng tắt nhanh càng ít nảy.
@export_range(1.0, 200.0, 1.0) var spring_stiffness := 55.0
@export_range(0.0, 40.0, 0.5) var spring_damping := 7.0
## Góc văng (radian) trên mỗi m/giây của vận tốc.
@export_range(0.0, 0.5, 0.005) var drag := 0.09

# Vị trí trong chu kỳ bước, 0..1. Chân trái chạm đất ở 0, chân phải ở 0,5
var _phase := 0.0
# 0: dáng đứng, 1: dáng chạy
var _blend := 0.0
var _time := 0.0
var _yaw := 0.0
var _yaw_rate := 0.0
var _bank := 0.0
var _hip_height := 0.0
var _thigh_length := 0.0
var _shin_length := 0.0
var _hair := Swing.new()
var _rope := Swing.new()
var _skirt := Swing.new()
var _hair_rest := Vector3.ZERO
var _rope_rest := Vector3.ZERO
var _skirt_front_rest := Vector3.ZERO
var _skirt_back_rest := Vector3.ZERO

@onready var _hips: Node3D = %Hips
@onready var _spine: Node3D = %Spine
@onready var _head: Node3D = %Head
@onready var _shoulder_l: Node3D = %ShoulderL
@onready var _shoulder_r: Node3D = %ShoulderR
@onready var _elbow_l: Node3D = %ElbowL
@onready var _elbow_r: Node3D = %ElbowR
@onready var _thigh_l: Node3D = %ThighL
@onready var _thigh_r: Node3D = %ThighR
@onready var _knee_l: Node3D = %KneeL
@onready var _knee_r: Node3D = %KneeR
@onready var _ankle_l: Node3D = %AnkleL
@onready var _ankle_r: Node3D = %AnkleR
@onready var _hair_tail: Node3D = %HairTail
@onready var _rope_end: Node3D = %RopeEnd
@onready var _skirt_front: Node3D = %SkirtFront
@onready var _skirt_back: Node3D = %SkirtBack


func _ready() -> void:
	_hip_height = _hips.position.y
	_thigh_length = -_knee_l.position.y
	_shin_length = -_ankle_l.position.y
	_hair_rest = _hair_tail.rotation
	_rope_rest = _rope_end.rotation
	_skirt_front_rest = _skirt_front.rotation
	_skirt_back_rest = _skirt_back.rotation
	_yaw = global_rotation.y


## Gọi mỗi nhịp vật lý. velocity: vận tốc thật của nhân vật, chỉ dùng phần nằm ngang. facing:
## hướng muốn quay mặt trên mặt đất; bằng 0 thì giữ hướng cũ.
func update_motion(velocity: Vector3, facing: Vector3, delta: float) -> void:
	if delta <= 0.0:
		return
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	var speed := flat.length()
	_time += delta
	_turn(facing, delta)
	_blend = lerpf(_blend, clampf(speed / run_speed, 0.0, 1.0), 1.0 - exp(-14.0 * delta))
	_phase = fposmod(_phase + speed * delta / _stride(), 1.0)
	var bank_target := clampf(_yaw_rate * 0.06, -1.0, 1.0) * deg_to_rad(bank_deg) * _blend
	_bank = lerpf(_bank, bank_target, 1.0 - exp(-8.0 * delta))
	_pose()
	# Vận tốc trong hệ trục của mô hình: -z là phía trước, +x là bên phải
	var local_velocity := Basis(Vector3.UP, _yaw).inverse() * flat
	_update_swings(local_velocity, delta)


## Quay mặt ngay về hướng facing, không quay dần. Gọi khi vào cảnh, hồi sinh.
func snap_facing(facing: Vector3) -> void:
	if Vector2(facing.x, facing.z).is_zero_approx():
		return
	_yaw = atan2(-facing.x, -facing.z)
	_yaw_rate = 0.0
	global_rotation.y = _yaw


func _turn(facing: Vector3, delta: float) -> void:
	var previous := _yaw
	if not Vector2(facing.x, facing.z).is_zero_approx():
		_yaw = rotate_toward(_yaw, atan2(-facing.x, -facing.z), turn_speed * delta)
	_yaw = wrapf(_yaw, -PI, PI)
	_yaw_rate = angle_difference(previous, _yaw) / delta
	global_rotation.y = _yaw


func _pose() -> void:
	var run := _blend
	var idle := 1.0 - run
	var breath := sin(_time * TAU * breath_rate)
	# 1 khi chân trái ở phía trước nhất, -1 khi chân phải ở phía trước nhất
	var stride := cos(_phase * TAU)
	# Hông: thấp nhất giữa lúc một chân chạm đất, cao nhất khi hai chân rời đất
	var beat := cos((_phase - _stance() * 0.5) * 2.0 * TAU)
	_hips.position.y = _hip_height - (run_crouch + beat * bob_height) * run
	_hips.position.y += (breath * 0.004 - 0.012) * idle
	_hips.rotation = Vector3(0.0, -stride * deg_to_rad(9.0) * run, _bank)
	# Thân: đổ về trước theo tốc độ, xoay ngược hông; đứng thì phập phồng theo nhịp thở
	var lean := deg_to_rad(lean_deg) * run
	var twist := stride * deg_to_rad(12.0) * run
	_spine.rotation = Vector3(-lean + breath * 0.015 * idle, twist, -_bank * 0.5)
	# Đầu: giữ nhìn thẳng khi chạy; đứng yên thì chốc chốc đảo nhìn hai bên
	var look := sin(_time * TAU * 0.11) * sin(_time * TAU * 0.037) * deg_to_rad(idle_look_deg)
	_head.rotation = Vector3(lean * 0.6, look * idle - twist * 0.5, 0.0)
	_pose_leg(_thigh_l, _knee_l, _ankle_l, _phase)
	_pose_leg(_thigh_r, _knee_r, _ankle_r, fposmod(_phase + 0.5, 1.0))
	# Tay vung ngược với chân cùng bên
	_pose_arm(_shoulder_l, _elbow_l, -stride, run, breath, 1.0)
	_pose_arm(_shoulder_r, _elbow_r, stride, run, breath, -1.0)


## Quãng đường một chu kỳ ở tốc độ hiện tại: đi chậm thì bước ngắn, chạy thì bước dài.
func _stride() -> float:
	return lerpf(walk_stride, stride_length, _blend)


## Phần của chu kỳ mà một chân chạm đất. Lấy theo quãng đường người đi được, nên trong lúc chạm
## đất bàn chân lùi đúng bằng quãng người tiến lên, tức là đứng yên trên mặt đất.
func _stance() -> float:
	return foot_travel / _stride()


## Đặt bàn chân theo đường đi của một bước rồi tính góc đùi, góc gối cho chân với tới đó.
func _pose_leg(thigh: Node3D, knee: Node3D, ankle: Node3D, phase: float) -> void:
	var step := _foot_step(phase)
	# Từ đứng chuyển sang bước rất nhanh, vì đi chậm chân cũng phải bước đủ dài
	var weight := smoothstep(0.0, 0.2, _blend)
	var forward := step.x * weight
	var sole := _hip_height - _thigh_length - _shin_length
	var down := _hips.position.y - sole - step.y * weight
	var reach := _thigh_length + _shin_length
	var distance := clampf(Vector2(forward, down).length(), 0.1, reach - 0.001)
	# Định lý cos trong tam giác đùi – ống chân – đường thẳng từ hông tới cổ chân
	var hip_angle := acos(clampf(
			(_thigh_length * _thigh_length + distance * distance - _shin_length * _shin_length)
			/ (2.0 * _thigh_length * distance), -1.0, 1.0))
	var knee_angle := acos(clampf(
			(_thigh_length * _thigh_length + _shin_length * _shin_length - distance * distance)
			/ (2.0 * _thigh_length * _shin_length), -1.0, 1.0))
	thigh.rotation.x = atan2(forward, down) + hip_angle
	knee.rotation.x = knee_angle - PI
	ankle.rotation.x = deg_to_rad(step.z) * weight - thigh.rotation.x - knee.rotation.x


## Vị trí cổ chân trong một bước. x: phía trước hông (mét), y: độ cao so với lúc đứng, z: góc bàn
## chân (độ, âm là mũi chân chúc xuống).
func _foot_step(phase: float) -> Vector3:
	var stance := _stance()
	var back := foot_reach - foot_travel
	if phase < stance:
		# Chạm đất: lùi đều; cuối bước nhấc gót, mũi chân còn tì đất
		var t := phase / stance
		var heel := smoothstep(0.55, 1.0, t)
		return Vector3(foot_reach - foot_travel * t, heel * 0.1, -heel * 38.0)
	var lift := foot_lift * lerpf(0.35, 1.0, _blend)
	var path: Array[Vector3] = [
		Vector3(back, 0.1, -38.0),
		Vector3(back * 0.95, 0.1 + lift * 0.62, -70.0),
		Vector3(-0.06, lift, -45.0),
		Vector3(foot_reach * 1.25, 0.1 + lift * 0.3, 0.0),
		Vector3(foot_reach, 0.0, 0.0)]
	var along := (phase - stance) / (1.0 - stance) * (path.size() - 1)
	var i := mini(floori(along), path.size() - 2)
	var before := path[maxi(i - 1, 0)]
	var after := path[mini(i + 2, path.size() - 1)]
	return path[i].cubic_interpolate(path[i + 1], before, after, along - i)


## swing_amount: 1 là vung hết ra trước, -1 là hết ra sau.
func _pose_arm(
		shoulder: Node3D, elbow: Node3D, swing_amount: float, run: float, breath: float,
		side: float
) -> void:
	var swing := swing_amount * deg_to_rad(arm_swing_deg) * run + breath * 0.02 * (1.0 - run)
	# side = 1 là tay trái (phía -x): dang ra ngoài là góc z âm
	shoulder.rotation = Vector3(swing, 0.0, -side * deg_to_rad(5.0 + 7.0 * run))
	var bend := deg_to_rad(elbow_bend_deg) + maxf(0.0, swing_amount) * deg_to_rad(20.0)
	elbow.rotation.x = deg_to_rad(10.0) * (1.0 - run) + bend * run


func _update_swings(local_velocity: Vector3, delta: float) -> void:
	# Vật treo trôi ngược chiều chạy: đi tới (-z) thì văng ra sau (góc x âm), đi sang phải (+x)
	# thì văng sang trái (góc z âm), rẽ thì văng ra phía ngoài
	var push := Vector2(local_velocity.z * drag, -local_velocity.x * drag + _yaw_rate * 0.02)
	var bounce := Vector2(sin(_phase * 2.0 * TAU) * 0.12 * _blend, 0.0)
	_hair.step(push + bounce, spring_stiffness, spring_damping, delta)
	_rope.step(push * 1.4 + bounce * 1.5, spring_stiffness * 0.8, spring_damping * 0.8, delta)
	_skirt.step(push * 0.6, spring_stiffness * 1.3, spring_damping, delta)
	_hair_tail.rotation = _hair_rest + Vector3(_hair.angle.x, 0.0, _hair.angle.y)
	_rope_end.rotation = _rope_rest + Vector3(_rope.angle.x, 0.0, _rope.angle.y)
	# Vạt trước bị đùi đẩy ra trước; vạt sau theo đùi lùi sau và bay theo gió
	var thigh_front := maxf(maxf(_thigh_l.rotation.x, _thigh_r.rotation.x), 0.0)
	var thigh_back := minf(minf(_thigh_l.rotation.x, _thigh_r.rotation.x), 0.0)
	var front := Vector3(thigh_front * 0.85, 0.0, _skirt.angle.y * 0.5)
	var back := Vector3(thigh_back * 0.85 + minf(_skirt.angle.x, 0.0) * 1.5, 0.0, _skirt.angle.y)
	_skirt_front.rotation = _skirt_front_rest + front
	_skirt_back.rotation = _skirt_back_rest + back


## Lò xo tắt dần cho một phần đung đưa: x là góc trước – sau, y là góc sang hai bên (radian).
class Swing:
	var angle := Vector2.ZERO
	var speed := Vector2.ZERO

	func step(target: Vector2, stiffness: float, damping: float, delta: float) -> void:
		speed += ((target - angle) * stiffness - speed * damping) * delta
		angle += speed * delta
