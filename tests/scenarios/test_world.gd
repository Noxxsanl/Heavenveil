extends "kit.gd"
## Khu Gò Hoang trong main.tscn: rương, lối tắt, cột cờ, truyền tống, biển chỉ đường, chết ở khu khác, quái lên
## xuống gò (S11-04, S11-06; docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 7, 9 và 11). Chạy thêm --fixed-fps 60.

const SYSTEMS := "res://levels/test/test_systems.tscn"
const HA_BA := "res://levels/test/test_boss_ha_ba.tscn"
const SPAWNS := 7


func scene_path() -> String:
	return "res://main.tscn"


func run() -> void:
	root.size = Vector2i(1920, 1080)
	_test_layout()
	await _test_chest()
	_test_books_placed()
	await _test_shortcut()
	await _test_banner()
	await _test_spawners()
	await _test_mound()
	await _test_travel()
	await _test_signpost()
	await _test_death_elsewhere()
	await _test_death_in_fight()
	await _test_shots_left()
	await _test_alone()


## Mọi thứ đặt trong khu đều đi bộ tới được từ đầu khu, uid không trùng.
func _test_layout() -> void:
	print("Bố trí khu")
	_start()
	check(Level.active.scene_file_path == SYSTEMS and (arena as Main).level == Level.active, "main.tscn mở ra ở Gò Hoang")
	check(player.global_position.distance_to(Vector3(1.0, 0.0, 14.2)) < 0.3, "đứng ở đầu khu")
	var map := player.get_world_3d().navigation_map
	var from := player.global_position
	for group: String in ["LinhDai", "Stations", "Npcs", "GatherPoints", "Persistent", "Spawns"]:
		for place: Node3D in _node(group).get_children():
			var at := place.global_position
			if place is ShortcutGate:
				at -= place.global_basis.z * 1.5
			var route := NavigationServer3D.map_get_path(map, from, at, true)
			var last := route[route.size() - 1] if not route.is_empty() else Vector3.INF
			var gap := Vector2(last.x - at.x, last.z - at.z).length()
			check(gap < 1.6 and absf(last.y - at.y) < 0.5, "%s: đi bộ tới cách %.2f m, cao lệch %.2f m" % [place.name, gap, absf(last.y - at.y)])
	var seen: Array[StringName] = []
	for path: String in [SYSTEMS, HA_BA]:
		var scene := (load(path) as PackedScene).instantiate()
		for node: Node in scene.find_children("*", "", true, false):
			if node is Chest or node is ShortcutGate or node is GatherPoint:
				check(not seen.has(node.get(&"uid")) and node.get(&"uid") != &"", "uid %s không trùng" % node.get(&"uid"))
				seen.append(node.get(&"uid"))
		scene.free()


func _test_chest() -> void:
	print("Rương")
	_start()
	var chest := _node("Persistent/RuongGoHoang") as Chest
	var lid := chest.get_node("%Lid") as Node3D
	await _stand(chest, Vector3(0.0, 0.0, 1.1))
	check(_prompt() == "Mở rương", "nhắc \"%s\"" % _prompt())
	await tap(&"interact", 3, "key")
	await ticks(40)
	check(GameState.linh_thach == 200 and GameState.count_of(&"mat_hac_thiet") == 2 and GameState.count_of(&"con_hoi_xuan_dan") == 1, "đồ vào thẳng túi: 200 Linh Thạch, 2 Hắc Thiết, 1 Hồi Xuân Đan")
	check(lid.rotation.x < -1.5, "nắp mở")
	check(_prompt() == "", "hết nhắc")
	await tap(&"interact", 3, "key")
	await ticks(10)
	check(GameState.linh_thach == 200, "bấm nữa không được thêm")
	GameState.rest_at(&"ld_test_02")
	await ticks(5)
	check(lid.rotation.x < -1.5 and _prompt() == "", "nghỉ ở Linh Đài: vẫn mở")
	check(GameState.has_item(&"bok_tich_van"), "rương ở gò có Tâm Quyết: Tích Vân")
	for each: Array in [["Persistent/RuongTrai", &"bok_ban_thach"], ["Persistent/RuongVenNuoc", &"bok_don_tho"]]:
		await _stand(_node(each[0]), Vector3(0.0, 0.0, 1.1))
		var hint := _prompt()
		await tap(&"interact", 3, "key")
		await ticks(10)
		check(hint == "Mở rương" and GameState.has_item(each[1]), "%s: nhắc \"%s\", có %s" % [each[0], hint, each[1]])


## Cuốn nào trong bảng books cũng có ít nhất một chỗ lấy ở khu này: rương, quái hay người bán (S12B-09).
func _test_books_placed() -> void:
	print("Chỗ nhặt sách")
	var places: Dictionary[StringName, int] = {}
	for chest: Chest in _node("Persistent").find_children("*", "Chest", false, false):
		for id: StringName in chest.items:
			places[id] = places.get(id, 0) + 1
	for table: StringName in [&"loot_thuy_tac_tinh_anh", &"loot_thuy_quy_tinh_anh", &"loot_ha_ba"]:
		for entry: LootEntry in (Database.get_data(table) as LootTableData).entries:
			places[entry.item] = places.get(entry.item, 0) + 1
	for goods: VendorEntry in (Database.get_data(&"vnd_cho_trai") as VendorData).entries:
		places[goods.item] = places.get(goods.item, 0) + 1
	var books := 0
	for id: StringName in [&"bok_xuat_phong", &"bok_quyen_lang_dao", &"bok_bat_phuong_con", &"bok_nghich_trieu_kiem", &"bok_liet_dia_tram", &"bok_lac_nham_con", &"bok_phuc_dia_phu", &"bok_ngu_kiem_thuat", &"bok_don_tho", &"bok_tuy_phong", &"bok_ban_thach", &"bok_tich_van", &"bok_nhien_huyet"]:
		books += 1 if places.get(id, 0) == 1 and Database.has_data(id) else 0
	check(books == 13, "%d trên 13 cuốn có đúng một chỗ lấy" % books)


func _test_shortcut() -> void:
	print("Lối tắt")
	_start()
	var gate := _node("Persistent/LoiTatChoTrai") as ShortcutGate
	# Phía có then là phía +z của node
	var inside := gate.global_basis.z.normalized()
	await _stand(gate, -inside * 1.2)
	check(_prompt() != "", "phía không có then: nhắc \"%s\"" % _prompt())
	var heard: Array[String] = []
	player.refused.connect(func(text: String) -> void: heard.append(text))
	await tap(&"interact", 3, "key")
	await ticks(5)
	check(not GameState.has_flag(gate.uid) and heard.size() == 1, "không mở được: \"%s\"" % ("" if heard.is_empty() else heard[0]))
	await _push(inside, 60)
	check(_side(gate) < 0.0, "và đi không lọt")
	await _stand(gate, inside * 1.2)
	await _push(-inside, 60)
	check(_side(gate) > 0.0, "phía có then, chưa mở: cũng không lọt")
	await _stand(gate, inside * 1.2)
	await tap(&"interact", 3, "key")
	await ticks(50)
	check(GameState.has_flag(gate.uid) and _prompt() == "", "gỡ then: mở, hết nhắc")
	await _push(-inside, 60)
	check(_side(gate) < -0.8, "đi qua được")
	await _push(inside, 90)
	check(_side(gate) > 0.8, "rồi quay về")
	GameState.rest_at(&"ld_test_02")
	await ticks(5)
	check(not (gate.get_node("%Bar") as Node3D).visible and (gate.get_node("%DoorShape") as CollisionShape3D).disabled, "nghỉ ở Linh Đài: vẫn mở")
	# Hai Linh Đài hai đầu cầu: có lối tắt thì gần hẳn
	GameState.restart()
	await ticks(3)


func _test_banner() -> void:
	print("Cột cờ")
	_start()
	var banner := _node("Persistent/CotCo") as Banner
	var cloth := banner.get_node("%Cloth") as Node3D
	await _stand(banner, Vector3(0.0, 0.0, 1.1))
	check(_prompt() == "" and not cloth.visible, "chưa tới bước dựng cờ: không nhắc, chưa có cờ")
	_reach_stage_four()
	await ticks(5)
	check(_prompt() == "Dựng cờ Tụ Nghĩa", "hạ hết lính: nhắc \"%s\"" % _prompt())
	await tap(&"interact", 3, "key")
	await ticks(90)
	check(GameState.has_flag(&"f_h1_trai_da_chiem") and cloth.visible and cloth.position.y > 2.5, "cờ lên tới đỉnh, bật f_h1_trai_da_chiem")
	check(QuestManager.is_at(&"qst_chinh_h1_go_hoang", &"s5"), "nhiệm vụ sang bước báo tin")


func _test_spawners() -> void:
	print("Quái theo nhiệm vụ")
	_start()
	await reset_player(Vector3(1.0, 0.0, 14.0))
	GameState.rest_at(&"")
	await ticks(5)
	check(_living() == SPAWNS - 1, "lúc đầu có %d con, chưa có thủy quỷ" % _living())
	QuestManager.start(&"qst_phu_h1_tieng_sao")
	EventBus.area_entered.emit(&"area_test_bai_lau")
	await ticks(3)
	var demon := _enemy("ThuyQuy")
	check(demon != null and demon.data.id == &"enm_thuy_quy_tinh_anh", "vào bãi lau khi có nhiệm vụ: thủy quỷ thổi sáo hiện ra ngay")
	await kill(demon)
	check(QuestManager.is_at(&"qst_phu_h1_tieng_sao", &"s3") and (_node("Npcs/HonCoGai") as Npc).is_present(), "hạ nó: hồn cô gái hiện lên")
	GameState.rest_at(&"")
	await ticks(5)
	check(_enemy("ThuyQuy") == null, "nghỉ rồi thì thủy quỷ không trở lại")
	# Lính đã chết trước khi nhận việc: tới lúc cần hạ thì đứng dậy, không bắt đi nghỉ
	EventBus.area_entered.emit(&"test_systems")
	for post: String in ["LinhChapPhap01", "LinhChapPhap02"]:
		await kill(_enemy(post))
	EventBus.npc_talked.emit(&"npc_lao_ngu")
	await ticks(3)
	check(_enemy("LinhChapPhap01") != null and not _enemy("LinhChapPhap01").health.is_dead() and _enemy("LinhChapPhap02") != null, "Lão Ngư giao việc: hai lính đã hạ có mặt lại")
	# Hạ từ dưới chân gò, trước khi lên tới nơi: con đó không tính, nhưng lên tới thì đủ ba con để hạ
	await kill(_enemy("LinhChapPhap02"))
	EventBus.area_entered.emit(&"area_test_go_hoang")
	await ticks(3)
	check(_enemy("LinhChapPhap02") != null and not _enemy("LinhChapPhap02").health.is_dead(), "lính hạ sớm từ dưới gò: lên tới nơi thì có lại")
	for post: String in ["LinhChapPhap01", "LinhChapPhap02", "LinhChapPhap03"]:
		await kill(_enemy(post))
	check(QuestManager.is_at(&"qst_chinh_h1_go_hoang", &"s4"), "hạ đủ ba")
	GameState.set_flag(&"f_h1_trai_da_chiem")
	GameState.rest_at(&"")
	await ticks(5)
	check(_enemy("LinhChapPhap01") == null and _enemy("LinhChapPhap03") == null and _enemy("ThuyTac01") != null, "dựng cờ rồi: lính không trở lại, thủy tặc thì có")


## Cảnh đầu tiên có đường đi lên gò cao 1 m: người và quái phải lên xuống được bằng cả hai lối.
func _test_mound() -> void:
	print("Lên xuống gò")
	_start()
	for spawner: Node in _node("Spawns").get_children():
		spawner.free()
	await ticks(3)
	for each: Array in [
			["bậc đá, đi lên", Vector3(0.5, 0.0, -2.5), Vector3(0.5, 1.0, -8.0)], ["dốc đất, đi xuống", Vector3(4.0, 1.0, -9.0), Vector3(9.5, 0.0, -9.5)],
			["dốc đất, đi lên", Vector3(9.5, 0.0, -9.5), Vector3(4.0, 1.0, -9.0)], ["bậc đá, đi xuống", Vector3(0.5, 1.0, -8.0), Vector3(0.5, 0.0, -2.5)],
	]:
		await reset_player(each[1])
		var arrived := await walk_to(each[2], 0.5, 400)
		check(arrived and absf(player.global_position.y - (each[2] as Vector3).y) < 0.15, "người chơi: %s, cao %.2f" % [each[0], player.global_position.y])
	var thief := load("res://actors/enemies/thuy_tac/thuy_tac.tscn") as PackedScene
	for each: Array in [
			["dưới bậc đá lên gò", Vector3(0.5, 0.0, -1.5), Vector3(0.5, 1.0, -8.5)], ["trên gò xuống bậc đá", Vector3(0.5, 1.0, -9.0), Vector3(0.5, 0.0, -2.0)],
			["dưới dốc lên gò", Vector3(10.0, 0.0, -9.0), Vector3(3.5, 1.0, -9.0)], ["trên gò xuống dốc", Vector3(3.0, 1.0, -9.0), Vector3(9.8, 0.0, -9.2)],
	]:
		var goal: Vector3 = each[2]
		await reset_player(goal)
		player.set_invincible(true)
		var enemy := await spawn_enemy(thief, each[1], goal - each[1])
		enemy.global_position = each[1]
		var close := await wait_until(func() -> bool: return enemy.global_position.distance_to(player.global_position) < 2.2, 600)
		check(close, "thủy tặc %s: còn cách %.1f m" % [each[0], enemy.global_position.distance_to(player.global_position)])
		await clear_enemies()
		player.set_invincible(false)
	# Lính bắn cung đứng trên gò, người chơi dưới chân bậc đá: thấy nhau, tên không chui đất
	await reset_player(Vector3(0.5, 0.0, -1.0))
	var archer := await spawn_enemy(load("res://actors/enemies/linh_chap_phap/linh_chap_phap.tscn") as PackedScene, Vector3(0.5, 1.0, -8.6))
	var health := player.health.current
	var hurt := await wait_until(func() -> bool: return player.health.current < health, 900)
	check(hurt, "lính trên gò bắn trúng người đứng dưới bậc đá (cách %.1f m)" % archer.global_position.distance_to(player.global_position))
	freeze(archer)
	archer.global_position = Vector3(0.5, 1.0, -8.0)
	teach(&"spl_hoa_phu")
	for each: Array in [["dưới lên", Vector3(0.5, 0.0, -1.5), Vector3(0.5, 1.0, -8.0)], ["trên xuống", Vector3(0.5, 1.0, -8.0), Vector3(0.5, 0.0, -1.5)]]:
		await park_player(Vector3(-4.0, 1.0, -12.0))
		archer.global_position = each[2]
		await reset_player(each[1], (each[2] as Vector3) - (each[1] as Vector3))
		var before := archer.health.current
		await tap(&"cast", 3, "pad")
		check(await wait_until(func() -> bool: return archer.health.current < before, 150), "Hỏa Phù từ %s trúng lính" % each[0])
		await wait_state(["Idle"], 120)
	await clear_enemies()


func _test_travel() -> void:
	print("Truyền tống")
	_start()
	var menu := arena.get_node("RestMenu") as RestMenu
	var travel := menu.get_node("%TravelButton") as Button
	await _rest("LinhDai/LinhDaiBenNuoc")
	check(menu.visible and not travel.visible, "mới thắp một Linh Đài: chưa có nút Truyền tống")
	await _stand_up()
	await _rest("LinhDai/LinhDaiGoHoang")
	check(travel.visible, "thắp hai: có nút")
	await _stand_up()
	SceneManager.load_level(HA_BA)
	check(await _arrived_at(HA_BA), "sang khu Hà Bá")
	await _rest("LinhDaiBenLau")
	travel.pressed.emit()
	await _frames(2)
	var places := (menu.get_node("%TravelMenu") as TravelMenu).get_node("%Places")
	var names: PackedStringArray = []
	for button: Button in places.get_children():
		names.append(button.text + (" [khóa]" if button.disabled else ""))
	check(names.size() == 3 and names[2].ends_with("[khóa]"), "ba nơi, chỗ đang ngồi không bấm được: %s" % ", ".join(names))
	check(root.gui_get_focus_owner() == places.get_child(0), "con trỏ ở nơi đầu tiên đi được")
	player.health.current = 30.0
	GameState.use_flask()
	var charges := GameState.flask_charges
	(places.get_child(0) as Button).pressed.emit()
	check(await _arrived_at(SYSTEMS), "chọn Linh Đài Bến Nước: sang khu Gò Hoang")
	var shrine := _node("LinhDai/LinhDaiBenNuoc") as LinhDai
	check(player.global_position.distance_to(shrine.spawn_point()) < 0.3 and state() == "Idle", "đứng cạnh Linh Đài đó, chơi tiếp được")
	check(not menu.visible and not get_tree().paused and not SceneManager.is_busy, "menu đóng, không còn bận")
	check(is_equal_approx(player.health.current, player.health.max_health) and GameState.flask_charges == GameState.flask_max and charges < GameState.flask_max, "máu đầy, hồ lô đầy")
	check(GameState.last_linh_dai == &"ld_test_02" and _living() == SPAWNS - 1, "tính như nghỉ ở đó: quái đứng đủ %d con" % _living())
	# Cùng khu: không nạp lại khu, quái đã hạ thì đứng dậy
	var level := Level.active
	await kill(_enemy("ThuyTac01"))
	check(SceneManager.travel_to(&"ld_test_03"), "đi tiếp sang Linh Đài Gò Hoang")
	check(not SceneManager.travel_to(&"ld_test_02"), "đang đi thì không nhận lệnh đi nữa")
	check(await wait_until(func() -> bool: return not SceneManager.is_busy, 300), "tới nơi")
	check(Level.active == level and player.global_position.distance_to((_node("LinhDai/LinhDaiGoHoang") as LinhDai).spawn_point()) < 0.3, "cùng khu thì không nạp lại")
	await ticks(3)
	check(_living() == SPAWNS - 1, "quái vừa hạ đứng dậy")
	check(SceneManager.travel_to(&"ld_test_01") and await _arrived_at(HA_BA), "về lại khu Hà Bá")
	check(player.global_position.distance_to((Level.active.get_node("LinhDaiBenLau") as LinhDai).spawn_point()) < 0.3, "đúng Linh Đài Bến Lau")
	check(not SceneManager.travel_to(&"ld_khong_co"), "Linh Đài chưa thắp: không đi được")
	check(get_tree().get_nodes_in_group(Player.GROUP).size() == 1 and root.find_children("*", "Level", true, false).size() == 1, "chỉ còn một người chơi, một khu")


func _test_signpost() -> void:
	print("Biển chỉ đường")
	_start()
	if Level.active.scene_file_path != HA_BA:
		SceneManager.load_level(HA_BA)
		await _arrived_at(HA_BA)
	player.health.current = 77.0
	var board := Level.active.get_node("BienGoHoang") as Signpost
	await _stand(board, Vector3(-0.9, 0.0, 0.0))
	check(_prompt() == "Tới Gò Hoang", "nhắc \"%s\"" % _prompt())
	player.health.current = 77.0
	await tap(&"interact", 3, "key")
	check(await _arrived_at(SYSTEMS), "sang Gò Hoang")
	var marker := _node("Markers/TuBenLau") as Marker3D
	check(player.global_position.distance_to(marker.global_position) < 0.3, "đứng cạnh biển bên kia")
	check(is_equal_approx(player.health.current, 77.0), "đi bộ sang thì máu giữ nguyên: %d" % roundi(player.health.current))
	await _stand(_node("Persistent/BienBenLau"), Vector3(-0.9, 0.0, 0.0))
	check(_prompt() == "Tới Bến Lau", "nhắc \"%s\"" % _prompt())
	await tap(&"interact", 3, "key")
	check(await _arrived_at(HA_BA), "về Bến Lau")
	check(player.global_position.distance_to((Level.active.get_node("Start") as Node3D).global_position) < 0.3, "đứng ở đầu khu")
	SceneManager.load_level(SYSTEMS)
	await _arrived_at(SYSTEMS)


func _test_death_elsewhere() -> void:
	print("Chết ở khu khác Linh Đài đã nghỉ")
	_start()
	await _rest("LinhDai/LinhDaiBenNuoc")
	await _stand_up()
	SceneManager.load_level(HA_BA)
	await _arrived_at(HA_BA)
	GameState.add_linh_thach(500)
	await reset_player(Vector3(0.5, 0.0, 33.0))
	await ticks(60)
	player.hurtbox.receive(info(9999.0))
	check(await _arrived_at(SYSTEMS, 900), "hồi sinh ở Gò Hoang, nơi nghỉ gần nhất")
	check(player.global_position.distance_to((_node("LinhDai/LinhDaiBenNuoc") as LinhDai).spawn_point()) < 0.3 and state() == "Idle", "cạnh Linh Đài Bến Nước")
	check(GameState.linh_thach == 0 and GameState.tan_niem_amount == 500 and GameState.tan_niem_level == HA_BA, "Tàn Niệm nằm lại khu Hà Bá")
	check(get_tree().get_nodes_in_group(&"tan_niem").is_empty() and root.find_children("*", "TanNiem", true, false).is_empty(), "không hiện ở khu này")
	SceneManager.load_level(HA_BA)
	await _arrived_at(HA_BA)
	var wisps := root.find_children("*", "TanNiem", true, false)
	check(wisps.size() == 1, "quay lại thì thấy nó")
	if not wisps.is_empty():
		await _stand(wisps[0] as Node3D, Vector3(0.0, 0.0, 0.8))
		await tap(&"interact", 3, "key")
		await ticks(60)
	check(GameState.linh_thach == 500, "nhặt lại đủ: %d" % GameState.linh_thach)


## Chết giữa trận Hà Bá mà Linh Đài đã nghỉ nằm ở Gò Hoang: không mang gì của trận theo về.
func _test_death_in_fight() -> void:
	print("Chết trong trận boss, về khu khác")
	_start()
	if Level.active.scene_file_path != SYSTEMS:
		SceneManager.load_level(SYSTEMS)
		await _arrived_at(SYSTEMS)
	await _rest("LinhDai/LinhDaiBenNuoc")
	await _stand_up()
	var bar := root.find_children("*", "BossBar", true, false)[0] as BossBar
	var fight := await _enter_fight()
	check(fight.in_fight and bar.visible, "vào trận")
	fight._water.rise(0.1)
	await reset_player(fight.clamp_inside(fight.global_position + Vector3(9.0, 0.0, 0.0), 1.0))
	await ticks(20)
	check(player.ground_run_scale < 1.0 and player.ground_dodge_scale < 1.0, "lội nước sâu: chạy %.2f" % player.ground_run_scale)
	player.hurtbox.invulnerable = false
	player.hurtbox.receive(info(9999.0))
	check(await _arrived_at(SYSTEMS, 900), "hồi sinh ở Gò Hoang")
	check(is_equal_approx(player.ground_run_scale, 1.0) and is_equal_approx(player.ground_dodge_scale, 1.0), "chân khô, chạy nhanh như thường")
	check(Level.active.camera_rig.partner == null, "camera thôi nhìn boss")
	await ticks(60)
	check(not bar.visible, "thanh boss đã tắt")
	# Người chơi gục trước, rồi boss chết vì đòn còn đang bay: boss không trở lại, nên Tinh Hạch phải về túi
	fight = await _enter_fight()
	player.hurtbox.invulnerable = false
	player.hurtbox.receive(info(9999.0))
	fight.boss.died.emit.call_deferred()
	LootDrop.spill(EnemyBase.LOOT_DROP, {&"key_tinh_hach_ha_ba": 1, &"mat_hac_thiet": 2}, fight.boss)
	check(await _arrived_at(SYSTEMS, 900), "lại về Gò Hoang")
	check(GameState.count_of(&"key_tinh_hach_ha_ba") == 1, "Tinh Hạch chưa kịp nhặt đã ở trong túi")
	check(root.find_children("*", "LootDrop", true, false).is_empty(), "không còn đốm sáng nào")


## Phép đang bay lúc đổi khu không rơi sang khu mới.
func _test_shots_left() -> void:
	print("Đổi khu lúc phép đang bay")
	_start()
	teach(&"spl_hoa_phu")
	await reset_player(Vector3(1.0, 0.0, 14.0), Vector3.RIGHT)
	await tap(&"cast", 3, "pad")
	check(await wait_until(func() -> bool: return _flying() > 0, 90), "phép đang bay")
	SceneManager.load_level(HA_BA)
	await wait_until(func() -> bool: return Level.active != null and Level.active.scene_file_path == HA_BA, 300)
	check(_flying() == 0, "sang khu mới: không còn viên nào")
	await _arrived_at(HA_BA)


## Cảnh Hà Bá mở một mình như mọi khi, không qua main.tscn.
func _test_alone() -> void:
	print("Cảnh Hà Bá mở riêng")
	GameState.reset()
	get_tree().change_scene_to_file(HA_BA)
	await wait_until(func() -> bool: return is_instance_valid(get_tree().current_scene) and get_tree().current_scene.scene_file_path == HA_BA, 300)
	await ticks(30)
	var scene := get_tree().current_scene
	check(scene.get_node_or_null("Player") != null and scene.get_node_or_null("HUD") != null, "có người chơi, HUD của nó")
	check(scene.get_node_or_null("BienGoHoang") == null, "không có biển chỉ đường, vì không có khu nào để sang")
	check(not SceneManager.in_main() and not SceneManager.can_travel(), "menu Linh Đài không mời truyền tống")
	get_tree().change_scene_to_file(SYSTEMS)
	check(await wait_until(func() -> bool: return SceneManager.in_main() and Level.active != null and Level.active.scene_file_path == SYSTEMS, 600), "mở riêng Gò Hoang (F6) thì tự vào main.tscn")
	await ticks(5)


# --- Hàm phụ ---


func _start() -> void:
	GameState.start_new(&"org_kiem_khach", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")


func _node(path: String) -> Node3D:
	return Level.active.get_node(path) as Node3D


func _stand(place: Node3D, offset: Vector3) -> void:
	await reset_player(place.global_position + offset, -offset)
	await ticks(8)


## Chữ nhắc của vật đang ở gần nhất; rỗng là không có gì.
func _prompt() -> String:
	return player.interactor.target.prompt if player.interactor.target != null else ""


func _flying() -> int:
	return player.skills._projectiles.filter(func(shot: Projectile) -> bool: return shot.is_flying()).size()


## Sang khu Hà Bá, bước vào đấu trường, chờ trận bắt đầu.
func _enter_fight() -> BossArena:
	SceneManager.load_level(HA_BA)
	await _arrived_at(HA_BA)
	var fight := Level.active.get_node("ArenaHaBa") as BossArena
	await reset_player(fight.global_position + Vector3(0.0, 0.1, 6.0))
	await wait_until(func() -> bool: return fight.in_fight, 120)
	return fight


## Giữ phím đi về phía này chừng ấy nhịp.
func _push(direction: Vector3, count: int) -> void:
	var toward := player._view_basis().inverse() * direction
	hold_move(Vector2(toward.x, toward.z).normalized())
	await ticks(count)
	hold_move(Vector2.ZERO)
	await ticks(10)


## Người chơi ở phía nào của cửa, cách mấy mét: dương là phía có then.
func _side(gate: ShortcutGate) -> float:
	return (player.global_position - gate.global_position).dot(gate.global_basis.z.normalized())


func _reach_stage_four() -> void:
	EventBus.area_entered.emit(&"test_systems")
	EventBus.npc_talked.emit(&"npc_lao_ngu")
	EventBus.area_entered.emit(&"area_test_go_hoang")
	for i: int in 3:
		EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")


func _enemy(post: String) -> EnemyBase:
	var enemy := (_node("Spawns/" + post) as EnemySpawner).enemy
	return enemy if is_instance_valid(enemy) else null


func _living() -> int:
	var count := 0
	for spawner: EnemySpawner in _node("Spawns").get_children():
		if is_instance_valid(spawner.enemy) and not spawner.enemy.health.is_dead():
			count += 1
	return count


## Đi tới Linh Đài này và ngồi xuống bằng phím.
func _rest(path: String) -> void:
	var shrine := _node(path) as LinhDai
	await reset_player(shrine.spawn_point(), shrine.spawn_direction())
	await ticks(8)
	await tap(&"interact", 3, "key")
	await wait_until(func() -> bool: return (arena.get_node("RestMenu") as RestMenu).visible, 300)
	check(GameState.last_linh_dai == shrine.linh_dai_id, "nghỉ ở %s" % shrine.display_name)


func _stand_up() -> void:
	press_key(KEY_ESCAPE)
	await _frames(3)
	await wait_state(["Idle"], 200)


## Chờ tới khi đứng trong khu này và màn đã sáng.
func _arrived_at(path: String, limit := 400) -> bool:
	await ticks(2)
	var ok := await wait_until(func() -> bool:
		return Level.active != null and Level.active.scene_file_path == path and not SceneManager.is_busy and state() == "Idle", limit)
	await ticks(5)
	return ok


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame
