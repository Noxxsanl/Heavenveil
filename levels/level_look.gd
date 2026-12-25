class_name LevelLook
extends Node
## Không khí của một khu và mức đồ họa đang dùng. Mỗi level đặt một node này, trỏ tới môi trường,
## CameraRig và vật liệu nước của nó. Bóng mây là của riêng từng khu; các thứ khác theo
## GraphicsPreset. Trước khi có Settings (S6), mức đồ họa lấy từ biến preset; F11 đổi khi thử.
## Đèn và hạt cần theo mức đồ họa thì cho vào nhóm lamp_lights, ambient_particles.

## Danh sách mức đồ họa, từ nhẹ tới nặng.
const PRESET_PATHS: Array[String] = [
	"res://data/graphics/thap.tres", "res://data/graphics/chuan.tres",
]
const WATER_SHADER := preload("res://shaders/water.gdshader")
const WATER_PLAIN_SHADER := preload("res://shaders/water_plain.gdshader")

@export var world_environment: WorldEnvironment
@export var camera_rig: CameraRig
## Vật liệu mặt nước của khu; bỏ trống nếu khu không có nước.
@export var water_material: ShaderMaterial
@export var preset: GraphicsPreset
## Độ đậm của bóng mây trôi trên mặt đất; 0 là trời quang hoặc trong nhà.
@export_range(0.0, 1.0, 0.05) var cloud_shadow := 0.0

# LevelLook vào cảnh sau cùng. Khi chuyển khu, level cũ có thể rời đi sau khi level mới đã vào;
# nhờ biến này nó không xóa bóng mây của level mới
static var _active: LevelLook


func _enter_tree() -> void:
	_active = self
	RenderingServer.global_shader_parameter_set(&"cloud_shadow", cloud_shadow)


func _ready() -> void:
	# Bản sao riêng, để bật tắt sương không ghi vào Environment dùng chung của scene
	world_environment.environment = world_environment.environment.duplicate() as Environment
	if preset != null:
		# Đợi các node anh em sẵn sàng rồi mới chỉnh
		apply_preset.call_deferred(preset)


func _exit_tree() -> void:
	if _active != self:
		return
	_active = null
	RenderingServer.global_shader_parameter_set(&"cloud_shadow", 0.0)


func apply_preset(value: GraphicsPreset) -> void:
	preset = value
	world_environment.environment.volumetric_fog_enabled = preset.volumetric_fog
	world_environment.environment.glow_enabled = preset.glow
	RenderingServer.directional_shadow_atlas_set_size(preset.shadow_map_size, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(preset.shadow_filter)
	RenderingServer.positional_soft_shadow_filter_set_quality(preset.shadow_filter)
	if camera_rig != null:
		camera_rig.tilt_shift = preset.tilt_shift
	if water_material != null:
		# Vật liệu dùng chung, nhưng mức đồ họa cũng chung cho cả game nên không cần bản sao
		water_material.shader = WATER_SHADER if preset.water_reflections else WATER_PLAIN_SHADER
	for node: Node in get_tree().get_nodes_in_group(&"lamp_lights"):
		(node as Light3D).shadow_enabled = preset.lamp_shadows
	for node: Node in get_tree().get_nodes_in_group(&"ambient_particles"):
		(node as GPUParticles3D).amount_ratio = preset.particle_ratio


## Chuyển sang mức kế tiếp trong PRESET_PATHS, hết thì quay lại đầu (phím F11).
func cycle_preset() -> void:
	var current: int = PRESET_PATHS.find(preset.resource_path) if preset != null else -1
	var next: String = PRESET_PATHS[(current + 1) % PRESET_PATHS.size()]
	apply_preset(load(next) as GraphicsPreset)
