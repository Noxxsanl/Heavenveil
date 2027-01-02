extends SceneTree
## Vẽ hình nhìn từ trên xuống của tám khu cho docs/dac-ta/khu-hoi-1.md, thẳng từ scene khu: nền là màu mặt đất như bản
## đồ nhỏ (MapImage), chữ và dấu đọc từ các vật trong khu, nét đứt là đường chính theo navmesh. Ghi ra SVG. Chạy lại
## sau khi dựng lại khu, từ thư mục gốc dự án:
##   <godot> --headless --path . --script tools/level/draw_maps.gd [-- <khu>]

const Sketch := preload("res://tools/level/level_sketch.gd")
const FOLDERS: Array[String] = ["res://levels/prologue/", "res://levels/act1/"]
const OUT := "res://docs/anh/khu-hoi-1/"
## Giây.
const TIME_LIMIT := 60.0
## Hình rộng chừng này điểm; một mét nhỏ nhất, lớn nhất là mấy điểm.
const WIDTH := 1000.0
const METER := Vector2(7.5, 13.0)
## Chừa quanh chỗ đi được chừng này mét.
const MARGIN := 5.0
const FONT := 12.0
## Bề rộng trung bình của một chữ, so với cỡ chữ.
const LETTER := 0.55
## Ngoài tầm camera thì khu không lát gì.
const EMPTY := "1d3a42"
## Sàn đấu trường là mô hình riêng, MapImage không thấy.
const ARENA := "#6b675c"
## Các vật cùng tên đứng gần nhau hơn chừng này mét thì chỉ ghi tên một lần.
const SAME_NAME := 24.0

## Vật có tên sẵn trong scene: lớp → biến giữ tên. Lớp không có ở đây và ở DOTS thì không vẽ.
const NAMED: Dictionary[StringName, StringName] = {
	&"LinhDai": &"display_name", &"Signpost": &"place_name", &"Station": &"display_name", &"GreyboxProp": &"label",
}
## Vật chỉ cần một chấm: lớp → [hình, màu].
const DOTS: Dictionary[StringName, Array] = {
	&"Chest": ["square", "#f2c14e"], &"ShortcutGate": ["bar", "#ff8c42"], &"FlagGate": ["bar", "#ff8c42"],
	&"EnemySpawner": ["dot", "#ff5a4f"], &"GatherPoint": ["dot", "#8ee06a"], &"Banner": ["square", "#ffffff"],
}
## Hai khu của Mở đầu không dựng từ sơ đồ: tên khu, tên các chỗ, đường chính ghi ở đây, theo đường dẫn node.
const PROLOGUE: Dictionary[String, Dictionary] = {
	"tram_tien_dai": {
		"title": "Trảm Tiên Đài",
		"route": ["Checkpoints/DauDai", "Checkpoints/GiaTangVat", "Checkpoints/DauCau", "Checkpoints/BanRuou", "ArenaDaoPhu"],
		"names": {
			"Props/BeChem": "Bệ chém", "Npcs/LaoTu": "Lão tù", "Props/CaoThi": "Cáo thị", "Props/GiaTangVat": "Giá tang vật",
			"Props/BanRuou": "Bàn rượu", "Props/SoTram": "Sổ trảm",
			"Persistent/CongSanCanh": "Cổng sân cánh", "Persistent/CongCau": "Cổng cầu"}},
	"phu_quan_trach": {
		"title": "Phù Quan Trạch",
		"route": ["Markers/Start", "LinhDaiPhuQuan", "Persistent/ConDo"],
		"names": {
			"Coffin/Box": "Quan tài số mười bảy", "Npcs/DangNhi": "Đăng Nhi", "Persistent/ConDo": "Đò sang Gò Hoang",
			"Props/QuanTaiLau": "Quan tài phủ lau", "Props/QuanTaiMuc": "Quan tài mục"}},
}

var _out: PackedStringArray = []
var _scale := 1.0
var _origin := Vector2.ZERO
var _width := 0.0
# Chỗ đã có chữ hoặc dấu, để chữ sau né ra
var _taken: Array[Rect2] = []


func _initialize() -> void:
	create_timer(TIME_LIMIT).timeout.connect(func() -> void:
		print("LỖI: quá %d giây chưa xong, xem lỗi ở trên" % TIME_LIMIT)
		quit(1))
	_run.call_deferred()


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(OUT)
	var wanted := OS.get_cmdline_user_args()
	for folder: String in FOLDERS:
		for file: String in DirAccess.get_files_at(folder):
			var area := file.get_basename()
			if file.get_extension() == "tscn" and (wanted.is_empty() or wanted.has(area)):
				await _draw(folder + file, area)
	quit()


func _draw(path: String, area: String) -> void:
	var level := (load(path) as PackedScene).instantiate() as Node3D
	var region := level.find_child("NavigationRegion3D", true, false) as NavigationRegion3D
	var nav := region.navigation_mesh
	var bounds := _bounds(nav)
	_scale = clampf(WIDTH / bounds.size.x, METER.x, METER.y)
	_origin = bounds.position
	_width = bounds.size.x * _scale
	_taken.clear()
	_out.clear()
	_draw_ground(level, bounds)
	var sketch: Sketch = null
	if FileAccess.file_exists(path.get_basename() + ".txt"):
		sketch = Sketch.read(path.get_basename() + ".txt") as Sketch
		_draw_ruler(sketch, bounds)
	var stops: Array[Vector3] = []
	if sketch != null:
		for symbol: String in sketch.info["route"].split(" ", false):
			stops.append(sketch.world_at(sketch.place_of(symbol).cells[0]))
	else:
		for node_path: String in PROLOGUE[area]["route"]:
			stops.append(_at(level.get_node(node_path) as Node3D, level))
	_draw_things(level, PROLOGUE.get(area, {}).get("names", {}))
	await _draw_route(nav, stops)
	_draw_compass(bounds)
	var size := bounds.size * _scale
	var title: String = sketch.info["title"] if sketch != null else PROLOGUE[area]["title"]
	var file := FileAccess.open(OUT + area + ".svg", FileAccess.WRITE)
	file.store_string(("<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 %d %d\" width=\"%d\" height=\"%d\">\n<title>%s</title>\n"
			+ "<style>text{font-family:'Segoe UI',Roboto,'Noto Sans',Arial,sans-serif;fill:#fff;paint-order:stroke;"
			+ "stroke:#0d1518;stroke-width:3px;stroke-linejoin:round}</style>\n%s\n</svg>\n") % [
			size.x, size.y, size.x, size.y, title, "\n".join(_out)])
	file.close()
	print("%s: %d × %d m, hình %d × %d, %d KB" % [title, bounds.size.x, bounds.size.y, size.x, size.y, roundi("\n".join(_out).length() / 1024.0)])
	level.free()


## Khung bao chỗ đi được, chừa thêm mép.
func _bounds(nav: NavigationMesh) -> Rect2:
	var vertices := nav.get_vertices()
	var result := Rect2(vertices[0].x, vertices[0].z, 0, 0)
	for vertex: Vector3 in vertices:
		result = result.expand(Vector2(vertex.x, vertex.z))
	result = result.grow(MARGIN)
	return Rect2(result.position.floor(), result.size.ceil())


## Mỗi màu một nét, gồm các dải ngang liền nhau.
func _draw_ground(level: Node3D, bounds: Rect2) -> void:
	# MapImage đổi chỗ từng ô ra tọa độ thế giới nên GridMap phải ở trong cây; phần còn lại của khu thì không cần chạy
	var holder := Node3D.new()
	root.add_child(holder)
	for node: Node in level.find_children("*", "GridMap", true, false):
		var grid := node as GridMap
		var place := _transform_of(grid, level)
		grid.get_parent().remove_child(grid)
		grid.owner = null
		holder.add_child(grid)
		grid.transform = place
	var map := MapImage.of(holder)
	var image := map.texture.get_image()
	var strips: Dictionary[String, PackedStringArray] = {}
	for z: int in range(int(bounds.position.y), int(bounds.end.y)):
		var start := int(bounds.position.x)
		var color := _pixel(image, map.area, start, z)
		for x: int in range(start + 1, int(bounds.end.x) + 1):
			var next := _pixel(image, map.area, x, z) if x < int(bounds.end.x) else ""
			if next == color:
				continue
			strips.get_or_add(color, PackedStringArray()).append("M%d %dh%dv1h-%dz" % [
					start - int(bounds.position.x), z - int(bounds.position.y), x - start, x - start])
			start = x
			color = next
	_out.append("<g transform=\"scale(%s)\" shape-rendering=\"crispEdges\">" % _number(_scale))
	for color: String in strips:
		_out.append("<path fill=\"#%s\" d=\"%s\"/>" % [color, "".join(strips[color])])
	_out.append("</g>")
	holder.free()


func _pixel(image: Image, area: Rect2, x: int, z: int) -> String:
	var at := Vector2i(x - int(area.position.x), z - int(area.position.y))
	if not Rect2i(Vector2i.ZERO, image.get_size()).has_point(at):
		return EMPTY
	var color := image.get_pixelv(at)
	if color.is_equal_approx(Color8(MapImage.UNKNOWN.r8, MapImage.UNKNOWN.g8, MapImage.UNKNOWN.b8)):
		return EMPTY
	# Gộp các màu gần nhau cho file nhẹ
	return Color8(color.r8 & 0xf8, color.g8 & 0xf8, color.b8 & 0xf8).to_html(false)


## Vạch số cột, số hàng của sơ đồ chữ: chỗ trong hình tìm được ngay trong file .txt.
func _draw_ruler(sketch: Sketch, bounds: Rect2) -> void:
	var size := bounds.size * _scale
	for column: int in range(10, sketch.size.x, 10):
		var x := _to_image(Vector2(column * 2 - 1 - sketch.size.x, 0)).x
		if x > 20.0 and x < size.x - 10.0:
			_out.append("<path d=\"M%s 0v%s\" stroke=\"#fff\" stroke-opacity=\".14\"/>" % [_number(x), _number(size.y)])
			_text(Vector2(x, 11), "cột %d" % column, 10.0, "middle", "#c9d6d8")
			_taken.append(Rect2(x - 20, 0, 40, 15))
	for row: int in range(10, sketch.size.y, 10):
		var y := _to_image(Vector2(0, row * 2 - 1 - sketch.size.y)).y
		if y > 20.0 and y < size.y - 10.0:
			_out.append("<path d=\"M0 %sh%s\" stroke=\"#fff\" stroke-opacity=\".14\"/>" % [_number(y), _number(size.x)])
			_text(Vector2(3, y - 3), "hàng %d" % row, 10.0, "start", "#c9d6d8")
			_taken.append(Rect2(0, y - 14, 46, 14))


func _draw_route(nav: NavigationMesh, stops: Array[Vector3]) -> void:
	var map := NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(map, nav.cell_size)
	NavigationServer3D.map_set_cell_height(map, nav.cell_height)
	NavigationServer3D.map_set_use_async_iterations(map, false)
	NavigationServer3D.map_set_active(map, true)
	var region := NavigationServer3D.region_create()
	NavigationServer3D.region_set_use_async_iterations(region, false)
	NavigationServer3D.region_set_map(region, map)
	NavigationServer3D.region_set_navigation_mesh(region, nav)
	for i: int in 3:
		await physics_frame
	var line: PackedStringArray = []
	var length := 0.0
	for i: int in stops.size() - 1:
		var path := NavigationServer3D.map_get_path(map, stops[i], stops[i + 1], true)
		for k: int in path.size():
			var at := _to_image(Vector2(path[k].x, path[k].z))
			line.append("%s %s" % [_number(at.x), _number(at.y)])
			length += path[k].distance_to(path[k - 1]) if k > 0 else 0.0
	NavigationServer3D.free_rid(region)
	NavigationServer3D.free_rid(map)
	for look: String in ["stroke=\"#0d1518\" stroke-width=\"5\" stroke-opacity=\".55\"", "stroke=\"#ffe9a8\" stroke-width=\"2.5\" stroke-dasharray=\"8 6\""]:
		_out.append("<path d=\"M%s\" fill=\"none\" stroke-linejoin=\"round\" stroke-linecap=\"round\" %s/>" % ["L".join(line), look])
	print("  đường chính %d m" % length)


## Dấu trước, chữ sau, để chữ né được mọi dấu. Nơi quan trọng được chọn chỗ đặt chữ trước.
func _draw_things(level: Node3D, names: Dictionary) -> void:
	var labels: Array[Dictionary] = []
	for node: Node in level.find_children("*", "Node3D", true, false):
		var kind := _kind_of(node)
		var at := _to_image(_flat(_at(node as Node3D, level)))
		var node_path := String(level.get_path_to(node))
		if kind == &"BossArena":
			_out.append("<circle cx=\"%s\" cy=\"%s\" r=\"%s\" fill=\"%s\" stroke=\"#ff5a4f\" stroke-width=\"3\"/>" % [
					_number(at.x), _number(at.y), _number(float(node.get(&"radius")) * _scale), ARENA])
			labels.append({"at": at, "text": _boss_name(node), "size": FONT + 3.0, "color": "#ffb3ad", "rank": 0})
		elif names.has(node_path):
			_mark("dot", "#ffffff", at, 3.0)
			labels.append({"at": at, "text": names[node_path], "size": FONT, "color": "#ffffff", "rank": 2})
		elif DOTS.has(kind):
			_mark(DOTS[kind][0], DOTS[kind][1], at, 4.0)
		elif NAMED.has(kind) and String(node.get(NAMED[kind])) != "":
			labels.append(_describe(node, kind, at))
		elif node.name == &"Start" and node is Marker3D:
			_mark("dot", "#ffe9a8", at, 6.0)
			labels.append({"at": at, "text": "Đầu khu", "size": FONT + 1.0, "color": "#ffe9a8", "rank": 1})
	labels.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["rank"] < b["rank"])
	var written: Array[Dictionary] = []
	for label: Dictionary in labels:
		var again := written.any(func(other: Dictionary) -> bool:
				return other["text"] == label["text"] and label["at"].distance_to(other["at"]) < SAME_NAME * _scale)
		if not again:
			written.append(label)
			_label(label)


func _describe(node: Node, kind: StringName, at: Vector2) -> Dictionary:
	var text: String = node.get(NAMED[kind])
	match kind:
		&"LinhDai":
			_mark("diamond", "#6fe3ff", at, 8.0)
			return {"at": at, "text": text, "size": FONT + 2.0, "color": "#a9efff", "rank": 0}
		&"Signpost":
			_mark("triangle", "#ffe9a8", at, 8.0)
			return {"at": at, "text": "→ " + text, "size": FONT + 2.0, "color": "#ffe9a8", "rank": 0}
		&"Station":
			_mark("square", "#9db8ff", at, 5.0)
			return {"at": at, "text": text, "size": FONT, "color": "#c4d3ff", "rank": 1}
	_mark("dot", "#ffffff", at, 2.5)
	return {"at": at, "text": text, "size": FONT - 1.0, "color": "#f4f4f0", "rank": 2}


func _boss_name(arena: Node) -> String:
	var boss := (arena.get(&"boss_scene") as PackedScene).instantiate()
	var result: String = (boss.get(&"data") as Resource).get(&"name")
	boss.free()
	return result


func _mark(shape: String, color: String, at: Vector2, radius: float) -> void:
	var look := "fill=\"%s\" stroke=\"#0d1518\" stroke-width=\"1.5\"" % color
	var x := _number(at.x)
	var y := _number(at.y)
	match shape:
		"square":
			_out.append("<rect x=\"%s\" y=\"%s\" width=\"%s\" height=\"%s\" %s/>" % [
					_number(at.x - radius), _number(at.y - radius), _number(radius * 2), _number(radius * 2), look])
		"bar":
			_out.append("<rect x=\"%s\" y=\"%s\" width=\"%s\" height=\"5\" %s/>" % [
					_number(at.x - radius * 2), _number(at.y - 2.5), _number(radius * 4), look])
		"diamond":
			_out.append("<path d=\"M%s %sl%s %sl-%s %sl-%s -%sz\" %s/>" % [x, _number(at.y - radius), radius, radius, radius, radius, radius, radius, look])
		"triangle":
			_out.append("<path d=\"M%s %sl%s %sh-%sz\" %s/>" % [x, _number(at.y - radius), radius, radius * 1.7, radius * 2, look])
		_:
			_out.append("<circle cx=\"%s\" cy=\"%s\" r=\"%s\" %s/>" % [x, y, _number(radius), look])
	_taken.append(Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2.0))


## Thử đặt chữ quanh dấu, lấy chỗ đè lên thứ khác ít nhất.
func _label(label: Dictionary) -> void:
	var at: Vector2 = label["at"]
	var height: float = label["size"]
	var width := String(label["text"]).length() * height * LETTER
	var best := Rect2()
	var least := INF
	for gap: float in [7.0, 14.0, 24.0]:
		var spots: Array[Vector2] = [
			Vector2(gap, -height * 0.5), Vector2(-gap - width, -height * 0.5), Vector2(-width * 0.5, -gap - height), Vector2(-width * 0.5, gap),
			Vector2(gap * 0.7, -gap - height * 0.6), Vector2(gap * 0.7, gap * 0.4), Vector2(-gap * 0.7 - width, -gap - height * 0.6),
			Vector2(-gap * 0.7 - width, gap * 0.4),
		]
		for spot: Vector2 in spots:
			var box := Rect2(at + spot, Vector2(width, height))
			var cost := gap * 0.5
			for other: Rect2 in _taken:
				cost += box.intersection(other).get_area()
			if box.position.x < 2.0 or box.end.x > _width - 2.0 or box.position.y < 2.0:
				cost += 10000.0
			if cost < least:
				least = cost
				best = box
	_taken.append(best)
	_text(Vector2(best.position.x, best.end.y - height * 0.18), label["text"], height, "start", label["color"])


## Camera nhìn chéo, nên "lên" trên màn hình là về phía góc trên bên trái của hình.
func _draw_compass(bounds: Rect2) -> void:
	var size := bounds.size * _scale
	_out.append("<path d=\"M44 44L22 22M22 22h11M22 22v11\" stroke=\"#fff\" stroke-width=\"3\" fill=\"none\" stroke-linecap=\"round\"/>")
	_text(Vector2(50, 46), "phía trên màn hình", 11.0, "start", "#ffffff")
	var wide := 20.0 * _scale
	_out.append("<path d=\"M%s %sv6h%sv-6\" stroke=\"#fff\" stroke-width=\"2\" fill=\"none\"/>" % [
			_number(size.x - wide - 14.0), _number(size.y - 18.0), _number(wide)])
	_text(Vector2(size.x - 14.0 - wide * 0.5, size.y - 20.0), "20 m · chạy 4 giây", 11.0, "middle", "#ffffff")


func _text(at: Vector2, text: String, size: float, anchor: String, color: String) -> void:
	_out.append("<text x=\"%s\" y=\"%s\" font-size=\"%s\"%s style=\"fill:%s\">%s</text>" % [
			_number(at.x), _number(at.y), _number(size), "" if anchor == "start" else " text-anchor=\"%s\"" % anchor, color, text.xml_escape()])


func _kind_of(node: Node) -> StringName:
	var script := node.get_script() as Script
	return script.get_global_name() if script != null else &""


func _to_image(at: Vector2) -> Vector2:
	return (at - _origin) * _scale


func _flat(at: Vector3) -> Vector2:
	return Vector2(at.x, at.z)


func _at(node: Node3D, level: Node3D) -> Vector3:
	return _transform_of(node, level).origin


## Khu không nằm trong cây, nên phải tự nhân vị trí từ node này lên tới gốc.
func _transform_of(node: Node3D, level: Node3D) -> Transform3D:
	var result := node.transform
	var parent := node.get_parent()
	while parent != null and parent != level:
		if parent is Node3D:
			result = (parent as Node3D).transform * result
		parent = parent.get_parent()
	return result


func _number(value: float) -> String:
	return String.num(value, 1).trim_suffix(".0")
