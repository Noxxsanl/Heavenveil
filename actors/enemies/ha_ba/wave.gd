extends AttackMove
## Sóng lan (atk_ha_ba_song): bức sóng dâng lên ở mép đấu trường sau lưng boss rồi chạy với tốc độ
## projectile_speed qua hết đấu trường, theo hướng boss đang nhìn. Bề ngang ôm theo hình tròn nên không có
## chỗ nào đứng yên mà thoát.

## Sóng hiện dần từ khung này của lúc khởi động.
const RISE_F := 28
## Sóng thấp dần khi tới mép bên kia trong quãng này, mét.
const SINK_DISTANCE := 1.5

## Ngọn sóng cao chừng này, chỉ để nhìn; vùng trúng đòn là hình của WaveHitbox.
@export_range(0.5, 5.0, 0.1, "suffix:m") var height := 3.0

var _direction := Vector3.FORWARD
var _running := false
var _box: BoxShape3D

@onready var _hitbox: Hitbox = %WaveHitbox
@onready var _crest: Node3D = %WaveCrest
@onready var _sound: AudioStreamPlayer3D = %WaveSound


func _ready() -> void:
	top_level = true
	# Bản riêng, vì bề ngang đổi suốt lúc chạy
	_box = _hitbox.shape_node.shape.duplicate() as BoxShape3D
	_hitbox.shape_node.shape = _box
	finish()


func begin() -> void:
	_running = false


func tick(frame: int, delta: float) -> void:
	if frame < attack.startup_f - attack.tracking_stop_f:
		_direction = boss.facing
	if frame >= RISE_F:
		var time := maxf(frame - attack.startup_f, 0.0) / AttackData.FRAMES_PER_SECOND
		_place(time * attack.projectile_speed, part(frame, RISE_F, attack.startup_f))
	if not _running and frame >= attack.startup_f:
		_running = true
		_hitbox.push_direction = _direction
		_hitbox.begin(attack, boss.data.attack_power)
		_hitbox.shape_node.disabled = false
		_sound.play()
	boss.brake(delta)


func finish() -> void:
	_hitbox.end()
	_crest.visible = false
	fade_out(_sound)


## travelled: đã chạy bao xa, từ mép này; rise: đã dâng cao tới đâu, 0..1.
func _place(travelled: float, rise: float) -> void:
	var radius := boss.arena.radius
	var along := minf(travelled, radius * 2.0) - radius
	var width := maxf(2.0 * sqrt(maxf(radius * radius - along * along, 0.0)), 5.0)
	var sink := clampf((radius - along) / SINK_DISTANCE, 0.15, 1.0)
	global_transform = Transform3D(
			Basis.looking_at(_direction), boss.arena.global_position + _direction * along)
	_box.size.x = width
	_crest.scale = Vector3(width, height * maxf(rise, 0.05) * sink, 1.0)
	if not _crest.visible:
		_crest.visible = true
		reset_physics_interpolation()
