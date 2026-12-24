class_name DebugKeys
extends Node
## Phím debug F1–F12, chỉ có trong bản debug: docs/kiem-thu.md, mục 4. Tới khi có main.tscn thì
## đặt node này trong từng cảnh thử. F8 báo lỗi (S6) sẽ phải giữ lại cả trong bản phát hành.

## Camera được F7 đổi orthographic ↔ perspective, F12 bật tắt dựng hình pixel.
@export var camera_rig: CameraRig


func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	# Phím debug chạy cả khi game tạm dừng
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_F7:
			if camera_rig != null:
				camera_rig.toggle_projection()
		KEY_F12:
			if camera_rig != null:
				camera_rig.toggle_pixel_view()
		_:
			return
	get_viewport().set_input_as_handled()
