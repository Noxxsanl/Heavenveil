class_name DebugKeys
extends Node
## Phím debug F1–F12, chỉ có trong bản debug: docs/kiem-thu.md, mục 4. Tới khi có main.tscn thì
## đặt node này trong từng cảnh thử. F8 báo lỗi (S6) sẽ phải giữ lại cả trong bản phát hành.

## Tham số dòng lệnh (sau dấu "--") để đo FPS rồi thoát, xem tools/benchmark.gd.
const BENCHMARK_ARGUMENT := "--do-fps"

## Camera được F7 đổi orthographic ↔ perspective, F12 bật tắt dựng hình pixel.
@export var camera_rig: CameraRig
## F11 đổi mức đồ họa của node này; F10 ghi tên mức đồ họa trong bảng FPS.
@export var level_look: LevelLook

var _overlay: PerformanceOverlay


func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	# Phím debug chạy cả khi game tạm dừng
	process_mode = Node.PROCESS_MODE_ALWAYS
	if is_instance_valid(level_look) and OS.get_cmdline_user_args().has(BENCHMARK_ARGUMENT):
		var benchmark := Benchmark.new()
		benchmark.level_look = level_look
		add_child(benchmark)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_F7:
			if camera_rig != null:
				camera_rig.toggle_projection()
		KEY_F10:
			_toggle_overlay()
		KEY_F11:
			# Level có thể đã bị giải phóng khi chuyển khu
			if is_instance_valid(level_look):
				level_look.cycle_preset()
		KEY_F12:
			if camera_rig != null:
				camera_rig.toggle_pixel_view()
		_:
			return
	get_viewport().set_input_as_handled()


func _toggle_overlay() -> void:
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
		return
	_overlay = PerformanceOverlay.new()
	_overlay.camera_rig = camera_rig
	_overlay.level_look = level_look
	add_child(_overlay)
