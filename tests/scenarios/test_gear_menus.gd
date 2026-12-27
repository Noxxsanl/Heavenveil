extends "kit.gd"
## Các màn đồ đạc bằng tay cầm và chuột: Trang bị, Túi Càn Khôn, Tâm Khiếu, Bí Kỹ, Đột phá, Tẩy tủy (S9-05,
## S9-07; docs/dac-ta/trang-bi-va-che-tao.md, mục 1, 2, 5, 6). Bố cục thì test_gear_layout đo. Chạy thêm
## --fixed-fps 60.

var _pause: PauseMenu
var _rest: RestMenu
var _gear: EquipmentMenu
var _bag: InventoryMenu
var _spells: SpellMenu
var _arts: ArtMenu


func scene_path() -> String:
	return "res://levels/test/test_boss_ha_ba.tscn"


func run() -> void:
	_pause = arena.get_node("PauseMenu")
	_rest = arena.get_node("RestMenu")
	_gear = _pause.get_node("%EquipmentMenu")
	_bag = _pause.get_node("%InventoryMenu")
	_spells = _rest.get_node("%SpellMenu")
	_arts = _rest.get_node("%ArtMenu")
	await _check_equipment_menu()
	await _check_inventory_menu()
	await _check_use_from_bag()
	await _check_assign()
	await _check_spell_menu()
	await _check_art_menu()
	await _check_no_weapon()
	await _check_breakthrough()
	await _check_respec()
	await _check_mouse()


func _check_equipment_menu() -> void:
	print("Bảng trang bị bằng tay cầm")
	GameState.start_new(&"org_kiem_khach", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")
	GameState.give_item(&"wpn_khai_son_dao")
	GameState.give_item(&"arm_thiet_giap_than")
	await _open_from_pause(1)
	check(_gear.visible and _focus() == _gear.get_node("%Rows").get_child(0), "mở ra đứng ở ô Vũ khí")
	check(_text(_gear, "%Table").contains("Kiểu né"), "bảng chỉ số có Kiểu né")
	await _pad(JOY_BUTTON_A)
	var grid := _gear.get_node("%Candidates") as Container
	check(_focus() == grid.get_child(0) and grid.get_child_count() == 3, "A: sang lưới, có Cởi ra và 2 vũ khí")
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	var shown := _text(_gear, "%Details")
	check(shown.contains("Khai Sơn Đao") and (_gear.get_node("%Message") as Label).text.begins_with("! Thiếu"), "xem Khai Sơn Đao: %s" % (_gear.get_node("%Message") as Label).text)
	check(_text(_gear, "%Table").contains("→"), "bảng so sánh có mũi tên thay đổi")
	check(_colors(_gear.get_node("%Table")) > 0, "có dòng tô xanh, đỏ")
	check(GameState.equipped(&"weapon_1").data_id == &"wpn_thanh_phong_kiem", "mới xem, chưa đổi")
	await _pad(JOY_BUTTON_A)
	check(GameState.equipped(&"weapon_1").data_id == &"wpn_khai_son_dao" and player.loadout.weapon.id == &"wpn_khai_son_dao", "A: cầm Khai Sơn Đao")
	check(_focus() == _gear.get_node("%Rows").get_child(0), "về lại ô Vũ khí")
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_B)
	check(_gear.visible and _focus() == _gear.get_node("%Rows").get_child(0), "B trong lưới: chỉ lùi về cột ô")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	check(GameState.equipped(&"weapon_2") != null, "xuống ô Vũ khí 2, lắp món đầu: %s" % GameState.equipped(&"weapon_2").data_id)
	var load_before := player.loadout.load_kind()
	_gear.get_node("%Rows").get_child(StatNames.EQUIP_SLOTS.find(&"body")).grab_focus()
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_A)
	_keep_real_load()
	check(GameState.equipped(&"body").data_id == &"arm_thiet_giap_than", "mặc thiết giáp; né %s → %s" % [load_before, player.loadout.load_kind()])
	await _pad(JOY_BUTTON_B)
	check(_pause.visible and _focus().name == "Equipment", "B: về Tạm dừng, đúng nút")
	await _pad(JOY_BUTTON_B)
	check(not get_tree().paused, "B: chơi tiếp")


func _check_inventory_menu() -> void:
	print("Túi Càn Khôn bằng tay cầm")
	GameState.start_new(&"org_kiem_khach", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")
	GameState.give_item(&"wpn_khai_son_dao")
	GameState.give_item(&"con_hoi_xuan_dan", 3)
	GameState.give_item(&"con_tui_linh_thach", 2)
	await _open_from_pause(2)
	var grid := _bag.get_node("%Grid") as Container
	var tab := _bag.get_node("%TabName") as Label
	check(tab.text == "Vũ khí" and _focus() == grid.get_child(0), "mở ra ở tab %s, món đầu" % tab.text)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_A)
	var actions := _bag.get_node("%Actions") as Container
	check(actions.visible and _focus() == actions.get_child(0), "A: hiện việc làm được: %s" % _buttons(actions))
	await _pad(JOY_BUTTON_B)
	check(not actions.visible and _focus() == grid.get_child(1), "B: về lại đúng món")
	await _pad(JOY_BUTTON_DPAD_LEFT)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	check(player.loadout.weapon.id == &"wpn_khai_son_dao", "mặc vào ô Vũ khí 1")
	for i: int in 6:
		await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	check(tab.text == "Tiêu hao", "RB sáu lần: tab %s" % tab.text)
	await _press(KEY_Q)
	await _press(KEY_E)
	check(tab.text == "Tiêu hao", "Q rồi E: vẫn tab %s" % tab.text)
	await _focus_item(&"con_tui_linh_thach")
	await _pad(JOY_BUTTON_A)
	var before := GameState.linh_thach
	await _pad(JOY_BUTTON_A)
	check(GameState.linh_thach > before and GameState.count_of(&"con_tui_linh_thach") == 1 and _bag.visible, "Túi Linh Thạch mở ngay trong túi: +%d" % (GameState.linh_thach - before))
	for i: int in 2:
		await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	check(tab.text == "Vật phẩm truyện" and _text(_bag, "%Details").contains("Chìa Đá Cổ"), "tab cuối: %s" % tab.text)
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	check(tab.text == "Vũ khí", "RB nữa thì quay vòng")
	await _pad(JOY_BUTTON_START)
	check(get_tree().paused, "Start trong túi không làm mất chỗ")
	await _pad(JOY_BUTTON_B)
	await _pad(JOY_BUTTON_B)
	check(not get_tree().paused, "B hai lần thì ra tới trận")


func _check_use_from_bag() -> void:
	print("Dùng đan từ trong túi")
	await reset_player(player.global_position)
	player.health.current = 100.0
	await _open_from_pause(2)
	for i: int in 6:
		await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	await _focus_item(&"con_hoi_xuan_dan")
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	check(not get_tree().paused and not _pause.visible and not _bag.visible, "chọn Dùng: mọi menu đóng, game chạy tiếp")
	check(await wait_state(["UseItem"], 10) >= 0, "nhân vật uống đan")
	await wait_state(["Idle"], 200)
	check(player.health.current > 100.0 and GameState.count_of(&"con_hoi_xuan_dan") == 2, "Khí Huyết lên %.0f, còn 2 viên" % player.health.current)


func _check_assign() -> void:
	print("Gán vào vòng chọn")
	await _open_from_pause(2)
	check((_bag.get_node("%TabName") as Label).text == "Tiêu hao", "mở lại thì vẫn ở tab lần trước")
	await _focus_item(&"con_hoi_xuan_dan")
	await _pad(JOY_BUTTON_A)
	var actions := _bag.get_node("%Actions") as Container
	for i: int in actions.get_child_count() - 1:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	var ring := _bag.get_node("%Ring") as RadialRing
	var slot := ring.slots.find(_focus() as ItemSlot)
	check(ring.is_visible_in_tree() and slot >= 0 and GameState.radial[slot] == &"", "mở vòng, đứng ở ô trống đầu tiên: %d" % slot)
	# Từ mỗi ô, D-pad bốn hướng tới được những ô nào; đi mãi phải tới đủ tám ô
	for from: int in ring.slots.size():
		var seen: Array[Control] = [ring.slots[from]]
		for at: Control in seen:
			for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
				var next := at.find_valid_focus_neighbor(side)
				if next is ItemSlot and not seen.has(next):
					seen.append(next)
		check(seen.size() == 8, "từ ô %d, D-pad tới được %d ô" % [from, seen.size()])
	check(await _steps(ring, [JOY_BUTTON_DPAD_DOWN]) >= 0, "bấm D-pad thật thì sang ô khác")
	ring.slots[5].grab_focus()
	await _pad(JOY_BUTTON_A)
	check(GameState.radial[5] == &"con_hoi_xuan_dan" and _bag.get_node("%BrowsePage").visible, "gán vào ô 5, về lưới")
	await _pad(JOY_BUTTON_B)
	await _pad(JOY_BUTTON_B)
	await ticks(5)


func _check_spell_menu() -> void:
	print("Tâm Khiếu ở Linh Đài")
	for id: StringName in [&"spl_phi_tieu_phu", &"spl_hoa_phu", &"spl_chuong_tam_loi"]:
		GameState.give_item(id)
	GameState.equip_spell(&"spl_phi_tieu_phu")
	await _open_rest("SpellsButton")
	var rows := _spells.get_node("%Rows") as Container
	check(_spells.visible and rows.get_child_count() == 3 and _focus() == rows.get_child(0), "ba phép đã học")
	var count := _spells.get_node("%Count") as Label
	var message := _spells.get_node("%Message") as Label
	check(count.text == "Đã dùng 1 trong 2 khiếu", count.text)
	await _pick(rows, "Hỏa Phù")
	check(GameState.spells.has(&"spl_hoa_phu") and GameState.radial.has(&"spl_hoa_phu"), message.text)
	await _pick(rows, "Chưởng Tâm Lôi")
	check(not GameState.spells.has(&"spl_chuong_tam_loi"), "%s: %s" % [count.text, message.text])
	await _pick(rows, "Phi Tiêu Phù")
	await _pick(rows, "Hỏa Phù")
	check(GameState.spells.is_empty() and not GameState.radial.has(&"spl_hoa_phu"), "chọn phép đang lắp thì tháo: %s" % message.text)
	await _pick(rows, "Chưởng Tâm Lôi")
	check(GameState.spells == ([&"spl_chuong_tam_loi"] as Array[StringName]), message.text)
	await _pad(JOY_BUTTON_B)
	check(_rest.visible and _focus().name == "SpellsButton", "B: về menu Linh Đài")
	await _leave_rest()


func _check_art_menu() -> void:
	print("Bí Kỹ, Phú Linh ở Linh Đài; nút Y dùng đúng Bí Kỹ vừa lắp")
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "")
	GameState.give_item(&"art_phong_bo")
	await _open_rest("ArtsButton")
	var weapons := _arts.get_node("%Weapons") as Container
	var arts := _arts.get_node("%Arts") as Container
	check(_arts.visible and _focus() == weapons.get_child(0), "đứng ở vũ khí đang cầm")
	var names := PackedStringArray()
	for row: Control in arts.get_children():
		names.append(_label_texts(row)[0])
	check(names.has("Phong Bộ"), "lắp được: %s" % ", ".join(names))
	await _pad(JOY_BUTTON_A)
	check(_focus() == arts.get_child(0), "A: sang danh sách Bí Kỹ")
	(arts.get_child(names.find("Phong Bộ")) as Control).grab_focus()
	await _pad(JOY_BUTTON_A)
	check(GameState.equipped(&"weapon_1").art_id == &"art_phong_bo", (_arts.get_node("%Message") as Label).text)
	var choice: ChoiceButton = null
	for child: Node in _arts.get_node("%AffinityBox").get_children():
		if child is ChoiceButton:
			choice = child
	choice.grab_focus()
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(GameState.equipped(&"weapon_1").affinity != &"", "phải: Phú Linh %s" % GameState.equipped(&"weapon_1").affinity)
	await _pad(JOY_BUTTON_DPAD_LEFT)
	check(GameState.equipped(&"weapon_1").affinity == &"", "trái: gỡ ra")
	await _pad(JOY_BUTTON_B)
	check(_arts.visible and _focus() == weapons.get_child(0), "B: về danh sách vũ khí")
	await _pad(JOY_BUTTON_B)
	await _leave_rest()
	await reset_player(player.global_position)
	await tap(&"art", 3, "pad")
	check(await wait_state(["Art"], 10) >= 0, "Y: vào Bí Kỹ")
	check(player.loadout.art.id == &"art_phong_bo", "đúng %s" % player.loadout.art.name)
	await wait_state(["Idle"], 200)


func _check_no_weapon() -> void:
	print("Bí Kỹ ở Linh Đài khi túi không có vũ khí nào")
	for item: ItemInstance in GameState.inventory.sorted(&"weapon"):
		GameState.unequip(GameState.slot_of(item.uid))
		GameState.remove_item(item.data_id)
	await _open_rest("ArtsButton")
	check((_arts.get_node("%Weapons") as Container).get_child_count() == 0 and _focus() == _arts.get_node("%Back"), "đứng ở nút Trở lại")
	for button: JoyButton in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN]:
		await _pad(button)
		check(_focus() == _arts.get_node("%Back"), "D-pad không đi vào chỗ trống")
	await _pad(JOY_BUTTON_B)
	check(not _arts.visible, "B: đóng")
	await _leave_rest()


func _check_breakthrough() -> void:
	print("Đột phá: có Tinh Hạch mới hiện nút, xong thì mất Tinh Hạch")
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "")
	player.start_rest("Thử")
	await ticks(5)
	var button := _rest.get_node("%BreakthroughButton") as Button
	check(not button.visible, "chưa có Tinh Hạch: không có nút")
	await _leave_rest()
	var needed := GameState.next_realm().required_item
	GameState.give_item(needed)
	player.start_rest("Thử")
	await ticks(5)
	check(button.visible, "có %s: %s" % [needed, button.text])
	button.grab_focus()
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_B)
	check(GameState.has_item(needed) and _focus() == button, "lùi lại thì không mất gì")
	var realm := GameState.realm_id
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	await _seconds(BreakthroughMenu.LOCK_TIME + 0.2)
	await _pad(JOY_BUTTON_A)
	check(GameState.realm_id != realm and not GameState.has_item(needed), "%s → %s, Tinh Hạch đã dùng" % [realm, GameState.realm_id])
	check(_rest.visible and _focus() != null and _focus().is_visible_in_tree(), "về Linh Đài, focus ở %s" % _focus().name)
	await _leave_rest()


func _check_respec() -> void:
	print("Tẩy tủy tốn một Tẩy Tủy Đan")
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "")
	GameState.give_item(&"con_tay_tuy_dan", 2)
	await _open_rest("RespecButton")
	var chart := _rest.get_node("%StarChart") as StarChart
	check(chart.visible and chart.mode == StarChart.Mode.RESPEC, "mở Tinh Đồ ở chế độ tẩy tủy")
	await _pad(JOY_BUTTON_B)
	check(GameState.count_of(&"con_tay_tuy_dan") == 2, "lùi ra thì chưa tốn")
	chart.respec_done.emit()
	check(GameState.count_of(&"con_tay_tuy_dan") == 1, "tẩy xong thì còn 1")
	await _leave_rest()


func _check_mouse() -> void:
	print("Chuột: rê sang ô khác, bấm thẳng vào món")
	root.size = Vector2i(1920, 1080)
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "")
	GameState.give_item(&"wpn_khai_son_dao")
	_pause.open()
	_pause.open_child(_gear)
	await _frames(3)
	var rows := _gear.get_node("%Rows") as Container
	await _click(rows.get_child(1) as Control)
	var grid := _gear.get_node("%Candidates") as Container
	check(grid.get_child_count() == 2, "bấm ô Vũ khí 2: lưới của ô đó có 2 món")
	await _click(grid.get_child(0) as Control)
	check(GameState.equipped(&"weapon_2") != null and GameState.equipped(&"weapon_2").data_id == &"wpn_khai_son_dao", "bấm Khai Sơn Đao: vào ô Vũ khí 2")
	_gear.close()
	_pause.open_child(_bag)
	await _frames(3)
	await _click(_bag.get_node("%Tabs").get_child(1) as Control)
	check((_bag.get_node("%TabName") as Label).text == "Giáp", "bấm tab: %s" % (_bag.get_node("%TabName") as Label).text)
	await _click(_bag.get_node("%Tabs").get_child(0) as Control)
	var items := _bag.get_node("%Grid") as Container
	var actions := _bag.get_node("%Actions") as Container
	var details := func() -> String: return _text(_bag, "%Details").get_slice("\n", 0)
	await _click(items.get_child(0) as Control)
	var first: String = details.call()
	check(actions.visible and items.get_child_count() == 2, "bấm %s: hiện %s" % [first, _buttons(actions)])
	move_mouse((items.get_child(1) as Control).get_global_rect().get_center())
	await _frames(3)
	check(actions.visible and details.call() == first, "rê chuột ngang qua ô khác: các nút vẫn còn, vẫn là %s" % details.call())
	await _click(items.get_child(1) as Control)
	check(actions.visible and details.call() != first, "bấm hẳn vào ô kia thì mới đổi: %s" % details.call())
	move_mouse((actions.get_child(0) as Control).get_global_rect().get_center())
	await _frames(3)
	check(_focus() == actions.get_child(0), "rê tới nút việc: đứng vào nút đó")
	await _press(KEY_ESCAPE)
	check(not actions.visible and _focus() == items.get_child(1), "lùi lại: về đúng ô vừa bấm")
	move_mouse((items.get_child(0) as Control).get_global_rect().get_center())
	await _frames(3)
	check(_focus() == items.get_child(0) and details.call() == first, "lúc này rê chuột lại đổi món như thường")
	_bag.close()
	_pause.close()


func _open_from_pause(downs: int) -> void:
	await _pad(JOY_BUTTON_START)
	for i: int in downs:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)


func _open_rest(button: String) -> void:
	player.start_rest("Thử")
	await ticks(5)
	(_rest.get_node("%" + button) as Control).grab_focus()
	await _pad(JOY_BUTTON_A)


## Bấm lần lượt các nút này trong vòng chọn; trả về ô đang đứng, −1 là ra khỏi vòng.
func _steps(ring: RadialRing, buttons: Array[JoyButton]) -> int:
	for button: JoyButton in buttons:
		await _pad(button)
	return ring.slots.find(_focus() as ItemSlot)


## Đứng vào dòng có tên này rồi bấm A.
func _pick(rows: Node, title: String) -> void:
	for row: Control in rows.get_children():
		if _label_texts(row).has(title):
			row.grab_focus()
	await _pad(JOY_BUTTON_A)


func _leave_rest() -> void:
	player.end_rest()
	await wait_state(["Idle"], 100)
	await ticks(3)


func _focus_item(id: StringName) -> void:
	for item: ItemInstance in GameState.inventory.items:
		if item.data_id == id and _bag._slots.has(item.uid):
			_bag._slots[item.uid].grab_focus()
	await process_frame


## Bài này xem tải trọng thật, không giữ mức né thường như các bài khác.
func _keep_real_load() -> void:
	player.loadout.weight = Loadout.weight_of(GameState.equipment)


func _focus() -> Control:
	return root.gui_get_focus_owner()


func _text(menu: Node, path: String) -> String:
	return "\n".join(_label_texts(menu.get_node(path)))


func _label_texts(node: Node) -> PackedStringArray:
	var texts := PackedStringArray()
	for label: Node in node.find_children("*", "Label", true, false):
		texts.append((label as Label).text)
	return texts


func _buttons(box: Node) -> String:
	var texts := PackedStringArray()
	for button: Button in box.get_children():
		texts.append(button.text)
	return ", ".join(texts)


func _colors(table: Node) -> int:
	var count := 0
	for label: Label in table.find_children("*", "Label", true, false):
		var color := label.get_theme_color(&"font_color")
		if color == StatText.UP_COLOR or color == StatText.DOWN_COLOR:
			count += 1
	return count


func _click(control: Control) -> void:
	var at := control.get_global_rect().get_center()
	move_mouse(at)
	await _frames(2)
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = at
		event.global_position = at
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _frames(1)


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame


func _press(code: Key) -> void:
	await process_frame
	press_key(code)


func _pad(button: JoyButton) -> void:
	await process_frame
	press_pad(button)


func _seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout
