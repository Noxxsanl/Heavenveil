extends "kit.gd"
## Đi bộ hết khối xám Hồi 1 (S13-04): người chơi thật chạy bằng phím di chuyển, không quái, mọi cửa đã mở; không lọt
## sàn, không kẹt. In số mét, số phút của đường chính và của cả khu, quãng dài nhất mà dọc đường không gặp gì; số liệu
## đó chép vào docs/dac-ta/khu-hoi-1.md, mục 5. Không ghi tên khu thì đi cả sáu:
##   … run_scenario.gd -- test_act1_walk ngoai_trach
## Chạy thêm --fixed-fps 60.

const Sketch := preload("res://tools/level/level_sketch.gd")
const FOLDER := "res://levels/act1/"
const AREAS: Array[String] = ["ngoai_trach", "thao_thi", "tu_nghia_trai", "noi_trach", "hac_thuy", "tan_ky_nguyen"]
## Thứ đáng dừng lại: đánh, mở, hái, nói chuyện, nghỉ.
const STOPS: Array[String] = ["enemy", "chest", "gather", "station", "linh_dai", "shortcut", "banner", "boss", "prop"]
## Đi ngang cách chừng này mét là gặp: chừng nửa khung hình.
const MEET := 8.0
## Kế hoạch S13: mỗi 15–20 giây chạy phải gặp một thứ, tức 75–100 m.
const LONGEST_GAP := 100.0

var _fell := 0


func scene_path() -> String:
	return "res://main.tscn"


func time_limit() -> int:
	return 240


func run() -> void:
	var wanted := OS.get_cmdline_user_args().slice(1)
	for area: String in AREAS:
		if wanted.is_empty() or wanted.has(area):
			await _walk_area(area)


func _walk_area(area: String) -> void:
	var sketch: Sketch = Sketch.read(FOLDER + area + ".txt")
	print(sketch.info["title"])
	# Hà Bá đã hạ thì vào đấu trường không mở trận, và Cổng Cờ thông
	for flag: StringName in [&"boss_ha_ba", &"shortcut_h1_noi_trach_01", &"shortcut_h1_hac_thuy_01"]:
		GameState.set_flag(flag)
	SceneManager.load_level(FOLDER + area + ".tscn")
	await wait_scene(func() -> bool: return not SceneManager.is_busy and Level.active != null and Level.active.scene_file_path.contains(area))
	var spawns := Level.active.get_node_or_null("Spawns")
	if spawns != null:
		spawns.free()
	await ticks(10)
	_fell = 0
	var stops: Array[Vector3] = []
	var left: Array[Array] = []
	for symbol: String in sketch.places:
		var place := sketch.places[symbol]
		for cell: Vector2i in place.cells:
			if STOPS.has(place.kind):
				stops.append(sketch.world_at(cell))
			if place.kind != "decor" and place.kind != "start":
				left.append([symbol, sketch.world_at(cell), _stop_of(place)])
	# Đường chính: theo dòng route của sơ đồ
	var gap := 0.0
	var longest := 0.0
	var main_meters := 0.0
	var start := Engine.get_physics_frames()
	var failed_legs: PackedStringArray = []
	for symbol: String in sketch.info["route"].split(" ", false).slice(1):
		var place := sketch.place_of(symbol)
		var path := _path_to(_nearest(place.cells.map(sketch.world_at)))
		for point: Vector3 in _samples(path):
			main_meters += 1.0
			gap += 1.0
			if stops.any(func(stop: Vector3) -> bool: return Vector2(stop.x - point.x, stop.z - point.z).length() < MEET):
				longest = maxf(longest, gap)
				gap = 0.0
		longest = maxf(longest, gap)
		if not await _go_to(path[-1], _stop_of(place)):
			failed_legs.append(symbol)
	var main_seconds := (Engine.get_physics_frames() - start) / 60.0
	check(failed_legs.is_empty(), "đường chính %s: %.0f m, %.0f giây %s" % [sketch.info["route"], main_meters, main_seconds, " ".join(failed_legs)])
	check(longest <= LONGEST_GAP, "quãng dài nhất không gặp gì: %.0f m" % longest)
	# Rồi ghé mọi chỗ còn lại, lần nào cũng tới chỗ gần nhất
	start = Engine.get_physics_frames()
	var meters := 0.0
	failed_legs.clear()
	var places := left.size()
	while not left.is_empty():
		var best := 0
		for i: int in left.size():
			if left[i][1].distance_squared_to(player.global_position) < left[best][1].distance_squared_to(player.global_position):
				best = i
		var target: Array = left.pop_at(best)
		meters += _samples(_path_to(target[1])).size()
		if not await _go_to(target[1], target[2]):
			failed_legs.append("%s %.0v" % [target[0], target[1]])
	check(failed_legs.is_empty(), "ghé cả %d chỗ: thêm %.0f m, %.0f giây %s" % [places, meters, (Engine.get_physics_frames() - start) / 60.0, " · ".join(failed_legs)])
	check(_fell == 0, "không lần nào lọt sàn (%d nhịp thấp hơn mặt đất)" % _fell)


## Đi tới cách chỗ này stop mét; đường vòng dài thì cho thêm thời gian.
func _go_to(at: Vector3, stop: float) -> bool:
	return await walk_to(at, stop, _samples(_path_to(at)).size() * 20 + 300)


func _physics_process(_delta: float) -> void:
	# Sàn đấu trường Hà Bá trũng tới −0,72
	if is_instance_valid(player) and player.global_position.y < -1.0:
		_fell += 1


func _stop_of(place: Sketch.Place) -> float:
	if place.kind == "landmark" or place.kind == "prop":
		return GreyboxProp.radius_of(StringName(place.arg(0))) + 1.3
	return 2.6 if ["linh_dai", "station", "chest", "banner", "exit", "gate", "shortcut"].has(place.kind) else 1.2


func _nearest(spots: Array) -> Vector3:
	var best: Vector3 = spots[0]
	for spot: Vector3 in spots:
		if spot.distance_squared_to(player.global_position) < best.distance_squared_to(player.global_position):
			best = spot
	return best


func _path_to(at: Vector3) -> PackedVector3Array:
	return NavigationServer3D.map_get_path(player.get_world_3d().navigation_map, player.global_position, at, true)


## Các điểm cách nhau một mét dọc theo đường này.
func _samples(path: PackedVector3Array) -> PackedVector3Array:
	var result: PackedVector3Array = []
	var left := 1.0
	for i: int in range(1, path.size()):
		var length := path[i - 1].distance_to(path[i])
		while left <= length:
			result.append(path[i - 1].lerp(path[i], left / length))
			left += 1.0
		left -= length
	return result
