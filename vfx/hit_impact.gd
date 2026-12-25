class_name HitImpact
extends Node3D
## Phản hồi ở chỗ trúng đòn: ngôi sao va chạm, hạt văng và tiếng theo chất liệu của Hurtbox (docs/
## dac-ta/chien-dau.md, mục 12; docs/am-thanh.md, mục 5). Đặt sẵn trong scene của mục tiêu rồi dùng
## lại, không tạo node mới cho mỗi đòn. Từ S5 tiếng chuyển sang AudioManager.play_hit().

## Màu hạt văng ra, lấy từ bảng màu.
const CHIP_COLORS: Dictionary[StringName, Color] = {
	&"thit": Color8(134, 48, 43),
	&"kim_loai": Color8(247, 164, 74),
	&"go": Color8(203, 167, 119),
	&"da": Color8(156, 161, 151),
	&"nuoc": Color8(118, 174, 165),
}
const HIT_SOUNDS: Dictionary[StringName, AudioStream] = {
	&"thit": preload("res://audio/sfx/sfx_hit_thit.tres"),
	&"kim_loai": preload("res://audio/sfx/sfx_hit_kim_loai.tres"),
	&"go": preload("res://audio/sfx/sfx_hit_go.tres"),
	&"da": preload("res://audio/sfx/sfx_hit_da.tres"),
	&"nuoc": preload("res://audio/sfx/sfx_hit_nuoc.tres"),
}
## Ngôi sao hiện trong chừng này giây của thời gian game; cộng lúc khựng hình là đủ thấy.
const STAR_TIME := 0.05

@export var hurtbox: Hurtbox
## Tiếng riêng, thay cho tiếng theo chất liệu; người chơi có tiếng kêu.
@export var sound_override: AudioStream

var _star_left := 0.0

@onready var _star: MeshInstance3D = %Star
@onready var _chips: GPUParticles3D = %Chips
@onready var _sound: AudioStreamPlayer3D = %Sound


func _ready() -> void:
	# Đứng yên ở chỗ trúng, không đi theo mục tiêu
	top_level = true
	_star.visible = false
	# Bản riêng, vì mỗi mục tiêu một màu hạt
	_chips.process_material = _chips.process_material.duplicate() as ParticleProcessMaterial
	hurtbox.hit_received.connect(_on_hit_received)


func _process(delta: float) -> void:
	if _star_left <= 0.0:
		return
	_star_left -= delta
	_star.visible = _star_left > 0.0


func _on_hit_received(info: DamageInfo) -> void:
	# Trục -Z theo chiều đòn đánh, nên hạt văng về phía sau mục tiêu
	var forward := info.direction if not info.direction.is_zero_approx() else Vector3.FORWARD
	global_transform = Transform3D(Basis.looking_at(forward), info.position)
	reset_physics_interpolation()
	_star.rotation.z = randf_range(-0.6, 0.6)
	_star.visible = true
	_star_left = STAR_TIME
	(_chips.process_material as ParticleProcessMaterial).color = CHIP_COLORS[hurtbox.surface]
	_chips.restart()
	var stream := sound_override if sound_override != null else HIT_SOUNDS[hurtbox.surface]
	# Gán stream là dừng mọi tiếng đang ngân, kể cả khi vẫn là stream cũ
	if _sound.stream != stream:
		_sound.stream = stream
	_sound.play()
