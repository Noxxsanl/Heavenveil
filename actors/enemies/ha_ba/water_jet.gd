extends AttackMove
## Phun tia nước (atk_ha_ba_phun): tia dài quét một góc hit_arc trong khung hiệu lực, cứ hit_step_f khung
## một nhát. Đặt dưới HitboxPivot để tự quay theo hướng nhìn của boss.

## Tia vươn hết chiều dài trong chừng này khung.
const REACH_F := 6

# Hướng lúc ngừng xoay theo người chơi; tia quét đều hai bên hướng này
var _aim := Vector3.FORWARD
var _side := 1.0
# Đã tới nhát thứ mấy. Khựng hình làm số khung đứng yên vài nhịp, nên không so khung cho chia hết được
var _last_hit := -1

@onready var _hitbox: Hitbox = %JetHitbox
@onready var _beam: MeshInstance3D = %Beam
@onready var _spray: GPUParticles3D = %Spray
@onready var _sound: AudioStreamPlayer3D = %JetSound


func _ready() -> void:
	finish()


func begin() -> void:
	_side = 1.0 if randf() < 0.5 else -1.0
	_last_hit = -1


func tick(frame: int, delta: float) -> void:
	if frame < attack.startup_f - attack.tracking_stop_f:
		_aim = boss.facing
	else:
		# Đầu quay sẵn về phía bắt đầu quét, đó cũng là dấu hiệu tia sẽ quét từ bên nào
		var sweep := part(frame, attack.startup_f, attack.startup_f + attack.active_f)
		var turned := minf(part(frame, attack.startup_f - attack.tracking_stop_f, attack.startup_f), 1.0)
		var angle := deg_to_rad(attack.hit_arc) * (sweep - 0.5) * _side * turned
		boss.facing = _aim.rotated(Vector3.UP, angle)
	if frame >= attack.startup_f:
		# hit_step_f bằng 0 là cả tia chỉ một nhát
		var hit := 0
		if attack.hit_step_f > 0:
			hit = floori(float(frame - attack.startup_f) / attack.hit_step_f)
		if hit != _last_hit:
			_last_hit = hit
			_hitbox.begin(attack, boss.data.attack_power)
			_hitbox.shape_node.disabled = false
		if not _beam.visible:
			_beam.visible = true
			_spray.emitting = true
			_sound.play()
		_beam.set_instance_shader_parameter(
				&"reach", part(frame, attack.startup_f - 1, attack.startup_f + REACH_F))
	boss.brake(delta)


func finish() -> void:
	_hitbox.end()
	_beam.visible = false
	_spray.emitting = false
	fade_out(_sound)
