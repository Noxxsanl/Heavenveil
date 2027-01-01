extends "test_sample_quests.gd"
## Trọn một vòng của cổng M2 (S12-05), như người chơi mới: màn hình chính → tạo nhân vật → nhận nhiệm vụ → đánh
## thật → báo tin lấy thưởng → lên cấp → mua đá, rèn đồ → về màn hình chính → Tiếp tục → chết, tắt ngang, mở lại,
## nhặt Tàn Niệm. Người chơi bất tử trong lúc đánh vì máy đánh vụng. Chạy thêm --fixed-fps 60.

const BANDITS: Array[String] = ["ThuyTac01", "ThuyTac02", "ThuyTacTinhAnh"]
const SHRINE := "LinhDai/LinhDaiBenNuoc"
## Đánh một con quá chừng này nhịp mà chưa hạ được thì coi như kẹt.
const FIGHT_LIMIT := 2400
## Những thứ một lần nghỉ làm mới, hoặc tự chạy theo thời gian.
const REFRESHED: Array[String] = ["saved_at", "play_time", "gathered_temp", "vendor_stock"]


func time_limit() -> int:
	return 160


func run() -> void:
	root.size = Vector2i(1920, 1080)
	await _create_character()
	await _take_quest_and_fight()
	await _level_up()
	await _fight_again()
	await _forge()
	await _leave_and_continue()
	await _die_and_cut_power()


func _create_character() -> void:
	print("Màn hình chính, tạo nhân vật")
	# Ô 3 là một nhân vật đã đi hết Mở đầu, nên được chọn đi thẳng
	GameState.reset()
	GameState.set_flag(&"f_h0_xong")
	SaveManager.begin(3)
	SaveManager.close()
	GameState.reset()
	arena.queue_free()
	await ticks(3)
	var title := (load("res://ui/menus/main_menu.tscn") as PackedScene).instantiate()
	root.add_child(title)
	get_tree().current_scene = title
	await ticks(3)
	# Chơi mới, ô 1, đi thẳng tới Gò Hoang, Kiếm Khách, Bắt đầu. Trọn Mở đầu thì có test_prologue
	(title.get_node("%NewGame") as Button).grab_focus()
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	(title.get_node("%CharacterMenu/%Start") as Button).grab_focus()
	await _pad(JOY_BUTTON_A)
	await _enter()
	check(SaveManager.slot == 1 and GameState.origin_id == &"org_kiem_khach" and GameState.level() == 8, "vào Gò Hoang: %s cấp %d, ô %d" % [GameState.origin().name, GameState.level(), SaveManager.slot])


func _take_quest_and_fight() -> void:
	print("Nhận nhiệm vụ, đánh, dựng cờ, báo tin")
	await _meet("LaoNgu", [0])
	check(QuestManager.is_at(MAIN, &"s2"), "Lão Ngư giao việc")
	await walk_to(Vector3(0.5, 0.0, 2.5), 0.5)
	await walk_to(Vector3(0.5, 1.0, -7.0), 0.5)
	for post: String in ["LinhChapPhap01", "LinhChapPhap02", "LinhChapPhap03"]:
		await _fight(post)
	check(QuestManager.is_at(MAIN, &"s4") and GameState.kills_of(&"enm_linh_chap_phap") == 3, "hạ ba lính bằng đòn thật, được %d Linh Thạch" % GameState.linh_thach)
	check(await walk_to(_node("Persistent/CotCo").global_position, 1.3), "tới cột cờ")
	await _interact("CotCo")
	await _gather("MoSat01")
	await _meet("LaoNgu", [])
	check(QuestManager.is_completed(MAIN), "xong Gò Hoang, có %d Linh Thạch" % GameState.linh_thach)
	check(_saved().section("quests").section(MAIN).text("state") == "completed", "đã tự lưu")


func _level_up() -> void:
	print("Nghỉ ở Linh Đài, lên cấp")
	check(await walk_to(_node(SHRINE).global_position, 1.3), "đi bộ tới Linh Đài")
	await tap(&"interact", 3, "key")
	await ticks(5)
	var menu := arena.get_node("RestMenu") as RestMenu
	check(state() == "Rest" and menu.visible, "nghỉ, menu mở")
	var cost := GameState.cost_to(_with_one(&"can_cot"))
	var stones := GameState.linh_thach
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	(menu.get_node("%StarChart/%Confirm") as Button).grab_focus()
	await _pad(JOY_BUTTON_A)
	check(GameState.level() == 9 and GameState.linh_thach == stones - cost, "Căn Cốt +1: cấp %d, trừ %d" % [GameState.level(), cost])
	for i: int in 4:
		if state() != "Rest":
			break
		await _pad(JOY_BUTTON_B)
		await ticks(5)
	await wait_state(["Idle"])
	check(GameState.last_linh_dai == &"ld_test_02", "thành chỗ hồi sinh")


## Nghỉ xong quái đứng dậy: quay lại đánh thêm cho đủ tiền rèn.
func _fight_again() -> void:
	print("Thủy tặc đứng dậy sau khi nghỉ, đánh lấy tiền rèn")
	var stones := GameState.linh_thach
	await walk_to(Vector3(-6.0, 0.0, 0.2), 0.8)
	for post: String in BANDITS:
		await _fight(post)
	check(GameState.linh_thach > stones, "Linh Thạch %d thành %d" % [stones, GameState.linh_thach])
	await walk_to(Vector3(-6.0, 0.0, 0.2), 0.8)
	await walk_to(Vector3(0.5, 0.0, 5.0), 0.8)


func _forge() -> void:
	print("Mua đá, cường hóa kiếm")
	check(await walk_to(_node("Stations/SapHang").global_position, 1.5), "tới sạp hàng")
	await tap(&"interact", 3, "key")
	await ticks(3)
	var shop := arena.get_node("CraftingMenus/ShopMenu") as ShopMenu
	check(shop.visible, "mở sạp")
	var held := GameState.count_of(&"mat_cuong_hoa_thach_ha")
	await _do(shop, "Cường Hóa Thạch hạ phẩm")
	check(GameState.count_of(&"mat_cuong_hoa_thach_ha") == held + 1, "mua một viên, còn %d Linh Thạch" % GameState.linh_thach)
	await _close(shop)
	check(await walk_to(_node("Stations/LoRen").global_position, 1.5), "tới Lò Rèn")
	await tap(&"interact", 3, "key")
	await ticks(3)
	var forge := arena.get_node("CraftingMenus/ForgeMenu") as ForgeMenu
	check(forge.visible, "mở Lò Rèn")
	var power := player.attack_power()
	await _do(forge, "Thanh Phong Kiếm")
	check(GameState.weapon_in_hand().enhance == 1 and player.attack_power() > power, "kiếm +1, công %.1f thành %.1f, còn %d Linh Thạch" % [power, player.attack_power(), GameState.linh_thach])
	await _close(forge)


func _leave_and_continue() -> void:
	print("Về màn hình chính rồi Tiếp tục")
	var before := SaveManager.snapshot()
	await _pad(JOY_BUTTON_START)
	(arena.get_node("PauseMenu/%MainMenu") as Button).pressed.emit()
	await wait_scene(func() -> bool: return get_tree().current_scene is MainMenu)
	GameState.reset()
	await ticks(3)
	await _pad(JOY_BUTTON_A)
	await _enter()
	var after := SaveManager.snapshot()
	check(JSON.stringify(_settled(before)) == JSON.stringify(_settled(after)), "mọi thứ còn nguyên")
	check(player.global_position.distance_to((_node(SHRINE) as LinhDai).spawn_point()) < 0.5, "đứng ở Linh Đài vừa nghỉ")
	check(GameState.has_flag(&"f_h1_trai_da_chiem"), "cờ trên gò vẫn dựng")
	check(player.attack_power() > 0.0 and GameState.weapon_in_hand().enhance == 1 and player.stats.level() == 9, "người chơi mới dựng lại đúng cấp, đúng kiếm")


func _die_and_cut_power() -> void:
	print("Chết, máy tắt ngang, mở lại, nhặt Tàn Niệm")
	GameState.add_linh_thach(400)
	var carried := GameState.linh_thach
	check(await walk_to(Vector3(0.5, 0.0, 5.0), 0.6), "đi ra xa Linh Đài")
	await ticks(20)
	player.set_invincible(false)
	player.hurtbox.receive(info(99999.0))
	check(state() == "Dead", "gục")
	await wait_until(func() -> bool: return GameState.tan_niem_amount > 0, 600)
	await ticks(3)
	check(_saved().section("world").section("tan_niem").whole("amount") == carried, "chết là lưu ngay: Tàn Niệm %d" % carried)
	# Không qua menu nào: như mất điện rồi mở lại game
	get_tree().change_scene_to_file("res://ui/menus/main_menu.tscn")
	await wait_scene(func() -> bool: return get_tree().current_scene is MainMenu)
	GameState.reset()
	await ticks(3)
	await _pad(JOY_BUTTON_A)
	await _enter()
	check(GameState.linh_thach == 0 and GameState.tan_niem_amount == carried, "mở lại: mang 0, Tàn Niệm %d còn đó" % GameState.tan_niem_amount)
	check(await walk_to(GameState.tan_niem_position, 0.3), "đi bộ tới chỗ đã chết")
	await ticks(10)
	if GameState.tan_niem_amount > 0:
		await tap(&"interact", 3, "key")
		await ticks(10)
	check(GameState.linh_thach == carried and GameState.tan_niem_amount == 0, "nhặt lại đủ %d" % GameState.linh_thach)
	check(_saved().section("player").whole("linh_thach") == carried and _saved().dictionary("world")["tan_niem"] == null, "và đã lưu")


# --- Hàm phụ ---


func _enter() -> void:
	await wait_main()
	_box = arena.get_node("DialogueBox")
	await wait_until(func() -> bool: return not SceneManager.is_busy, 400)
	player.set_invincible(true)
	# Thủy tặc trên đường thì đánh ngắt lời; nghỉ xong chúng mới đứng dậy
	for post: String in BANDITS:
		if _enemy(post) != null:
			_enemy(post).free()
	await ticks(5)


## Chạy tới con này rồi đánh bằng nút Đánh cho tới khi nó gục.
func _fight(post: String) -> void:
	var enemy := _enemy(post)
	var swings := 0
	var map := player.get_world_3d().navigation_map
	var aim := Vector3.ZERO
	for i: int in FIGHT_LIMIT:
		if not is_instance_valid(enemy) or enemy.health.is_dead():
			break
		var offset := enemy.global_position - player.global_position
		offset.y = 0.0
		# Còn xa thì vòng theo navmesh, tới gần thì nhìn thẳng vào nó
		if i % 10 == 0:
			var path := NavigationServer3D.map_get_path(map, player.global_position, enemy.global_position, true)
			aim = path[1] - player.global_position if path.size() > 2 and offset.length() > 2.0 else offset
			aim.y = 0.0
		var toward := player._view_basis().inverse() * aim.normalized()
		hold_move(Vector2(toward.x, toward.z) if offset.length() > 1.2 else Vector2(toward.x, toward.z) * 0.3)
		if offset.length() < 2.0 and i % 12 == 0:
			swings += 1
			await tap(&"attack", 2, "pad")
		await physics_frame
	hold_move(Vector2.ZERO)
	check(not is_instance_valid(enemy) or enemy.health.is_dead(), "%s gục sau %d lần bấm Đánh" % [post, swings])
	await wait_state(["Idle", "Move"])


## Đứng vào dòng này, sang cột phải, bấm nút việc chính một lần.
func _do(menu: ListMenu, title: String) -> void:
	for row: Control in menu.get_node("%Rows").get_children():
		if row.find_children("*", "Label", true, false).any(func(label: Label) -> bool: return label.text == title):
			row.grab_focus()
			await _pad(JOY_BUTTON_A)
			(menu.get_node("%Action") as Button).grab_focus()
			await _pad(JOY_BUTTON_A)
			return
	check(false, "không có dòng %s" % title)


func _close(menu: GameMenu) -> void:
	for i: int in 3:
		if menu.visible:
			await _pad(JOY_BUTTON_B)
	check(not menu.visible and not get_tree().paused, "đóng màn, chơi tiếp")


func _with_one(attribute: StringName) -> Dictionary[StringName, int]:
	var result := GameState.attributes.duplicate()
	result[attribute] += 1
	return result


func _saved() -> SaveReader:
	return SaveReader.new(SaveManager.read(1).data)


func _settled(data: Dictionary) -> Dictionary:
	var result := data.duplicate(true)
	for key: String in REFRESHED:
		result.erase(key)
		(result["world"] as Dictionary).erase(key)
	return result


func _pad(button: JoyButton) -> void:
	await process_frame
	press_pad(button)
