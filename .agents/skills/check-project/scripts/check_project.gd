extends SceneTree
## Kiểm tra nhanh cả dự án: nhập asset, nạp thử mọi script, scene, shader, resource, rồi soát vài luật
## dễ phá của docs/kien-truc.md và docs/quy-uoc.md.
##
## Chạy từ thư mục gốc dự án:
##   <Godot ..._console.exe> --headless --path . --script .agents/skills/check-project/scripts/check_project.gd
## Tùy chọn, viết sau dấu "--", lặp lại được:
##   --scene=res://levels/test/test_marsh.tscn   chạy thử scene đó 5 giây game, không mở cửa sổ
## Thoát 0 khi không có lỗi, 1 khi có lỗi. Cảnh báo không đổi mã thoát.

const WARNING_PREFIX := "debug/gdscript/warnings/"
const WARN := 1
const ERROR := 2
const SCENE_FRAMES := 300
const MAX_IDLE_FRAMES := 60
const RESOURCE_TYPES: Array[String] = ["tscn", "tres", "scn", "res", "gdshader"]
const NAMED_TYPES: Array[String] = [
	"gd", "gdshader", "tscn", "tres", "csv", "dialogue",
	"png", "aseprite", "wav", "ogg", "mp3", "ttf", "otf",
]

## Luật soát theo từng dòng code. skip: các đường dẫn được phép làm khác.
const RULES: Array[Dictionary] = [
	{
		"pattern": "\\bEngine\\.time_scale\\s*[-+*/]?=(?!=)",
		"skip": ["res://autoload/time_scale.gd"],
		"is_error": true,
		"message": "gán Engine.time_scale ngoài autoload TimeScale (kien-truc.md, mục 9)",
	},
	{
		"pattern": "^ +\\S",
		"skip": [],
		"is_error": true,
		"message": "thụt lề bằng dấu cách, phải dùng tab (quy-uoc.md, mục 2)",
	},
	{
		"pattern": "\\bTime\\.get_ticks_[mu]sec\\(",
		"skip": ["res://autoload/time_scale.gd", "res://tools/", "res://tests/"],
		"is_error": false,
		"message": "đo bằng giờ thực; thời gian gameplay phải cộng delta (kien-truc.md, mục 9)",
	},
	{
		"pattern": "(get_node(_or_null)?\\(\\s*\"|\\$\"?)\\.\\./\\.\\.",
		"skip": [],
		"is_error": false,
		"message": "đường dẫn node đi lên nhiều cấp; dùng %TenNode hoặc @export (quy-uoc.md, mục 2)",
	},
	{
		"pattern": "\\bprint(_debug|_rich|s|t)?\\(",
		"skip": ["res://tools/", "res://tests/", "res://levels/test/"],
		"is_error": false,
		"message": "còn print() thử nghiệm (quy-uoc.md, mục 2)",
	},
]

var _files: Array[String] = []
var _errors: Array[String] = []
var _warnings: Array[String] = []
var _capture := ErrorCapture.new()
var _idle_frames := 0


func _initialize() -> void:
	_run.call_deferred()


## Lưới an toàn: _run() chặn vòng lặp chính tới khi xong, nên còn chạy tới đây nhiều khung hình
## nghĩa là nó đã dừng giữa chừng vì lỗi. Thoát thay vì treo.
func _process(_delta: float) -> bool:
	_idle_frames += 1
	if _idle_frames > MAX_IDLE_FRAMES:
		print("LỖI       script kiểm tra dừng giữa chừng, xem lỗi ở trên")
		quit(1)
	return false


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.has("--check-files"):
		# Tiến trình con: danh sách class_name đã được bước nhập cập nhật
		await _check_files()
		_write_report()
		quit(0)
		return

	if not _is_right_version():
		_print_result("chưa kiểm tra gì")
		quit(1)
		return
	# Bước này chạy cả editor. Khung tìm kiếm của addon Dialogue Manager không tự dọn lúc editor thoát, nên bỏ
	# qua các dòng còn sót của riêng bước này; scene chạy thử thì vẫn báo
	_run_child("nhập asset", ["--import"], true)
	var summary: String = _run_checks_in_child()
	for arg: String in args:
		if arg.begins_with("--scene="):
			_check_scene(arg.trim_prefix("--scene="))
	_print_result(summary)
	quit(1 if not _errors.is_empty() else 0)


## Mở dự án bằng bản Godot khác sẽ chuyển đổi file và khó quay lại (docs/SETUP.md, mục 5).
func _is_right_version() -> bool:
	var info: Dictionary = Engine.get_version_info()
	var running: String = "%d.%d" % [info["major"], info["minor"]]
	var features: PackedStringArray = ProjectSettings.get_setting(
			"application/config/features", PackedStringArray())
	if features.is_empty() or features.has(running):
		return true
	_add(_errors, "dự án dùng Godot %s nhưng đang chạy bằng bản %s" % [features[0], running])
	return false


## Nạp và soát trong một tiến trình mới, vì Godot chỉ đọc danh sách class_name lúc khởi động.
func _run_checks_in_child() -> String:
	var report_path: String = _report_path()
	DirAccess.remove_absolute(report_path)
	var script_path: String = (get_script() as Script).resource_path
	var output: Array = []
	var arguments: Array[String] = _base_arguments()
	arguments.append_array(["--script", script_path, "--", "--check-files"])
	OS.execute(OS.get_executable_path(), arguments, output, true)

	var report: Variant = JSON.parse_string(FileAccess.get_file_as_string(report_path))
	DirAccess.remove_absolute(report_path)
	if report is not Dictionary:
		_add(_errors, "không chạy được bước soát file:\n%s" % "".join(output))
		return "chưa soát được file"
	_errors.append_array(report["errors"])
	_warnings.append_array(report["warnings"])
	return report["summary"]


func _check_scene(scene_path: String) -> void:
	if not ResourceLoader.exists(scene_path):
		_add(_errors, "%s: không có scene này" % scene_path)
		return
	# --verbose để Godot kể tên từng thứ còn sót lúc thoát, _only_sounds_left() cần danh sách đó
	_run_child("chạy %s" % scene_path, [
		"--verbose", "--fixed-fps", "60", "--quit-after", str(SCENE_FRAMES), scene_path,
	])


## Chạy một tiến trình Godot con và nhặt các dòng lỗi, cảnh báo nó in ra. skips_leftovers: không báo những thứ
## còn sót lúc thoát.
func _run_child(label: String, extra: Array[String], skips_leftovers := false) -> void:
	var output: Array = []
	var arguments: Array[String] = _base_arguments()
	arguments.append_array(extra)
	var code: int = OS.execute(OS.get_executable_path(), arguments, output, true)
	var lines: PackedStringArray = "".join(output).split("\n")
	var only_sounds: bool = _only_sounds_left(lines)
	var has_node_left: bool = "".join(output).contains(" - Node path: ")
	for i: int in lines.size():
		var line: String = lines[i].strip_edges()
		if only_sounds and _is_leftover_summary(line):
			continue
		if skips_leftovers and (_is_leftover_summary(line) or _is_leftover_rid(line)):
			continue
		# Do --verbose gây ra lúc kể tên node còn sót; dòng tổng kết ObjectDB vẫn được báo
		if has_node_left and line.contains("Cannot get path of node as it is not in a scene tree"):
			continue
		var place: String = ""
		if i + 1 < lines.size() and lines[i + 1].strip_edges().begins_with("at: "):
			place = " [%s]" % lines[i + 1].strip_edges().trim_prefix("at: ")
		if line.contains("ERROR: "):
			_add(_errors, "%s: %s%s" % [label, line.get_slice("ERROR: ", 1), place])
		elif line.contains("WARNING: "):
			_add(_warnings, "%s: %s%s" % [label, line.get_slice("WARNING: ", 1), place])
	if code != 0:
		_add(_errors, "%s: Godot thoát với mã %d" % [label, code])


## Dòng tổng kết Godot in lúc thoát khi còn sót đối tượng hoặc tài nguyên. Rò RID có dòng riêng,
## không tính ở đây nên vẫn bị báo.
func _is_leftover_summary(line: String) -> bool:
	return line.contains("ObjectDB instance") or line.contains("still in use at exit")


## Dòng báo còn sót RID lúc thoát.
func _is_leftover_rid(line: String) -> bool:
	return line.contains("RID") and line.contains("leaked")


## Thoát đúng lúc một tiếng đang phát thì Godot báo còn sót luồng âm thanh, dù game không sai gì.
## Trả về true khi mọi thứ còn sót đều là luồng âm thanh, kể cả gói dữ liệu bên trong file OGG. Sót thêm
## thứ khác, kể cả node AudioStreamPlayer, hoặc Godot không kể tên thứ nào, thì vẫn phải báo.
func _only_sounds_left(lines: PackedStringArray) -> bool:
	var found: bool = false
	for line: String in lines:
		var type: String = ""
		if line.contains("Leaked instance: "):
			type = line.get_slice("Leaked instance: ", 1)
		elif line.contains("Resource still in use: "):
			type = line.get_slice("(", line.get_slice_count("(") - 1)
		else:
			continue
		var is_stream := type.begins_with("AudioStream") or type.begins_with("OggPacketSequence")
		if not is_stream or type.begins_with("AudioStreamPlayer"):
			return false
		found = true
	return found


func _add(list: Array[String], text: String) -> void:
	if not list.has(text):
		list.append(text)


func _base_arguments() -> Array[String]:
	return ["--headless", "--path", ProjectSettings.globalize_path("res://")]


func _report_path() -> String:
	return ProjectSettings.globalize_path("res://.godot/check_project.json")


func _write_report() -> void:
	var scripts: int = _files.filter(_is_script).size()
	var resources: int = _files.filter(_is_resource).size()
	var file := FileAccess.open(_report_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify({
		"errors": _errors,
		"warnings": _warnings,
		"summary": "%d script, %d scene và resource" % [scripts, resources],
	}))


func _print_result(summary: String) -> void:
	for text: String in _errors:
		print("LỖI       ", text)
	for text: String in _warnings:
		print("CẢNH BÁO  ", text)
	print("KẾT QUẢ: %s · %d lỗi · %d cảnh báo" % [summary, _errors.size(), _warnings.size()])


func _check_files() -> void:
	_collect("res://")
	OS.add_logger(_capture)
	for path: String in _files:
		if _is_script(path) or _is_resource(path):
			for text: String in _load_and_capture(path):
				_add(_errors, text)
			for text: String in _capture.warnings:
				_add(_warnings, "%s: %s" % [path, text])
		_check_name(path)
		if _is_script(path):
			_check_rules(path)
	await _check_gdscript_warnings()
	OS.remove_logger(_capture)


func _collect(folder: String) -> void:
	if FileAccess.file_exists(folder.path_join(".gdignore")):
		return
	for file_name: String in DirAccess.get_files_at(folder):
		_files.append(folder.path_join(file_name))
	for folder_name: String in DirAccess.get_directories_at(folder):
		if not folder_name.begins_with(".") and folder.path_join(folder_name) != "res://addons":
			_collect(folder.path_join(folder_name))


## Nạp lại file từ đĩa, trả về các lỗi Godot báo trong lúc nạp.
func _load_and_capture(path: String) -> Array[String]:
	_capture.clear()
	var resource: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
	if resource is Shader:
		resource.get_rid()  # shader chỉ được biên dịch khi có nơi cần tới nó
	return _capture.take(path)


## Godot chỉ in cảnh báo GDScript trong editor. Tạm nâng các cảnh báo đang bật thành lỗi rồi nạp
## lại từng script để thấy chúng khi chạy không cửa sổ. Không lưu thay đổi này vào project.godot.
func _check_gdscript_warnings() -> void:
	for property: Dictionary in ProjectSettings.get_property_list():
		var key: String = property["name"]
		if key.begins_with(WARNING_PREFIX) and ProjectSettings.get_setting(key) is int:
			if ProjectSettings.get_setting(key) == WARN:
				ProjectSettings.set_setting(key, ERROR)
	await process_frame
	await process_frame
	for path: String in _files.filter(_is_script):
		for text: String in _load_and_capture(path):
			if text.contains("(Warning treated as error.)"):
				_add(_warnings, text.replace(" (Warning treated as error.)", ""))


func _check_rules(path: String) -> void:
	var lines: PackedStringArray = _code_lines(path)
	for rule: Dictionary in RULES:
		var skips: Array = rule["skip"]
		if skips.any(func(prefix: String) -> bool: return path.begins_with(prefix)):
			continue
		var regex := RegEx.create_from_string(rule["pattern"])
		for i: int in lines.size():
			if regex.search(lines[i]) == null:
				continue
			var text: String = "%s:%d: %s" % [path, i + 1, rule["message"]]
			if rule["is_error"]:
				_errors.append(text)
			else:
				_warnings.append(text)


## Các dòng của file, trong đó chú thích và nội dung chuỗi nhiều dòng được thay bằng dòng trống.
func _code_lines(path: String) -> PackedStringArray:
	var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
	var in_text: bool = false
	for i: int in lines.size():
		var started_in_text: bool = in_text
		if lines[i].count("\"\"\"") % 2 == 1:
			in_text = not in_text
		lines[i] = "" if started_in_text else lines[i].get_slice("#", 0)
	return lines


func _check_name(path: String) -> void:
	var extension: String = path.get_extension()
	if extension in ["scn", "res"]:
		_warnings.append("%s: lưu dạng văn bản .tscn, .tres (quy-uoc.md, mục 1)" % path)
	if extension not in NAMED_TYPES:
		return
	var regex := RegEx.create_from_string("^[a-z0-9_/.]+$")
	if regex.search(path.trim_prefix("res://")) == null:
		_warnings.append("%s: tên phải là snake_case không dấu (quy-uoc.md, mục 1)" % path)


func _is_script(path: String) -> bool:
	return path.get_extension() == "gd"


func _is_resource(path: String) -> bool:
	return path.get_extension() in RESOURCE_TYPES


## Nhận lỗi engine báo ra, thay vì phải đọc lại chữ trong console.
class ErrorCapture extends Logger:
	var warnings: Array[String] = []
	var _script_errors: Array[String] = []
	var _shader_errors: Array[String] = []
	var _other_errors: Array[String] = []
	var _mutex := Mutex.new()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
		var text: String = rationale if not rationale.is_empty() else code
		text = text.trim_prefix("Parse Error: ")
		_mutex.lock()
		if error_type == ERROR_TYPE_SCRIPT:
			_script_errors.append("%s:%d: %s" % [file, line, text])
		elif error_type == ERROR_TYPE_SHADER:
			_shader_errors.append("shader, dòng %d: %s" % [line, text])
		elif error_type == ERROR_TYPE_ERROR:
			_other_errors.append(text)
		elif error_type == ERROR_TYPE_WARNING:
			warnings.append(text)
		_mutex.unlock()

	func clear() -> void:
		_mutex.lock()
		warnings.clear()
		_script_errors.clear()
		_shader_errors.clear()
		_other_errors.clear()
		_mutex.unlock()

	## Lỗi script đã ghi sẵn file và dòng. Lỗi chung chỉ dùng khi không có lỗi nào cụ thể hơn.
	func take(path: String) -> Array[String]:
		_mutex.lock()
		var result: Array[String] = _script_errors.duplicate()
		for text: String in _shader_errors:
			result.append("%s: %s" % [path, text])
		if result.is_empty():
			for text: String in _other_errors:
				result.append("%s: %s" % [path, text])
		_mutex.unlock()
		return result
