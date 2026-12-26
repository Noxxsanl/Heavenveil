class_name HaBaModel
extends ActorModel
## Mô hình tạm của Hà Bá dựng từ khối cơ bản (S5-08, QĐ-019): thân người, đầu cá sấu, đuôi rắn bảy khúc.
## Dáng đứng, trườn tính bằng code: thở, đầu lắc lư, đuôi uốn sóng theo quãng đi và văng ra phía ngoài
## khi quay người. Mặt trước là trục -Z, gốc ở mặt đất.

## Cứ trườn hết quãng này thì báo một tiếng bước, mét.
const SLITHER_STEP := 1.3
## Góc của đuôi khi nằm trên đất: khúc đầu chúi xuống, khúc hai nằm ngang lại.
const TAIL_DROP_DEG := 24.0

@export_group("Đuôi")
## Góc uốn mỗi khúc lúc đứng yên và lúc trườn, độ.
@export_range(0.0, 45.0, 0.5, "suffix:°") var idle_curl_deg := 7.0
@export_range(0.0, 45.0, 0.5, "suffix:°") var move_curl_deg := 15.0
## Số lần uốn mỗi giây lúc đứng yên; lúc trườn thì theo quãng đi, mỗi mét chừng này lần.
@export_range(0.0, 2.0, 0.05, "suffix:Hz") var idle_rate := 0.22
@export_range(0.0, 2.0, 0.05) var waves_per_meter := 0.35

var _time := 0.0
var _wave := 0.0
var _distance := 0.0
# 0: đứng yên, 1: đang trườn
var _blend := 0.0
var _turn_curl := 0.0
var _whisker := Swing.new()

@onready var _body: Node3D = %Body
@onready var _spine: Node3D = %Spine
@onready var _neck: Node3D = %Neck
@onready var _head: Node3D = %Head
@onready var _jaw: Node3D = %Jaw
@onready var _shoulder_l: Node3D = %ShoulderL
@onready var _shoulder_r: Node3D = %ShoulderR
@onready var _elbow_l: Node3D = %ElbowL
@onready var _elbow_r: Node3D = %ElbowR
@onready var _whisker_l: Node3D = %WhiskerL
@onready var _whisker_r: Node3D = %WhiskerR
@onready var _marks: Node3D = %Marks
@onready var _tail: Array[Node3D] = [%Tail1, %Tail2, %Tail3, %Tail4, %Tail5, %Tail6, %Tail7]
@onready var _body_height := _body.position.y


func _ready() -> void:
	super()
	_joints = [
		_body, _spine, _neck, _head, _jaw, _shoulder_l, _shoulder_r, _elbow_l, _elbow_r]
	_joints.append_array(_tail)
	set_enraged(false)


## Phase 2: vằn sáng trên ngực và dọc đuôi.
func set_enraged(on: bool) -> void:
	_marks.visible = on
	for part: Node3D in _tail:
		for child: Node in part.get_children():
			if child.is_in_group(&"ha_ba_marks"):
				(child as Node3D).visible = on


func _advance(local_velocity: Vector3, delta: float) -> void:
	_time += delta
	var speed := Vector2(local_velocity.x, local_velocity.z).length()
	_blend = lerpf(_blend, clampf(speed / 3.0, 0.0, 1.0), 1.0 - exp(-7.0 * delta))
	_wave += idle_rate * delta + speed * waves_per_meter * delta
	_turn_curl = lerpf(_turn_curl, clampf(_yaw_rate, -4.0, 4.0) * 5.0, 1.0 - exp(-6.0 * delta))
	_distance += speed * delta
	if _distance >= SLITHER_STEP:
		_distance = 0.0
		if _animated.is_empty():
			foot_planted.emit()


func _pose() -> void:
	var breath := sin(_time * TAU * 0.28)
	var sway := sin(_wave * TAU)
	_body.position = Vector3(sway * 0.05 * _blend, _body_height + breath * 0.02 - 0.06 * _blend, 0.0)
	_body.rotation = Vector3(0.0, sway * 0.12 * _blend, 0.0)
	_spine.rotation = Vector3(
			deg_to_rad(-9.0 - 9.0 * _blend) + breath * 0.03, -sway * 0.12 * _blend, sway * 0.03)
	_neck.rotation = Vector3(deg_to_rad(-12.0) - breath * 0.03, sin(_time * 0.7) * 0.06, 0.0)
	_head.rotation = Vector3(deg_to_rad(14.0 + 7.0 * _blend), sin(_time * 0.9) * 0.1, sin(_time * 0.6) * 0.05)
	_jaw.rotation = Vector3(deg_to_rad(-7.0) - (breath * 0.5 + 0.5) * 0.09, 0.0, 0.0)
	# Tay buông về trước, vuốt khép hờ, hai tay đưa lệch nhịp
	for side: float in [-1.0, 1.0]:
		var shoulder := _shoulder_l if side < 0.0 else _shoulder_r
		var elbow := _elbow_l if side < 0.0 else _elbow_r
		var swing := sin(_time * TAU * 0.28 + side * 0.8) * 0.05 + side * sway * 0.2 * _blend
		shoulder.rotation = Vector3(deg_to_rad(16.0) + swing, 0.0, side * deg_to_rad(20.0))
		elbow.rotation = Vector3(deg_to_rad(48.0) + swing, 0.0, 0.0)
	var curl := lerpf(idle_curl_deg, move_curl_deg, _blend)
	for i: int in _tail.size():
		var bend := sin((_wave - i * 0.13) * TAU) * curl - _turn_curl * (0.4 + i * 0.12)
		var pitch := TAIL_DROP_DEG if i == 0 else (-TAIL_DROP_DEG if i == 1 else 0.0)
		_tail[i].rotation = Vector3(deg_to_rad(pitch), deg_to_rad(bend), 0.0)


func _trail(local_velocity: Vector3, delta: float) -> void:
	var push := Vector2(local_velocity.z * 0.08, -local_velocity.x * 0.08 + _yaw_rate * 0.05)
	_whisker.step(push, 60.0, 6.0, delta)
	_whisker_l.rotation = Vector3(_whisker.angle.x, 0.0, _whisker.angle.y)
	_whisker_r.rotation = Vector3(_whisker.angle.x, 0.0, _whisker.angle.y)
