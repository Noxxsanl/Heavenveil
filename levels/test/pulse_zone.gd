class_name PulseZone
extends Node3D
## Vùng gây đòn theo nhịp, để thử né (S3-06): vòng trên mặt đất đầy dần trong lúc khởi động, chớp trắng
## trước khi đánh, rồi gây đòn trong khung hiệu lực. Mọi mốc lấy từ AttackData, đếm bằng thời gian game.

## Vệt sáng lúc đánh tan trong chừng này khung.
const FADE_F := 12

@export var attack: AttackData
## Kẻ ra đòn: chỉ lấy sức đánh.
@export var attacker: EnemyData

var _time := 0.0

@onready var _hitbox: Hitbox = %Hitbox
@onready var _ring: MeshInstance3D = %Ring


func _ready() -> void:
	if attack == null or attacker == null:
		push_error("%s: chưa gán attack hoặc attacker" % get_path())
		set_physics_process(false)
		return
	_start_cycle()


func _physics_process(delta: float) -> void:
	_time += delta
	# Cộng một chút để sai số làm tròn của phép cộng dồn không làm hụt một khung
	var frame := floori(_time * AttackData.FRAMES_PER_SECOND + 0.01)
	if frame >= attack.total_f():
		_start_cycle()
		return
	var strike_from := attack.startup_f
	var strike_to := attack.startup_f + attack.active_f
	var active := frame >= strike_from and frame < strike_to
	_hitbox.shape_node.disabled = not active
	var warned := frame >= strike_from - attack.flash_before_f and frame < strike_from
	var faded := clampf(1.0 - float(frame - strike_to) / FADE_F, 0.0, 1.0)
	_show(
			clampf(float(frame) / strike_from, 0.0, 1.0) if frame < strike_to else 0.0,
			1.0 if warned else 0.0,
			0.0 if frame < strike_from else faded)


func _start_cycle() -> void:
	_time = 0.0
	_hitbox.begin(attack, attacker.attack_power)
	_show(0.0, 0.0, 0.0)


func _show(fill: float, warn: float, strike: float) -> void:
	_ring.set_instance_shader_parameter(&"fill", fill)
	_ring.set_instance_shader_parameter(&"warn", warn)
	_ring.set_instance_shader_parameter(&"strike", strike)
