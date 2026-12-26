class_name FogGate
extends StaticBody3D
## Cửa sương của đấu trường: mở thì chỉ là màn sương mỏng, đi xuyên qua được; đóng thì sương dày và chặn
## đường tới khi trận đấu xong. Mặt sương dựng theo trục X của node.

const OPEN_DENSITY := 0.6
const CLOSED_DENSITY := 1.0
const FADE_TIME := 0.6

var _density := 0.0
var _tween: Tween

@onready var _shape: CollisionShape3D = %Barrier
@onready var _veils: Array[MeshInstance3D] = [%Veil, %VeilBack]
@onready var _sound: AudioStreamPlayer3D = %GateSound


func _ready() -> void:
	_shape.disabled = true
	_set_density(OPEN_DENSITY)


func is_closed() -> bool:
	return not _shape.disabled


func close() -> void:
	_shape.set_deferred(&"disabled", false)
	_sound.play()
	_fade_to(CLOSED_DENSITY)


func open() -> void:
	_shape.set_deferred(&"disabled", true)
	_fade_to(OPEN_DENSITY)


func _fade_to(density: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_density, _density, density, FADE_TIME)


func _set_density(density: float) -> void:
	_density = density
	for veil: MeshInstance3D in _veils:
		veil.set_instance_shader_parameter(&"density", density)
