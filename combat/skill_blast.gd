class_name SkillBlast
extends Node3D
## Phép đánh thẳng xuống một chỗ, không có đường bay: Chưởng Tâm Lôi (docs/dac-ta/trang-bi-va-che-tao.md,
## mục 4). Người chơi giữ node này lại để dùng lần sau. Scene đặt %Hitbox, %Bolt là phần sáng lóe lên rồi
## tắt, %Burst là hạt tóe.

## Trúng một kẻ.
signal struck(hurtbox: Hurtbox, info: DamageInfo)

## Vùng gây đòn bật chừng này giây: vừa đủ vài nhịp vật lý để bắt được kẻ đứng trong vùng, không phải số
## cân bằng.
const STRIKE_TIME := 0.08
## Tia sét còn sáng, rồi hạt còn bay chừng này giây.
const BOLT_TIME := 0.22
const LIFE_TIME := 0.8

## Tiếng nổ, phát qua AudioManager.
@export var sound: AudioStream

var _time := 0.0

@onready var _hitbox: Hitbox = %Hitbox
@onready var _bolt: Node3D = %Bolt
@onready var _burst: GPUParticles3D = %Burst


func _ready() -> void:
	# Đứng ở chỗ đánh xuống, không đi theo người niệm
	top_level = true
	_hitbox.hit.connect(struck.emit)
	stop()


func _physics_process(delta: float) -> void:
	_time += delta
	if _time >= STRIKE_TIME:
		_hitbox.shape_node.disabled = true
	_bolt.visible = _time < BOLT_TIME
	# Tia sét mảnh dần rồi tắt
	var width := maxf(1.0 - _time / BOLT_TIME, 0.05)
	_bolt.scale = Vector3(width, 1.0, width)
	if _time >= LIFE_TIME:
		stop()


## Đánh xuống mặt đất ở điểm này.
func strike(
		attack: AttackData, attack_power: float, source: Node3D, at: Vector3, element: StringName,
		bonus: StrikeBonus) -> void:
	_time = 0.0
	# Mỗi lần xoay một hướng để hai tia không giống hệt nhau
	global_transform = Transform3D(Basis(Vector3.UP, randf() * TAU), at)
	reset_physics_interpolation()
	_hitbox.source = source
	_hitbox.element = element
	_hitbox.bonus = bonus
	_hitbox.begin(attack, attack_power)
	_hitbox.shape_node.disabled = false
	visible = true
	_bolt.visible = true
	_burst.restart()
	if sound != null:
		AudioManager.play_sfx_3d(sound, at)
	set_physics_process(true)


func is_idle() -> bool:
	return not is_physics_processing()


## Tắt ngay, dù đang đánh dở.
func stop() -> void:
	_hitbox.end()
	visible = false
	set_physics_process(false)
