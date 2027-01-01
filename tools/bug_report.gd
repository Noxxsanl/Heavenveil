extends CanvasLayer
## Autoload BugReport: F8 chụp màn hình, hỏi một dòng ghi chú rồi lưu ra user://bug_reports/<ngày giờ>/
## (S6-01). Có trong mọi bản build, vì người chơi thử dùng bản phát hành. Mỗi báo cáo gồm ảnh, ghi chú,
## thông tin lúc đó, bản lưu của nhân vật, nhật ký của Godot và sổ ghi buổi chơi.

const FOLDER := "user://bug_reports"
const GODOT_LOG := "user://logs/godot.log"
const HOLD_ID := &"bug_report"

## Thư mục của báo cáo vừa lưu.
var last_folder := ""
## File chữ kèm vào mọi báo cáo: tên trong báo cáo → đường dẫn. Cảnh nào có sổ ghi thì tự thêm vào.
var attachments: Dictionary[String, String] = {}

var _image: Image
var _open := false
var _return_focus: Control
# Người chơi đang làm gì lúc bấm F8, trước khi khung ghi chú hiện ra
var _info := ""

@onready var _form: Control = %Form
@onready var _note: TextEdit = %Note
@onready var _save: Button = %Save
@onready var _cancel: Button = %Cancel
@onready var _done: Control = %Done
@onready var _done_title: Label = %DoneTitle
@onready var _path: Label = %Path
@onready var _open_folder: Button = %OpenFolder
@onready var _resume: Button = %Resume


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_save.pressed.connect(save)
	_cancel.pressed.connect(_close)
	_open_folder.pressed.connect(
			func() -> void: OS.shell_open(ProjectSettings.globalize_path(last_folder)))
	_resume.pressed.connect(_close)
	_loop_focus([_note, _save, _cancel])
	_loop_focus([_open_folder, _resume])
	UiSound.attach(self)


## Ô ghi chú nhận cả Tab lẫn Enter, nên lưu bằng bàn phím thì dùng Ctrl+Enter.
func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not visible or not _form.visible:
		return
	if key.pressed and not key.echo and key.ctrl_pressed and key.keycode == KEY_ENTER:
		get_viewport().set_input_as_handled()
		save()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if key.physical_keycode == KEY_F8 and not _open:
		get_viewport().set_input_as_handled()
		_begin()


## Menu nằm dưới tự bỏ qua phím trong lúc khung này mở (is_open()), nên Esc và B đều về tới đây.
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


## Khung ghi chú đang mở, hoặc đang chụp màn hình để mở. Menu khác không nhận phím trong lúc này.
func is_open() -> bool:
	return _open


## Ghi mọi thứ ra đĩa, rồi cho biết nằm ở đâu.
func save() -> void:
	last_folder = "%s/%s" % [FOLDER, _stamp()]
	var error := DirAccess.make_dir_recursive_absolute(last_folder)
	if error == OK and _image != null:
		error = _image.save_png(last_folder + "/screenshot.png")
	if error == OK:
		error = _write("note.txt", _note.text)
	if error == OK:
		error = _write("info.txt", _info)
	if error == OK:
		error = _write("save_snapshot.json", JSON.stringify(SaveManager.snapshot(), "\t"))
	if error != OK:
		_show_done(tr("Không lưu được báo lỗi"), error_string(error))
		return
	_copy_text(GODOT_LOG, "godot.log")
	for file_name: String in attachments:
		_copy_text(attachments[file_name], file_name)
	_show_done(tr("Đã ghi lại, cảm ơn bạn"), _shown_path(last_folder))


func _begin() -> void:
	_open = true
	_return_focus = get_viewport().gui_get_focus_owner()
	_info = _describe()
	TimeScale.hold_pause(HOLD_ID, true)
	_image = await _capture()
	_note.text = ""
	_form.show()
	_done.hide()
	visible = true
	_note.grab_focus()


func _close() -> void:
	visible = false
	_open = false
	_image = null
	TimeScale.hold_pause(HOLD_ID, false)
	if is_instance_valid(_return_focus) and _return_focus.is_visible_in_tree():
		_return_focus.grab_focus()
	_return_focus = null


## Khung hình đang hiện, chưa có khung ghi chú. Chạy không cửa sổ thì không có ảnh.
func _capture() -> Image:
	if DisplayServer.get_name() == "headless":
		return null
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func _describe() -> String:
	var scene := get_tree().current_scene
	var lines: PackedStringArray = [
		"Phiên bản: %s (%s)" % [
				ProjectSettings.get_setting("application/config/version"),
				"debug" if OS.is_debug_build() else "release"],
		"Lúc: %s" % Time.get_datetime_string_from_system(false, true),
		"Máy: %s %s · %s" % [OS.get_name(), OS.get_version(), OS.get_processor_name()],
		"GPU: %s" % RenderingServer.get_video_adapter_name(),
		"Cửa sổ: %s, giao diện %.2f lần" % [get_window().size, get_window().content_scale_factor],
		"Đồ họa: %s · FPS: %d" % [Settings.value("video", "preset"), Engine.get_frames_per_second()],
		"Đang dùng: %s" % ("tay cầm " + Input.get_joy_name(0) if Settings.with_pad else "bàn phím, chuột"),
		"Cảnh: %s" % (scene.scene_file_path if scene != null else "?"),
		"Đang tạm dừng: %s" % ("có" if get_tree().paused else "không"),
	]
	lines.append("Nhân vật: %s · cấp %d · %s · độ khó %s · %s" % [
			GameState.origin().name, GameState.level(), GameState.realm().name, GameState.difficulty,
			"ô lưu %d" % SaveManager.slot if SaveManager.slot != SaveManager.NO_SLOT else "không lưu"])
	if Level.active != null:
		lines.append("Khu: %s" % Level.active.scene_file_path)
	for id: StringName in QuestManager.list(QuestManager.ACTIVE):
		lines.append("Nhiệm vụ: %s · %s" % [id, QuestManager.stage_of(id).id])
	var player := get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player != null and player.machine.current != null:
		lines.append("Người chơi: %s · %s · Khí Huyết %d/%d · Thể Lực %d · Linh Lực %d" % [
				player.global_position.snapped(Vector3.ONE * 0.01), player.machine.current.name,
				ceili(player.health.current), ceili(player.health.max_health),
				player.stamina.current, player.mana.current])
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		var enemy := node as EnemyBase
		lines.append("Địch: %s · %s · %s · Khí Huyết %d/%d" % [
				enemy.data.id, enemy.global_position.snapped(Vector3.ONE * 0.01),
				enemy.machine.current.name if enemy.machine.current != null else &"?",
				ceili(enemy.health.current), ceili(enemy.health.max_health)])
	return "\n".join(lines) + "\n"


func _show_done(title: String, text: String) -> void:
	_done_title.text = title
	_path.text = text
	_form.hide()
	_done.show()
	_resume.grab_focus()


## Đường dẫn để hiện lên màn hình: dán vào Explorer là tới, mà không lộ tên người dùng Windows khi người
## chơi thử đang quay màn hình.
func _shown_path(path: String) -> String:
	var full := ProjectSettings.globalize_path(path)
	var data := OS.get_environment("APPDATA").replace("\\", "/")
	if data != "" and full.begins_with(data):
		full = "%APPDATA%" + full.trim_prefix(data)
	return full.replace("/", "\\")


## Mũi tên, D-pad chỉ đi vòng trong các ô này, không nhảy xuống nút của menu nằm dưới.
func _loop_focus(cells: Array[Control]) -> void:
	for i: int in cells.size():
		var before := cells[i].get_path_to(cells[i - 1])
		var after := cells[i].get_path_to(cells[(i + 1) % cells.size()])
		cells[i].focus_neighbor_left = before
		cells[i].focus_neighbor_top = before
		cells[i].focus_previous = before
		cells[i].focus_neighbor_right = after
		cells[i].focus_neighbor_bottom = after
		cells[i].focus_next = after


func _write(file_name: String, text: String) -> Error:
	var file := FileAccess.open("%s/%s" % [last_folder, file_name], FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(text)
	return file.get_error()


## Chép một file chữ, bỏ đường dẫn tới thư mục cá nhân vì trong đó có tên người dùng Windows.
func _copy_text(from: String, file_name: String) -> void:
	var text := FileAccess.get_file_as_string(from)
	var home := OS.get_environment("USERPROFILE")
	if home != "":
		text = text.replace(home, "~").replace(home.replace("\\", "/"), "~")
	if text != "":
		_write(file_name, text)


func _stamp() -> String:
	return Time.get_datetime_string_from_system(false, true).replace(":", "-").replace(" ", "_")
