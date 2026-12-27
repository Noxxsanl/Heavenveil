class_name Projectile
extends Node3D
## Đạn bay thẳng, ngang mặt đất, không đổi hướng: tên của lính Chấp Pháp, phép của người chơi. Tên
## chạm vách thì cắm lại một lúc, trúng người thì mất; phép (bursts) chạm gì cũng nổ. Bay hết
## projectile_range thì mất; bị né thì bay tiếp. Người bắn giữ đạn lại để dùng lần sau. Scene con đặt
## Hitbox và hình của đạn, mũi quay về -Z.

## Trúng một kẻ rồi nổ hoặc mất.
signal struck(hurtbox: Hurtbox, info: DamageInfo)

const WORLD_MASK := 1
## Cắm trên vách chừng này giây rồi mất.
const STICK_TIME := 1.2
## Nổ xong thì chờ hạt tan chừng này giây.
const BURST_TIME := 0.6

## Chạm vách hay trúng người đều nổ tung thay vì cắm lại. Cần node %Burst là GPUParticles3D one_shot.
@export var bursts := false
## Tiếng nổ, phát qua AudioManager.
@export var burst_sound: AudioStream

var _attack: AttackData
var _direction := Vector3.FORWARD
var _distance_left := 0.0
# Đã dừng bay: đang cắm trên vách, hoặc đang nổ
var _linger_left := 0.0

@onready var _hitbox: Hitbox = %Hitbox
## Mũi đạn, chỗ chạm vách.
@onready var _tip: Node3D = %Tip
## Phần chỉ hiện khi đang bay.
@onready var _streak: Node3D = %Streak
@onready var _stick_sound := get_node_or_null(^"%StickSound") as AudioStreamPlayer3D
@onready var _burst := get_node_or_null(^"%Burst") as GPUParticles3D


func _ready() -> void:
	# Bay độc lập với người bắn
	top_level = true
	_hitbox.hit.connect(_on_hit)
	_stop()


## Trong nhịp vật lý, sau Hitbox: chỗ đạn vừa bay tới được xét ở nhịp sau.
func _physics_process(delta: float) -> void:
	if _linger_left > 0.0:
		_linger_left -= delta
		if _linger_left <= 0.0:
			_stop()
		return
	var step := minf(_attack.projectile_speed * delta, _distance_left)
	var tip := _tip.global_position
	if _hits_wall(tip, tip + _direction * step):
		return
	global_position += _direction * step
	_distance_left -= step
	if _distance_left <= 0.0:
		if bursts:
			_explode()
		else:
			_stop()


## Bắn từ điểm này theo hướng nằm ngang này. source: người bắn, để tính hướng đẩy lùi và để Phản
## kích biết quay về đâu. bonus: xem Hitbox. Đứng sát vách tới mức mũi đạn đã ở bên kia thì chạm vách luôn.
func launch(
		attack: AttackData, attack_power: float, source: Node3D, from: Vector3,
		direction: Vector3, element: StringName = &"vat_ly", bonus: StrikeBonus = null) -> void:
	_attack = attack
	_direction = direction
	_distance_left = attack.projectile_range
	_linger_left = 0.0
	global_transform = Transform3D(Basis.looking_at(direction), from)
	reset_physics_interpolation()
	_hitbox.source = source
	_hitbox.element = element
	_hitbox.bonus = bonus
	_hitbox.begin(attack, attack_power)
	_hitbox.shape_node.disabled = false
	_streak.visible = true
	visible = true
	set_physics_process(true)
	_hits_wall(Vector3(source.global_position.x, from.y, source.global_position.z), _tip.global_position)


func is_flying() -> bool:
	return is_physics_processing() and _linger_left <= 0.0


## Không còn bay, không còn cắm hay nổ: bắn lại được.
func is_idle() -> bool:
	return not is_physics_processing()


## Có vách trên quãng này thì dừng mũi đạn ở đó, nổ hoặc cắm lại.
func _hits_wall(from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to, WORLD_MASK)
	var wall := get_world_3d().direct_space_state.intersect_ray(query)
	if wall.is_empty():
		return false
	global_position += (wall["position"] as Vector3) - _tip.global_position
	if bursts:
		_explode()
	else:
		_stick()
	return true


## Cắm lại trên vách.
func _stick() -> void:
	_hitbox.end()
	_streak.visible = false
	_linger_left = STICK_TIME
	_stick_sound.play()


func _explode() -> void:
	_hitbox.end()
	_streak.visible = false
	_linger_left = BURST_TIME
	_burst.restart()
	if burst_sound != null:
		AudioManager.play_sfx_3d(burst_sound, global_position)


func _stop() -> void:
	_hitbox.end()
	visible = false
	set_physics_process(false)


func _on_hit(hurtbox: Hurtbox, info: DamageInfo) -> void:
	struck.emit(hurtbox, info)
	if bursts:
		_explode()
	else:
		_stop()
