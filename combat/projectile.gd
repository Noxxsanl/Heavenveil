class_name Projectile
extends Node3D
## Đạn bay thẳng, ngang mặt đất, không đổi hướng: tên của lính Chấp Pháp, về sau là phép. Chạm vách
## thì cắm lại một lúc, trúng người thì mất, bay hết projectile_range cũng mất; bị né thì bay tiếp.
## Người bắn giữ một viên và dùng lại, nên mỗi lúc chỉ có một viên đang bay. Scene con đặt Hitbox và
## hình của đạn, mũi quay về -Z.

const WORLD_MASK := 1
## Cắm trên vách chừng này giây rồi mất.
const STICK_TIME := 1.2

var _attack: AttackData
var _direction := Vector3.FORWARD
var _distance_left := 0.0
var _stick_left := 0.0

@onready var _hitbox: Hitbox = %Hitbox
## Mũi đạn, chỗ chạm vách.
@onready var _tip: Node3D = %Tip
@onready var _streak: Node3D = %Streak
@onready var _stick_sound: AudioStreamPlayer3D = %StickSound


func _ready() -> void:
	# Bay độc lập với người bắn
	top_level = true
	_hitbox.hit.connect(_on_hit)
	_stop()


## Trong nhịp vật lý, sau Hitbox: chỗ đạn vừa bay tới được xét ở nhịp sau.
func _physics_process(delta: float) -> void:
	if _stick_left > 0.0:
		_stick_left -= delta
		if _stick_left <= 0.0:
			_stop()
		return
	var step := minf(_attack.projectile_speed * delta, _distance_left)
	var from := _tip.global_position
	var query := PhysicsRayQueryParameters3D.create(from, from + _direction * step, WORLD_MASK)
	var wall := get_world_3d().direct_space_state.intersect_ray(query)
	if not wall.is_empty():
		_stick((wall["position"] as Vector3) - from)
		return
	global_position += _direction * step
	_distance_left -= step
	if _distance_left <= 0.0:
		_stop()


## Bắn từ điểm này theo hướng nằm ngang này. source: người bắn, để tính hướng đẩy lùi và để Phản
## kích biết quay về đâu.
func launch(
		attack: AttackData, attack_power: float, source: Node3D, from: Vector3,
		direction: Vector3) -> void:
	_attack = attack
	_direction = direction
	_distance_left = attack.projectile_range
	_stick_left = 0.0
	global_transform = Transform3D(Basis.looking_at(direction), from)
	reset_physics_interpolation()
	_hitbox.source = source
	_hitbox.begin(attack, attack_power)
	_hitbox.shape_node.disabled = false
	_streak.visible = true
	visible = true
	set_physics_process(true)


func is_flying() -> bool:
	return is_physics_processing() and _stick_left <= 0.0


## Cắm vào vách: tiến nốt quãng này rồi đứng lại.
func _stick(rest: Vector3) -> void:
	global_position += rest
	_hitbox.end()
	_streak.visible = false
	_stick_left = STICK_TIME
	_stick_sound.play()


func _stop() -> void:
	_hitbox.end()
	visible = false
	set_physics_process(false)


func _on_hit(_hurtbox: Hurtbox, _info: DamageInfo) -> void:
	_stop()
