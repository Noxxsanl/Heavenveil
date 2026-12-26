extends AttackMove
## Lặn rồi trồi lên (atk_ha_ba_lan): chìm xuống, bóng nước bám theo người chơi tới tracking_stop_f khung
## trước khi trồi lên thì đứng yên, hết khởi động thì trồi lên ngay tại đó. Bóng nước và vùng gây đòn
## rộng hit_range. Dưới nước thì không trúng đòn và không cản đường.

## Mốc trong lúc khởi động, khớp với animation, tính bằng khung: chìm hẳn, bóng nước hiện ra.
const SUNK_F := 44
const SHADOW_F := 60
## Trồi lên mà người chơi ở gần hơn chừng này mét thì boss chưa cản đường mà trườn ra với tốc độ này
## (m/giây). Hai thân lồng vào nhau mà bật va chạm ngay thì bộ vật lý hất cả hai lên trời.
const CLEAR_DISTANCE := 1.1
const MAKE_ROOM_SPEED := 4.0
## Dời boss tới dưới bóng nước trước khi trồi lên chừng này khung.
const ARRIVE_BEFORE_F := 8
const FADE_F := 14

var _center := Vector3.ZERO
var _sunk := false
var _solid := true
var _arrived := false
var _risen := false

@onready var _hitbox: Hitbox = %DiveHitbox
@onready var _ring: WarningRing = %DiveRing
@onready var _glint_point: Node3D = %DiveGlint
@onready var _splash: GPUParticles3D = %DiveSplash
@onready var _sound: AudioStreamPlayer3D = %DiveSound


func _ready() -> void:
	top_level = true
	_hitbox.end()


func begin() -> void:
	_sunk = false
	_solid = true
	_arrived = false
	_risen = false


func tick(frame: int, delta: float) -> void:
	if not _sunk and frame >= SUNK_F:
		_sunk = true
		_solid = false
		boss.set_solid(false)
		boss.hurtbox.iframes = true
		_burst(boss.global_position)
	if frame >= SHADOW_F and frame < attack.startup_f:
		_show_shadow(frame)
	if not _arrived and frame >= attack.startup_f - ARRIVE_BEFORE_F:
		_arrived = true
		boss.global_position = _center
		boss.reset_physics_interpolation()
	if frame >= attack.startup_f:
		if not _risen:
			_rise()
		_ring.show_progress(0.0, false, 1.0 - part(frame, attack.startup_f, attack.startup_f + FADE_F))
	if _sunk and not _risen:
		boss.halt()
		boss.model.update_motion(Vector3.ZERO, boss.facing, delta)
	elif _solid:
		boss.brake(delta)
	elif _player_offset().length() > CLEAR_DISTANCE:
		_become_solid()
		boss.brake(delta)
	else:
		boss.move(-_away() * MAKE_ROOM_SPEED, delta)


func finish() -> void:
	_hitbox.end()
	_ring.visible = false
	boss.hurtbox.iframes = false
	if _solid:
		return
	# Hết giờ mà vẫn còn lồng nhau thì dời hẳn ra
	if _risen and boss.target != null and _player_offset().length() < CLEAR_DISTANCE:
		boss.global_position -= _away() * (CLEAR_DISTANCE - _player_offset().length())
	_become_solid()


func _become_solid() -> void:
	_solid = true
	boss.set_solid(true)


func _show_shadow(frame: int) -> void:
	if frame < attack.startup_f - attack.tracking_stop_f or not _ring.visible:
		_center = boss.arena.clamp_inside(boss.target.global_position, BossBase.EDGE_MARGIN)
		_ring.place(_center, attack.hit_range, boss.arena.surface_height)
		_glint_point.global_position = _center + Vector3.UP * 0.5
	_ring.show_progress(
			part(frame, SHADOW_F, attack.startup_f), frame >= attack.startup_f - attack.flash_before_f,
			0.0)


func _rise() -> void:
	_risen = true
	boss.hurtbox.iframes = false
	_hitbox.push_direction = _away()
	_hitbox.global_position = _center
	_hitbox.reset_physics_interpolation()
	_hitbox.begin(attack, boss.data.attack_power)
	_hitbox.shape_node.disabled = false
	_burst(_center)
	boss.target.feel_tremor(attack.shake * 0.5)


## Từ boss tới người chơi, trên mặt đất.
func _player_offset() -> Vector3:
	var offset := boss.target.global_position - boss.global_position
	return Vector3(offset.x, 0.0, offset.z)


## Hướng từ boss ra phía người chơi; đứng trùng chỗ thì theo hướng boss đang nhìn.
func _away() -> Vector3:
	var offset := _player_offset()
	return boss.facing if offset.length() < 0.05 else offset.normalized()


func _burst(at: Vector3) -> void:
	_splash.global_position = Vector3(at.x, boss.arena.surface_height(at), at.z)
	_splash.restart()
	_sound.global_position = at
	_sound.play()
