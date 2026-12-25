class_name PerformanceOverlay
extends CanvasLayer
## Bảng FPS ở góc màn hình (S2-04), DebugKeys bật tắt bằng F10. Đo trong từng giây một: FPS trung
## bình, khung hình chậm nhất, thời gian CPU và GPU để dựng cả cửa sổ lẫn ảnh thấp của PixelView.

const REFRESH := 1.0

## Góc trái trên, dưới các thanh của HUD.
const LABEL_POSITION := Vector2(32, 104)

## Để đo đúng viewport đang dựng 3D; bỏ trống thì chỉ đo cửa sổ.
var camera_rig: CameraRig
## Để ghi tên mức đồ họa; cảnh không có thì bỏ trống.
var level_look: LevelLook

var _label := Label.new()
var _last_tick := 0
var _elapsed := 0.0
var _frames := 0
var _slowest := 0.0
var _gpu_time := 0.0
var _cpu_time := 0.0
# Viewport đã bật đo thời gian dựng hình, để tắt lại khi đóng bảng
var _measured: Array[RID] = []


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_label.position = LABEL_POSITION
	_label.add_theme_constant_override(&"outline_size", 8)
	_label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.04, 0.08, 0.9))
	add_child(_label)
	_measure_viewports()
	_label.text = "Đang đo…"
	_last_tick = Time.get_ticks_usec()


func _exit_tree() -> void:
	for viewport: RID in _measured:
		RenderingServer.viewport_set_measure_render_time(viewport, false)


func _process(_delta: float) -> void:
	# Đồng hồ thực chứ không phải delta: Godot cắt ngắn delta của khung hình khựng lâu, và làm chậm
	# lúc trúng đòn cũng đổi delta
	var now: int = Time.get_ticks_usec()
	var frame_time: float = (now - _last_tick) / 1_000_000.0
	_last_tick = now
	_elapsed += frame_time
	_frames += 1
	_slowest = maxf(_slowest, frame_time)
	for viewport: RID in rendering_viewports(get_viewport(), camera_rig):
		_gpu_time += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
		_cpu_time += RenderingServer.viewport_get_measured_render_time_cpu(viewport)
	if _elapsed < REFRESH:
		return
	_label.text = _report()
	_measure_viewports()
	_elapsed = 0.0
	_frames = 0
	_slowest = 0.0
	_gpu_time = 0.0
	_cpu_time = 0.0


## Cửa sổ, và viewport dựng 3D nếu PixelView đang bật.
static func rendering_viewports(window: Viewport, rig: CameraRig) -> Array[RID]:
	var result: Array[RID] = [window.get_viewport_rid()]
	if is_instance_valid(rig):
		var world_view: RID = rig.get_world_viewport().get_viewport_rid()
		if not result.has(world_view):
			result.append(world_view)
	return result


func _report() -> String:
	var preset_name: String = "không rõ"
	if is_instance_valid(level_look) and level_look.preset != null:
		preset_name = level_look.preset.display_name
	var draws: float = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	return "\n".join([
		"%d FPS · %.1f ms, chậm nhất %.1f ms" % [
				roundi(_frames / _elapsed), _elapsed / _frames * 1000.0, _slowest * 1000.0],
		"Dựng hình: GPU %.1f ms · CPU %.1f ms · %d lệnh vẽ" % [
				_gpu_time / _frames, _cpu_time / _frames, roundi(draws)],
		"Đồ họa: %s · quái: %d" % [
				preset_name, get_tree().get_nodes_in_group(&"active_enemies").size()],
		RenderingServer.get_video_adapter_name(),
	])


## Xem lại mỗi lần làm mới bảng, vì F12 đổi viewport dựng 3D.
func _measure_viewports() -> void:
	for viewport: RID in rendering_viewports(get_viewport(), camera_rig):
		if not _measured.has(viewport):
			RenderingServer.viewport_set_measure_render_time(viewport, true)
			_measured.append(viewport)
