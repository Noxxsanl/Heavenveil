extends SceneTree
## In đúng phần tài liệu và code cần cho một việc, để khỏi phải mở cả file. Mọi thứ lấy thẳng từ
## docs/ và mã nguồn, không có bản chép riêng.
##
## Chạy từ thư mục gốc dự án:
##   <Godot ..._console.exe> --headless --no-header --path . --script .agents/skills/start-task/scripts/context.gd -- <lệnh>
## Lệnh:
##   sprint S5                  docs/context.md, tiến độ và bàn giao, kế hoạch, chỗ bị thay, câu hỏi còn mở;
##                              mã có chữ cũng được: S12B
##   spec S5                    các mục đặc tả của sprint, theo docs/README.md, mục 3
##   doc kien-truc 4-5,8        các mục 4, 5, 8 của docs/kien-truc.md; bỏ số mục thì in mục lục
##   code                       mỗi script một dòng: đường dẫn, lớp, việc nó làm
##   code actors/enemies combat signal, @export, biến và hàm công khai của script có đường dẫn chứa các chuỗi đó
## Thoát 0 khi in được, 1 khi lệnh sai hoặc không tìm thấy.

const PLANS: Array[String] = ["res://docs/sprint-gd0-gd2.md", "res://docs/sprint-gd3-gd4.md"]
const DECISIONS := "res://docs/quyet-dinh.md"
const INDEX := "res://docs/README.md"
const CONTEXT := "res://docs/context.md"
## Số sprint hai chữ số, rồi tới chữ cái nếu có.
const JOURNAL := "res://docs/nhat-ky/sprint-S%02d%s.md"
const DOC_DIRS: Array[String] = ["res://docs/", "res://docs/dac-ta/", "res://docs/nhat-ky/"]
const SKIPPED_DIRS: Array[String] = ["addons", "build", "docs"]
## Không ghi thư mục thì bỏ qua hai nơi này, vì ít khi cần.
const HIDDEN_DIRS: Array[String] = ["res://tests/", "res://tools/"]
## Hàm mà mọi trạng thái đều viết lại, in ra chỉ thêm rối.
const STATE_OVERRIDES: Array[String] = ["enter", "exit", "update", "physics_update", "handle_input"]
## Dài hơn chừng này ký tự thì Claude Code cất đầu ra vào file, chỉ hiện phần đầu.
const MAX_OUTPUT := 28000

var _out: PackedStringArray = []
var _failed := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var command := args[0] if not args.is_empty() else ""
	var rest := args.slice(1)
	if command == "code":
		_add_code(rest)
	elif command == "sprint" and rest.size() == 1:
		_add_sprint(_sprint_code(rest[0]))
	elif command == "spec" and rest.size() == 1:
		_add_spec(_sprint_code(rest[0]))
	elif command == "doc" and not rest.is_empty():
		_add_doc(_find_doc(rest[0]), ",".join(rest.slice(1)))
	else:
		_fail("Dùng: sprint S5 | spec S5 | doc <file> [mục] | code [chuỗi lọc...]")
	var text := "\n".join(_out)
	print(text)
	if text.length() > MAX_OUTPUT:
		print("\n(!) Dài %d ký tự, có thể bị cắt. Ghi hẹp lại: ít mục hơn, hoặc lọc sâu hơn." % text.length())
	quit(1 if _failed else 0)


func _fail(message: String) -> void:
	_failed = true
	printerr(message)


# --- Sprint ---


## "S5", "s05" và "S5-01" đều ra "S5"; "s12a-02" ra "S12A". Mã sai thì trả lại nguyên văn.
func _sprint_code(text: String) -> String:
	var found := RegEx.create_from_string("^[Ss]?0*(\\d+)([A-Za-z]?)(?:-\\d+)?$").search(text)
	return "S" + found.get_string(1) + found.get_string(2).to_upper() if found != null else text


func _add_sprint(sprint: String) -> void:
	var plan_path := ""
	var plan: PackedStringArray = []
	for path: String in PLANS:
		if plan.is_empty():
			plan_path = path
			plan = _plan_of(sprint, path)
	if plan.is_empty():
		_fail("Không có sprint %s trong %s" % [sprint, ", ".join(PLANS)])
		return
	_title("Bối cảnh hiện tại: docs/context.md")
	if FileAccess.file_exists(CONTEXT):
		_add_lines(_read(CONTEXT))
	else:
		_out.append("Chưa có. Viết theo skill next-sprint, phần A.")
	_add_journal(sprint)
	_title("Kế hoạch %s: %s" % [sprint, plan_path.trim_prefix("res://")])
	_add_lines(plan)
	_add_decisions(sprint)
	_title("Đặc tả của %s (in bằng lệnh: spec %s)" % [sprint, sprint])
	var docs := _docs_of(sprint)
	for doc: String in docs:
		_out.append("- %s: %s" % [doc, docs[doc] if docs[doc] != "" else "cả file, xem mục lục rồi chọn mục"])


func _plan_of(sprint: String, path: String) -> PackedStringArray:
	var found: PackedStringArray = []
	var inside := false
	for line: String in _read(path):
		if line.begins_with("## ") or line.begins_with("### "):
			inside = line.begins_with("### %s " % sprint)
		if inside and line != "---":
			found.append(line)
	return found


## Trạng thái từng việc, thứ tự làm và mục Bàn giao trong nhật ký của sprint.
func _add_journal(sprint: String) -> void:
	var number := sprint.trim_prefix("S").to_int()
	var path := JOURNAL % [number, sprint.trim_prefix("S%d" % number)]
	_title("Tiến độ: %s" % path.trim_prefix("res://"))
	if not FileAccess.file_exists(path):
		_out.append("Chưa có nhật ký: sprint chưa mở, dùng skill next-sprint.")
		return
	var heading := ""
	for line: String in _read(path):
		if line.begins_with("## "):
			heading = line
		if heading.contains("Việc trong sprint") and line.begins_with("| S"):
			_out.append("- %s: %s" % [_cell(line, 1), _cell(line, 5)])
		elif (heading.contains("Thứ tự làm") or heading.contains("Bàn giao")) and line.strip_edges() != "":
			_out.append(line)


func _add_decisions(sprint: String) -> void:
	_title("Sổ quyết định: docs/quyet-dinh.md")
	var replaced := RegEx.create_from_string("^%s\\b" % sprint)
	var docs := _docs_of(sprint)
	var section := 0
	for line: String in _read(DECISIONS):
		if line.begins_with("## "):
			section = line.trim_prefix("## ").to_int()
		if not line.begins_with("| "):
			continue
		var first := _cell(line, 1)
		if section == 1 and replaced.search(first) != null:
			_out.append("- Kế hoạch đã bị thay: " + line)
		elif section == 2 and first.begins_with("CQ-") and not line.trim_suffix("|").get_slice("|", line.get_slice_count("|") - 2).contains("Đã chốt"):
			_out.append("- Câu hỏi còn mở: " + line)
		elif section == 4 and _is_about(first, docs):
			_out.append("- Đề xuất chờ duyệt: " + line)


## Ô đầu của bảng đề xuất có trỏ vào mục nào mà sprint này dùng không.
func _is_about(first: String, docs: Dictionary[String, String]) -> bool:
	for doc: String in docs:
		if not first.contains(doc.get_file()):
			continue
		var needed := _numbers_in(docs[doc])
		if needed.is_empty():
			return true
		for number: int in _numbers_in(first.get_slice("mục", 1)):
			if number in needed:
				return true
	return false


## Tài liệu của sprint → phần ghi mục, theo bảng "Sprint → tài liệu".
func _docs_of(sprint: String) -> Dictionary[String, String]:
	var docs: Dictionary[String, String] = {}
	var link := RegEx.create_from_string("\\(([^)]+\\.md)\\)[,\\s]*(.*)")
	var note := RegEx.create_from_string("\\s*\\([^)]*\\)")
	for line: String in _read(INDEX):
		if not line.begins_with("| %s |" % sprint):
			continue
		for part: String in _cell(line, 2).split(";"):
			var found := link.search(part)
			if found != null:
				docs["docs/" + found.get_string(1)] = note.sub(found.get_string(2), "", true).strip_edges()
	return docs


func _add_spec(sprint: String) -> void:
	var docs := _docs_of(sprint)
	if docs.is_empty():
		_fail("Không có %s trong bảng ở docs/README.md, mục 3" % sprint)
	for doc: String in docs:
		_add_doc("res://" + doc, docs[doc])


# --- Tài liệu ---


func _find_doc(doc_name: String) -> String:
	for dir: String in DOC_DIRS:
		var path := dir + doc_name.get_file().trim_suffix(".md") + ".md"
		if FileAccess.file_exists(path):
			return path
	return doc_name


func _add_doc(path: String, sections: String) -> void:
	if not FileAccess.file_exists(path):
		_fail("Không có tài liệu %s" % path)
		return
	var wanted := _numbers_in(sections)
	var numbered := RegEx.create_from_string("^## (\\d+)\\.")
	var inside := false
	var found := 0
	_title("%s%s" % [path.trim_prefix("res://"), ", " + sections if sections != "" else ": mục lục"])
	for line: String in _read(path):
		if line.begins_with("## "):
			var heading := numbered.search(line)
			inside = heading != null and heading.get_string(1).to_int() in wanted
			found += int(inside)
			if wanted.is_empty():
				_out.append(line)
		if inside and line.strip_edges() != "":
			_out.append(line)
	if found < wanted.size():
		_fail("%s: chỉ thấy %d trong %d mục cần in" % [path, found, wanted.size()])


## "mục 1–2, 5" → [1, 2, 5].
func _numbers_in(text: String) -> Array[int]:
	var numbers: Array[int] = []
	for found: RegExMatch in RegEx.create_from_string("(\\d+)(?:\\s*[-–]\\s*(\\d+))?").search_all(text):
		var first := found.get_string(1).to_int()
		var last := maxi(first, found.get_string(2).to_int())
		for number: int in range(first, last + 1):
			if number not in numbers:
				numbers.append(number)
	return numbers


# --- Code ---


func _add_code(filters: PackedStringArray) -> void:
	var paths := _scripts_in("res://", filters)
	if paths.is_empty():
		_fail("Không có script nào khớp %s" % " ".join(filters))
	for path: String in paths:
		_add_script(path, not filters.is_empty())


func _scripts_in(dir: String, filters: PackedStringArray) -> PackedStringArray:
	var paths: PackedStringArray = []
	for file: String in DirAccess.get_files_at(dir):
		var path := dir.path_join(file)
		if file.ends_with(".gd") and _is_wanted(path, filters):
			paths.append(path)
	for sub: String in DirAccess.get_directories_at(dir):
		if sub not in SKIPPED_DIRS and not sub.begins_with("."):
			paths.append_array(_scripts_in(dir.path_join(sub), filters))
	return paths


func _is_wanted(path: String, filters: PackedStringArray) -> bool:
	if filters.is_empty():
		return not HIDDEN_DIRS.any(func(dir: String) -> bool: return path.begins_with(dir))
	for filter: String in filters:
		if path.contains(filter):
			return true
	return false


func _add_script(path: String, detailed: bool) -> void:
	var title := path.trim_prefix("res://")
	var about := ""
	var about_open := true
	var members: PackedStringArray = []
	var signature := ""
	for raw: String in _read(path):
		var line := raw
		if signature != "":
			signature += " " + raw.strip_edges()
			if not raw.contains(")"):
				continue
			line = signature
			signature = ""
		elif (raw.begins_with("func ") or raw.begins_with("static func ")) and not raw.contains(")"):
			signature = raw
			continue
		if line.begins_with("class_name "):
			title += " · " + line.trim_prefix("class_name ")
		elif line.begins_with("extends "):
			title += " < " + line.trim_prefix("extends ")
		elif about_open and line.begins_with("## "):
			about += line.trim_prefix("## ") + " "
		elif about != "" and about_open:
			about_open = false
		_add_member(line, members)
	_out.append("\n" + title if detailed else "- %s: %s" % [title, _first_sentence(about)])
	if detailed:
		_out.append("  " + about)
		for member: String in members:
			_out.append("  " + member)


func _add_member(line: String, members: PackedStringArray) -> void:
	if line.begins_with("signal ") or line.begins_with("enum "):
		members.append(line)
	elif line.begins_with("@export") and line.contains("var "):
		members.append("@export " + line.substr(line.find("var ") + 4).trim_suffix(":"))
	elif line.begins_with("var ") and not line.begins_with("var _"):
		members.append(line.trim_suffix(":"))
	elif line.begins_with("func ") or line.begins_with("static func "):
		var function := line.get_slice("func ", 1)
		if not function.begins_with("_") and function.get_slice("(", 0) not in STATE_OVERRIDES:
			members.append(line.trim_suffix(":").trim_suffix(" -> void"))


func _first_sentence(text: String) -> String:
	var end := text.find(". ")
	return text.left(end + 1) if end >= 0 else text.strip_edges()


# --- Chung ---


func _read(path: String) -> PackedStringArray:
	return FileAccess.get_file_as_string(path).replace("\r", "").split("\n")


func _title(text: String) -> void:
	_out.append("\n######## " + text)


func _add_lines(lines: PackedStringArray) -> void:
	for line: String in lines:
		if line.strip_edges() != "":
			_out.append(line)


## Ô thứ mấy của một hàng bảng markdown, đếm từ 1.
func _cell(row: String, column: int) -> String:
	return row.get_slice("|", column).strip_edges()
