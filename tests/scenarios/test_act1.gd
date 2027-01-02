extends "kit.gd"
## Khối xám Hồi 1 (S13-02 đến S13-04; docs/dac-ta/khu-hoi-1.md): scene khớp với sơ đồ, đổi một ký tự thì khu đổi theo,
## gõ sai thì báo, biển hai đầu khớp nhau, uid không trùng, từ đầu khu đi được tới mọi vật, camera không bị vách che,
## dấu chỉ đường dẫn sang khu có đích. Đi bộ thật thì ở test_act1_walk.gd; lối tắt, Hà Bá, Cổng Cờ thì ở
## test_act1_flow.gd. Chạy thêm --fixed-fps 60.

const Sketch := preload("res://tools/level/level_sketch.gd")
const Builder := preload("res://tools/level/level_builder.gd")
const MapBuilder := preload("res://tools/level/world_map_builder.gd")
const FOLDER := "res://levels/act1/"
const AREAS: Array[String] = ["ngoai_trach", "thao_thi", "tu_nghia_trai", "noi_trach", "hac_thuy", "tan_ky_nguyen"]
const GO_HOANG := "res://levels/test/test_systems.tscn"
const PHU_QUAN := "res://levels/prologue/phu_quan_trach.tscn"
## Công trình được che người chơi ở nhiều nhất chừng này phần số ô đi được.
const HIDDEN_MAX := 0.05

var _guide: QuestGuide


func scene_path() -> String:
	return "res://main.tscn"


func run() -> void:
	_guide = arena.get_node("HUD/%QuestGuide")
	_test_sketches()
	_test_one_letter()
	_test_mistakes()
	_test_turn()
	_test_signs()
	_test_uids()
	_test_routes()
	await _test_reach()
	await _test_guide()
	await _test_area_command()


func _test_sketches() -> void:
	print("Scene khớp với sơ đồ")
	for area: String in AREAS:
		var builder := Builder.new(Sketch.read(FOLDER + area + ".txt"))
		check(builder.sketch.errors.is_empty(), "%s: sơ đồ không lỗi %s" % [area, " · ".join(builder.sketch.errors)])
		check(builder.build_scene() == FileAccess.get_file_as_string(builder.scene_path()), "%s: dựng lại ra đúng file đang có" % area)
		check(builder.problems.is_empty() and builder.lost_cells().is_empty(), "%s: đứng đâu cũng thấy vật mốc" % area)
	check(MapBuilder.is_fresh(), "bảng đường khớp với các scene khu")


func _test_one_letter() -> void:
	print("Đổi một ký tự thì khu đổi theo")
	var before := Builder.new(Sketch.read(FOLDER + "thao_thi.txt"))
	var after := Builder.new(Sketch.read(FOLDER + "thao_thi.txt"))
	# Một ô đất giữa chợ thành vách đá
	var cell := Vector2i(17, 17)
	check(after.sketch.raw_at(cell) == ".", "ô đem đổi đang là đất")
	after.sketch.rows[cell.y] = after.sketch.rows[cell.y].substr(0, cell.x) + "#" + after.sketch.rows[cell.y].substr(cell.x + 1)
	var old := before.build_grid()
	var new := after.build_grid()
	var changed := 0
	var inside := true
	for at: Vector3i in old.get_used_cells() + new.get_used_cells():
		if old.get_cell_item(at) != new.get_cell_item(at):
			changed += 1
			var from := Vector2i(cell.x * 2 - before.sketch.size.x, cell.y * 2 - before.sketch.size.y)
			inside = inside and Rect2i(from, Vector2i(2, 2)).has_point(Vector2i(at.x, at.z))
	check(changed > 0 and inside, "chỉ đúng ô đó đổi: %d khối" % changed)
	old.free()
	new.free()


func _test_mistakes() -> void:
	print("Sơ đồ gõ sai thì báo, không im lặng bỏ qua")
	var text := FileAccess.get_file_as_string(FOLDER + "hac_thuy.txt")
	var cases: Array[Array] = [
		["B shortcut 01 turn=90", "B shortcut 01 trun=90", "không có tùy chọn trun"],
		["O boss ", "O bos ", "không biết loại bos"],
		["T landmark ", "U landmark ", "ký hiệu U khai hai lần"],
		["X landmark be ", "X landmark be ground=* ", "ground=* không phải ký tự nền"],
		["route = A K O\n", "", "thiếu dòng route"],
		["route = A K O", "route = A K Z", "route đi qua Z"],
		["mood = toi", "mod = toi", "dòng mod trong [level]"],
		["edge = nuoc", "edge = dat", "edge phải là"],
	]
	for case: Array in cases:
		var sketch: Sketch = Sketch.new()
		sketch._parse("", text.replace(case[0], case[1]))
		check(text.contains(case[0]) and "\n".join(sketch.errors).contains(case[2]), "%s: %s" % [
				(case[1] as String).strip_edges() if case[1] != "" else "bỏ dòng route", "chưa báo" if sketch.errors.is_empty() else sketch.errors[0]])


func _test_turn() -> void:
	print("Quái, cây ghi turn thì quay đúng góc đó, không ghi thì mỗi ô một góc cố định")
	var sketch: Sketch = Sketch.new()
	sketch._parse(FOLDER + "hac_thuy.txt", FileAccess.get_file_as_string(FOLDER + "hac_thuy.txt")
			+ "\nq enemy enm_thuy_quy turn=90\nw decor lieu_01 turn=90\n")
	check(sketch.errors.is_empty(), "khai lại ký hiệu dùng chung thì được %s" % " · ".join(sketch.errors))
	var level := Builder.new(sketch).build_scene()
	var turned := "transform = Transform3D(0, 0, 1.0, 0, 1.0, 0, -1.0, 0, 0, "
	for node_name: String in ["ThuyQuy", "Lieu"]:
		var blocks := Array(level.split("[node ")).filter(
				func(block: String) -> bool: return block.begins_with("name=\"%s" % node_name))
		check(blocks.size() >= 2 and blocks.all(func(block: String) -> bool: return block.contains(turned)),
				"%s: %d cái đều quay 90°" % [node_name, blocks.size()])


func _test_signs() -> void:
	print("Biển hai đầu khớp nhau")
	for path: String in MapBuilder.level_paths():
		var level := (load(path) as PackedScene).instantiate()
		for node: Node in level.find_children("*", "", true, false):
			if not node is Signpost:
				continue
			var signpost := node as Signpost
			var title := "%s → %s" % [path.get_file(), signpost.place_name]
			if not ResourceLoader.exists(signpost.level_path):
				check(false, "%s: không có khu đó" % title)
				continue
			var other := (load(signpost.level_path) as PackedScene).instantiate()
			var spot := other.find_child(signpost.spawn_id, true, false) if signpost.spawn_id != &"" else other.get(&"start") as Node
			if spot == null:
				for shrine: Node in other.find_children("*", "", true, false):
					if shrine is LinhDai and (shrine as LinhDai).linh_dai_id == signpost.spawn_id:
						spot = shrine
			check(spot != null or signpost.spawn_id == &"", "%s: có chỗ đứng %s" % [title, signpost.spawn_id])
			if path.begins_with(FOLDER) and signpost.level_path.begins_with(FOLDER):
				var back := other.find_children("*", "", true, false).filter(
						func(there: Node) -> bool: return there is Signpost and (there as Signpost).level_path == path)
				check(back.size() == 1 and spot != null and (back[0] as Node3D).position.distance_to((spot as Node3D).position) < 4.0,
						"%s: đứng cạnh biển quay lại" % title)
			other.free()
		level.free()


func _test_uids() -> void:
	print("uid không trùng giữa các khu")
	var owners: Dictionary[StringName, String] = {}
	var clash: PackedStringArray = []
	for path: String in MapBuilder.level_paths():
		var level := (load(path) as PackedScene).instantiate()
		for node: Node in level.find_children("*", "", true, false):
			var id: StringName = &""
			if node is Chest or node is ShortcutGate or node is GatherPoint:
				id = node.get(&"uid")
			elif node is LinhDai:
				id = (node as LinhDai).linh_dai_id
			if id == &"":
				continue
			if owners.has(id):
				clash.append("%s ở %s và %s" % [id, owners[id].get_file(), path.get_file()])
			owners[id] = path
		level.free()
	check(clash.is_empty(), "%d rương, lối tắt, điểm hái, Linh Đài %s" % [owners.size(), " · ".join(clash)])


## Bảng đường không cần mở khu: hỏi thẳng WorldMap.
func _test_routes() -> void:
	print("Chỉ đường qua nhiều khu")
	var open: Array[StringName] = []
	var is_open := func(flag: StringName) -> bool: return open.has(flag)
	var map := QuestGuide.WORLD
	var cases: Array[Array] = [
		[PHU_QUAN, &"npc_lao_ngu", GO_HOANG, "từ Phù Quan Trạch tìm Lão Ngư: lên đò"],
		[FOLDER + "thao_thi.tscn", &"npc_lao_ngu", FOLDER + "ngoai_trach.tscn", "từ Thảo Thị: ra Ngoại Trạch trước"],
		[FOLDER + "ngoai_trach.tscn", &"h1_hac_thuy", FOLDER + "tu_nghia_trai.tscn", "tìm Hắc Thủy Vực khi lối tắt còn cài then: qua trại"],
		[FOLDER + "hac_thuy.tscn", &"ld_h1_03", "", "Cổng Cờ chưa mở: không chỉ sang Tàn Kỳ Nguyên"],
		[FOLDER + "ngoai_trach.tscn", &"enm_thuy_tac", "", "quái có ở ngay khu này: không đẩy đi khu khác"],
		[FOLDER + "ngoai_trach.tscn", &"npc_khong_co", "", "không ai biết ở đâu: không chỉ"],
		[PHU_QUAN, &"ld_h1_01", "", "lối khối xám ở Phù Quan Trạch chỉ có trong bản debug: không chỉ vào"],
	]
	for case: Array in cases:
		var got := map.next_area(case[0], case[1], is_open)
		check(got == case[2], "%s (%s)" % [case[3], got.get_file()])
	open.append_array([&"shortcut_h1_noi_trach_01", &"boss_ha_ba"] as Array[StringName])
	check(map.next_area(FOLDER + "ngoai_trach.tscn", &"h1_hac_thuy", is_open) == FOLDER + "noi_trach.tscn", "mở lối tắt rồi: đi thẳng Nội Trạch")
	check(map.next_area(FOLDER + "hac_thuy.tscn", &"ld_h1_03", is_open) == FOLDER + "tan_ky_nguyen.tscn", "hạ Hà Bá rồi: qua Cổng Cờ")


## Từ đầu khu có đường tới từng vật. Cửa và cổng không nằm trong navmesh, nên đường đi coi như chúng đã mở.
func _test_reach() -> void:
	print("Từ đầu khu đi được tới mọi thứ")
	for area: String in AREAS:
		await _enter(area)
		var level := Level.active
		var map := player.get_world_3d().navigation_map
		var start := level.start.global_position
		var far: PackedStringArray = []
		var count := 0
		for group: String in ["Markers", "LinhDai", "Stations", "Persistent", "Spawns", "GatherPoints", "Props"]:
			var parent := level.get_node_or_null(group)
			for node: Node in parent.get_children() if parent != null else []:
				if group == "Props" and not node is GreyboxProp:
					continue
				var at := (node as Node3D).global_position
				var path := NavigationServer3D.map_get_path(map, start, at, true)
				count += 1
				if path.is_empty() or path[-1].distance_to(at) > _reach_of(node):
					far.append("%s cách %.1f" % [node.name, INF if path.is_empty() else path[-1].distance_to(at)])
		check(far.is_empty() and count > 20, "%s: %d chỗ %s" % [area, count, " · ".join(far)])
		_check_view(area)


## Ở từng ô đi được, ngực người đứng đó có lộ ra trước camera không.
func _check_view(area: String) -> void:
	var sketch := Sketch.read(FOLDER + area + ".txt") as Sketch
	var back := get_viewport().get_camera_3d().global_basis.z
	var space := player.get_world_3d().direct_space_state
	var cells := sketch.reach_from_start()
	var by_wall := 0
	var by_prop := 0
	for cell: Vector2i in cells:
		var chest := sketch.world_at(cell) + Vector3.UP * 1.1
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(chest + back * 0.4, chest + back * 25.0, 1))
		if hit.is_empty():
			continue
		if hit["collider"] is GridMap:
			by_wall += 1
		else:
			by_prop += 1
	check(by_wall == 0 and by_prop < cells.size() * HIDDEN_MAX, "%s: vách che %d ô, công trình che %.1f%% trong %d ô" % [
			area, by_wall, 100.0 * by_prop / cells.size(), cells.size()])


## Vật chặn đường có bề dày: đường đi dừng cách tâm nó chừng này mét là tới.
func _reach_of(node: Node) -> float:
	if node is GreyboxProp:
		return GreyboxProp.radius_of((node as GreyboxProp).shape) + 1.2
	return 1.0 if node is Marker3D or node is EnemySpawner or node is GatherPoint else 2.6


func _test_guide() -> void:
	print("Dấu chỉ trong khu chỉ vào đúng biển")
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "")
	QuestManager.start(&"qst_chinh_h1_go_hoang")
	QuestManager.track(&"qst_chinh_h1_go_hoang")
	var steps: Array[Array] = [["tu_nghia_trai", "BienNgoaiTrach"], ["ngoai_trach", "BienGoHoang"]]
	for step: Array in steps:
		await _enter(step[0])
		_guide.refresh()
		var mark := _guide.nearest
		check(mark != null and mark.get_parent().name == StringName(step[1]), "ở %s tìm Lão Ngư: chỉ vào %s" % [step[0], mark.get_parent().name if mark != null else &"(không có)"])
		check(_guide.path.size() >= 2, "có đường chấm tới biển: %d đoạn" % (_guide.path.size() - 1))


## Lệnh console area: đồng hồ để lập bảng số phút từng khu, và lối tắt tới một khu.
func _test_area_command() -> void:
	print("Lệnh area: tới khu, đếm phút và mét")
	press_key(KEY_QUOTELEFT)
	await process_frame
	var console := arena.find_child("DebugConsole", true, false) as DebugConsole
	check(console.execute("area cho_la").begins_with("Cần tên khu") and console.execute("area cho_la").contains("thao_thi"), "sai tên thì liệt kê các khu")
	console.execute("area thao_thi")
	await wait_scene(func() -> bool: return not SceneManager.is_busy and Level.active != null and Level.active.scene_file_path.contains("thao_thi"))
	check(not console.visible and not get_tree().paused, "đóng console, sang Thảo Thị")
	check(console.execute("area reset") == "Chưa đo được gì", "reset: đếm lại từ đầu")
	hold_move(Vector2(0, -1))
	await ticks(60)
	hold_move(Vector2.ZERO)
	var total: Vector3 = AreaClock.totals["thao_thi"]
	check(near(total.x, 1.0, 0.05) and total.y > 2.5 and total.y < 5.5, "chạy một giây: %.2f giây, %.1f m" % [total.x, total.y])
	EventBus.enemy_killed.emit(&"enm_thuy_tac", &"thuong")
	check(AreaClock.totals["thao_thi"].z == 1.0 and console.execute("area").contains("Tổng: 0.0 phút"), console.execute("area").replace("\n", " | "))
	AreaClock.totals.clear()


func _enter(area: String) -> void:
	SceneManager.load_level(FOLDER + area + ".tscn")
	await wait_scene(func() -> bool: return not SceneManager.is_busy and Level.active != null and Level.active.scene_file_path.contains(area))
	player.set_invincible(true)
	await ticks(6)
