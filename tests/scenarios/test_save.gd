extends "kit.gd"
## Lưu và tải (S12-01; docs/dac-ta/luu-game-va-cai-dat.md, mục 1 đến 6): mọi trường đi qua file rồi về đúng,
## file hỏng, mất điện giữa lúc ghi, các mốc tự lưu, tắt game lúc đang ngã, F5 và F9, file mẫu của từng bản.
## Chạy thêm --fixed-fps 60.

const SYSTEMS := "res://levels/test/test_systems.tscn"
const SHRINE := &"ld_test_02"
const FIXTURES := "res://tests/fixtures"
const MAIN_QUEST := &"qst_chinh_h1_go_hoang"

# Các lần game_saved, save_failed: số ô
var _saves: Array[int] = []
var _failures: Array[int] = []


func scene_path() -> String:
	return "res://main.tscn"


func run() -> void:
	EventBus.game_saved.connect(func(number: int) -> void: _saves.append(number))
	EventBus.save_failed.connect(func(number: int) -> void: _failures.append(number))
	_test_round_trip()
	_test_edited_file()
	_test_broken_files()
	_test_interrupted_write()
	_test_unwritable()
	_test_slots()
	_test_fixtures()
	await _test_autosave()
	await _test_death()
	await _test_waiting_item()
	await _test_resume()
	await _test_quick_save()


# --- File ---


func _test_round_trip() -> void:
	print("Mọi thứ đi qua file rồi về đúng như cũ")
	_build_rich_character()
	GameState.drop_tan_niem(SYSTEMS, Vector3(1.25, 0.5, -3.75))
	GameState.add_linh_thach(321)
	SaveManager.begin(1)
	var before := SaveManager.snapshot()
	var items := GameState.inventory.items.size()
	GameState.reset()
	check(GameState.player_name == GameState.DEFAULT_NAME and QuestManager.list(QuestManager.ACTIVE).is_empty(), "chơi mới thì mọi thứ về đầu")
	check(SaveManager.load_slot(1), "tải ô 1")
	var after := SaveManager.snapshot()
	for key: String in before:
		if key != "saved_at":
			_same(before[key], after[key], key)
	check(GameState.inventory.items.size() == items and GameState.inventory.next_uid == before["next_item_uid"], "túi đồ: %d món, uid kế tiếp %d" % [items, GameState.inventory.next_uid])
	check(GameState.weapon_in_hand().enhance == 3 and GameState.weapon_in_hand().affinity == &"aff_cuong", "vũ khí đang cầm: +3, Cương")
	check(typeof(GameState.get_flag(&"f_thu_so")) == TYPE_INT and GameState.get_flag(&"f_thu_so") == 7 and GameState.get_flag(&"f_thu_co") is bool, "cờ số vẫn là số nguyên, cờ đúng sai vẫn là đúng sai")
	check(GameState.tan_niem_position == Vector3(1.25, 0.5, -3.75) and GameState.linh_thach == 321, "Tàn Niệm đúng chỗ, Linh Thạch đang mang đúng số")
	check(GameState.flask_charges == GameState.flask_max and GameState.additives_ready, "tải lại tính như nghỉ: hồ lô đầy")
	var text := FileAccess.get_file_as_string(SaveManager.path_of(1))
	check(text.contains("\n\t\"save_version\": %d" % SaveManager.SAVE_VERSION), "file mở ra đọc được")
	check(_order(after) == _order(before), "nhiệm vụ, Linh Đài giữ đúng thứ tự nhận và thắp: %s" % [_order(after)])
	check(text.length() < 50000, "file nặng %.1f KB" % (text.length() / 1024.0))


## File bị sửa tay: sai kiểu, ID lạ, số vô lý. Không được văng, và bù bằng giá trị mặc định.
func _test_edited_file() -> void:
	print("File sửa tay, thiếu trường, ID không còn trong game")
	_put(1, {"save_version": 1, "player": {"origin": "org_kiem_khach"}})
	check(SaveManager.load_slot(1), "chỉ có xuất thân cũng tải được")
	check(GameState.level() == _origin_level(&"org_kiem_khach") and GameState.difficulty == &"tu_si" and GameState.radial.size() == GameState.RADIAL_SIZE, "phần thiếu là mặc định")
	_put(1, {
		"save_version": 1, "difficulty": "khong_co", "play_time": "lau", "inventory": [
			{"uid": 1, "id": "wpn_khong_co"}, {"uid": 2, "id": "wpn_thanh_phong_kiem", "enhance": "ba"}, 5, null,
			{"uid": 2, "id": "wpn_thanh_phong_kiem"}, {"uid": -4, "id": "mat_hac_thiet"},
			{"uid": 3, "id": "mat_hac_thiet", "count": 1e300},
		],
		"next_item_uid": 1,
		"player": {
			"origin": "org_kiem_khach", "name": 12, "palette": "pal_khong_co", "realm": [], "talents": ["tln_khong_co", 4],
			"linh_thach": -50, "attributes": {"can_cot": 9999, "luc_dao": "x"}, "active_weapon": 9,
			"equipment": {"weapon_1": 2, "weapon_2": 2, "body": 2, "head": 77}, "spells": ["spl_hoa_phu"],
			"radial": ["spl_hoa_phu", "khong_co"], "radial_index": 99, "flask": {"fruits": 99, "additives": ["add_cuong_luc"]},
		},
		"world": {
			"last_linh_dai": "ld_khong_co", "discovered_linh_dai": {"ld_cu": {"level": "res://khong_co.tscn"}},
			"tan_niem": {"level": "res://khong_co.tscn", "position": [1, 2, 3], "amount": 400},
			"flags": {"f_sai": "chu"}, "vendor_stock": {"vnd_khong_co": {"mat_hac_thiet": 1}},
			"bestiary": {"enm_khong_co": 5}, "reputation": {"fac_tan_tu": 99}, "dao_tam": 500,
		},
		"quests": {"qst_khong_co": {"state": "active"}, "qst_hd_thiet_ty": {"state": "la_lung"}},
		"tracked_quest": "qst_khong_co",
	})
	check(SaveManager.load_slot(1), "file đầy chỗ sai vẫn tải được")
	check(GameState.inventory.items.size() == 2 and GameState.inventory.next_uid > 3, "túi còn %d món đọc được, uid kế tiếp %d" % [GameState.inventory.items.size(), GameState.inventory.next_uid])
	check(GameState.equipment == ({&"weapon_1": 2} as Dictionary[StringName, int]), "một món không mặc ở hai ô")
	check(GameState.attributes[&"can_cot"] == GameState.BALANCE.attribute_max and GameState.dao_tam == 100 and GameState.reputation_rank(&"fac_tan_tu") == 4, "số vượt mức thì lấy mức cao nhất")
	check(GameState.linh_thach == 400 and GameState.tan_niem_amount == 0, "Tàn Niệm ở khu không còn: trả lại thẳng 400 Linh Thạch")
	check(GameState.last_linh_dai == &"" and GameState.flags.is_empty() and GameState.vendor_stock.is_empty() and GameState.bestiary.is_empty(), "ID lạ thì bỏ")
	check(GameState.spells.is_empty() and GameState.radial.count(&"") == GameState.RADIAL_SIZE and GameState.flask_max == GameState.flask_cap(), "phép chưa học không vào vòng chọn; hồ lô dừng ở trần %d" % GameState.flask_max)
	check(QuestManager.list(QuestManager.ACTIVE) == ([&"qst_hd_thiet_ty"] as Array[StringName]) and QuestManager.is_at(&"qst_hd_thiet_ty", &"s1"), "nhiệm vụ lạ thì bỏ; trạng thái lạ thì làm lại từ bước đầu")
	_put(1, {"save_version": 1, "player": {"origin": "org_khong_co"}})
	var name_before := GameState.player_name
	check(not SaveManager.load_slot(1) and GameState.player_name == name_before, "xuất thân không có trong game: không tải, trạng thái giữ nguyên")
	_clean(1)


func _test_broken_files() -> void:
	print("File hỏng: lấy bản dự phòng, không ghi đè lên file hỏng")
	_two_saves()
	_write_text("", "{\"save_version\": 1, \"player\": {\"na")
	var record := SaveManager.read(1)
	check(record.state == SaveManager.State.READY and record.from_backup, "save_1.json hỏng: đọc được .bak")
	check(SaveManager.load_slot(1) and GameState.linh_thach == 100, "tải bản trước: %d Linh Thạch" % GameState.linh_thach)
	check(SaveManager.message != "" and _exists(".corrupt1"), "có câu báo, file hỏng giữ lại là .corrupt1")
	SaveManager.message = ""
	GameState.add_linh_thach(5)
	check(SaveManager.save_now() and SaveManager.load_slot(1) and GameState.linh_thach == 105 and SaveManager.message == "", "lưu lại được như thường")

	_two_saves()
	for ending: String in ["", ".bak"]:
		_write_text(ending, "hỏng")
	record = SaveManager.read(1)
	check(record.state == SaveManager.State.BROKEN and SaveManager.latest() == null, "hỏng cả hai: ô không đọc được, không có gì để Tiếp tục")
	check(not SaveManager.load_slot(1) and SaveManager.read(1).state == SaveManager.State.EMPTY, "tải thì thôi, ô thành trống")
	check(_exists(".corrupt2") and _exists(".bak.corrupt1"), "file hỏng vẫn còn, không đè lên file hỏng lần trước")

	_put(1, {"save_version": SaveManager.SAVE_VERSION + 1, "player": {"origin": "org_kiem_khach"}})
	check(SaveManager.read(1).state == SaveManager.State.TOO_NEW and not SaveManager.load_slot(1) and _exists(""), "file của bản game mới hơn: từ chối, để nguyên file")
	SaveManager.erase(1)
	check(SaveManager.read(1).state == SaveManager.State.EMPTY and _exists(".corrupt3"), "xóa ô đó: trống, nhưng file chỉ bị đổi tên")
	_clean(1)


## Mất điện ở từng bước ghi.
func _test_interrupted_write() -> void:
	print("Game tắt ngang lúc đang ghi")
	_two_saves()
	_write_text(".tmp", "{\"save_version\": 1, \"pl")
	check(SaveManager.load_slot(1) and GameState.linh_thach == 200, "file tạm viết dở: dùng file chính")
	_two_saves()
	# File tạm đã xong mà chưa kịp đổi tên: nó mới nhất
	GameState.add_linh_thach(50)
	_write_text(".tmp", JSON.stringify(SaveManager.snapshot()))
	check(SaveManager.load_slot(1) and GameState.linh_thach == 250, "file tạm đã xong: dùng nó (%d)" % GameState.linh_thach)
	check(SaveManager.message == "", "không phải báo gì")
	DirAccess.remove_absolute(SaveManager.path_of(1))
	check(SaveManager.load_slot(1) and GameState.linh_thach == 250, "dừng giữa hai lần đổi tên: vẫn còn file tạm")
	GameState.add_linh_thach(50)
	check(SaveManager.save_now() and not _exists(".tmp") and SaveManager.load_slot(1) and GameState.linh_thach == 300, "lưu lần kế thì dọn xong")
	_write_text("", "hỏng")
	check(SaveManager.load_slot(1) and GameState.linh_thach == 250, "bản dự phòng chính là bản bị ngắt: %d" % GameState.linh_thach)
	SaveManager.message = ""
	_clean(1)


func _test_unwritable() -> void:
	print("Không ghi được: báo, và giữ file cũ")
	_two_saves()
	var blocked := SaveManager.path_of(1) + ".tmp"
	DirAccess.make_dir_absolute(blocked)
	_failures.clear()
	GameState.add_linh_thach(1)
	check(not SaveManager.save_now() and _failures == ([1] as Array[int]), "báo save_failed")
	DirAccess.remove_absolute(blocked)
	check(SaveManager.load_slot(1) and GameState.linh_thach == 200, "file cũ còn nguyên")
	_clean(1)


func _test_slots() -> void:
	print("Ba ô, ô chơi gần nhất, xóa ô")
	check(SaveManager.latest() == null and SaveManager.read_all().size() == 3, "chưa có ô nào")
	for number: int in [1, 2, 3]:
		GameState.start_new(&"org_dao_si", &"", GameState.DEFAULT_PALETTE, "Người %d" % number)
		SaveManager.begin(number)
		_stamp(number, "2027-01-0%dT10:00:00" % (4 - number if number < 3 else 2))
	check(SaveManager.latest().slot == 1 and SaveManager.slot == 3, "ô 1 chơi gần đây nhất")
	check(SaveReader.new(SaveManager.read(2).data).section("player").text("name") == "Người 2", "mỗi ô một nhân vật")
	SaveManager.erase(1)
	check(SaveManager.read(1).state == SaveManager.State.EMPTY and not _exists(".bak") and SaveManager.latest().slot == 2, "xóa ô 1: hết cả bản dự phòng; còn lại ô 2 gần nhất")
	check(SaveManager.load_slot(2) and GameState.player_name == "Người 2" and SaveManager.slot == 2, "tải ô 2")
	GameState.start_new(&"org_vo_phu", &"", GameState.DEFAULT_PALETTE, "Người mới")
	SaveManager.begin(2)
	check(not FileAccess.file_exists(SaveManager.path_of(2) + ".bak"), "nhân vật mới đè lên ô cũ: không để lại bản dự phòng của người trước")
	_saves.clear()
	SaveManager.close()
	check(SaveManager.save_now() and _saves.is_empty(), "không chơi ô nào thì không ghi gì")
	for number: int in [1, 2, 3]:
		_clean(number)


## Mỗi bản save giữ một file mẫu; bản nào cũng phải tải được bằng game hiện tại.
func _test_fixtures() -> void:
	print("File mẫu của từng bản")
	for version: int in range(1, SaveManager.SAVE_VERSION + 1):
		var path := "%s/save_v%d.json" % [FIXTURES, version]
		var text := FileAccess.get_file_as_string(path)
		check(text != "", "có %s" % path)
		_write_text("", text)
		var record := SaveManager.read(1)
		check(record.state == SaveManager.State.READY and SaveReader.new(record.data).whole("save_version") == SaveManager.SAVE_VERSION, "bản %d: chuyển lên bản %d" % [version, SaveManager.SAVE_VERSION])
		check(SaveManager.load_slot(1), "tải được")
		check(GameState.player_name == "Mộ Dung Tuyết" and GameState.origin_id == &"org_kiem_khach" and GameState.difficulty == &"nghich_thien", "%s, %s, cấp %d" % [GameState.player_name, GameState.origin().name, GameState.level()])
		check(GameState.weapon_in_hand().data_id == &"wpn_khai_son_dao" and GameState.weapon_in_hand().enhance == 3, "vũ khí đang cầm")
		check(GameState.tan_niem_amount == 1800 and GameState.last_linh_dai == SHRINE and GameState.has_flag(&"f_h1_gap_lao_ngu"), "Tàn Niệm, Linh Đài, cờ")
		check(QuestManager.is_at(MAIN_QUEST, &"s3") and QuestManager.tracked == MAIN_QUEST, "nhiệm vụ đang làm dở")
		if version == 1:
			check(GameState.weapon_in_hand().art_id == &"art_ba_dao_tram" and GameState.weapon_in_hand().art_2_id == &"" and GameState.inner_art == &"", "bản 1: Bí Kỹ cũ còn nguyên, ô 2 trống, chưa có tâm pháp")
		else:
			check(GameState.weapon_in_hand().art_2_id == &"art_phong_bo" and GameState.inner_art == &"inn_tich_van", "ô Bí Kỹ 2 và tâm pháp còn nguyên")
		if version == SaveManager.SAVE_VERSION:
			# Trường nào mới thêm mà quên ghi vào file mẫu thì hiện ra ở đây
			_same(JSON.parse_string(text), SaveManager.snapshot(), "", ["saved_at", "game_version"])
		else:
			check(GameState.has_flask and GameState.flask_max > 0 and GameState.wake_level == "", "file từ trước S12C: có sẵn hồ lô, không dậy ở Mở đầu")
		# Ô lưu từ trước S12A chưa có giới tính
		var old: Dictionary = JSON.parse_string(text)
		(old["player"] as Dictionary).erase("gender")
		_put(1, old)
		check(SaveManager.load_slot(1) and GameState.gender == &"nam" and GameState.player_name == "Mộ Dung Tuyết", "file chưa ghi giới tính: nam, mọi thứ khác như cũ")
	_clean(1)


# --- Lúc chơi ---


func _test_autosave() -> void:
	print("Tự lưu đúng lúc")
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "Lữ khách")
	SaveManager.begin(1)
	_saves.clear()
	check(not (arena.get_node("HUD/%SaveIcon") as Control).modulate.a == 0.0, "biểu tượng lưu sáng lên")
	GameState.discover_linh_dai(SHRINE, "Linh Đài", SYSTEMS)
	GameState.rest_at(SHRINE)
	EventBus.boss_defeated.emit(&"boss_thu")
	await ticks(2)
	check(_saves == ([1] as Array[int]), "nghỉ và hạ boss cùng lúc: ghi một lần")
	check(_saved().section("world").text("last_linh_dai") == SHRINE, "trong file đã có Linh Đài vừa nghỉ")
	await _expect_save("hạ boss", func() -> void: EventBus.boss_defeated.emit(&"boss_thu"))
	await _expect_save("nhặt Tàn Niệm", func() -> void: EventBus.tan_niem_recovered.emit(5))
	await _expect_save("xong nhiệm vụ", func() -> void: QuestManager.force_complete(&"qst_hd_thiet_ty"))
	check(_saved().section("quests").section("qst_hd_thiet_ty").text("state") == "completed", "file ghi nhiệm vụ đã xong")
	await _expect_save("sang khu", func() -> void: EventBus.area_entered.emit(Level.active.area_id))
	_saves.clear()
	EventBus.area_entered.emit(&"vung_trong_khu")
	GameState.add_linh_thach(10)
	await ticks(3)
	check(_saves.is_empty(), "vào một vùng trong khu, nhặt tiền: chưa lưu")
	await _expect_save("bấm nút X của cửa sổ", func() -> void: SaveManager.notification(NOTIFICATION_WM_CLOSE_REQUEST))
	check(_saved().section("player").whole("linh_thach") == GameState.linh_thach, "số tiền vừa nhặt đã vào file")
	var played := GameState.play_time
	var from := Time.get_ticks_msec()
	await ticks(120)
	var passed_time := (Time.get_ticks_msec() - from) / 1000.0
	check(near(GameState.play_time - played, passed_time, 0.1), "thời gian chơi theo giờ thực: +%.2f, đồng hồ +%.2f" % [GameState.play_time - played, passed_time])
	TimeScale.hold_pause(&"thu", true)
	played = GameState.play_time
	for i: int in 30:
		await process_frame
	TimeScale.hold_pause(&"thu", false)
	check(GameState.play_time == played, "tạm dừng thì không tính")
	await ticks(70)
	check((arena.get_node("HUD/%SaveIcon") as Control).modulate.a == 0.0, "biểu tượng lưu đã tan")
	EventBus.save_failed.emit(1)
	var notice := arena.get_node("HUD/%Notice") as Label
	check(await wait_until(func() -> bool: return notice.text == "Không lưu được game", 4800), "không lưu được thì HUD báo")
	# Câu dài nhất xuống dòng, và vẫn nằm trên mấy thanh ở nửa dưới màn hình
	notice.text = "Bản lưu mới nhất bị hỏng, đã dùng bản trước đó"
	await ticks(2)
	check(notice.get_visible_line_count() == notice.get_line_count() and notice.get_line_count() <= 2 and notice.get_global_rect().end.y < 400.0, "câu báo dài nhất: %d dòng, tới %d" % [notice.get_line_count(), notice.get_global_rect().end.y])


func _test_death() -> void:
	print("Chết rồi tắt game ngay")
	GameState.add_linh_thach(700)
	var carried := GameState.linh_thach
	var spot := player.safe_spot
	player.health.apply_damage(info(99999.0))
	player.machine.transition_to(&"Dead", {"info": info()})
	# Vừa gục, chưa ngã xong nên Tàn Niệm chưa rơi
	check(GameState.linh_thach == carried, "đang ngã: tiền còn trên người")
	SaveManager.save_now()
	check(GameState.linh_thach == 0 and GameState.tan_niem_amount == carried, "tắt game lúc này: đã rơi thành Tàn Niệm")
	var world := _saved().section("world").section("tan_niem")
	check(_saved().section("player").whole("linh_thach") == 0 and world.whole("amount") == carried, "file ghi 0 Linh Thạch, Tàn Niệm %d" % world.whole("amount"))
	GameState.reset()
	check(SaveManager.load_slot(1), "mở lại")
	await _resume()
	var wisps := Level.active.get_children().filter(func(node: Node) -> bool: return node is TanNiem)
	check(wisps.size() == 1 and (wisps[0] as Node3D).global_position.distance_to(spot) < 0.1, "Tàn Niệm nằm đúng chỗ đã chết")
	check(GameState.linh_thach == 0 and not player.health.is_dead(), "Linh Thạch đang mang: 0, người còn sống")
	# Ngã xong như bình thường thì không rơi lần nữa
	GameState.add_linh_thach(50)
	player.health.apply_damage(info(99999.0))
	player.machine.transition_to(&"Dead", {"info": info()})
	_saves.clear()
	SaveManager.save_now()
	await wait_until(func() -> bool: return not player.health.is_dead(), 900)
	check(GameState.tan_niem_amount == 50 and GameState.linh_thach == 0, "lưu lúc ngã rồi chơi tiếp: chỉ rơi một lần (%d)" % GameState.tan_niem_amount)
	check(_saves.size() >= 2, "ngã xong lại tự lưu lần nữa")
	await wait_until(func() -> bool: return not SceneManager.is_busy and state() == "Idle", 300)


func _test_waiting_item() -> void:
	print("Vật phẩm truyện còn nằm dưới đất")
	var drop := (load("res://objects/loot_drop/loot_drop.tscn") as PackedScene).instantiate() as LootDrop
	drop.items = {&"key_tinh_hach_ha_ba": 1, &"mat_hac_thiet": 2}
	drop.position = Vector3(50, 0, 50)
	Level.active.add_child(drop)
	var iron := GameState.count_of(&"mat_hac_thiet")
	SaveManager.save_now()
	check(_saved().section("pending_items").whole("key_tinh_hach_ha_ba") == 1, "file ghi kèm Tinh Hạch chưa nhặt")
	check(SaveManager.load_slot(1) and GameState.has_item(&"key_tinh_hach_ha_ba") and GameState.count_of(&"mat_hac_thiet") == iron + 2, "tải lại: đã ở trong túi")
	await _resume()
	check(GameState.count_of(&"key_tinh_hach_ha_ba") == 1, "không bị nhân đôi khi khu cũ đóng lại")


func _test_resume() -> void:
	print("Tải lại: đứng dậy ở Linh Đài nghỉ gần nhất")
	var shrine := _shrine(SHRINE)
	player.place(Vector3(0.0, 0.0, 9.0), Vector3.BACK)
	player.health.apply_damage(info(50.0))
	GameState.use_flask()
	GameState.rest_at(SHRINE)
	GameState.use_flask()
	await ticks(3)
	SaveManager.save_now()
	GameState.reset()
	check(SaveManager.load_slot(1), "tải ô 1")
	await _resume()
	shrine = _shrine(SHRINE)
	check(player.global_position.distance_to(shrine.spawn_point()) < 0.5, "đứng ở %s" % SHRINE)
	check(player.health.current == player.health.max_health and GameState.flask_charges == GameState.flask_max, "máu đầy, hồ lô đầy")
	check(QuestManager.is_at(MAIN_QUEST, &"s1"), "nhiệm vụ đầu không bị nhận lại từ đầu")
	check(SaveManager.slot == 1, "chơi tiếp trên ô 1")
	# Chưa nghỉ ở đâu
	GameState.start_new(&"org_tang_nhan", &"", GameState.DEFAULT_PALETTE, "")
	SaveManager.begin(2)
	check(SaveManager.load_slot(2), "ô chưa nghỉ lần nào")
	await _resume()
	check(Level.active.scene_file_path == SYSTEMS and player.global_position.distance_to(Level.active.start.global_position) < 0.5, "về đầu khu mở đầu")


func _test_quick_save() -> void:
	print("F5 lưu nhanh, F9 tải nhanh")
	GameState.add_linh_thach(1234)
	var stones := GameState.linh_thach
	_saves.clear()
	press_key(KEY_F5)
	check(_saves == ([SaveManager.QUICK_SLOT] as Array[int]) and FileAccess.file_exists(SaveManager.path_of(0)), "F5 ghi vào file riêng")
	check(SaveManager.slot == 2, "ô đang chơi không đổi")
	GameState.add_linh_thach(1000)
	await process_frame
	press_key(KEY_F9)
	check(GameState.linh_thach == stones, "F9 về đúng lúc lưu: %d" % GameState.linh_thach)
	await wait_main()
	check(SaveManager.slot == SaveManager.NO_SLOT, "chơi tiếp trên bản lưu nhanh thì không ghi đè ô thật")
	var console := (load("res://tools/debug_console.tscn") as PackedScene).instantiate() as DebugConsole
	get_tree().current_scene.add_child(console)
	check(console.execute("save") == "Đã lưu nhanh", "lệnh save")
	GameState.add_linh_thach(1)
	check(console.execute("load") == "Đã tải lại" and GameState.linh_thach == stones, "lệnh load")
	await wait_main()
	_clean(0)
	check(not SaveManager.quick_load(), "chưa có bản lưu nhanh thì F9 không làm gì")
	check(not get_tree().paused, "game vẫn chạy")


# --- Hàm phụ ---


## Nhân vật có đủ mọi thứ cần lưu.
func _build_rich_character() -> void:
	GameState.start_new(&"org_kiem_khach", &"key_linh_qua_tu", &"pal_khoi_lam", "Mộ Dung Tuyết", &"nghich_thien", &"nu")
	GameState.set_wake_level("res://levels/prologue/phu_quan_trach.tscn")
	check(GameState.advance_realm(GameState.talent_options(GameState.next_realm())[0]), "đột phá")
	for attribute: StringName in [&"luc_dao", &"than_thuc", &"ngo_tinh"]:
		GameState.set_attribute(attribute, 20)
	GameState.add_play_time(5423.5)
	GameState.give_item(&"wpn_khai_son_dao", 1, {"enhance": 3, "affinity": &"aff_cuong", "art": &"art_ba_dao_tram"})
	GameState.equip(GameState.inventory.first(&"wpn_khai_son_dao").uid, &"weapon_2")
	GameState.swap_weapon()
	GameState.give_item(&"tsm_huyet_ngoc")
	GameState.equip(GameState.inventory.first(&"tsm_huyet_ngoc").uid, &"talisman_1")
	GameState.give_item(&"mat_hac_thiet", 5)
	GameState.give_item(&"con_hoi_xuan_dan", 3, {"grade": 2})
	GameState.give_item(&"con_hoi_xuan_dan", 2)
	GameState.give_item(&"tool_dinh_than_phu")
	GameState.give_item(&"key_linh_lo", 2)
	GameState.upgrade_flask(&"key_linh_lo")
	GameState.give_item(&"add_cuong_luc")
	GameState.set_additive(1, &"add_cuong_luc")
	GameState.give_item(&"spl_hoa_phu")
	GameState.equip_spell(&"spl_hoa_phu")
	GameState.assign_radial(3, &"tool_dinh_than_phu")
	GameState.assign_radial(6, &"con_hoi_xuan_dan")
	GameState.select_radial(3)
	GameState.add_linh_thach(2000)
	check(GameState.buy(&"vnd_cho_trai", &"con_hoi_xuan_dan", 2), "mua hàng có hạn")
	GameState.discover_linh_dai(SHRINE, "Linh Đài Bến Nước", SYSTEMS)
	GameState.last_linh_dai = SHRINE
	GameState.set_flag(&"f_thu_co")
	GameState.set_flag(&"f_thu_tat", false)
	GameState.set_flag(&"f_thu_so", 7)
	GameState.mark_gathered(&"gather_go_hoang_01", false)
	GameState.add_kills(&"enm_thuy_tac", 34)
	GameState.change_dao_tam(-15)
	GameState.change_di_hoa(4)
	GameState.change_reputation(&"fac_tan_tu", 2)
	GameState.record_choice(&"tieng_sao_giai_thoat")
	QuestManager.start(&"qst_hd_thiet_ty")
	QuestManager.start(&"qst_phu_h1_tieng_sao")
	QuestManager.force_complete(&"qst_phu_h1_tieng_sao")
	QuestManager.track(&"qst_hd_thiet_ty")


## So hai cây dữ liệu theo nghĩa của JSON: 3 và 3.0 là một. Chỉ báo những chỗ khác.
func _same(a: Variant, b: Variant, where: String, skip: Array[String] = []) -> void:
	var differences: PackedStringArray = []
	_compare(a, b, where, skip, differences)
	check(differences.is_empty(), "%s giữ nguyên%s" % [where if where != "" else "cả file", "" if differences.is_empty() else ": " + "; ".join(differences)])


func _compare(a: Variant, b: Variant, where: String, skip: Array[String], differences: PackedStringArray) -> void:
	if a is Dictionary and b is Dictionary:
		var keys := {}
		for key: Variant in (a as Dictionary).keys() + (b as Dictionary).keys():
			keys[String(key)] = true
		for key: String in keys:
			if not skip.has(key):
				_compare(a.get(key, "(thiếu)"), b.get(key, "(thiếu)"), "%s/%s" % [where, key], skip, differences)
	elif a is Array and b is Array and a.size() == b.size():
		for i: int in a.size():
			_compare(a[i], b[i], "%s[%d]" % [where, i], skip, differences)
	elif (a is int or a is float) and (b is int or b is float):
		if not is_equal_approx(a, b):
			differences.append("%s: %s → %s" % [where, a, b])
	elif typeof(a) != typeof(b) or a != b:
		differences.append("%s: %s → %s" % [where, a, b])


func _origin_level(id: StringName) -> int:
	var level := GameState.level()
	var origin := Database.get_data(id) as OriginData
	check(origin.attributes() == GameState.attributes, "thuộc tính là của xuất thân")
	return level


## Ô 1 có bản dự phòng 100 Linh Thạch và bản mới 200.
func _two_saves() -> void:
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "")
	GameState.add_linh_thach(100)
	SaveManager.begin(1)
	GameState.add_linh_thach(100)
	check(SaveManager.save_now() and _exists(".bak"), "ghi hai lần: có bản dự phòng")


## Thứ tự của nhiệm vụ rồi tới Linh Đài; từ điển so bằng nhau thì không xét thứ tự.
func _order(data: Dictionary) -> Array:
	return (data["quests"] as Dictionary).keys() + ((data["world"] as Dictionary)["discovered_linh_dai"] as Dictionary).keys()


func _saved() -> SaveReader:
	return SaveReader.new(SaveManager.read(SaveManager.slot).data)


func _put(number: int, data: Dictionary) -> void:
	_clean(number)
	var file := FileAccess.open(SaveManager.path_of(number), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))


## Ghi thẳng vào một file của ô 1.
func _write_text(ending: String, text: String) -> void:
	var file := FileAccess.open(SaveManager.path_of(1) + ending, FileAccess.WRITE)
	file.store_string(text)


func _exists(ending: String) -> bool:
	return FileAccess.file_exists(SaveManager.path_of(1) + ending)


func _stamp(number: int, at: String) -> void:
	var data := SaveManager.read(number).data
	data["saved_at"] = at
	var file := FileAccess.open(SaveManager.path_of(number), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))


func _clean(number: int) -> void:
	for ending: String in [".tmp", "", ".bak"]:
		DirAccess.remove_absolute(SaveManager.path_of(number) + ending)


func _expect_save(what: String, action: Callable) -> void:
	_saves.clear()
	action.call()
	await ticks(2)
	check(_saves == ([1] as Array[int]), "%s: tự lưu" % what)


func _resume() -> void:
	SceneManager.resume()
	await wait_main()


func _shrine(id: StringName) -> LinhDai:
	for node: Node in get_tree().get_nodes_in_group(LinhDai.GROUP):
		if (node as LinhDai).linh_dai_id == id:
			return node as LinhDai
	return null
