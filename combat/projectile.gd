class_name Projectile
extends Node3D
## Đạn bay thẳng, không đổi hướng: tên của lính Chấp Pháp, phép của người chơi, vết nứt chạy trên đất. Bay
## ngang mặt đất, trừ khi kẻ bị nhắm đứng cao hơn hay thấp hơn. Tên chạm vách thì cắm lại một lúc, trúng
## người thì mất; phép (bursts) chạm gì cũng nổ. Bay hết projectile_range thì mất; bị né thì bay tiếp. Người
## bắn giữ đạn lại để dùng lần sau. Scene con đặt Hitbox và hình của đạn, mũi quay về -Z.

## Trúng một kẻ rồi nổ hoặc mất.
signal struck(hurtbox: Hurtbox, info: DamageInfo)

## Nhóm để tìm đạn đang bay: Bát Phương Côn gạt tên.
const GROUP := &"projectiles"
const WORLD_MASK := 1
## Đạn bám đất dò xuống dưới mũi chừng này mét; không thấy đất thì là tới mép vực, dừng ở đó.
const GROUND_REACH := 3.0
## Người bắn và kẻ bị nhắm đứng chênh nhau quá chừng này mét thì đạn bay chếch.
const LEVEL_GAP := 0.2
## Đạn ra khỏi miệng thú thì nhập vào đường bay sau chừng này mét.
const RISE_DISTANCE := 1.6
## Cắm trên vách chừng này giây rồi mất.
const STICK_TIME := 1.2
## Nổ xong thì chờ hạt tan chừng này giây.
const BURST_TIME := 0.6

## Chạm vách hay trúng người đều nổ tung thay vì cắm lại. Cần node %Burst là GPUParticles3D one_shot.
@export var bursts := false
## Tiếng nổ, phát qua AudioManager.
@export var burst_sound: AudioStream
## Hình của đạn chạy sát mặt đất; vùng gây đòn vẫn bay ngang ngực.
@export var hugs_ground := false
## Hình của đạn bắt đầu thấp hơn đường bay chừng này mét: miệng cóc, đầu rắn ở thấp hơn ngực người. Vùng gây
## đòn thì bay ngang ngực ngay từ đầu.
@export_range(0.0, 2.0, 0.05, "suffix:m") var rises_from := 0.0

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
## Hạt rải lại trên đường bay, còn thấy một lúc sau khi đạn mất; không bắt buộc.
@onready var _trail := get_node_or_null(^"%Trail") as GPUParticles3D


func _ready() -> void:
	# Bay độc lập với người bắn
	top_level = true
	add_to_group(GROUP)
	_hitbox.hit.connect(_on_hit)
	stop()


## Trong nhịp vật lý, sau Hitbox: chỗ đạn vừa bay tới được xét ở nhịp sau.
func _physics_process(delta: float) -> void:
	if _linger_left > 0.0:
		_linger_left -= delta
		if _linger_left <= 0.0:
			stop()
		return
	var step := minf(_attack.projectile_speed * delta, _distance_left)
	var tip := _tip.global_position
	if _hits_wall(tip, tip + _direction * step):
		return
	global_position += _direction * step
	_distance_left -= step
	_lift_streak()
	if _distance_left <= 0.0 or (hugs_ground and not _lay_on_ground()):
		_finish()


## Bắn từ điểm này theo hướng nằm ngang này. source: người bắn, để tính hướng đẩy lùi và để Phản
## kích biết quay về đâu. bonus: xem Hitbox. aim: kẻ bị nhắm; đứng khác độ cao thì đạn bay chếch cho vừa tầm.
## Đứng sát vách tới mức mũi đạn đã ở bên kia thì chạm vách luôn.
func launch(
		attack: AttackData, attack_power: float, source: Node3D, from: Vector3,
		direction: Vector3, element: StringName = &"vat_ly", bonus: StrikeBonus = null,
		aim: Node3D = null) -> void:
	_attack = attack
	_direction = direction if aim == null else _tilted(direction, from, source, aim)
	_distance_left = attack.projectile_range
	_linger_left = 0.0
	global_transform = Transform3D(Basis.looking_at(_direction), from)
	reset_physics_interpolation()
	_hitbox.source = source
	_hitbox.element = element
	_hitbox.bonus = bonus
	_hitbox.begin(attack, attack_power)
	_hitbox.shape_node.disabled = false
	_streak.visible = true
	visible = true
	set_physics_process(true)
	if hugs_ground:
		_lay_on_ground()
	_lift_streak()
	if _trail != null:
		_trail.restart()
	_hits_wall(Vector3(source.global_position.x, from.y, source.global_position.z), _tip.global_position)


## Bay cùng loạt với viên kia: ai đã trúng một viên thì các viên còn lại bay qua. Gọi sau launch().
func join_volley(other: Projectile) -> void:
	_hitbox.share_struck(other._hitbox)


func is_flying() -> bool:
	return is_physics_processing() and _linger_left <= 0.0


## Kẻ đã bắn.
func shooter() -> Node3D:
	return _hitbox.source


## Không còn bay, không còn cắm hay nổ: bắn lại được.
func is_idle() -> bool:
	return not is_physics_processing()


## Hướng này, ngửa lên hay chúc xuống theo độ cao của kẻ bị nhắm.
func _tilted(direction: Vector3, from: Vector3, source: Node3D, aim: Node3D) -> Vector3:
	var rise := aim.global_position.y - source.global_position.y
	var distance := Vector2(aim.global_position.x - from.x, aim.global_position.z - from.z).length()
	if absf(rise) < LEVEL_GAP or distance < absf(rise):
		return direction
	return (direction + Vector3.UP * rise / distance).normalized()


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


## Đặt hình của đạn sát đất dưới mũi. Trả về false khi dưới đó không có đất.
func _lay_on_ground() -> bool:
	var from := _tip.global_position
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * GROUND_REACH, WORLD_MASK)
	var ground := get_world_3d().direct_space_state.intersect_ray(query)
	if ground.is_empty():
		return false
	var height := (ground["position"] as Vector3).y
	for part: Node3D in [_streak, _trail, _burst] as Array[Node3D]:
		if part != null:
			part.global_position.y = height
	return true


func _lift_streak() -> void:
	if rises_from > 0.0:
		var flown := _attack.projectile_range - _distance_left
		_streak.position.y = -rises_from * (1.0 - smoothstep(0.0, RISE_DISTANCE, flown))


## Hết đường bay.
func _finish() -> void:
	if bursts:
		_explode()
	else:
		stop()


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
	if _trail != null:
		_trail.emitting = false
	if burst_sound != null:
		AudioManager.play_sfx_3d(burst_sound, global_position)


## Tắt ngay, dù đang bay, đang cắm hay đang nổ.
func stop() -> void:
	_hitbox.end()
	visible = false
	set_physics_process(false)


func _on_hit(hurtbox: Hurtbox, info: DamageInfo) -> void:
	struck.emit(hurtbox, info)
	if not _attack.pierce:
		_finish()
