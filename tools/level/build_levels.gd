extends SceneTree
## Dựng khu từ sơ đồ chữ: đọc levels/act1/<khu>.txt, nướng navmesh từ bản nháp, soát, rồi mới ghi <khu>.tscn và
## <khu>_nav.tres. Một khu hỏng thì không khu nào bị ghi. Cách viết sơ đồ: docs/dac-ta/khu-hoi-1.md, mục 2. Từ thư
## mục gốc dự án:
##   <godot> --headless --path . --script tools/level/build_levels.gd                 (mọi khu)
##   <godot> --headless --path . --script tools/level/build_levels.gd -- ngoai_trach  (một khu)
##   <godot> --headless --path . --script tools/level/build_levels.gd -- --check      (chỉ soát và so, không ghi)

const Sketch := preload("res://tools/level/level_sketch.gd")
const Builder := preload("res://tools/level/level_builder.gd")
## Nạp lúc chạy: nó nhắc tới các lớp cần autoload, mà script này được biên dịch trước khi có autoload.
const MAP_BUILDER := "res://tools/level/world_map_builder.gd"
const FOLDER := "res://levels/act1/"
const ARENA_SCRIPT := "res://levels/boss_arena.gd"
## Chỗ để bản nháp trong lúc nướng navmesh.
const DRAFT := "user://build_levels."
## Nướng lại mà đỉnh lệch quá chừng này mét thì là khác, không phải do làm tròn lúc ghi file.
const NAV_SLACK := 0.01

## Giây. Cả sáu khu dựng hết chừng nửa phút.
const TIME_LIMIT := 90.0

var _failed := false


func _initialize() -> void:
	# Một lỗi giữa chừng làm _run dừng mà không tới quit(): quá giờ thì tự thoát
	create_timer(TIME_LIMIT).timeout.connect(func() -> void:
		print("LỖI: quá %d giây chưa xong, xem lỗi ở trên" % TIME_LIMIT)
		quit(1))
	# Cảnh cần autoload, mà --script chạy trước chúng
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var wanted := OS.get_cmdline_user_args()
	var only_check := wanted.has("--check")
	var builders: Array[Builder] = []
	for file: String in DirAccess.get_files_at(FOLDER):
		if file.get_extension() != "txt":
			continue
		if wanted.size() > (1 if only_check else 0) and not wanted.has(file.get_basename()):
			continue
		var builder := Builder.new(Sketch.read(FOLDER + file))
		builders.append(builder)
		_complain(file, builder.sketch.errors)
	if builders.is_empty():
		_complain(FOLDER, ["không có sơ đồ nào khớp"])
	if not _failed:
		var texts: PackedStringArray = []
		for builder: Builder in builders:
			texts.append(builder.build_scene())
			_complain(builder.sketch.path.get_file(), builder.problems)
			_report(builder)
		var meshes: Array[NavigationMesh] = []
		if not _failed:
			for i: int in builders.size():
				meshes.append(await _bake(builders[i], texts[i]))
		if not _failed:
			for i: int in builders.size():
				if only_check:
					_compare(builders[i], texts[i], meshes[i])
				else:
					_write(builders[i], texts[i], meshes[i])
	if not _failed:
		_refresh_world_map(only_check)
	quit(1 if _failed else 0)


func _start_of(builder: Builder) -> Vector3:
	return builder.sketch.world_at(builder.sketch.place_of(builder.sketch.info["start"]).cells[0])


## Chỉ giữ các mảnh nối với đầu khu. Tường vô hình trên mặt nước cao đúng bằng mặt gò, nên nóc của nó cũng thành
## navmesh; để lại thì file nặng gấp rưỡi, và quái đứng sát nước có thể bám nhầm lên đó.
func _drop_islands(nav: NavigationMesh, start: Vector3) -> void:
	var vertices := nav.get_vertices()
	var by_edge: Dictionary[Vector2i, Array] = {}
	var first := 0
	var nearest := INF
	for i: int in nav.get_polygon_count():
		var corners := nav.get_polygon(i)
		var center := Vector3.ZERO
		for k: int in corners.size():
			center += vertices[corners[k]] / corners.size()
			var edge := _edge(corners[k], corners[(k + 1) % corners.size()])
			by_edge[edge] = by_edge.get(edge, []) + [i]
		if center.distance_squared_to(start) < nearest:
			nearest = center.distance_squared_to(start)
			first = i
	var kept: Dictionary[int, bool] = {first: true}
	var queue: Array[int] = [first]
	while not queue.is_empty():
		var corners := nav.get_polygon(queue.pop_back())
		for k: int in corners.size():
			for other: int in by_edge[_edge(corners[k], corners[(k + 1) % corners.size()])]:
				if not kept.has(other):
					kept[other] = true
					queue.append(other)
	var polygons: Array[PackedInt32Array] = []
	var used: PackedVector3Array = []
	var new_index: Dictionary[int, int] = {}
	for i: int in nav.get_polygon_count():
		if not kept.has(i):
			continue
		var corners := nav.get_polygon(i)
		for k: int in corners.size():
			if not new_index.has(corners[k]):
				new_index[corners[k]] = used.size()
				used.append(vertices[corners[k]])
			corners[k] = new_index[corners[k]]
		polygons.append(corners)
	nav.clear_polygons()
	nav.vertices = used
	for polygon: PackedInt32Array in polygons:
		nav.add_polygon(polygon)


func _edge(a: int, b: int) -> Vector2i:
	return Vector2i(mini(a, b), maxi(a, b))


## Sơ đồ chỉ biết ô nào nối ô nào; vật đặt giữa lối hẹp có bịt mất lối không thì phải hỏi navmesh.
func _check_reach(builder: Builder, nav: NavigationMesh) -> void:
	var map := NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(map, nav.cell_size)
	NavigationServer3D.map_set_cell_height(map, nav.cell_height)
	NavigationServer3D.map_set_use_async_iterations(map, false)
	NavigationServer3D.map_set_active(map, true)
	var region := NavigationServer3D.region_create()
	NavigationServer3D.region_set_use_async_iterations(region, false)
	NavigationServer3D.region_set_map(region, map)
	NavigationServer3D.region_set_navigation_mesh(region, nav)
	# Bản đồ đường đi chỉ nhận vùng mới ở nhịp vật lý sau
	for i: int in 3:
		await physics_frame
	var start := _start_of(builder)
	for target: Array in builder.targets():
		var at: Vector3 = target[1]
		var path := NavigationServer3D.map_get_path(map, start, at, true)
		if path.is_empty() or path[-1].distance_to(at) > target[2]:
			_complain(builder.nav_path().get_file(), ["%s: từ đầu khu không đi tới được" % target[0]])
	NavigationServer3D.free_rid(region)
	NavigationServer3D.free_rid(map)


## Bảng đường đọc từ mọi scene khu, nên dựng sau cùng.
func _refresh_world_map(only_check: bool) -> void:
	var map_builder := load(MAP_BUILDER) as GDScript
	var path: String = map_builder.get_script_constant_map()["PATH"]
	if map_builder.call(&"is_fresh"):
		return
	if only_check:
		_complain(path.get_file(), ["khác các scene khu: chạy lại build_levels.gd"])
		return
	var error := ResourceSaver.save(map_builder.call(&"build"), path)
	if error != OK:
		_complain(path.get_file(), ["không ghi được: %s" % error_string(error)])
	print("  đã ghi %s" % path.get_file())


func _complain(title: String, lines: PackedStringArray) -> void:
	for line: String in lines:
		print("LỖI %s: %s" % [title, line])
		_failed = true


func _report(builder: Builder) -> void:
	var tally := builder.tally()
	var lost := builder.lost_cells()
	print("%s: %d × %d m, đi được %d m²; quái %d, rương %d, điểm hái %d, mốc %d" % [
			builder.sketch.info["title"], builder.sketch.size.x * 2, builder.sketch.size.y * 2, builder.walkable_area(),
			tally.get("enemy", 0), tally.get("chest", 0), tally.get("gather", 0), tally.get("landmark", 0)])
	if not lost.is_empty():
		var spots := " ".join(builder.suggest_marks(lost).map(
				func(cell: Vector2i) -> String: return "%d,%d" % [cell.x + 1, cell.y + 1]))
		_complain(builder.sketch.path.get_file(), [
				"%d ô không thấy vật mốc nào; đặt thêm ở (cột,hàng) %s" % [lost.size(), spots]])


func _compare(builder: Builder, text: String, nav: NavigationMesh) -> void:
	if FileAccess.get_file_as_string(builder.scene_path()) != text:
		_complain(builder.scene_path().get_file(), ["khác sơ đồ: chạy lại build_levels.gd"])
	var saved := load(builder.nav_path()) as NavigationMesh if ResourceLoader.exists(builder.nav_path()) else null
	if saved == null or not _is_same_mesh(saved, nav):
		_complain(builder.nav_path().get_file(), ["khác navmesh vừa nướng: chạy lại build_levels.gd"])


func _is_same_mesh(a: NavigationMesh, b: NavigationMesh) -> bool:
	if a.get_polygon_count() != b.get_polygon_count() or a.vertices.size() != b.vertices.size():
		return false
	for i: int in a.vertices.size():
		if a.vertices[i].distance_to(b.vertices[i]) > NAV_SLACK:
			return false
	return true


func _write(builder: Builder, text: String, nav: NavigationMesh) -> void:
	_store(builder.scene_path(), text)
	var error := ResourceSaver.save(nav, builder.nav_path())
	if error != OK:
		_complain(builder.nav_path().get_file(), ["không ghi được: %s" % error_string(error)])
	print("  đã ghi %s, navmesh %d mảnh" % [builder.scene_path().get_file(), nav.get_polygon_count()])


func _store(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


## Nướng navmesh của khu từ bản nháp của cảnh, và soát đường đi trên đó.
func _bake(builder: Builder, text: String) -> NavigationMesh:
	var nav := NavigationMesh.new()
	nav.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav.geometry_collision_mask = 1
	nav.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	nav.geometry_source_group_name = &"navmesh_source"
	nav.cell_size = 0.125
	nav.cell_height = 0.125
	nav.agent_max_slope = 48.0
	nav.filter_baking_aabb = builder.nav_bounds()
	# Cảnh trỏ tới navmesh, nên file đó phải có trước khi nạp cảnh
	ResourceSaver.save(nav, DRAFT + "tres")
	_store(DRAFT + "tscn", text.replace(builder.nav_path(), DRAFT + "tres"))
	var level := (ResourceLoader.load(DRAFT + "tscn", "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene).instantiate()
	DirAccess.remove_absolute(DRAFT + "tscn")
	DirAccess.remove_absolute(DRAFT + "tres")
	# Chỉ cần khối va chạm: bỏ phần chạy của khu và của đấu trường, chúng đòi có người chơi
	level.set_script(null)
	for node: Node in level.find_children("*", "", true, false):
		var script := node.get_script() as Script
		if script != null and script.resource_path == ARENA_SCRIPT:
			node.set_script(null)
	root.add_child(level)
	await process_frame
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nav, source, level)
	NavigationServer3D.bake_from_source_geometry_data(nav, source)
	level.free()
	if nav.get_polygon_count() == 0:
		_complain(builder.nav_path().get_file(), ["navmesh rỗng"])
		return nav
	_drop_islands(nav, _start_of(builder))
	await _check_reach(builder, nav)
	return nav
