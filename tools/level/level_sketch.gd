extends RefCounted
## Đọc sơ đồ chữ của một khu (levels/act1/<khu>.txt) và soát nó. Mỗi ký tự của [map] là một ô 2 × 2 m; phía trên
## tờ sơ đồ là −z. Ký hiệu, cách viết: docs/dac-ta/khu-hoi-1.md, mục 2.

## Cạnh một ô của sơ đồ, mét.
const CELL := 2
## Các dòng của [level]. Thiếu thì báo, trừ edge: bỏ trống là nước.
const LEVEL_KEYS: Array[String] = ["scene", "title", "area_id", "mood", "edge", "start", "route"]
## Quanh khu là nước hay vách đá.
const EDGES: PackedStringArray = ["nuoc", "da"]
## Loại vật → tùy chọn nó nhận, ngoài COMMON_OPTIONS.
const KINDS: Dictionary[String, Array] = {
	"start": ["face"],
	"exit": ["face", "spawn", "mark", "lock"],
	"linh_dai": ["turn"],
	"chest": ["turn", "items", "stones"],
	"shortcut": ["turn"],
	"gate": ["turn"],
	"banner": ["turn"],
	"station": ["turn", "vendor"],
	"enemy": ["turn", "unless", "name"],
	"gather": ["turn"],
	"decor": ["turn"],
	"prop": ["turn"],
	"landmark": ["turn"],
	"boss": ["turn"],
}
const COMMON_OPTIONS: Array[String] = ["ground", "y"]
## Nền: [khối nền, khối tầng một, độ cao mặt đất, đi được]. Khối là ID trong marsh_blocks.tres, −1 là không có.
const TERRAIN: Dictionary[String, Array] = {
	".": [0, -1, 0, true],  # đất cỏ
	",": [1, -1, 0, true],  # bùn
	"=": [10, -1, 0, true],  # đường đá
	"_": [5, -1, 0, true],  # sàn ván trên nước
	":": [4, -1, 0, true],  # bãi lau
	"^": [0, 0, 1, true],  # gò đất cao 1 m
	"%": [0, 10, 1, true],  # nền đá cao 1 m
	"/": [0, -1, 0, true],  # dốc, bậc: tự quay về phía ô cao bên cạnh
	"~": [2, -1, 0, false],  # nước
	"-": [2, -1, 0, false],  # lạch nông: nay là nước, để dành cho Đạp Thủy (S16-06)
	"#": [6, 6, 2, false],  # vách đá cao 2 m
	"|": [0, -1, 0, false],  # rào cọc
	" ": [-1, -1, 0, false],  # để trống
}
const RAMP := "/"
const FENCE := "|"
const WALL := "#"
const WATER: Array[String] = ["~", "-"]
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
## Ký hiệu chữ thường dùng chung cho mọi khu; khu nào cần khác thì khai lại trong [places] của nó.
const COMMON := """
t enemy enm_thuy_tac
c enemy enm_linh_chap_phap
l enemy enm_lau_lang
d enemy enm_doc_thiem
m enemy enm_thuy_mang
q enemy enm_thuy_quy
h enemy enm_chien_hon
s gather mo_sat
i gather linh_chi
u gather huyet_sam
o decor den_long_01
w decor lieu_01
b decor bui_lau_01
v decor thuyen_01 ground=~ y=-0.35
"""


## Một ký hiệu trong [places]: là gì, và các ô có nó.
class Place:
	var symbol := ""
	var kind := ""
	var args: PackedStringArray = []
	var options: Dictionary[String, String] = {}
	var cells: Array[Vector2i] = []

	func arg(index: int, fallback: String = "") -> String:
		return args[index] if index < args.size() else fallback

	func option(key: String, fallback: String = "") -> String:
		return options.get(key, fallback)


var path := ""
## Các dòng "khóa = giá trị" của [level].
var info: Dictionary[String, String] = {}
var rows: PackedStringArray = []
## Số cột, số hàng.
var size := Vector2i.ZERO
var places: Dictionary[String, Place] = {}
var errors: PackedStringArray = []


static func read(file_path: String) -> RefCounted:
	var sketch := new() as RefCounted
	sketch.call(&"_parse", file_path, FileAccess.get_file_as_string(file_path))
	return sketch


## Ký tự nền ở ô này; ô có vật thì theo nền của các ô quanh nó.
func ground_at(cell: Vector2i) -> String:
	var symbol := raw_at(cell)
	if TERRAIN.has(symbol):
		return symbol
	var place: Place = places.get(symbol)
	if place != null and place.options.has("ground"):
		return place.options["ground"]
	var votes: Dictionary[String, int] = {}
	var best := "."
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			var near := raw_at(cell + Vector2i(x, y))
			if near == RAMP or not TERRAIN.has(near) or not TERRAIN[near][3]:
				continue
			votes[near] = votes.get(near, 0) + 1
			if votes[near] > votes.get(best, 0):
				best = near
	return best


func raw_at(cell: Vector2i) -> String:
	if cell.y < 0 or cell.y >= rows.size() or cell.x < 0 or cell.x >= rows[cell.y].length():
		return " "
	return rows[cell.y][cell.x]


func is_walkable(cell: Vector2i) -> bool:
	return TERRAIN[ground_at(cell)][3]


func height_at(cell: Vector2i) -> int:
	return TERRAIN[ground_at(cell)][2]


## Tâm của một ô trong khu, trên mặt đất. Giữa sơ đồ là gốc của khu.
func world_at(cell: Vector2i) -> Vector3:
	return Vector3(cell.x * CELL - size.x + 1, height_at(cell), cell.y * CELL - size.y + 1)


## Hướng đi lên của một ô dốc: bên đó cao, bên kia thấp.
func ramp_side(cell: Vector2i) -> Vector2i:
	for side: Vector2i in SIDES:
		if is_walkable(cell + side) and height_at(cell + side) == 1 and ground_at(cell - side) != RAMP \
				and is_walkable(cell - side) and height_at(cell - side) == 0:
			return side
	return Vector2i.ZERO


## Từ ô này bước sang ô bên cạnh được không.
func can_step(from: Vector2i, to: Vector2i) -> bool:
	if not is_walkable(from) or not is_walkable(to):
		return false
	for pair: Array in [[from, to], [to, from]]:
		if ground_at(pair[0]) != RAMP:
			continue
		var up := ramp_side(pair[0])
		var step: Vector2i = pair[1] - pair[0]
		if ground_at(pair[1]) == RAMP:
			return step != up and step != -up and ramp_side(pair[1]) == up
		return step == up or step == -up
	return height_at(from) == height_at(to)


## Mọi ô tới được khi đi bộ từ đầu khu.
func reach_from_start() -> Dictionary[Vector2i, bool]:
	return reach(place_of(info["start"]).cells[0])


## Mọi ô tới được khi đi bộ từ ô này.
func reach(from: Vector2i) -> Dictionary[Vector2i, bool]:
	var seen: Dictionary[Vector2i, bool] = {from: true}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for side: Vector2i in SIDES:
			if not seen.has(cell + side) and can_step(cell, cell + side):
				seen[cell + side] = true
				queue.append(cell + side)
	return seen


func place_of(symbol: String) -> Place:
	return places.get(symbol)


func _parse(file_path: String, text: String) -> void:
	path = file_path
	if text == "":
		errors.append("không đọc được file, hoặc file trống")
		return
	for line: String in COMMON.strip_edges().split("\n"):
		_add_place(line)
	var section := ""
	var declared: Array[String] = []
	for line: String in text.replace("\r", "").split("\n"):
		if line.begins_with("[") and line.strip_edges().ends_with("]"):
			section = line.strip_edges().trim_prefix("[").trim_suffix("]")
		elif section == "map":
			if line != "":
				rows.append(line)
				size.x = maxi(size.x, line.length())
		elif line.strip_edges() == "" or line.begins_with(";"):
			continue
		elif section == "level":
			info[line.get_slice("=", 0).strip_edges()] = line.substr(line.find("=") + 1).strip_edges()
		elif section == "places":
			var symbol := line.strip_edges().left(1)
			if declared.has(symbol):
				errors.append("ký hiệu %s khai hai lần trong [places]" % symbol)
			declared.append(symbol)
			_add_place(line)
	size.y = rows.size()
	_find_cells()
	_check()


func _add_place(line: String) -> void:
	var words := _split(line)
	if words.size() < 2 or words[0].length() != 1:
		errors.append("dòng không đọc được: %s" % line)
		return
	var place := Place.new()
	place.symbol = words[0]
	place.kind = words[1]
	for word: String in words.slice(2):
		var at := word.find("=")
		if at > 0 and word.substr(0, at).is_valid_identifier():
			place.options[word.substr(0, at)] = word.substr(at + 1)
		else:
			place.args.append(word)
	places[place.symbol] = place


## Tách theo dấu cách, giữ nguyên phần trong ngoặc kép.
func _split(line: String) -> PackedStringArray:
	var words: PackedStringArray = []
	var word := ""
	var quoted := false
	for letter: String in line.strip_edges():
		if letter == "\"":
			quoted = not quoted
		elif letter == " " and not quoted:
			if word != "":
				words.append(word)
			word = ""
		else:
			word += letter
	if word != "":
		words.append(word)
	return words


func _find_cells() -> void:
	for y: int in rows.size():
		for x: int in rows[y].length():
			var symbol := rows[y][x]
			if TERRAIN.has(symbol):
				continue
			if places.has(symbol):
				places[symbol].cells.append(Vector2i(x, y))
			else:
				errors.append("ký hiệu %s ở cột %d, hàng %d chưa khai trong [places]" % [symbol, x + 1, y + 1])


func _check() -> void:
	for key: String in LEVEL_KEYS:
		if key != "edge" and not info.has(key):
			errors.append("thiếu dòng %s trong [level]" % key)
	for key: String in info:
		if not LEVEL_KEYS.has(key):
			errors.append("dòng %s trong [level] không biết là gì" % key)
	if not EDGES.has(info.get("edge", EDGES[0])):
		errors.append("edge phải là một trong: %s" % ", ".join(EDGES))
	for symbol: String in info.get("route", "").split(" ", false):
		if place_of(symbol) == null or place_of(symbol).cells.is_empty():
			errors.append("route đi qua %s mà trên sơ đồ không có" % symbol)
	for symbol: String in places:
		var place := places[symbol]
		if not KINDS.has(place.kind):
			errors.append("%s: không biết loại %s" % [symbol, place.kind])
			continue
		for option: String in place.options:
			if not COMMON_OPTIONS.has(option) and not KINDS[place.kind].has(option):
				errors.append("%s (%s): không có tùy chọn %s" % [symbol, place.kind, option])
		if place.options.has("ground") and not TERRAIN.has(place.options["ground"]):
			errors.append("%s (%s): ground=%s không phải ký tự nền" % [symbol, place.kind, place.options["ground"]])
			place.options.erase("ground")
		if place.cells.is_empty() and not COMMON.contains("\n%s %s" % [symbol, place.kind]):
			errors.append("%s (%s) có trong [places] mà không có trên sơ đồ" % [symbol, place.kind])
	for y: int in size.y:
		for x: int in size.x:
			_check_cell(Vector2i(x, y))
	var start := place_of(info.get("start", ""))
	if start == null or start.cells.size() != 1:
		errors.append("start phải là một ký hiệu có đúng một ô")
		return
	var seen := reach(start.cells[0])
	for symbol: String in places:
		for cell: Vector2i in places[symbol].cells:
			if places[symbol].kind != "decor" and is_walkable(cell) and not seen.has(cell):
				errors.append("%s ở cột %d, hàng %d không đi tới được từ đầu khu" % [symbol, cell.x + 1, cell.y + 1])


func _check_cell(cell: Vector2i) -> void:
	var ground := ground_at(cell)
	if ground == RAMP and ramp_side(cell) == Vector2i.ZERO:
		errors.append("dốc ở cột %d, hàng %d không nằm giữa một ô cao và một ô thấp" % [cell.x + 1, cell.y + 1])
	if not is_walkable(cell):
		return
	for side: Vector2i in SIDES:
		if ground_at(cell + side) == " ":
			errors.append("cột %d, hàng %d giáp chỗ trống: bước ra là rơi" % [cell.x + 1, cell.y + 1])
			return
