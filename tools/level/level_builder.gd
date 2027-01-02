extends RefCounted
## Dựng một khu từ sơ đồ đã đọc (level_sketch.gd): ghi <khu>.tscn theo đúng cấu trúc ở docs/kien-truc.md, mục 3. File
## viết ra như chép tay, cùng sơ đồ thì ra đúng từng chữ, nên git chỉ báo chỗ thật sự đổi.

const Sketch := preload("res://tools/level/level_sketch.gd")
const BLOCKS := "res://art/environment/marsh/marsh_blocks.tres"
const WATER_MATERIAL := "res://art/environment/marsh/nuoc_01.tres"

## Khối trong marsh_blocks.tres.
const GROUND := 0
const WATER := 2
const SHORE_STRAIGHT := 3
const WALL := 6
const RAMP_EARTH := 7
const SHORE_CONVEX := 8
const SHORE_CONCAVE := 9
const RAMP_STONE := 11
const FENCE := 13
const GRASS_LOW := 14
const GRASS_TALL := 15
## Nền nào thì mép nước có bờ thoải.
const SOFT_GROUND: Array[String] = [".", ",", ":"]
## Cỏ mọc trên nền nào: [khối, phần số ô có].
const GRASS: Dictionary[String, Array] = {".": [GRASS_LOW, 0.1], ":": [GRASS_TALL, 0.55], "^": [GRASS_LOW, 0.1]}
## Quanh chỗ đi được, lát thêm nước hay đá ra xa chừng này ô sơ đồ: khung hình nhìn xa chừng 14 m.
const SURROUND := 8
## Chỗ của mặt sàn riêng trong đấu trường Hà Bá (tools/art/build_arena_floor.gd).
const ARENA_HOLE := 12.5
## Khung hình rộng 20 m, sâu 17,5 m trên mặt đất, camera xoay 45° (camera/camera_rig.gd). Trừ mép.
const VIEW := Vector2(9.0, 7.5)
## Camera nghiêng 40°: vật cao 1 m thì ngọn hiện cao hơn chân bằng chừng này mét mặt đất.
const RISE := 1.19
const MARK_KINDS: Array[String] = ["landmark", "linh_dai", "exit", "banner", "station"]

const ENEMY_SCENES: Dictionary[String, String] = {
	"enm_linh_chap_phap": "res://actors/enemies/linh_chap_phap/linh_chap_phap.tscn",
	"enm_linh_chap_phap_tinh_anh": "res://actors/enemies/linh_chap_phap/linh_chap_phap_tinh_anh.tscn",
	"enm_thuy_tac": "res://actors/enemies/thuy_tac/thuy_tac.tscn",
	"enm_thuy_tac_tinh_anh": "res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn",
	"enm_lau_lang": "res://actors/enemies/lau_lang/lau_lang.tscn",
	"enm_lau_lang_tinh_anh": "res://actors/enemies/lau_lang/lau_lang_tinh_anh.tscn",
	"enm_doc_thiem": "res://actors/enemies/doc_thiem/doc_thiem.tscn",
	"enm_doc_thiem_tinh_anh": "res://actors/enemies/doc_thiem/doc_thiem_tinh_anh.tscn",
	"enm_thuy_mang": "res://actors/enemies/thuy_mang/thuy_mang.tscn",
	"enm_thuy_mang_tinh_anh": "res://actors/enemies/thuy_mang/thuy_mang_tinh_anh.tscn",
	"enm_thuy_quy": "res://actors/enemies/thuy_quy/thuy_quy.tscn",
	"enm_thuy_quy_tinh_anh": "res://actors/enemies/thuy_quy/thuy_quy_tinh_anh.tscn",
	# Chưa có mô hình: Ngục Tốt đứng thay. S18 làm xong thì sửa dòng này
	"enm_chien_hon": "res://actors/enemies/nguc_tot/nguc_tot.tscn",
}
const SCENES: Dictionary[String, String] = {
	"linh_dai": "res://objects/linh_dai/linh_dai.tscn", "exit": "res://objects/signpost/signpost.tscn",
	"chest": "res://objects/chest/chest.tscn", "shortcut": "res://objects/shortcut/shortcut.tscn",
	"gate": "res://objects/flag_gate/flag_gate.tscn", "banner": "res://objects/banner/banner.tscn",
	"prop": "res://objects/greybox/greybox_prop.tscn", "landmark": "res://objects/greybox/greybox_prop.tscn",
}
## Không khí tạm của khối xám: nền trời, sáng nền (màu, độ mạnh), sương, nắng (màu, độ mạnh), bóng mây.
const MOODS: Dictionary[String, Array] = {
	"sang": [Color(0.72, 0.8, 0.86), Color(0.6, 0.72, 0.92), 0.65, Color(0.76, 0.83, 0.88), Color(1, 0.92, 0.76), 1.5, 0.35],
	"chieu": [Color(0.78, 0.68, 0.56), Color(0.66, 0.66, 0.8), 0.62, Color(0.82, 0.74, 0.64), Color(1, 0.8, 0.56), 1.4, 0.3],
	"toi": [Color(0.12, 0.18, 0.2), Color(0.5, 0.66, 0.72), 0.62, Color(0.25, 0.35, 0.37), Color(0.74, 0.88, 0.92), 0.95, 0.2],
	"co_chien": [Color(0.66, 0.64, 0.58), Color(0.64, 0.66, 0.7), 0.68, Color(0.72, 0.69, 0.62), Color(1, 0.94, 0.82), 1.25, 0.45],
}
## Nắng chếch từ góc trái trên của khung hình, như các khu cũ.
const SUN_PLACE := (
		"Transform3D(0.980581, 0.154542, -0.120741, 0, 0.615661, 0.788011, "
		+ "0.196116, -0.772708, 0.603706, 0, 6, 0)")
## Thứ tự của các nhóm node trong cảnh, như docs/kien-truc.md; true là nguồn của navmesh.
const GROUPS: Dictionary[String, bool] = {
	"Markers": false, "LinhDai": true, "Stations": true, "Persistent": false, "Spawns": false, "GatherPoints": false, "Props": true,
}

var sketch: Sketch
var problems: PackedStringArray = []

var _resources: Dictionary[String, String] = {}
var _resource_lines: PackedStringArray = []
var _sub_lines: PackedStringArray = []
var _nodes: Dictionary[String, PackedStringArray] = {}
var _extra: PackedStringArray = []
var _names: Dictionary[String, int] = {}
var _counts: Dictionary[String, int] = {}


func _init(from: Sketch) -> void:
	sketch = from


func scene_path() -> String:
	return sketch.path.get_basename() + ".tscn"


func nav_path() -> String:
	return sketch.path.get_basename() + "_nav.tres"


## Vùng mà navmesh được nướng: cả khu, từ dưới nước tới trên mặt gò 1 m.
func nav_bounds() -> AABB:
	return AABB(Vector3(-sketch.size.x, -1, -sketch.size.y), Vector3(sketch.size.x * 2, 2.75, sketch.size.y * 2))


# --- Khối ---


## Dữ liệu ô của GridMap, dựng bằng một GridMap thật để đúng cách mã hóa của Godot.
func build_grid() -> GridMap:
	var grid := GridMap.new()
	grid.mesh_library = load(BLOCKS) as MeshLibrary
	grid.cell_size = Vector3.ONE
	var near := _near_walkable()
	for cell: Vector2i in near:
		_fill(grid, cell)
	for symbol: String in sketch.places:
		if sketch.places[symbol].kind == "boss":
			for cell: Vector2i in sketch.places[symbol].cells:
				_cut_arena(grid, sketch.world_at(cell))
	return grid


## Các ô sơ đồ cần lát: đi được, hoặc đủ gần để lọt vào khung hình.
func _near_walkable() -> Dictionary[Vector2i, bool]:
	var result: Dictionary[Vector2i, bool] = {}
	for y: int in sketch.size.y:
		for x: int in sketch.size.x:
			if not sketch.is_walkable(Vector2i(x, y)):
				continue
			for dy: int in range(-SURROUND, SURROUND + 1):
				for dx: int in range(-SURROUND, SURROUND + 1):
					result[Vector2i(x + dx, y + dy)] = true
	return result


func _fill(grid: GridMap, cell: Vector2i) -> void:
	var ground := sketch.ground_at(cell)
	if ground == " ":
		ground = Sketch.WALL if sketch.info.get("edge", "nuoc") == "da" else "~"
	var at := Vector2i(cell.x * 2 - sketch.size.x, cell.y * 2 - sketch.size.y)
	for dz: int in 2:
		for dx: int in 2:
			_fill_block(grid, cell, ground, at, Vector2i(dx, dz))


func _fill_block(grid: GridMap, cell: Vector2i, ground: String, corner: Vector2i, part: Vector2i) -> void:
	var at := corner + part
	var base: int = Sketch.TERRAIN[ground][0]
	var top: int = Sketch.TERRAIN[ground][1]
	match ground:
		Sketch.WALL:
			# Vách dày thì chỉ mặt trên lộ ra
			if _is_buried(cell):
				grid.set_cell_item(Vector3i(at.x, 1, at.y), WALL)
				return
			for y: int in range(-1, 1 if _blocks_view(cell) else 2):
				grid.set_cell_item(Vector3i(at.x, y, at.y), WALL)
			return
		Sketch.RAMP:
			_fill_ramp(grid, cell, at, part)
			return
		Sketch.FENCE:
			grid.set_cell_item(Vector3i(at.x, -1, at.y), GROUND)
			_fill_fence(grid, cell, at, part)
			return
		"_":
			grid.set_cell_item(Vector3i(at.x, -1, at.y), base, _turn(grid, 90.0 if _runs_sideways(cell) else 0.0))
			return
	var cheek := _ramp_cheek(cell, part)
	if cheek >= 0:
		grid.set_cell_item(Vector3i(at.x, -1, at.y), base)
		grid.set_cell_item(Vector3i(at.x, 0, at.y), cheek)
		return
	if SOFT_GROUND.has(ground):
		var shore := _shore(cell, part)
		if shore.x >= 0:
			grid.set_cell_item(Vector3i(at.x, -1, at.y), shore.x, _turn(grid, shore.y))
			return
	grid.set_cell_item(Vector3i(at.x, -1, at.y), base)
	if top >= 0:
		grid.set_cell_item(Vector3i(at.x, 0, at.y), top)
	if GRASS.has(ground) and sketch.raw_at(cell) == ground and _chance(at) < float(GRASS[ground][1]):
		grid.set_cell_item(Vector3i(at.x, Sketch.TERRAIN[ground][2], at.y), GRASS[ground][0], _turn(grid, 90.0 * (at.x & 3)))


func _is_buried(cell: Vector2i) -> bool:
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			var near := sketch.ground_at(cell + Vector2i(x, y))
			if near != Sketch.WALL and near != " ":
				return false
	return true


## Ô vách này đứng giữa camera và một chỗ đi được: camera nhìn từ phía (+x, +z), vách cao 2 m thì che mất người đứng
## ngay sau nó, nên chỉ cho cao 1 m. Sát mặt gò thì vẫn phải cao 2 m mới chặn được.
func _blocks_view(cell: Vector2i) -> bool:
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			if sketch.is_walkable(cell + Vector2i(x, y)) and sketch.height_at(cell + Vector2i(x, y)) > 0:
				return false
	return [Vector2i.LEFT, Vector2i.UP, -Vector2i.ONE].any(func(back: Vector2i) -> bool: return sketch.is_walkable(cell + back))


## Nửa ô sát bên cao là dốc, nửa kia là đất bằng.
func _fill_ramp(grid: GridMap, cell: Vector2i, at: Vector2i, part: Vector2i) -> void:
	var up := sketch.ramp_side(cell)
	var high := sketch.ground_at(cell + up)
	grid.set_cell_item(Vector3i(at.x, -1, at.y), Sketch.TERRAIN[sketch.ground_at(cell - up)][0])
	if _is_near(part, up):
		grid.set_cell_item(Vector3i(at.x, 0, at.y), RAMP_STONE if high == "%" else RAMP_EARTH, _turn_to(grid, up))


## Khối tầng một của má dốc; −1 là chỗ này không phải má. Hai bên dốc có má cao bằng mặt gò, nên dốc lõm vào gò: không
## có má thì đường đi cắt chéo qua mép dốc, mà mép đó chặn chân cả người lẫn quái.
func _ramp_cheek(cell: Vector2i, part: Vector2i) -> int:
	if sketch.height_at(cell) != 0 or not sketch.is_walkable(cell) or sketch.ground_at(cell) == Sketch.RAMP:
		return -1
	for side: Vector2i in Sketch.SIDES:
		if sketch.ground_at(cell + side) != Sketch.RAMP:
			continue
		var up := sketch.ramp_side(cell + side)
		if side != up and side != -up and _is_near(part, side) and _is_near(part, up):
			return Sketch.TERRAIN[sketch.ground_at(cell + side + up)][1]
	return -1


## Mét đất này nằm ở nửa ô sát cạnh này.
func _is_near(part: Vector2i, side: Vector2i) -> bool:
	return part.x == maxi(side.x, 0) if side.x != 0 else part.y == maxi(side.y, 0)


## Hàng rào dày một mét: cọc ở góc (+x, +z) của ô sơ đồ, nối sang ô rào bên trái và bên trên.
func _fill_fence(grid: GridMap, cell: Vector2i, at: Vector2i, part: Vector2i) -> void:
	var left := sketch.ground_at(cell + Vector2i.LEFT) == Sketch.FENCE
	var above := sketch.ground_at(cell + Vector2i.UP) == Sketch.FENCE
	var level := Vector3i(at.x, 0, at.y)
	if part == Vector2i.ONE:
		grid.set_cell_item(level, FENCE, _turn(grid, 90.0 if above and not left else 0.0))
	elif part == Vector2i(0, 1) and left:
		grid.set_cell_item(level, FENCE)
	elif part == Vector2i(1, 0) and above:
		grid.set_cell_item(level, FENCE, _turn(grid, 90.0))
	elif part == Vector2i.ZERO and not left and not above and (sketch.ground_at(cell + Vector2i(-1, -1)) == Sketch.FENCE):
		# Hai ô rào chạm nhau ở góc: bít khe chéo
		grid.set_cell_item(level, FENCE)
		grid.set_cell_item(level + Vector3i(1, 0, 0), FENCE)


## Ván lát ngang lối đi: cầu chạy theo trục x thì phải xoay tấm ván.
func _runs_sideways(cell: Vector2i) -> bool:
	var across := 0
	for side: Vector2i in Sketch.SIDES:
		if Sketch.WATER.has(sketch.ground_at(cell + side)):
			across += 1 if side.y != 0 else -1
	return across > 0


## Khối bờ cho một mét đất này: [khối, góc xoay]; khối −1 là không giáp nước.
func _shore(cell: Vector2i, part: Vector2i) -> Vector2i:
	var side_x := Vector2i(1 if part.x == 1 else -1, 0)
	var side_y := Vector2i(0, 1 if part.y == 1 else -1)
	var wet_x := Sketch.WATER.has(sketch.ground_at(cell + side_x))
	var wet_y := Sketch.WATER.has(sketch.ground_at(cell + side_y))
	var wet_corner := Sketch.WATER.has(sketch.ground_at(cell + side_x + side_y))
	# Khối góc: góc có nước là (+x, +z) khi chưa xoay
	var corner := 0
	if part == Vector2i(1, 0):
		corner = 90
	elif part == Vector2i(0, 0):
		corner = 180
	elif part == Vector2i(0, 1):
		corner = 270
	if wet_x and wet_y:
		return Vector2i(SHORE_CONVEX, corner)
	if wet_x:
		return Vector2i(SHORE_STRAIGHT, 90 if side_x.x > 0 else 270)
	if wet_y:
		return Vector2i(SHORE_STRAIGHT, 0 if side_y.y > 0 else 180)
	if wet_corner:
		return Vector2i(SHORE_CONCAVE, corner)
	return Vector2i(-1, 0)


func _cut_arena(grid: GridMap, center: Vector3) -> void:
	var reach := ceili(ARENA_HOLE)
	for z: int in range(-reach, reach + 1):
		for x: int in range(-reach, reach + 1):
			if Vector2(x + 0.5, z + 0.5).length() < ARENA_HOLE:
				for y: int in range(-1, 2):
					grid.set_cell_item(Vector3i(floori(center.x) + x, y, floori(center.z) + z), GridMap.INVALID_CELL_ITEM)


func _turn(grid: GridMap, degrees: float) -> int:
	return grid.get_orthogonal_index_from_basis(Basis(Vector3.UP, deg_to_rad(degrees)).orthonormalized())


## Xoay khối để phía −z của nó quay về hướng này của sơ đồ.
func _turn_to(grid: GridMap, side: Vector2i) -> int:
	return _turn(grid, rad_to_deg(Vector2(side).angle_to(Vector2.UP)))


## Số cố định từ 0 tới 1 cho mỗi ô, để cỏ không đổi chỗ sau mỗi lần dựng.
func _chance(at: Vector2i) -> float:
	return (hash(at) % 1000) / 1000.0


# --- Cảnh ---


## Toàn văn của file .tscn.
func build_scene() -> String:
	if not MOODS.has(sketch.info["mood"]):
		problems.append("mood phải là một trong: %s" % ", ".join(PackedStringArray(MOODS.keys())))
		return ""
	var cells: PackedInt32Array = (build_grid_data()["cells"])
	for group: String in GROUPS:
		_nodes[group] = []
	for symbol: String in sketch.places:
		var place: Sketch.Place = sketch.places[symbol]
		for i: int in place.cells.size():
			_add_place(place, place.cells[i])
	return _compose(cells)


func build_grid_data() -> Dictionary:
	var grid := build_grid()
	var data: Dictionary = grid.get(&"data")
	grid.free()
	return data


func _add_place(place: Sketch.Place, cell: Vector2i) -> void:
	var at := sketch.world_at(cell)
	if place.options.has("y"):
		at.y = place.option("y").to_float()
	var number := _count(place.kind + place.symbol)
	match place.kind:
		"start":
			_marker("Start", at, _degrees(place.option("face", "N")))
		"exit":
			_add_exit(place, at)
		"linh_dai":
			_instance("LinhDai", place.arg(1), SCENES["linh_dai"], _place_at(at, place), [
					"linh_dai_id = &\"%s\"" % place.arg(0), "display_name = \"%s\"" % place.arg(1)])
		"chest":
			_add_chest(place, at)
		"shortcut":
			_instance("Persistent", "LoiTat" + place.arg(0), SCENES["shortcut"], _place_at(at, place), [
					"uid = &\"shortcut_%s_%s\"" % [sketch.info["area_id"], place.arg(0)]])
		"gate":
			_instance("Persistent", "Cong " + place.arg(0), SCENES["gate"], _place_at(at, place), ["flag = &\"%s\"" % place.arg(0)])
		"banner":
			_instance("Persistent", "CotCo", SCENES["banner"], _place_at(at, place), ["flag = &\"%s\"" % place.arg(0)], true)
		"station":
			var vendor: Array[String] = []
			if place.options.has("vendor"):
				vendor.append("vendor_id = &\"%s\"" % place.option("vendor"))
			_instance("Stations", place.arg(0), "res://objects/station/%s.tscn" % place.arg(0), _place_at(at, place), vendor)
		"enemy":
			_add_enemy(place, at, cell)
		"gather":
			var scene := "res://objects/gather_point/%s.tscn" % place.arg(0)
			_instance("GatherPoints", place.arg(0), scene, _wander(at, place, cell), [
					"uid = &\"gather_%s_%02d\"" % [sketch.info["area_id"], _count("gather")]])
		"decor":
			_instance("Props", place.arg(0).trim_suffix("_01"), "res://art/environment/marsh/%s.tscn" % place.arg(0), _wander(at, place, cell), [])
		"prop", "landmark":
			_instance("Props", place.arg(1, place.arg(0)), SCENES["prop"], _place_at(at, place), [
					"shape = &\"%s\"" % place.arg(0), "label = \"%s\"" % place.arg(1)])
		"boss":
			_add_boss(place, at)
	if number > 1 and ["start", "exit", "linh_dai", "chest", "shortcut", "gate", "banner", "boss"].has(place.kind):
		problems.append("%s (%s) chỉ được có một ô" % [place.symbol, place.kind])


## Biển chỉ đường, và chỗ đứng khi đi từ khu kia sang.
func _add_exit(place: Sketch.Place, at: Vector3) -> void:
	var face := _degrees(place.option("face", "S"))
	# Mặt biển là +z, nên quay thêm nửa vòng để nhìn về phía người đi tới
	var lines: Array[String] = ["level_path = \"%s\"" % place.arg(1), "place_name = \"%s\"" % place.arg(0)]
	for option: String in ["spawn", "lock"]:
		if place.options.has(option):
			lines.append("%s = &\"%s\"" % ["spawn_id" if option == "spawn" else option, place.option(option)])
	_instance("Persistent", "Bien " + place.arg(0), SCENES["exit"], _transform(at, face + 180.0), lines)
	if place.options.has("mark"):
		_marker(place.option("mark"), at + Basis(Vector3.UP, deg_to_rad(face)) * Vector3(0, 0, -2.0), face)
	if not ResourceLoader.exists(place.arg(1)) and not FileAccess.file_exists(place.arg(1).get_basename() + ".txt"):
		problems.append("%s: không có khu %s" % [place.symbol, place.arg(1)])


func _add_chest(place: Sketch.Place, at: Vector3) -> void:
	var lines: Array[String] = ["uid = &\"chest_%s_%s\"" % [sketch.info["area_id"], place.arg(0)]]
	var items: PackedStringArray = []
	for item: String in place.option("items").split(",", false):
		items.append("&\"%s\": %s" % [item.get_slice(":", 0), item.get_slice(":", 1)])
	if not items.is_empty():
		lines.append("items = Dictionary[StringName, int]({\n%s\n})" % ",\n".join(items))
	if place.options.has("stones"):
		lines.append("linh_thach = %s" % place.option("stones"))
	_instance("Persistent", "Ruong" + place.arg(0), SCENES["chest"], _place_at(at, place), lines, true)


func _add_enemy(place: Sketch.Place, at: Vector3, cell: Vector2i) -> void:
	var id := place.arg(0)
	if not ENEMY_SCENES.has(id):
		problems.append("%s: chưa biết scene của %s" % [place.symbol, id])
		return
	var lines: Array[String] = [
		"script = %s" % _resource("Script", "res://actors/enemies/enemy_spawner.gd"),
		"enemy_scene = %s" % _resource("PackedScene", ENEMY_SCENES[id])]
	if place.options.has("unless"):
		lines.append("appears = %s" % _sub("Resource", "Resource", [
				"script = %s" % _resource("Script", "res://levels/world_condition.gd"), "no_flag = &\"%s\"" % place.option("unless")]))
	_node("Spawns", place.option("name", id.trim_prefix("enm_")), "Node3D", _wander(at, place, cell), lines)


func _add_boss(place: Sketch.Place, at: Vector3) -> void:
	_extra.append("[node name=\"%s\" parent=\".\" instance=%s]\ntransform = %s\n" % [
			place.arg(0).get_file().get_basename().to_pascal_case(), _resource("PackedScene", place.arg(0)), _place_at(at, place)])


func _marker(node_name: String, at: Vector3, degrees: float) -> void:
	_node("Markers", node_name, "Marker3D", _transform(at + Vector3.UP * 0.02, degrees), [])


func _instance(group: String, title: String, scene: String, place: String, lines: Array[String], blocks: bool = false) -> void:
	if not ResourceLoader.exists(scene):
		problems.append("không có scene %s" % scene)
		return
	var text := "[node name=\"%s\" parent=\"%s\"%s instance=%s]\ntransform = %s\n" % [
			_name(title), group, " groups=[\"navmesh_source\"]" if blocks else "", _resource("PackedScene", scene), place]
	_nodes[group].append(text + "".join(lines.map(func(line: String) -> String: return line + "\n")))


func _node(group: String, title: String, type: String, place: String, lines: Array[String]) -> void:
	var text := "[node name=\"%s\" type=\"%s\" parent=\"%s\"]\ntransform = %s\n" % [_name(title), type, group, place]
	_nodes[group].append(text + "".join(lines.map(func(line: String) -> String: return line + "\n")))


## Một node viết theo kiểu file .tscn: dòng đầu, rồi mỗi thuộc tính một dòng.
func _node_text(header: String, lines: Array[String]) -> String:
	return "[node %s]\n" % header + "".join(lines.map(func(line: String) -> String: return line + "\n"))


func _compose(cells: PackedInt32Array) -> String:
	var level := _resource("Script", "res://levels/level.gd")
	var ambient := _resource("AudioStream", "res://audio/ambient/amb_dam_sang.ogg")
	var nav := _resource("NavigationMesh", nav_path())
	var blocks := _resource("MeshLibrary", BLOCKS)
	var director := _resource("Script", "res://actors/enemies/enemy_director.gd")
	var balance := _resource("Resource", "res://data/balance.tres")
	var look := _resource("Script", "res://levels/level_look.gd")
	var water := _resource("Material", WATER_MATERIAL)
	var mood: Array = MOODS[sketch.info["mood"]]
	var environment := _sub("Environment", "Environment", _environment(mood))
	var body: PackedStringArray = []
	body.append(_node_text("name=\"%s\" type=\"Node3D\" node_paths=PackedStringArray(\"look\", \"start\")" % sketch.info["scene"], [
		"script = %s" % level,
		"area_id = &\"%s\"" % sketch.info["area_id"],
		"ambient = %s" % ambient,
		"look = NodePath(\"LevelLook\")",
		"start = NodePath(\"Markers/Start\")",
	]))
	body.append(_node_text("name=\"WorldEnvironment\" type=\"WorldEnvironment\" parent=\".\"", [
		"environment = %s" % environment,
	]))
	body.append(_node_text("name=\"DirectionalLight3D\" type=\"DirectionalLight3D\" parent=\".\"", [
		"transform = %s" % SUN_PLACE,
		"light_color = %s" % _color(mood[4]),
		"light_energy = %s" % mood[5],
		"shadow_enabled = true",
		"directional_shadow_mode = 0",
		"directional_shadow_max_distance = 40.0",
	]))
	body.append(_node_text("name=\"NavigationRegion3D\" type=\"NavigationRegion3D\" parent=\".\"", [
		"navigation_mesh = %s" % nav,
	]))
	body.append(_node_text(
			"name=\"GridMap\" type=\"GridMap\" parent=\"NavigationRegion3D\" groups=[\"navmesh_source\"]", [
		"mesh_library = %s" % blocks,
		"cell_size = Vector3(1, 1, 1)",
		"collision_mask = 0",
		"data = {",
		"\"cells\": PackedInt32Array(%s)" % ", ".join(Array(cells).map(func(value: int) -> String: return str(value))),
		"}",
	]))
	for group: String in GROUPS:
		if group == "Spawns":
			body.append(_node_text("name=\"EnemyDirector\" type=\"Node\" parent=\".\"", [
				"script = %s" % director,
				"balance = %s" % balance,
			]))
		if _nodes[group].is_empty():
			continue
		var tag := " groups=[\"navmesh_source\"]" if GROUPS[group] else ""
		body.append(_node_text("name=\"%s\" type=\"Node3D\" parent=\".\"%s" % [group, tag], []))
		body.append_array(_nodes[group])
	body.append_array(_extra)
	body.append(_node_text(
			"name=\"LevelLook\" type=\"Node\" parent=\".\" node_paths=PackedStringArray(\"world_environment\")", [
		"script = %s" % look,
		"world_environment = NodePath(\"../WorldEnvironment\")",
		"water_material = %s" % water,
		"cloud_shadow = %s" % mood[6],
	]))
	return "[gd_scene format=3]\n\n%s\n\n%s\n%s" % ["\n".join(_resource_lines), "\n".join(_sub_lines), "\n".join(body)]


func _environment(mood: Array) -> Array[String]:
	return [
		"background_mode = 1", "background_color = %s" % _color(mood[0]), "ambient_light_source = 2",
		"ambient_light_color = %s" % _color(mood[1]), "ambient_light_energy = %s" % mood[2], "glow_enabled = true",
		"glow_intensity = 0.5", "fog_enabled = true", "fog_light_color = %s" % _color(mood[3]), "fog_density = 0.001",
		"fog_sky_affect = 0.0", "fog_height = 0.3", "fog_height_density = 0.15", "volumetric_fog_enabled = true",
		"volumetric_fog_density = 0.0", "volumetric_fog_length = 45.0", "volumetric_fog_detail_spread = 1.0",
		"volumetric_fog_ambient_inject = 0.6", "adjustment_enabled = true", "adjustment_contrast = 1.05",
		"adjustment_saturation = 1.05"]


func _resource(type: String, path: String) -> String:
	if not _resources.has(path):
		_resources[path] = "%d_%s" % [_resources.size() + 1, path.get_file().get_basename()]
		_resource_lines.append("[ext_resource type=\"%s\" path=\"%s\" id=\"%s\"]" % [type, path, _resources[path]])
	return "ExtResource(\"%s\")" % _resources[path]


func _sub(type: String, prefix: String, lines: Array[String]) -> String:
	var id := "%s_%d" % [prefix, _count("sub")]
	_sub_lines.append("[sub_resource type=\"%s\" id=\"%s\"]\n%s\n" % [type, id, "\n".join(lines)])
	return "SubResource(\"%s\")" % id


func _count(key: String) -> int:
	_counts[key] = _counts.get(key, 0) + 1
	return _counts[key]


## Tên node không dấu, không trùng: cái đầu để trơn, từ cái thứ hai thêm số.
func _name(title: String) -> String:
	var base := plain(title).validate_node_name().to_pascal_case()
	_names[base] = _names.get(base, 0) + 1
	return base if _names[base] == 1 else "%s%02d" % [base, _names[base]]


## Bỏ dấu tiếng Việt.
static func plain(text: String) -> String:
	const MARKED := "àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđ"
	const BARE := "aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd"
	var result := ""
	for letter: String in text:
		var at := MARKED.find(letter.to_lower())
		if at < 0:
			result += letter
		else:
			result += BARE[at] if letter == letter.to_lower() else BARE[at].to_upper()
	return result


## Hướng trên sơ đồ hoặc số độ → góc quay quanh trục đứng; 0 là nhìn về phía trên sơ đồ (−z).
func _degrees(face: String) -> float:
	const NAMES: Dictionary[String, float] = {
		"N": 0.0, "NW": 45.0, "W": 90.0, "SW": 135.0, "S": 180.0, "SE": 225.0, "E": 270.0, "NE": 315.0,
	}
	return NAMES[face] if NAMES.has(face) else face.to_float()


func _place_at(at: Vector3, place: Sketch.Place) -> String:
	return _transform(at, place.option("turn", "0").to_float())


## Quái, cây, chỗ hái: không ghi turn thì mỗi ô một góc quay cố định, để chúng không nhìn cùng một phía.
func _wander(at: Vector3, place: Sketch.Place, cell: Vector2i) -> String:
	return _place_at(at, place) if place.options.has("turn") else _transform(at, float(hash(cell * 7) % 24) * 15.0)


func _transform(at: Vector3, degrees: float) -> String:
	var turned := Basis(Vector3.UP, deg_to_rad(degrees))
	var values: PackedStringArray = []
	for row: int in 3:
		for column: int in 3:
			values.append(_number(turned[column][row]))
	for axis: int in 3:
		values.append(_number(at[axis]))
	return "Transform3D(%s)" % ", ".join(values)


func _number(value: float) -> String:
	var rounded := snappedf(value, 0.000001)
	return "0" if is_zero_approx(rounded) else String.num(rounded, 6)


func _color(color: Color) -> String:
	return "Color(%s, %s, %s, 1)" % [_number(color.r), _number(color.g), _number(color.b)]


# --- Soát ---


## Ô tới được mà đứng ở đó không thấy vật mốc nào trong khung hình.
func lost_cells() -> Array[Vector2i]:
	# Chỗ của vật mốc → chiều cao của nó
	var marks: Dictionary[Vector3, float] = {}
	for symbol: String in sketch.places:
		var place := sketch.places[symbol]
		if not MARK_KINDS.has(place.kind):
			continue
		for cell: Vector2i in place.cells:
			marks[sketch.world_at(cell)] = GreyboxProp.height_of(StringName(place.arg(0))) if place.kind == "landmark" else 2.0
	var result: Array[Vector2i] = []
	for cell: Vector2i in sketch.reach_from_start():
		var here := sketch.world_at(cell)
		if not marks.keys().any(func(mark: Vector3) -> bool: return _in_view(mark - here, marks[mark])) and not _in_arena(here):
			result.append(cell)
	return result


## Nên đặt thêm vật mốc ở đâu để hết chỗ lạc: mỗi lần chọn ô nhìn thấy được từ nhiều chỗ lạc nhất.
func suggest_marks(lost: Array[Vector2i]) -> Array[Vector2i]:
	var left: Array[Vector2i] = lost.duplicate()
	var result: Array[Vector2i] = []
	while not left.is_empty():
		var best: Vector2i = left[0]
		var most := 0
		for cell: Vector2i in left:
			var count := 0
			for other: Vector2i in left:
				count += int(_sees(other, cell))
			if count > most:
				best = cell
				most = count
		result.append(best)
		left = left.filter(func(other: Vector2i) -> bool: return not _sees(other, best))
	return result


func _sees(from: Vector2i, mark: Vector2i) -> bool:
	return _in_view(sketch.world_at(mark) - sketch.world_at(from), 2.0)


## Vật cao chừng này, cách người chơi chừng này, có lọt vào khung hình không.
func _in_view(offset: Vector3, height: float) -> bool:
	# Camera nhìn chéo: ngang màn hình là (+x, −z), lên phía trên màn hình là (−x, −z). Vật cao thì ngọn ló lên
	# từ mép dưới dù chân đã ra ngoài khung
	var down := (offset.x + offset.z) * 0.7071
	return absf(offset.x - offset.z) * 0.7071 <= VIEW.x and down >= -VIEW.y and down <= VIEW.y + maxf(height - 1.0, 0.0) * RISE


## Trong đấu trường thì cả sân là vật mốc.
func _in_arena(here: Vector3) -> bool:
	for symbol: String in sketch.places:
		if sketch.places[symbol].kind == "boss":
			for cell: Vector2i in sketch.places[symbol].cells:
				if sketch.world_at(cell).distance_to(here) < ARENA_HOLE + 2.0:
					return true
	return false


## Mọi chỗ người chơi cần tới, và đường đi được dừng cách tâm nó nhiều nhất bao nhiêu mét: [tên, chỗ, khoảng cách].
func targets() -> Array[Array]:
	var result: Array[Array] = []
	for symbol: String in sketch.places:
		var place := sketch.places[symbol]
		if place.kind == "decor":
			continue
		var gap := 1.0
		match place.kind:
			"prop", "landmark":
				gap = GreyboxProp.radius_of(StringName(place.arg(0))) + 1.2
			"linh_dai", "station", "chest", "banner":
				gap = 2.6
		for cell: Vector2i in place.cells:
			result.append(["%s ở cột %d, hàng %d" % [symbol, cell.x + 1, cell.y + 1], sketch.world_at(cell), gap])
	return result


func walkable_area() -> float:
	var count := 0
	for y: int in sketch.size.y:
		for x: int in sketch.size.x:
			count += 1 if sketch.is_walkable(Vector2i(x, y)) else 0
	return float(count * Sketch.CELL * Sketch.CELL)


## Số ô của mỗi loại: "enemy" → 31.
func tally() -> Dictionary[String, int]:
	var result: Dictionary[String, int] = {}
	for symbol: String in sketch.places:
		var kind := sketch.places[symbol].kind
		result[kind] = result.get(kind, 0) + sketch.places[symbol].cells.size()
	return result
