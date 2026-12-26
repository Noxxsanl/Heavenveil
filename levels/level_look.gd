class_name LevelLook
extends Node
## Không khí của một khu và mức đồ họa đang dùng. Mỗi level đặt một node này, trỏ tới môi trường,
## CameraRig và vật liệu nước của nó. Bóng mây là của riêng từng khu; các thứ khác theo
## GraphicsPreset, chọn trong Cài đặt (khóa video/preset). F11 đổi tạm khi thử, không ghi vào Cài đặt.
## Đèn và hạt cần theo mức đồ họa thì cho vào nhóm lamp_lights, ambient_particles.

## Mức đồ họa theo giá trị của khóa video/preset, từ nhẹ tới nặng.
const PRESET_PATHS: Dictionary[String, String] = {
	"thap": "res://data/graphics/thap.tres", "chuan": "res://data/graphics/chuan.tres",
}
const WATER_SHADER := preload("res://shaders/water.gdshader")
const WATER_PLAIN_SHADER := preload("res://shaders/water_plain.gdshader")

@export var world_environment: WorldEnvironment
@export var camera_rig: CameraRig
## Vật liệu mặt nước của khu; bỏ trống nếu khu không có nước.
@export var water_material: ShaderMaterial
## Độ đậm của bóng mây trôi trên mặt đất; 0 là trời quang hoặc trong nhà.
@export_range(0.0, 1.0, 0.05) var cloud_shadow := 0.0

## Mức đang áp; null khi chưa áp.
var preset: GraphicsPreset

# LevelLook vào cảnh sau cùng. Khi chuyển khu, level cũ có thể rời đi sau khi level mới đã vào;
# nhờ biến này nó không xóa bóng mây của level mới
static var _active: LevelLook


func _enter_tree() -> void:
	_active = self
	RenderingServer.global_shader_parameter_set(&"cloud_shadow", cloud_shadow)


func _ready() -> void:
	# Bản sao riêng, để bật tắt sương không ghi vào Environment dùng chung của scene
	world_environment.environment = world_environment.environment.duplicate() as Environment
	EventBus.settings_changed.connect(_on_settings_changed)
	# Đợi các node anh em sẵn sàng rồi mới chỉnh
	_apply_setting.call_deferred()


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
	var paths := PRESET_PATHS.values()
	var current := paths.find(preset.resource_path) if preset != null else -1
	apply_preset(load(paths[(current + 1) % paths.size()]) as GraphicsPreset)


func _on_settings_changed(section: String, key: String) -> void:
	if section == "video" and key == "preset":
		_apply_setting()


func _apply_setting() -> void:
	apply_preset(load(PRESET_PATHS[Settings.value("video", "preset")]) as GraphicsPreset)
