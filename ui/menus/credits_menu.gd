class_name CreditsMenu
extends GameMenu
## Màn Ghi công: những thứ của người khác có trong game, đọc từ CREDITS.md, rồi toàn văn các giấy phép đi kèm và
## giấy phép của Godot, là điều các giấy phép đó bắt buộc. Ghi thêm một dòng vào CREDITS.md là màn này có theo.
## Lên, xuống để cuộn; giữ thì chạy liên tục.

const SOURCE := "res://CREDITS.md"
## Nơi để toàn văn giấy phép, đi kèm trong bản xuất nhờ bộ lọc của export_presets.cfg.
const LICENSE_FOLDERS: Array[String] = ["res://art/licenses", "res://audio/licenses"]
const ADDONS := "res://addons"
const ADDON_LICENSE := "LICENSE"
## Giữ phím thì chữ chạy chừng này điểm ảnh mỗi giây.
const SCROLL_SPEED := 900.0
const HEADING_SIZE := 36
const HEADING_COLOR := Color(0.525, 0.188, 0.169)
## Cột đầu của bảng là tên; có cột này trống là dòng chờ, chưa đưa vào game.
const ADDED_COLUMN := "Ngày thêm"
const SHOWN_COLUMNS: Array[String] = ["Tác giả", "Giấy phép", "Link"]

var _written := false

@onready var _text: RichTextLabel = %Text
@onready var _back: Button = %Back


func _setup() -> void:
	first_focus = _back
	_back.pressed.connect(close)


func _process(delta: float) -> void:
	if visible and not BugReport.is_open():
		_text.get_v_scroll_bar().value += Input.get_axis(&"ui_up", &"ui_down") * SCROLL_SPEED * delta


func open() -> void:
	# Dài vài trăm KB, nên chỉ dựng khi có người mở
	if not _written:
		_written = true
		_write()
	_text.get_v_scroll_bar().value = 0.0
	super()


func _write() -> void:
	_add_heading(ProjectSettings.get_setting("application/config/name") as String)
	_text.add_text(tr("Làm bằng Godot Engine. Hình ảnh, mô hình, âm thanh không ghi ở dưới là tự làm cho game này."))
	_text.add_text("\n")
	for entry: String in entries(FileAccess.get_file_as_string(SOURCE)):
		_text.add_text("\n" + entry + "\n")
	for path: String in license_files():
		_add_heading(path.trim_prefix("res://"))
		_text.add_text(FileAccess.get_file_as_string(path).strip_edges() + "\n")
	_add_heading("Godot Engine")
	_text.add_text(Engine.get_license_text().strip_edges() + "\n")
	_add_heading(tr("Thành phần có trong Godot Engine"))
	for component: Dictionary in Engine.get_copyright_info():
		_text.add_text("\n%s\n" % component["name"])
		for part: Dictionary in component["parts"]:
			for holder: String in part["copyright"]:
				_text.add_text("© %s\n" % holder)
			_text.add_text("%s\n" % part["license"])
	var licenses := Engine.get_license_info()
	for license: String in licenses:
		_add_heading(license)
		_text.add_text((licenses[license] as String).strip_edges() + "\n")


func _add_heading(text: String) -> void:
	_text.add_text("\n")
	_text.push_color(HEADING_COLOR)
	_text.push_font_size(HEADING_SIZE)
	_text.add_text(text)
	_text.pop()
	_text.pop()
	_text.add_text("\n")


## Các thứ đã có trong game, đọc từ các bảng của CREDITS.md, mỗi thứ một đoạn.
static func entries(source: String) -> Array[String]:
	var result: Array[String] = []
	var columns: PackedStringArray = []
	for line: String in source.split("\n"):
		if not line.begins_with("|"):
			columns.clear()
			continue
		var cells: PackedStringArray = []
		for cell: String in line.strip_edges().trim_prefix("|").trim_suffix("|").split("|"):
			cells.append(_plain(cell))
		if columns.is_empty():
			columns = cells
			continue
		var added := columns.find(ADDED_COLUMN)
		if added < 0 or added >= cells.size() or cells[added] == "" or cells[added].begins_with("--"):
			continue
		var parts: PackedStringArray = [cells[0]]
		for column: String in SHOWN_COLUMNS:
			var at := columns.find(column)
			if at >= 0 and at < cells.size() and cells[at] != "":
				parts.append(cells[at])
		result.append("\n".join(parts))
	return result


## Mọi file giấy phép đi kèm game.
static func license_files() -> Array[String]:
	var result: Array[String] = []
	for folder: String in LICENSE_FOLDERS:
		if DirAccess.dir_exists_absolute(folder):
			for file: String in DirAccess.get_files_at(folder):
				if file.ends_with(".txt"):
					result.append(folder.path_join(file))
	for addon: String in DirAccess.get_directories_at(ADDONS):
		var path := ADDONS.path_join(addon).path_join(ADDON_LICENSE)
		if FileAccess.file_exists(path):
			result.append(path)
	return result


## Bỏ dấu của markdown.
static func _plain(cell: String) -> String:
	return cell.strip_edges().replace("`", "").replace("**", "")
