class_name DebugKeys
extends Node
## Phím debug F1–F12 và console (phím `), chỉ có trong bản debug: docs/kiem-thu.md, mục 4. Tới khi có
## main.tscn thì đặt node này trong từng cảnh thử. F8 báo lỗi là autoload BugReport, có trong mọi bản.

## Tham số dòng lệnh (sau dấu "--") để đo FPS rồi thoát, xem tools/benchmark.gd.
const BENCHMARK_ARGUMENT := "--do-fps"
## Tham số dòng lệnh để vào thẳng một cảnh, ví dụ --scene=res://levels/test/test_arena.tscn. Bản
## build không nhận đường dẫn cảnh trực tiếp như khi chạy bằng Godot.
const SCENE_ARGUMENT := "--scene="
const CONSOLE := preload("res://tools/debug_console.tscn")
## F6 cộng chừng này Linh Thạch.
const LINH_THACH_GIFT := 10000

## Camera được F7 đổi orthographic ↔ perspective, F12 bật tắt dựng hình pixel.
@export var camera_rig: CameraRig
## F11 đổi mức đồ họa của node này; F10 ghi tên mức đồ họa trong bảng FPS.
@export var level_look: LevelLook
## F2 hiện trạng thái của người chơi, F4 bật tắt bất tử. Cảnh không có người chơi thì bỏ trống.
@export var player: Player

# Cảnh mở theo tham số cũng có DebugKeys; biến static để nó không mở lại lần nữa
static var _scene_opened := false

var _overlay: PerformanceOverlay
var _hitbox_view: HitboxView
var _player_view: PlayerView
var _enemy_view: EnemyView
var _console: DebugConsole
# Dòng chữ nhắc là đang bật bất tử
var _invincible_note: CanvasLayer


func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	var scene_path := _requested_scene()
	if scene_path != "" and not _scene_opened:
		_scene_opened = true
		# Cảnh đang nạp dở, đợi hết khung hình này mới đổi
		get_tree().change_scene_to_file.call_deferred(scene_path)
		return
	# Phím debug chạy cả khi game tạm dừng
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Biến static còn giữ giá trị của cảnh trước, trong khi khung vùng chém của F1 thì không
	DamageNumbers.enabled = false
	if player != null:
		var clock := AreaClock.new()
		clock.player = player
		add_child(clock)
	# Trong main.tscn, khu được gắn sau node này nên level_look tới muộn hơn
	_start_benchmark.call_deferred()


func _start_benchmark() -> void:
	if is_instance_valid(level_look) and OS.get_cmdline_user_args().has(BENCHMARK_ARGUMENT):
		var benchmark := Benchmark.new()
		benchmark.level_look = level_look
		add_child(benchmark)
		if player != null:
			# Đứng yên giữa đám quái mà không chết, để số quái không đổi trong lúc đo
			player.set_invincible(true)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or BugReport.is_open():
		return
	# F9 đổi cảnh ngay, sau đó node này không còn viewport
	var viewport := get_viewport()
	match key.physical_keycode:
		KEY_F1:
			_toggle_hitbox_view()
		KEY_F2:
			_toggle_player_view()
		KEY_F3:
			_toggle_enemy_view()
		KEY_F4:
			_toggle_invincible()
		KEY_F5:
			SaveManager.quick_save()
		KEY_F6:
			GameState.add_linh_thach(LINH_THACH_GIFT)
		KEY_F7:
			if camera_rig != null:
				camera_rig.toggle_projection()
		KEY_F9:
			SaveManager.quick_load()
		KEY_F10:
			_toggle_overlay()
		KEY_F11:
			# Level có thể đã bị giải phóng khi chuyển khu
			if is_instance_valid(level_look):
				level_look.cycle_preset()
		KEY_F12:
			if camera_rig != null:
				camera_rig.toggle_pixel_view()
		KEY_QUOTELEFT:
			_open_console()
		_:
			return
	viewport.set_input_as_handled()


func _requested_scene() -> String:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with(SCENE_ARGUMENT):
			return argument.trim_prefix(SCENE_ARGUMENT)
	return ""


func _open_console() -> void:
	if _console == null:
		_console = CONSOLE.instantiate() as DebugConsole
		_console.player = player
		_console.invincible_toggled.connect(_toggle_invincible)
		add_child(_console)
	_console.open()


func _toggle_hitbox_view() -> void:
	if _hitbox_view != null:
		_hitbox_view.queue_free()
		_hitbox_view = null
	else:
		_hitbox_view = HitboxView.new()
		add_child(_hitbox_view)
	DamageNumbers.enabled = _hitbox_view != null


func _toggle_player_view() -> void:
	if _player_view != null:
		_player_view.queue_free()
		_player_view = null
		return
	if not is_instance_valid(player):
		return
	_player_view = PlayerView.new()
	_player_view.player = player
	add_child(_player_view)


func _toggle_enemy_view() -> void:
	if _enemy_view != null:
		_enemy_view.queue_free()
		_enemy_view = null
	else:
		_enemy_view = EnemyView.new()
		add_child(_enemy_view)


func _toggle_invincible() -> void:
	if not is_instance_valid(player):
		return
	player.set_invincible(not player.invincible)
	if _invincible_note == null:
		_invincible_note = _create_invincible_note()
		add_child(_invincible_note)
	_invincible_note.visible = player.invincible


func _create_invincible_note() -> CanvasLayer:
	var label := Label.new()
	label.text = "Bất tử (F4)"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_anchors_and_offsets_preset(
			Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 32)
	label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	label.add_theme_constant_override(&"outline_size", 8)
	label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.04, 0.08, 0.9))
	var layer := CanvasLayer.new()
	layer.layer = 99
	layer.add_child(label)
	return layer


func _toggle_overlay() -> void:
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
		return
	_overlay = PerformanceOverlay.new()
	_overlay.camera_rig = camera_rig
	_overlay.level_look = level_look
	add_child(_overlay)
