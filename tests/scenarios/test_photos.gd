extends "kit.gd"
## Chụp ảnh mọi khu (S13-05; docs/kiem-thu.md, mục 4): mỗi khu đủ góc mà không thừa, vật nào đáng xem cũng nằm trong
## ít nhất một ảnh, đi chụp không làm truyện hay trận đánh nào bắt đầu, ảnh và tờ gom ghi ra đúng chỗ. Chạy không cửa
## sổ thì không có hình để xem; đẹp hay không phải mở ảnh thật. Chạy thêm --fixed-fps 60.

## Nhiều hơn chừng này góc một khu thì soát không nổi.
const MOST := 40
## Nửa khung hình trên mặt đất, đo từ chỗ người chơi đứng, theo chiều ngang và chiều dọc màn hình; trừ mép nửa mét.
const FRAME := Vector2(9.5, 8.0)

var _tour: PhotoTour


func scene_path() -> String:
	return "res://main.tscn"


func run() -> void:
	for flag: StringName in PhotoTour.FLAGS:
		GameState.set_flag(flag)
	_tour = PhotoTour.new()
	_tour.folder = "user://photos_thu_%d" % OS.get_process_id()
	add_child(_tour)
	_check_names()
	_check_files()
	var areas := PhotoTour.areas()
	check(areas.size() == 8, "chụp %d khu, không chụp cảnh thử" % areas.size())
	for path: String in areas:
		await _check_area(path)


func _check_names() -> void:
	print("Tên file")
	var spot := PhotoTour.Spot.new()
	for case: Array in [["Cái cân Thảo Thị", "cai_can_thao_thi"], ["Ngoại Trạch (khối xám)", "ngoai_trach_khoi_xam"], ["Đá mài gươm", "da_mai_guom"]]:
		spot.title = case[0]
		check(spot.file_name() == case[1], "%s → %s" % [spot.title, spot.file_name()])


func _check_files() -> void:
	print("Ghi ảnh: cắt mép, tờ gom, bỏ ảnh cũ của đúng khu đó")
	var red := Image.create_empty(960, 540, false, Image.FORMAT_RGBA8)
	red.fill(Color.RED)
	var blue := red.duplicate() as Image
	blue.fill(Color.BLUE)
	var sheet := _tour._sheet([red, red, red, red, blue] as Array[Image])
	check(sheet.get_size() == Vector2i(1920, 540) and sheet.get_pixel(1919, 0) == Color.RED and sheet.get_pixel(10, 300) == Color.BLUE
			and sheet.get_pixel(700, 300) == Color.BLACK, "năm ảnh xếp thành hai hàng, bốn ảnh một hàng")
	_tour._clear_folder("noi_trach")
	_tour._save(red, "noi_trach_01_cu")
	_tour._save(blue, "ngoai_trach_01_cu")
	_tour._clear_folder("noi_trach")
	var files := DirAccess.get_files_at(_tour.folder)
	check(files.has("ngoai_trach_01_cu.png") and not files.has("noi_trach_01_cu.png"), "chỉ bỏ ảnh của khu sắp chụp")
	check(FileAccess.file_exists(_tour.folder.path_join(".gdignore")), "editor không nhập ảnh vào dự án")
	DirAccess.remove_absolute(_tour.folder.path_join("ngoai_trach_01_cu.png"))
	DirAccess.remove_absolute(_tour.folder.path_join(".gdignore"))
	DirAccess.remove_absolute(_tour.folder)


func _check_area(path: String) -> void:
	var area := path.get_file().get_basename()
	var flags := GameState.flags.duplicate()
	await _tour.run(arena as Main, [path] as Array[String])
	var level := (arena as Main).level
	var list := _tour.taken[area] as Array[PhotoTour.Spot]
	check(level.scene_file_path == path and list.size() >= 4 and list.size() <= MOST, "%s: %d góc" % [area, list.size()])
	var missed: Array[String] = []
	for kinds: Dictionary[String, StringName] in [PhotoTour.MAIN_KINDS, PhotoTour.OTHER_KINDS]:
		for spot: PhotoTour.Spot in PhotoTour.subjects(level, kinds):
			if not list.any(func(taken: PhotoTour.Spot) -> bool: return _is_in_frame(spot.subject - taken.stand)):
				missed.append(spot.title)
	check(missed.is_empty(), "vật nào cũng lọt khung hình của một ảnh %s" % ", ".join(missed))
	var space := level.get_world_3d().direct_space_state
	var lost: Array[String] = []
	for spot: PhotoTour.Spot in list:
		var ground := space.intersect_ray(PhysicsRayQueryParameters3D.create(
				spot.stand + Vector3.UP * 1.0, spot.stand + Vector3.DOWN * 1.0, 1))
		if ground.is_empty() or absf((ground["position"] as Vector3).y - spot.stand.y) > 0.3:
			lost.append(spot.title)
	check(lost.is_empty(), "góc nào cũng đứng trên mặt đất %s" % ", ".join(lost))
	check(await _sees_all(level), "ảnh toàn cảnh thấy đủ cả khu")
	check(GameState.flags == flags and player.health.current == player.health.max_health and not _fighting(level),
			"không truyện nào chạy, không ai đánh nhau")


func _is_in_frame(offset: Vector3) -> bool:
	return absf(offset.dot(PhotoTour.TO_RIGHT)) <= FRAME.x and absf(offset.dot(PhotoTour.TO_CAMERA)) <= FRAME.y


## Mọi khối của khu nằm trong khung hình toàn cảnh, và khung hình không thừa quá một nửa mỗi chiều.
func _sees_all(level: Level) -> bool:
	var view := SubViewport.new()
	view.size = PhotoTour.OVERVIEW_SIZE
	var camera := _tour._overview_camera(arena as Main)
	view.add_child(camera)
	add_child(view)
	await physics_frame
	var used := Rect2()
	for node: Node in level.find_children("*", "GridMap", true, false):
		var grid := node as GridMap
		for cell: Vector3i in grid.get_used_cells():
			var at := camera.unproject_position(grid.to_global(grid.map_to_local(cell)))
			used = used.expand(at) if used.has_area() else Rect2(at, Vector2.ONE)
	view.free()
	var frame := Vector2(PhotoTour.OVERVIEW_SIZE)
	return Rect2(Vector2.ZERO, frame).encloses(used) and (used.size.x > frame.x * 0.9 or used.size.y > frame.y * 0.9)


func _fighting(level: Level) -> bool:
	return level.find_children("*", "BossArena", true, false).any(func(node: Node) -> bool: return (node as BossArena).in_fight)
