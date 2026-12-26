class_name PulseZone
extends Node3D
## Vùng gây đòn theo nhịp, để thử né (S3-06, S4-01): vòng trên mặt đất đầy dần trong lúc khởi động,
## chớp báo trước khi đánh, rồi gây đòn trong khung hiệu lực. Chớp trắng là đòn né chuẩn được; chớp
## đỏ kèm âm trầm là đòn không né chuẩn được. Mọi mốc lấy từ AttackData, đếm bằng thời gian game.

## Vệt sáng lúc đánh tan trong chừng này khung.
const FADE_F := 12
## Màu chớp báo: docs/dac-ta/chien-dau.md, mục 13.
const WHITE_WARNING := Color(1.0, 1.0, 1.0, 0.9)
const RED_WARNING := Color(1.0, 0.13, 0.08, 0.95)

@export var attack: AttackData
## Có thì cứ một lượt attack lại một lượt đòn này.
@export var alternate: AttackData
## Kẻ ra đòn: chỉ lấy sức đánh.
@export var attacker: EnemyData

var _time := 0.0
# Đòn của lượt này
var _current: AttackData
var _warned := false

@onready var _hitbox: Hitbox = %Hitbox
@onready var _ring: MeshInstance3D = %Ring
@onready var _red_sound: AudioStreamPlayer3D = %RedSound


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
	if frame >= _current.total_f():
		_start_cycle()
		return
	var strike_from := _current.startup_f
	var strike_to := _current.startup_f + _current.active_f
	var active := frame >= strike_from and frame < strike_to
	_hitbox.shape_node.disabled = not active
	var warned := frame >= strike_from - _current.flash_before_f and frame < strike_from
	if warned and not _warned and _current.red:
		_red_sound.play()
	_warned = warned
	var faded := clampf(1.0 - float(frame - strike_to) / FADE_F, 0.0, 1.0)
	_show(
			clampf(float(frame) / strike_from, 0.0, 1.0) if frame < strike_to else 0.0,
			1.0 if warned else 0.0,
			0.0 if frame < strike_from else faded)


func _start_cycle() -> void:
	_time = 0.0
	_current = alternate if alternate != null and _current == attack else attack
	_hitbox.begin(_current, attacker.attack_power)
	_ring.set_instance_shader_parameter(
			&"warn_color", RED_WARNING if _current.red else WHITE_WARNING)
	_show(0.0, 0.0, 0.0)


func _show(fill: float, warn: float, strike: float) -> void:
	_ring.set_instance_shader_parameter(&"fill", fill)
	_ring.set_instance_shader_parameter(&"warn", warn)
	_ring.set_instance_shader_parameter(&"strike", strike)
