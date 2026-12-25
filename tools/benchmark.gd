class_name Benchmark
extends Node
## Đo FPS từng mức đồ họa rồi thoát, để số đo ở các lần so được với nhau (S2-04, cổng M1, M2).
## DebugKeys tạo node này khi chạy bản debug với tham số --do-fps sau dấu "--":
##   Heavenveil.exe --disable-vsync -- --do-fps
## Thêm --gpu-index 1 trước "--" để đo GPU tích hợp. Mất khoảng 35 giây. Kết quả in ra màn hình
## lệnh và ghi nối vào user://benchmark.txt.

## Chờ sau khi nạp cảnh. Đo ngay thì mức đầu tiên thấp hơn thật tới 30%.
const START_UP := 12.0
## Chờ sau mỗi lần đổi mức đồ họa.
const WARM_UP := 3.0
const MEASURE := 8.0
const OUTPUT_PATH := "user://benchmark.txt"

var level_look: LevelLook

var _viewports: Array[RID] = []
# Mili giây của từng khung hình trong lần đo hiện tại
var _frame_times: PackedFloat32Array = []
var _gpu_times: PackedFloat32Array = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	_viewports = PerformanceOverlay.rendering_viewports(get_viewport(), level_look.camera_rig)
	for viewport: RID in _viewports:
		RenderingServer.viewport_set_measure_render_time(viewport, true)
	var lines: PackedStringArray = [
		"%s · %s · cửa sổ %s · %s" % [
				Time.get_datetime_string_from_system(false, true),
				RenderingServer.get_video_adapter_name(),
				Vector2i(get_viewport().get_visible_rect().size), level_look.owner.scene_file_path]]
	await get_tree().create_timer(START_UP).timeout
	for path: String in LevelLook.PRESET_PATHS:
		var preset := load(path) as GraphicsPreset
		level_look.apply_preset(preset)
		await get_tree().create_timer(WARM_UP).timeout
		await _measure()
		lines.append(_summary(preset))
	print("\n".join(lines))
	_append_to_file("\n".join(lines) + "\n\n")
	get_tree().quit()


func _measure() -> void:
	_frame_times.clear()
	_gpu_times.clear()
	var total: float = 0.0
	# Đồng hồ thực, vì Godot cắt ngắn delta của khung hình khựng lâu
	var last: int = Time.get_ticks_usec()
	while total < MEASURE:
		await get_tree().process_frame
		var now: int = Time.get_ticks_usec()
		var frame_time: float = (now - last) / 1_000_000.0
		last = now
		total += frame_time
		_frame_times.append(frame_time * 1000.0)
		var gpu_time: float = 0.0
		for viewport: RID in _viewports:
			gpu_time += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
		_gpu_times.append(gpu_time)


func _summary(preset: GraphicsPreset) -> String:
	var total: float = 0.0
	for frame_time: float in _frame_times:
		total += frame_time
	_frame_times.sort()
	_gpu_times.sort()
	var count: int = _frame_times.size()
	# Khung hình chậm thứ 1%: 99% số khung hình nhanh hơn mức này
	var slow: float = _frame_times[mini(floori(count * 0.99), count - 1)]
	return "%s: %.0f FPS trung bình · %.0f FPS ở 1%% khung chậm nhất · GPU %.2f ms (giữa)" % [
		preset.display_name, count / total * 1000.0, 1000.0 / slow,
		_gpu_times[floori(count * 0.5)]]


func _append_to_file(text: String) -> void:
	var is_new: bool = not FileAccess.file_exists(OUTPUT_PATH)
	var file := FileAccess.open(OUTPUT_PATH, FileAccess.WRITE if is_new else FileAccess.READ_WRITE)
	if file == null:
		push_error("Không ghi được %s" % OUTPUT_PATH)
		return
	file.seek_end()
	file.store_string(text)
