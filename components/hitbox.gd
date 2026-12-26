class_name Hitbox
extends Area3D
## Vùng gây đòn của vũ khí, đòn quái, bẫy (docs/kien-truc.md, mục 8). Nhân vật gọi begin() lúc bắt
## đầu đòn; animation bật CollisionShape3D trong khung hiệu lực; đòn bị cắt ngang thì gọi end().
## Vùng chém là hình quạt dựng theo hit_range và hit_arc của đòn, hướng về -Z, nên đặt node này dưới
## một HitboxPivot xoay theo hướng đánh. Đòn có hit_range bằng 0 thì giữ hình đặt sẵn trong scene.
## Layer player_hitbox hoặc enemy_hitbox, mask là layer hurtbox của phe kia.

## Đã đánh trúng (mục tiêu đang bất tử thì không báo).
signal hit(hurtbox: Hurtbox, info: DamageInfo)

## Nhóm để phím F1 tìm ra mọi vùng gây đòn.
const GROUP := &"hitboxes"
## Sau ActionPlayer (−2) bật tắt vùng chém, trước StateMachine (0): trạng thái đổi sang đòn kế ngay
## khi hết khung hiệu lực thì nhịp hiệu lực cuối đã được xét rồi.
const PHYSICS_PRIORITY := -1
const FAN_STEPS := 8

@export var shape_node: CollisionShape3D
## Kẻ ra đòn; đẩy lùi tính theo hướng từ node này tới mục tiêu.
@export var source: Node3D

@export_group("Hình quạt")
## Vùng chém cao từ mặt đất tới đây; mặc định là quá đầu người.
@export_range(0.5, 5.0, 0.1, "suffix:m") var fan_height := 1.9
## Đỉnh quạt lùi ra sau tâm người đánh chừng này, để địch đứng sát người vẫn trúng.
@export_range(0.0, 2.0, 0.05, "suffix:m") var fan_back := 0.3

## Lần vung này là Phản kích; ghi vào DamageInfo.
var is_counter := false

var _attack: AttackData
var _attack_power := 0.0
var _charge := 0.0
var _attack_id := 0
var _struck: Array[Hurtbox] = []
var _was_active := false

# Mỗi lần vung một số, không trùng giữa các nhân vật
static var _last_attack_id := 0


func _ready() -> void:
	process_physics_priority = PHYSICS_PRIORITY
	add_to_group(GROUP)


func _physics_process(_delta: float) -> void:
	var active := not shape_node.disabled
	# Danh sách chồng nhau của nhịp này là kết quả bước vật lý trước, nên nhịp vừa tắt vẫn phải xét
	if active or _was_active:
		_strike_overlaps()
	_was_active = active


## Bắt đầu một lần vung. charge: phần tụ lực 0..1.
func begin(attack: AttackData, attack_power: float, charge := 0.0) -> void:
	end()
	_attack = attack
	_attack_power = attack_power
	_charge = charge
	_last_attack_id += 1
	_attack_id = _last_attack_id
	_struck.clear()
	if attack.hit_range > 0.0:
		_shape_as_fan(attack.hit_range, attack.hit_arc)


## Tắt ngay, khi đòn xong hoặc bị cắt ngang.
func end() -> void:
	shape_node.disabled = true
	_was_active = false


func _strike_overlaps() -> void:
	for area: Area3D in get_overlapping_areas():
		var hurtbox := area as Hurtbox
		if hurtbox == null or _struck.has(hurtbox):
			continue
		var info := DamageCalculator.compute(_attack, _attack_power, hurtbox.defense, _charge)
		info.attack_id = _attack_id
		info.is_counter = is_counter
		info.source = source
		var away := hurtbox.global_position - source.global_position
		info.direction = Vector3(away.x, 0.0, away.z).normalized()
		info.position = hurtbox.global_position - info.direction * 0.25
		# Mục tiêu đang bất tử thì chưa tính là trúng: hết bất tử mà còn trong vùng thì vẫn dính
		if hurtbox.receive(info):
			_struck.append(hurtbox)
			hit.emit(hurtbox, info)


func _shape_as_fan(radius: float, arc_deg: float) -> void:
	var points: PackedVector3Array = [Vector3(0.0, 0.0, fan_back)]
	for i: int in FAN_STEPS + 1:
		var angle := deg_to_rad(arc_deg) * (float(i) / FAN_STEPS - 0.5)
		points.append(Vector3(sin(angle), 0.0, -cos(angle)) * radius)
	for i: int in points.size():
		points.append(points[i] + Vector3.UP * fan_height)
	var fan := ConvexPolygonShape3D.new()
	fan.points = points
	shape_node.shape = fan
