class_name Hitbox
extends Area3D
## Vùng gây đòn của vũ khí, đòn quái, bẫy (docs/kien-truc.md, mục 8). Nhân vật gọi begin() lúc bắt
## đầu đòn; animation bật CollisionShape3D trong khung hiệu lực; đòn bị cắt ngang thì gọi end().
## Vùng chém là hình quạt dựng theo hit_range và hit_arc của đòn, hướng về -Z, nên đặt node này dưới
## một HitboxPivot xoay theo hướng đánh; hit_arc 360 là cả vòng tròn. Đòn có hit_range bằng 0 thì giữ
## hình đặt sẵn trong scene.
## Layer player_hitbox hoặc enemy_hitbox, mask là layer hurtbox của phe kia.

## Đã đánh trúng (mục tiêu đang bất tử thì không báo).
signal hit(hurtbox: Hurtbox, info: DamageInfo)

## Nhóm để phím F1 tìm ra mọi vùng gây đòn.
const GROUP := &"hitboxes"
## Sau ActionPlayer (−2) bật tắt vùng chém, trước StateMachine (0): trạng thái đổi sang đòn kế ngay
## khi hết khung hiệu lực thì nhịp hiệu lực cuối đã được xét rồi.
const PHYSICS_PRIORITY := -1
## Mép quạt chia thành chừng này đoạn; vòng tròn thì gấp đôi.
const FAN_STEPS := 8
const WORLD_MASK := 1
## Dò vách ngang ngực, cùng độ cao với đường tên bay: vách 1 m không chặn, vách từ 2 m thì chặn
## (QĐ-031).
const CHEST_HEIGHT := 1.2

@export var shape_node: CollisionShape3D
## Kẻ ra đòn; đẩy lùi tính theo hướng từ node này tới mục tiêu.
@export var source: Node3D
## Vách cao quá ngực đứng giữa kẻ ra đòn và mục tiêu thì chặn đòn. Tắt với đạn, sóng: thứ tự bay tới
## mục tiêu, không tính từ chỗ kẻ ra đòn.
@export var blocked_by_walls := true

@export_group("Hình quạt")
## Vùng chém cao từ mặt đất tới đây; mặc định là quá đầu người.
@export_range(0.5, 5.0, 0.1, "suffix:m") var fan_height := 1.9
## Đỉnh quạt lùi ra sau tâm người đánh chừng này, để địch đứng sát người vẫn trúng.
@export_range(0.0, 2.0, 0.05, "suffix:m") var fan_back := 0.3

## Lần vung này là Phản kích; ghi vào DamageInfo.
var is_counter := false
## Đòn đẩy mục tiêu theo hướng này thay vì ra xa kẻ ra đòn, ví dụ sóng; bằng 0 là không dùng.
var push_direction := Vector3.ZERO
## Hệ của đòn, khi AttackData không ghi hệ riêng.
var element: StringName = &"vat_ly"
## Hệ số của trang bị, Thiên Phú nhân thêm vào đòn; null là không có (kẻ địch).
var bonus: StrikeBonus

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
	# Danh sách chồng nhau của nhịp này là kết quả bước vật lý trước, nên nhịp vừa tắt vẫn phải xét
	if _was_active or not shape_node.disabled:
		_strike_overlaps()
	# Đọc lại, vì bên nghe signal hit có thể vừa gọi end()
	_was_active = not shape_node.disabled


## Bắt đầu một lần vung. charge: phần tụ lực 0..1.
func begin(attack: AttackData, attack_power: float, charge := 0.0) -> void:
	end()
	_attack = attack
	_attack_power = attack_power
	_charge = charge
	_last_attack_id += 1
	_attack_id = _last_attack_id
	# Danh sách mới, vì danh sách cũ có thể đang dùng chung với viên đạn khác trong loạt
	_struck = []
	if attack.hit_range > 0.0:
		_shape_as_fan(attack.hit_range, attack.hit_arc)


## Dùng chung danh sách kẻ đã trúng với vùng kia, tới lần begin() sau: nhiều viên đạn mà chỉ tính một lần trúng.
func share_struck(other: Hitbox) -> void:
	_struck = other._struck


## Tắt ngay, khi đòn xong hoặc bị cắt ngang. Bên nghe signal hit cũng gọi được, để đòn chỉ trúng một kẻ.
func end() -> void:
	shape_node.disabled = true
	_was_active = false
	_attack_id = 0


func _strike_overlaps() -> void:
	var swing := _attack_id
	for area: Area3D in get_overlapping_areas():
		var hurtbox := area as Hurtbox
		if hurtbox == null or _struck.has(hurtbox) or _is_behind_wall(hurtbox):
			continue
		var info := DamageCalculator.compute(_attack, _attack_power, hurtbox.defense, _charge)
		info.attack_id = _attack_id
		info.is_counter = is_counter
		info.source = source
		info.element = _attack.element_or(element)
		DamageCalculator.apply_element(info, hurtbox.weakness, hurtbox.resists, GameState.BALANCE)
		var status := _attack.status if _attack.status != null else Database.status_of(info.element)
		DamageCalculator.apply_status(
				info, status, _charge, hurtbox.weakness,
				0.0 if status == null else hurtbox.status_resist(status.element), GameState.BALANCE)
		DamageCalculator.apply_multipliers(
				info, bonus, hurtbox.family, hurtbox.species, hurtbox.damage_taken_mult)
		var away := push_direction
		if away.is_zero_approx():
			away = hurtbox.global_position - source.global_position
		info.direction = Vector3(away.x, 0.0, away.z).normalized()
		info.position = hurtbox.global_position - info.direction * hurtbox.impact_offset
		# Mục tiêu đang bất tử thì chưa tính là trúng: hết bất tử mà còn trong vùng thì vẫn dính
		if hurtbox.receive(info):
			_struck.append(hurtbox)
			hit.emit(hurtbox, info)
			if _attack_id != swing:
				return


func _is_behind_wall(hurtbox: Hurtbox) -> bool:
	if not blocked_by_walls:
		return false
	var from := source.global_position + Vector3.UP * CHEST_HEIGHT
	var to := hurtbox.global_position
	to.y = from.y
	var query := PhysicsRayQueryParameters3D.create(from, to, WORLD_MASK)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _shape_as_fan(radius: float, arc_deg: float) -> void:
	var points: PackedVector3Array = [Vector3(0.0, 0.0, fan_back)]
	var steps := FAN_STEPS if arc_deg < 180.0 else FAN_STEPS * 2
	for i: int in steps + 1:
		var angle := deg_to_rad(arc_deg) * (float(i) / steps - 0.5)
		points.append(Vector3(sin(angle), 0.0, -cos(angle)) * radius)
	for i: int in points.size():
		points.append(points[i] + Vector3.UP * fan_height)
	var fan := ConvexPolygonShape3D.new()
	fan.points = points
	shape_node.shape = fan
