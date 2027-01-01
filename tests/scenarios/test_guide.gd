extends "kit.gd"
## Bản đồ nhỏ và dấu chỉ đường (S12A-04; docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 12): đích đúng cho từng loại mục
## tiêu, phía trên bản đồ là phía trên màn hình, mũi tên khi đích ngoài khung hình, các góc HUD không đè nhau.
## Chạy thêm --fixed-fps 60.

const MAIN := &"qst_chinh_h1_go_hoang"
const FLUTE := &"qst_phu_h1_tieng_sao"
const SMITH := &"qst_hd_thiet_ty"

var _hud: Hud
var _guide: QuestGuide
var _map: Minimap
var _marker: GoalMarker


func scene_path() -> String:
	return "res://main.tscn"


func run() -> void:
	root.size = Vector2i(1920, 1080)
	_hud = arena.get_node("HUD")
	_guide = _hud.get_node("%QuestGuide")
	_map = _hud.get_node("%Minimap")
	_marker = _hud.get_node("%GoalMarker")
	await _begin()
	_test_first_goal()
	await _test_layout()
	await _test_reach()
	await _test_kill()
	await _test_flag()
	await _test_collect()
	await _test_choice()
	await _test_others()
	_test_every_quest()
	await _test_boss_level()
	await _test_prologue_goals()


func _test_first_goal() -> void:
	print("Vào game là biết đi đâu")
	check(QuestManager.tracked == MAIN and _target() == "LaoNgu", "việc đầu: nói chuyện với Lão Ngư, dấu chỉ vào %s" % _target())
	check((_hud.get_node("%MapFrame") as Control).is_visible_in_tree() and _marker.visible, "bản đồ và dấu đều hiện")
	check(not _marker.is_off_screen and _marker_text() == "%d m" % roundi(_guide.flat_distance(_guide.nearest)), "Lão Ngư trong khung hình: viên thoi, ghi %s" % _marker_text())
	check(_map.to_map(player.global_position).is_equal_approx(_map.size * 0.5), "người chơi ở giữa bản đồ")
	# Bản đồ xoay theo camera: vật ở đâu trên màn hình thì ở phía đó trên bản đồ
	var camera := get_viewport().get_camera_3d()
	var here := camera.unproject_position(player.global_position)
	for place: String in ["Npcs/LaoNgu", "Npcs/DanChai", "LinhDai/LinhDaiBenNuoc", "Stations/SapHang"]:
		var at := _node(place).global_position
		var on_screen := camera.unproject_position(at) - here
		var on_map := _map.to_map(at) - _map.size * 0.5
		check(signf(on_screen.x) == signf(on_map.x) and signf(on_screen.y) == signf(on_map.y) and near(on_map.length(), Vector2(at.x - player.global_position.x, at.z - player.global_position.z).length() * Minimap.SCALE, 0.5), "%s: màn hình %s, bản đồ %s" % [place, on_screen.round(), on_map.round()])
	check(_guide.givers.has(&"npc_dan_chai") and _guide.givers.has(&"npc_thiet_ty") and not _guide.givers.has(&"npc_lao_ngu"), "người có việc mới: %s" % ", ".join(_guide.givers))
	check(not _mark("LinhDai/LinhDaiBenNuoc").is_lit, "Linh Đài chưa thắp")
	GameState.discover_linh_dai(&"ld_test_02", "Linh Đài Bến Nước", MainMenu.WORLD_SCENE)


func _test_layout() -> void:
	print("Góc màn hình không đè nhau")
	await ticks(3)
	var hints := arena.get_node("ControlHints/%Panel") as Control
	var areas: Dictionary[String, Rect2] = {
		"thanh máu": (_hud.get_node("Status/Bars") as Control).get_global_rect(),
		"gợi ý phím": hints.get_global_rect(),
		"bản đồ": (_hud.get_node("%MapFrame") as Control).get_global_rect(),
		"Linh Thạch": (_hud.get_node("Stones") as Control).get_global_rect(),
		"nhiệm vụ": (_hud.get_node("Status/Side/QuestTracker") as Control).get_global_rect(),
		"ô hồ lô": (_hud.get_node("%FlaskSlot") as Control).get_global_rect(),
		"ô vũ khí": (_hud.get_node("%WeaponSlot") as Control).get_global_rect(),
	}
	check(hints.visible, "bảng gợi ý phím đang hiện")
	var names := areas.keys()
	for i: int in names.size():
		check(Rect2(0, 0, 1920, 1080).encloses(areas[names[i]]), "%s nằm trong màn hình: %s" % [names[i], areas[names[i]]])
		for j: int in range(i + 1, names.size()):
			if areas[names[i]].intersects(areas[names[j]]):
				check(false, "%s đè lên %s: %s, %s" % [names[i], names[j], areas[names[i]], areas[names[j]]])
	# Mũi tên chạy quanh giữa màn hình, hướng nào cũng không đè lên bản đồ và chữ nhiệm vụ
	var clear := true
	for degrees: int in range(0, 360, 5):
		var at := Vector2(960, 540) + Vector2.from_angle(deg_to_rad(degrees)) * GoalMarker.ELLIPSE
		for place: String in ["thanh máu", "gợi ý phím", "bản đồ", "Linh Thạch", "ô hồ lô", "ô vũ khí"]:
			clear = clear and not areas[place].intersects(Rect2(at - Vector2(28, 28), Vector2(56, 56)))
	check(clear, "mũi tên ở hướng nào cũng không đè lên góc HUD")


func _test_reach() -> void:
	print("Tới một nơi")
	EventBus.npc_talked.emit(&"npc_lao_ngu")
	await _settle()
	check(_target() == "VungGoHoang", "bước 2: dấu chuyển sang gò: %s" % _target())
	check(_marker.is_off_screen and _marker_text().ends_with(" m"), "ngoài khung hình: mũi tên, còn %s" % _marker_text())
	var camera := get_viewport().get_camera_3d()
	var real := (camera.unproject_position(_guide.nearest.global_position) - camera.unproject_position(player.global_position + Vector3.UP * 1.5)).normalized()
	check(_marker._direction.dot(real) > 0.99, "mũi tên đúng hướng: lệch %.1f°" % rad_to_deg(_marker._direction.angle_to(real)))
	var at := _map.edge_point(_map.to_map(_guide.nearest.global_position))
	check(Rect2(Vector2.ZERO, _map.size).has_point(at), "đích xa thì đứng ở mép bản đồ: %s" % at.round())
	check(_guide.path.size() > 2 and _crosses_bridge(), "đường chấm đi qua cầu, %d đoạn" % (_guide.path.size() - 1))
	# Đi tới nơi thì bước xong, dấu sang việc khác
	var before := _guide.flat_distance(_guide.nearest)
	check(await walk_to(Vector3(0.5, 0.0, 2.5), 0.5), "đi theo đường chấm qua cầu")
	await _settle()
	check(_guide.nearest != null and _guide.flat_distance(_guide.nearest) < before - 8.0, "gần lại: %.0f m → %.0f m" % [before, _guide.flat_distance(_guide.nearest)])


func _test_kill() -> void:
	print("Hạ quái")
	check(await walk_to(Vector3(0.5, 1.0, -7.0), 0.5), "lên gò")
	await _settle()
	check(QuestManager.is_at(MAIN, &"s3") and _guide.goals.size() == 3, "ba lính đều có dấu trên bản đồ")
	var first := _guide.nearest.get_parent() as EnemyBase
	check(first != null and first.data.id == &"enm_linh_chap_phap", "dấu chỉ vào lính gần nhất")
	await kill(first)
	await _settle()
	check(_guide.goals.size() == 2 and _guide.nearest.get_parent() != first, "hạ một: còn hai dấu, chuyển sang lính kế")
	for post: String in ["LinhChapPhap01", "LinhChapPhap02", "LinhChapPhap03"]:
		var enemy := (_node("Spawns/" + post) as EnemySpawner).enemy
		if is_instance_valid(enemy) and not enemy.health.is_dead():
			await kill(enemy)


func _test_flag() -> void:
	print("Dựng cờ rồi báo tin")
	await _settle()
	check(QuestManager.is_at(MAIN, &"s4") and _target() == "CotCo", "bước 4: cột cờ")
	GameState.set_flag(&"f_h1_trai_da_chiem")
	await _settle()
	check(_target() == "LaoNgu" and not _mark("Persistent/CotCo").active, "dựng xong: về chỗ Lão Ngư")
	EventBus.npc_talked.emit(&"npc_lao_ngu")
	await _settle()
	check(QuestManager.tracked == &"" and _guide.goals.is_empty() and not _marker.visible, "xong hết việc: không còn dấu")
	check((_hud.get_node("%MapFrame") as Control).is_visible_in_tree(), "bản đồ vẫn còn")


func _test_collect() -> void:
	print("Hái đồ rồi giao")
	QuestManager.start(SMITH)
	await _settle()
	check(QuestManager.is_at(SMITH, &"s2") and _guide.goals.size() == 4 and _guide.nearest.get_parent() is GatherPoint, "bốn mỏ sắt đều có dấu")
	check(not _guide.givers.has(&"npc_thiet_ty"), "đã nhận thì thôi chấm than")
	var mine := _guide.nearest.get_parent() as GatherPoint
	GameState.mark_gathered(mine.uid, false)
	mine._refresh()
	await _settle()
	check(_guide.goals.size() == 3 and _guide.nearest.get_parent() != mine, "mỏ đã đào thì bỏ dấu")
	GameState.give_item(&"mat_hac_thiet", 3)
	await _settle()
	check(QuestManager.is_at(SMITH, &"s3") and _target() == "ThietTyCho", "đủ sắt: về chỗ Thiết Tý đang ngồi: %s" % _target())
	check(QuestManager.deliver(SMITH), "giao đồ")
	await _settle()
	check(_target() == "ThietTyCho", "chọn lời mời: vẫn là Thiết Tý")


func _test_choice() -> void:
	print("Lựa chọn với người khác người giao việc")
	QuestManager.start(FLUTE)
	QuestManager.track(FLUTE)
	await _settle()
	check(_target() == "VungBaiLau", "vào bãi lau")
	EventBus.area_entered.emit(&"area_test_bai_lau")
	await _settle()
	var demon := (_node("Spawns/ThuyQuy") as EnemySpawner).enemy
	check(demon != null and _guide.nearest != null and _guide.nearest.get_parent() == demon, "thủy quỷ hiện ra: dấu chỉ vào nó")
	await kill(demon)
	await _settle()
	check(QuestManager.is_at(FLUTE, &"s3") and _target() == "HonCoGai", "định đoạt hồn cô gái: chỉ vào nàng, không phải Dân Chài: %s" % _target())


func _test_others() -> void:
	print("Dấu khác trên bản đồ")
	QuestManager.track(&"")
	await _settle()
	check(_guide.nearest == null and not _marker.visible, "thôi theo dõi: không chỉ gì")
	check(_mark("Stations/LoRen").kind == MapMark.STATION and _mark("Persistent/BienBenLau").kind == MapMark.EXIT, "trạm, lối sang khu khác")
	check(not _mark("Npcs/ThietTyTrai").active and _mark("Npcs/ThietTyCho").active, "Thiết Tý chỉ có một chấm, ở chỗ đang đứng")
	player.talk_started.emit(_node("Npcs/DanChai") as Npc)
	check(not (_hud.get_node("%MapFrame") as Control).is_visible_in_tree() and not _marker.is_visible_in_tree(), "đang nói chuyện thì bản đồ ẩn")
	player.talk_ended.emit()


## Việc nào của nhiệm vụ nào ở bản đồ thử cũng có chỗ để chỉ vào.
func _test_every_quest() -> void:
	print("Mục tiêu nào cũng chỉ được")
	var known := _places()
	for spawner: Node in _node("Spawns").get_children():
		var enemy := (spawner as EnemySpawner).enemy_scene.instantiate() as EnemyBase
		known.append(enemy.data.id)
		enemy.free()
	for id: StringName in Database.ids(QuestManager.PREFIX):
		if QuestManager.quest(id).is_trial:
			_check_places(id, known)


## Mở đầu trải qua hai khu, mỗi việc có chỗ ở đúng một khu.
func _test_prologue_goals() -> void:
	print("Mục tiêu của Mở đầu")
	var known: Array[StringName] = []
	for path: String in [MainMenu.PROLOGUE_SCENE, TramTienDai.NEXT_LEVEL]:
		await SceneManager.load_level(path)
		await _settle()
		known.append_array(_places())
	_check_places(&"qst_chinh_h0_thoat_dai", known)


func _places() -> Array[StringName]:
	var known: Array[StringName] = []
	for node: Node in get_tree().get_nodes_in_group(MapMark.GROUP):
		known.append_array((node as MapMark).targets)
	return known


func _check_places(id: StringName, known: Array[StringName]) -> void:
	var data := QuestManager.quest(id)
	for stage: QuestStage in data.stages:
		for objective: QuestObjective in stage.objectives:
			var place := QuestGuide.place_for(data, objective)
			check(known.has(place), "%s %s: %s → %s" % [id, stage.id, objective.hint, place])


func _test_boss_level() -> void:
	print("Sang khu khác")
	await SceneManager.load_level("res://levels/test/test_boss_ha_ba.tscn")
	await _settle()
	check((_hud.get_node("%MapFrame") as Control).is_visible_in_tree() and _map._drawn_level == Level.active, "bản đồ vẽ lại theo khu mới: %s" % _map._image.area)


# --- Hàm phụ ---


func _begin() -> void:
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "")
	SceneManager.load_level(MainMenu.WORLD_SCENE)
	await wait_until(func() -> bool: return not SceneManager.is_busy, 300)
	player.hurtbox.invulnerable = true
	await ticks(40)
	await _settle()


## Đợi QuestGuide tính lại và HUD vẽ theo.
func _settle() -> void:
	await ticks(20)
	await process_frame


func _node(path: String) -> Node3D:
	return Level.active.get_node(path) as Node3D


func _mark(path: String) -> MapMark:
	return _node(path).get_node("MapMark") as MapMark


func _target() -> String:
	return String(_guide.nearest.get_parent().name) if _guide.nearest != null else "không có"


func _marker_text() -> String:
	return (_hud.get_node("%GoalDistance") as Label).text


## Đường đi có đoạn vượt mặt nước ở chỗ có cầu: z từ 1 tới 4, x quanh 0,5 hoặc 14,5.
func _crosses_bridge() -> bool:
	for i: int in range(1, _guide.path.size()):
		for step: int in 11:
			var at := _guide.path[i - 1].lerp(_guide.path[i], step / 10.0)
			if at.z > 1.0 and at.z < 4.0 and not (absf(at.x - 0.5) < 1.5 or absf(at.x - 14.5) < 1.5):
				return false
	return true
