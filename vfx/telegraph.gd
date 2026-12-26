class_name Telegraph
extends Node3D
## Chớp báo đòn của kẻ địch (docs/dac-ta/chien-dau.md, mục 13): tia sáng lóe lên flash_before_f
## khung trước khung hiệu lực. Trắng là đòn né chuẩn được. Đỏ là đòn không né chuẩn được: tia dài
## hơn, kèm âm trầm riêng. Đặt node này ở chỗ thường lóe sáng, tức là vũ khí; chiêu không dùng vũ
## khí thì truyền chỗ khác vào flash(). Đếm theo thời gian game.

const WHITE := Color(1.0, 1.0, 1.0)
const RED := Color(1.0, 0.13, 0.08)
const WHITE_REACH := 0.75
const RED_REACH := 1.0
## Bùng ra trong phần này của thời gian chớp, phần còn lại thì thu dần về END_REACH.
const BURST_PART := 0.3
const END_REACH := 0.4

var _time := 0.0
var _duration := 0.0
var _reach := 0.0
# Chỗ lóe riêng của lần này; null là chỗ đặt node
var _anchor: Node3D

@onready var _glint: MeshInstance3D = %Glint
@onready var _red_sound: AudioStreamPlayer3D = %RedSound


func _ready() -> void:
	cancel()


func _process(delta: float) -> void:
	_time += delta
	if _time >= _duration:
		cancel()
		return
	_follow_anchor()
	var part := _time / _duration
	var size := (
			smoothstep(0.0, BURST_PART, part) if part < BURST_PART
			else lerpf(1.0, END_REACH, inverse_lerp(BURST_PART, 1.0, part)))
	_glint.set_instance_shader_parameter(&"reach", size * _reach)


## at: lóe ở node này thay vì chỗ đặt Telegraph.
func flash(attack: AttackData, at: Node3D = null) -> void:
	_anchor = at
	_time = 0.0
	_duration = attack.flash_before_f / AttackData.FRAMES_PER_SECOND
	_reach = RED_REACH if attack.red else WHITE_REACH
	_glint.set_instance_shader_parameter(&"color", RED if attack.red else WHITE)
	_glint.set_instance_shader_parameter(&"reach", 0.0)
	_follow_anchor()
	_glint.visible = true
	set_process(true)
	if attack.red:
		_red_sound.play()
		AudioManager.duck_music()


func is_flashing() -> bool:
	return _glint.visible


## Tắt ngay, khi đòn bị cắt ngang.
func cancel() -> void:
	_glint.visible = false
	set_process(false)


func _follow_anchor() -> void:
	_glint.global_position = _anchor.global_position if _anchor != null else global_position
