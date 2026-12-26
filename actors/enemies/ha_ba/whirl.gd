extends AttackMove
## Xoáy nước (atk_ha_ba_xoay): boss lướt về giữa đấu trường, hút người chơi lại gần với tốc độ pull_speed
## trong hai giây, rồi đập xuống quanh mình, rộng hit_range. Xoáy, vòng đỏ, sức hút và cú đập đều lấy tâm
## là chỗ boss đã dừng lại.

## Mốc trong lúc khởi động, khớp với animation, tính bằng khung: dừng ở giữa đấu trường, bắt đầu hút.
const CENTER_F := 40
const PULL_F := 60
const FADE_F := 14
## Lướt không nhanh hơn chừng này, m/giây. Bị người chơi chắn đường thì dừng ở chỗ tới được.
const GLIDE_SPEED_MAX := 18.0
## Người chơi đã ở gần tâm hơn chừng này mét thì thôi hút.
const PULL_NEAREST := 1.0

var _center := Vector3.ZERO
var _slammed := false

@onready var _hitbox: Hitbox = %WhirlHitbox
@onready var _ring: WarningRing = %WhirlRing
@onready var _swirl: MeshInstance3D = %Swirl
@onready var _splash: GPUParticles3D = %WhirlSplash
@onready var _loop_sound: AudioStreamPlayer3D = %WhirlSound
@onready var _slam_sound: AudioStreamPlayer3D = %WhirlSlam


func _ready() -> void:
	top_level = true
	_hitbox.end()
	_swirl.visible = false


func begin() -> void:
	_slammed = false


func tick(frame: int, delta: float) -> void:
	if frame < CENTER_F:
		_glide(CENTER_F - frame, delta)
	else:
		# Không trượt theo đà, để thân boss đứng đúng tâm vòng đỏ
		boss.halt()
		boss.brake(delta)
	if frame >= PULL_F and frame < attack.startup_f:
		if not _swirl.visible:
			_show_swirl()
		_pull()
		_ring.show_progress(
				part(frame, PULL_F, attack.startup_f), frame >= attack.startup_f - attack.flash_before_f, 0.0)
	elif frame >= attack.startup_f:
		if not _slammed:
			_slam()
		_ring.show_progress(0.0, false, 1.0 - part(frame, attack.startup_f, attack.startup_f + FADE_F))


func finish() -> void:
	_hitbox.end()
	_ring.visible = false
	_swirl.visible = false
	fade_out(_loop_sound)
	if boss.target != null:
		boss.target.pull = Vector3.ZERO


## Lướt về giữa, vừa tới nơi khi hết frames_left khung.
func _glide(frames_left: int, delta: float) -> void:
	var offset := boss.arena.global_position - boss.global_position
	offset.y = 0.0
	var velocity := offset * AttackData.FRAMES_PER_SECOND / frames_left
	boss.move(velocity.limit_length(GLIDE_SPEED_MAX), delta)


func _show_swirl() -> void:
	_center = boss.global_position
	_swirl.global_position = Vector3(_center.x, boss.arena.surface_height(_center) + 0.04, _center.z)
	_swirl.reset_physics_interpolation()
	_swirl.visible = true
	_ring.place(_center, attack.hit_range, boss.arena.surface_height)
	_loop_sound.global_position = _center
	_loop_sound.play()


func _pull() -> void:
	var offset := _center - boss.target.global_position
	offset.y = 0.0
	var pulled := offset.length() > PULL_NEAREST and not boss.target.health.is_dead()
	boss.target.pull = offset.normalized() * attack.pull_speed if pulled else Vector3.ZERO


func _slam() -> void:
	_slammed = true
	_swirl.visible = false
	_loop_sound.stop()
	boss.target.pull = Vector3.ZERO
	_hitbox.global_position = _center
	_hitbox.reset_physics_interpolation()
	_hitbox.begin(attack, boss.data.attack_power)
	_hitbox.shape_node.disabled = false
	_splash.global_position = _center
	_splash.restart()
	_slam_sound.global_position = _center
	_slam_sound.play()
	boss.target.feel_tremor(attack.shake * 0.6)
