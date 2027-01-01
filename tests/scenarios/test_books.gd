extends "kit.gd"
## Sách công pháp và hai Bí Kỹ trên một vũ khí (S12B-02, S12B-03; docs/dac-ta/cong-phap.md, mục 1, 2). Chạy
## thêm --fixed-fps 60.

var _pause: PauseMenu
var _bag: InventoryMenu
var _rest: RestMenu
var _arts: ArtMenu
# Chỗ đứng lúc mở cảnh, ngoài đấu trường: vào trong là Hà Bá đánh
var _home := Vector3.ZERO


func scene_path() -> String:
	return "res://levels/test/test_boss_ha_ba.tscn"


func run() -> void:
	_pause = arena.get_node("PauseMenu")
	_bag = _pause.get_node("%InventoryMenu")
	_rest = arena.get_node("RestMenu")
	_arts = _rest.get_node("%ArtMenu")
	_home = player.global_position
	_check_lessons()
	_check_reading()
	_check_known()
	_check_drops()
	_check_slots()
	_check_saved()
	await _check_reading_from_bag()
	await _check_tap_and_hold()
	await _check_single_art()
	await _check_own_button()
	await _check_hud()
	await _check_art_menu()


func _check_lessons() -> void:
	print("Cuốn nào dạy món gì")
	var ids := Database.ids("bok_")
	check(ids.size() == 27, "%d cuốn" % ids.size())
	var wrong := PackedStringArray()
	for id: StringName in ids:
		var book := Database.get_data(id) as BookData
		var lesson := GameState.lesson_of(book)
		if lesson == null or not book.name.ends_with(lesson.name):
			wrong.append(id)
	check(wrong.is_empty(), "cuốn nào cũng có món để dạy, tên sách đúng tên món: %s" % ", ".join(wrong))


func _check_reading() -> void:
	print("Đọc sách")
	_start()
	var read: Array[StringName] = []
	var note := func(id: StringName) -> void: read.append(id)
	EventBus.book_read.connect(note)
	check(_read(&"bok_phong_bo") == GameState.BookResult.READY, "Võ Phổ: học xong lắp luôn")
	var weapon := GameState.weapon_in_hand()
	check(not GameState.has_item(&"bok_phong_bo") and GameState.has_item(&"art_phong_bo"), "mất sách, được Bí Kỹ")
	check(weapon.art_id == &"art_nhat_thiem" and weapon.art_2_id == &"art_phong_bo", "vào ô trống đầu tiên: %s, %s" % [weapon.art_id, weapon.art_2_id])
	check(_read(&"bok_huyet_anh") == GameState.BookResult.LEARNED and weapon.art_2_id == &"art_phong_bo", "hai ô đều đầy: học được, không thay chiêu đang mang")
	check(_read(&"bok_ba_dao_tram") == GameState.BookResult.LEARNED, "Bí Kỹ không hợp kiếm: học được, chưa lắp")
	check(_read(&"bok_chuong_tam_loi") != GameState.BookResult.REFUSED and GameState.has_item(&"spl_chuong_tam_loi"), "Pháp Quyển: biết Chưởng Tâm Lôi")
	check(_read(&"bok_tuy_phong") == GameState.BookResult.READY and GameState.inner_art == &"inn_tuy_phong", "Tâm Quyết đầu tiên: vận dụng luôn")
	check(_read(&"bok_ban_thach") == GameState.BookResult.LEARNED and GameState.inner_art == &"inn_tuy_phong", "cuốn sau: học được, tâm pháp đang dùng giữ nguyên")
	check(read.size() == 6 and read[0] == &"bok_phong_bo", "báo book_read %d lần" % read.size())
	EventBus.book_read.disconnect(note)


func _check_known() -> void:
	print("Cuốn đã học")
	GameState.give_item(&"bok_phong_bo")
	var copy := _find(&"bok_phong_bo")
	check(not GameState.can_read(copy.data() as BookData), "không đọc lại được")
	check(GameState.read_book(copy.uid) == GameState.BookResult.REFUSED and GameState.has_item(&"bok_phong_bo"), "đọc thử: bị từ chối, sách còn nguyên")
	check(GameState.can_sell(copy.uid), "bán được")
	check(not GameState.can_sell(_find(&"inn_tuy_phong").uid), "tâm pháp đang vận dụng thì không bán được")
	GameState.give_item(&"bok_phong_bo")
	check(GameState.inventory.count_of(&"bok_phong_bo") == 2, "nhặt cuốn thứ hai: gộp chồng")


func _check_drops() -> void:
	print("Quái chỉ rơi cuốn chưa có, ưu tiên cuốn hợp vũ khí")
	var kept := GameState.to_dict()
	var table := Database.get_data(&"loot_thuy_tac_tinh_anh") as LootTableData
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_start()
	check(_books_in(table, rng) == ([&"bok_xuat_phong"] as Array[StringName]), "cầm kiếm: rơi Xuất Phong")
	GameState.start_new(&"org_vo_phu", &"", GameState.DEFAULT_PALETTE, "")
	check(_books_in(table, rng) == ([&"bok_quyen_lang_dao"] as Array[StringName]), "cầm đại đao: rơi Quyển Lãng Đao")
	GameState.start_new(&"org_tang_nhan", &"", GameState.DEFAULT_PALETTE, "")
	var got: Array[StringName] = []
	for i: int in 4:
		for id: StringName in _books_in(table, rng):
			got.append(id)
			if i % 2 == 0:
				_read(id)
			else:
				GameState.give_item(id)
	check(got.size() == 3 and got[0] == &"bok_bat_phuong_con", "cầm côn, hạ bốn con: %s rồi thôi" % ", ".join(got))
	check((Database.get_data(&"vnd_cho_trai") as VendorData).entry_of(&"bok_nghich_trieu_kiem") != null, "người bán có Nghịch Triều Kiếm")
	_start()
	GameState.add_linh_thach(5000)
	check(GameState.buy(&"vnd_cho_trai", &"bok_nghich_trieu_kiem") and GameState.linh_thach == 4100, "mua một cuốn: 900 Linh Thạch")
	check(not GameState.buy(&"vnd_cho_trai", &"bok_nghich_trieu_kiem"), "chỉ có một cuốn")
	GameState.give_item(&"art_liet_dia_tram")
	check(not GameState.buy(&"vnd_cho_trai", &"bok_liet_dia_tram") and GameState.linh_thach == 4100, "chiêu đã học thì không bán, không mất tiền")
	GameState.from_dict(kept)


func _books_in(table: LootTableData, rng: RandomNumberGenerator) -> Array[StringName]:
	var result: Array[StringName] = []
	for id: StringName in table.roll(rng, 1.0, GameState.loot_rank):
		if Database.get_data(id) is BookData:
			result.append(id)
	return result


func _check_slots() -> void:
	print("Hai ô Bí Kỹ")
	var weapon := GameState.weapon_in_hand()
	check(GameState.set_art(weapon.uid, &"art_phong_bo", 0) and weapon.art_id == &"art_phong_bo" and weapon.art_2_id == &"art_nhat_thiem", "lắp chiêu đang ở ô kia: hai ô đổi chỗ")
	check(GameState.set_art(weapon.uid, &"art_huyet_anh", 1) and weapon.art_2_id == &"art_huyet_anh" and weapon.art_id == &"art_phong_bo", "ô 2 nhận chiêu mới, ô 1 giữ nguyên")
	check(not GameState.set_art(weapon.uid, &"art_ba_dao_tram", 1), "chiêu không hợp: từ chối")
	check(not GameState.set_art(weapon.uid, &"art_luu_van_kiem_y", 1), "chiêu chưa học: từ chối")
	check(not GameState.can_sell(_find(&"art_huyet_anh").uid), "chiêu đang ở ô 2 thì không bán được")


func _check_saved() -> void:
	print("Lưu rồi tải lại")
	var before := GameState.to_dict()
	var text := JSON.stringify(before)
	GameState.start_new(&"org_vo_phu", &"", GameState.DEFAULT_PALETTE, "")
	check(GameState.inner_art == &"" and not GameState.has_item(&"art_phong_bo"), "nhân vật mới thì chưa học gì")
	check(GameState.from_dict(JSON.parse_string(text) as Dictionary), "tải lại")
	var weapon := GameState.weapon_in_hand()
	check(weapon.art_id == &"art_phong_bo" and weapon.art_2_id == &"art_huyet_anh", "hai ô còn nguyên: %s, %s" % [weapon.art_id, weapon.art_2_id])
	check(GameState.inner_art == &"inn_tuy_phong" and GameState.has_item(&"inn_ban_thach"), "tâm pháp còn nguyên")
	check(GameState.has_item(&"art_ba_dao_tram") and GameState.has_item(&"spl_chuong_tam_loi") and GameState.inventory.count_of(&"bok_phong_bo") == 2, "chiêu, phép, sách chưa đọc còn nguyên")


func _check_reading_from_bag() -> void:
	print("Đọc trong Túi Càn Khôn")
	_start()
	GameState.give_item(&"bok_phong_bo")
	await _pad(JOY_BUTTON_START)
	for i: int in 2:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(_bag.visible, "mở túi")
	for i: int in 9:
		await _focus_item(&"bok_phong_bo")
		if _focused_book():
			break
		await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	var shown := _texts(_bag.get_node("%Details"))
	check(shown.contains("Võ Phổ: Phong Bộ") and shown.contains("Lùi nhanh"), "chi tiết sách kể chiêu sẽ học")
	await _pad(JOY_BUTTON_A)
	var focus := root.gui_get_focus_owner() as Button
	check(focus != null and focus.text == "Đọc", "A: việc đầu tiên là Đọc")
	await _pad(JOY_BUTTON_A)
	check(GameState.has_item(&"art_phong_bo") and not GameState.has_item(&"bok_phong_bo"), "A nữa: đã học")
	var message := (_bag.get_node("%Message") as Label).text
	check(message.contains("Phong Bộ") and message.to_lower().contains("giữ"), "chỉ luôn cách dùng: %s" % message)
	while get_tree().paused:
		await _pad(JOY_BUTTON_B)
	await ticks(3)


func _check_tap_and_hold() -> void:
	print("Bấm ra chiêu 1, giữ ra chiêu 2")
	await _two_arts()
	var wrong := 0
	for device: String in ["pad", "mouse"]:
		for held: int in [1, 3, 6, 10, 13]:
			if await _art_after(held, device) != &"art_nhat_thiem":
				wrong += 1
	check(wrong == 0, "nhấn từ 1 đến 13 khung, tay cầm và chuột: luôn ra chiêu 1 (%d lần sai)" % wrong)
	wrong = 0
	for device: String in ["pad", "mouse"]:
		for held: int in [17, 20, 30, 60]:
			if await _art_after(held, device) != &"art_phong_bo":
				wrong += 1
	check(wrong == 0, "giữ từ 17 khung trở lên: luôn ra chiêu 2 (%d lần sai)" % wrong)
	await _ready_up()
	send(&"art", true, "pad")
	var frames := await wait_state(["Art"], 40)
	send(&"art", false, "pad")
	check(frames >= 14 and frames <= 18, "giữ: chiêu 2 ra sau %d khung, không đợi thả nút (%s)" % [frames, state()])
	await wait_state(["Idle"], 200)
	await ticks(20)
	check(state() == "Idle", "thả nút sau khi chiêu 2 đã ra: không ra thêm chiêu 1")
	await _ready_up()
	await tap(&"attack", 2, "pad")
	await ticks(14)
	await tap(&"art", 3, "pad")
	await wait_state(["Art"], 60)
	check(state() == "Art" and _running_art() == &"art_nhat_thiem", "bấm giữa đòn đánh: nối sang chiêu 1")
	await wait_state(["Idle"], 200)
	await _ready_up()
	await tap(&"attack", 2, "pad")
	send(&"art", true, "pad")
	await wait_state(["Art"], 80)
	check(state() == "Art" and _running_art() == &"art_phong_bo", "giữ giữa đòn đánh: nối sang chiêu 2")
	send(&"art", false, "pad")
	await wait_state(["Idle"], 200)


func _check_single_art() -> void:
	print("Một chiêu thì bấm là ra ngay")
	_start()
	await _ready_up()
	send(&"art", true, "pad")
	var frames := await wait_state(["Art"], 30)
	check(frames <= 2 and _running_art() == &"art_nhat_thiem", "ra sau %d khung dù còn giữ nút" % frames)
	send(&"art", false, "pad")
	await wait_state(["Idle"], 200)
	var weapon := GameState.weapon_in_hand()
	GameState.give_item(&"art_phong_bo")
	GameState.set_art(weapon.uid, &"art_phong_bo", 1)
	weapon.put_art(0, &"")
	EventBus.equipment_changed.emit()
	await ticks(2)
	check(player.loadout.art_2 == null and await _art_after(2, "pad") == &"art_phong_bo", "chỉ ô 2 có chiêu: bấm là ra chiêu đó")


func _check_own_button() -> void:
	print("Chiêu 2 ở nút riêng")
	await _two_arts()
	Settings.change("gameplay", "art_2_button", true)
	await _ready_up()
	send(&"art", true, "pad")
	var frames := await wait_state(["Art"], 30)
	check(frames <= 2 and _running_art() == &"art_nhat_thiem", "nút Bí Kỹ: chiêu 1 ra ngay (%d khung), giữ cũng vậy" % frames)
	await ticks(30)
	send(&"art", false, "pad")
	await wait_state(["Idle"], 200)
	for device: String in ["pad", "key"]:
		await _ready_up()
		await _tap_art_2(device)
		await wait_state(["Art"], 10)
		check(state() == "Art" and _running_art() == &"art_phong_bo", "nút riêng (%s): chiêu 2" % device)
		await wait_state(["Idle"], 200)
	Settings.change("gameplay", "art_2_button", false)
	await _ready_up()
	await _tap_art_2("pad")
	await ticks(20)
	check(state() == "Idle", "tắt đi: nút riêng không làm gì (%s)" % state())


func _check_hud() -> void:
	print("Hai ô trên HUD")
	await _two_arts()
	var hud := arena.get_node("HUD") as Hud
	var slot := hud.get_node("%Art2Slot") as ActionSlot
	await ticks(2)
	check(slot.visible and _texts(slot).contains("Giữ") and _texts(slot).contains("10"), "ô chiêu 2: nhãn Giữ, tốn 10: %s" % _texts(slot).replace("\n", " "))
	Settings.change("gameplay", "art_2_button", true)
	await ticks(2)
	check(not _texts(slot).contains("Giữ"), "nút riêng thì ghi tên nút: %s" % _texts(slot).replace("\n", " "))
	Settings.change("gameplay", "art_2_button", false)
	_start()
	await ticks(2)
	check(not slot.visible, "một chiêu thì ẩn ô 2")


func _check_art_menu() -> void:
	print("Lắp ô 2 ở Linh Đài bằng tay cầm")
	_start()
	GameState.give_item(&"art_phong_bo")
	player.start_rest("Thử")
	await ticks(5)
	(_rest.get_node("%ArtsButton") as Control).grab_focus()
	await _pad(JOY_BUTTON_A)
	check(_arts.visible, "mở màn Bí Kỹ")
	await _pad(JOY_BUTTON_A)
	_arts._slots.grab_focus()
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_texts(_arts.get_node("%Arts")).contains("Ô 1") and _arts._slot == 1, "sang phải ở nút chọn ô: đang lắp ô 2")
	for row: Control in _arts.get_node("%Arts").get_children():
		if _texts(row).contains("Phong Bộ"):
			row.grab_focus()
	await _pad(JOY_BUTTON_A)
	var weapon := GameState.weapon_in_hand()
	check(weapon.art_id == &"art_nhat_thiem" and weapon.art_2_id == &"art_phong_bo", "A: Phong Bộ vào ô 2, ô 1 giữ nguyên")
	check(_texts(_arts.get_node("%Arts")).contains("Ô 2"), "danh sách ghi chiêu nào ở ô nào")
	player.end_rest()
	await wait_state(["Idle"], 100)


func _start() -> void:
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "")


## Kiếm Khách mang Nhất Thiểm ở ô 1, Phong Bộ ở ô 2.
func _two_arts() -> void:
	_start()
	GameState.give_item(&"art_phong_bo")
	GameState.set_art(GameState.weapon_in_hand().uid, &"art_phong_bo", 1)
	await ticks(2)


func _ready_up() -> void:
	await reset_player(_home, Vector3.BACK)


## Nhấn nút Bí Kỹ chừng này khung rồi thả: chiêu nào đã ra.
func _art_after(held: int, device: String) -> StringName:
	await _ready_up()
	send(&"art", true, device)
	var used := &""
	for i: int in held + 30:
		if i == held:
			send(&"art", false, device)
		await physics_frame
		if state() == "Art" and used == &"":
			used = _running_art()
	await wait_state(["Idle"], 200)
	return used


## Nút riêng của chiêu 2: cò trái trên tay cầm, phím C trên bàn phím.
func _tap_art_2(device: String) -> void:
	if device == "key":
		await tap(&"art_2", 2, device)
		return
	for value: float in [1.0, 0.0] as Array[float]:
		var event := InputEventJoypadMotion.new()
		event.axis = JOY_AXIS_TRIGGER_LEFT
		event.axis_value = value
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await ticks(2)


func _running_art() -> StringName:
	return (player.machine.current as Node).get("_art").id if state() == "Art" else &""


func _read(id: StringName) -> GameState.BookResult:
	GameState.give_item(id)
	return GameState.read_book(_find(id).uid)


func _find(id: StringName) -> ItemInstance:
	for item: ItemInstance in GameState.inventory.items:
		if item.data_id == id:
			return item
	return null


func _focus_item(id: StringName) -> void:
	var item := _find(id)
	if item != null and _bag._slots.has(item.uid):
		_bag._slots[item.uid].grab_focus()
	await process_frame


func _focused_book() -> bool:
	var item := _find(&"bok_phong_bo")
	return _bag._slots.has(item.uid) and _bag._slots[item.uid].has_focus()


func _texts(node: Node) -> String:
	var texts := PackedStringArray()
	for label: Node in node.find_children("*", "Label", true, false):
		if (label as Label).is_visible_in_tree():
			texts.append((label as Label).text)
	return "\n".join(texts)


func _pad(button: JoyButton) -> void:
	await process_frame
	press_pad(button)
	await ticks(1)
