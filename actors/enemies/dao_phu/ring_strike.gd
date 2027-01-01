extends AttackMove
## Đòn của Đao Phủ đánh cả vòng tròn quanh một điểm, có vòng báo trên mặt đất: Xoay Đao quanh mình, Nhảy Chém ở chỗ
## rơi xuống. Vùng gây đòn rộng hit_range của đòn.

const FADE_F := 14
## Nhảy không nhanh hơn chừng này, m/giây.
const LEAP_SPEED_MAX := 20.0
## Rơi xuống cách người chơi chừng này mét, để hai thân không lồng vào nhau.
const LAND_SHORT := 1.0

## Vòng báo hiện trước khi đòn trúng chừng này khung.
@export_range(1, 120, 1, "suffix:khung") var warn_f := 46
## Nhảy tới chỗ người chơi, rời đất ở khung này; 0 là đánh tại chỗ.
@export_range(0, 120, 1, "suffix:khung") var leap_from_f := 0
@export var warn_color := Color(1.0, 0.13, 0.08, 0.95)
## Cung của vệt lưỡi: vùng gây đòn là cả vòng tròn, nhưng nhát bổ xuống thì lưỡi chỉ đi một phần.
@export_range(10.0, 360.0, 5.0, "suffix:°") var trail_arc := 360.0

var _center := Vector3.ZERO
var _struck := false
var _ring_shown := false
var _trail: AttackData

@onready var _hitbox: Hitbox = $Hitbox
@onready var _ring: WarningRing = $Ring
@onready var _slam_sound: AudioStreamPlayer3D = $SlamSound


func _ready() -> void:
	top_level = true
	_trail = attack.duplicate() as AttackData
	_trail.hit_arc = trail_arc
	_hitbox.end()
	_ring.set_instance_shader_parameter(&"warn_color", warn_color)


func begin() -> void:
	_struck = false
	_ring_shown = false
	boss.prepare_trail(_trail)
	_center = boss.global_position


func tick(frame: int, delta: float) -> void:
	_aim(frame)
	if frame >= attack.startup_f - warn_f and frame < attack.startup_f:
		_warn(frame)
	elif frame >= attack.startup_f:
		if not _struck:
			_strike()
		_ring.show_progress(0.0, false, 1.0 - part(frame, attack.startup_f, attack.startup_f + FADE_F))
	if leap_from_f > 0 and frame >= leap_from_f and frame < attack.startup_f:
		var offset := _flat(_center - boss.global_position)
		var velocity := offset * AttackData.FRAMES_PER_SECOND / (attack.startup_f - frame)
		boss.move(velocity.limit_length(LEAP_SPEED_MAX), delta)
	else:
		boss.halt()
		boss.brake(delta)


func finish() -> void:
	_hitbox.end()
	_ring.visible = false


## Chỗ đòn sẽ trúng: quanh mình, hoặc sát trước mặt người chơi tới khi chốt.
func _aim(frame: int) -> void:
	if leap_from_f == 0:
		_center = boss.global_position
		return
	if frame >= attack.startup_f - attack.tracking_stop_f:
		return
	var toward := _flat(boss.target.global_position - boss.global_position)
	var reach := maxf(toward.length() - LAND_SHORT, 0.0)
	_center = boss.arena.clamp_inside(boss.global_position + toward.normalized() * reach, BossBase.EDGE_MARGIN)


func _warn(frame: int) -> void:
	if not _ring_shown or leap_from_f > 0:
		_ring_shown = true
		_ring.place(_center, attack.hit_range, boss.arena.surface_height)
	_ring.show_progress(
			part(frame, attack.startup_f - warn_f, attack.startup_f), frame >= attack.startup_f - attack.flash_before_f, 0.0)


func _strike() -> void:
	_struck = true
	_hitbox.global_position = boss.global_position
	_hitbox.reset_physics_interpolation()
	_hitbox.begin(attack, boss.data.attack_power)
	_hitbox.shape_node.disabled = false
	_slam_sound.global_position = boss.global_position
	_slam_sound.play()
	if boss.target != null:
		boss.target.feel_tremor(attack.shake * 0.5)


func _flat(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)
