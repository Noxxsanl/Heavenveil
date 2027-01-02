extends "kit.gd"
## Bố cục các màn đồ đạc và menu, không cần mở cửa sổ (S9-07): túi có đủ mọi món, đi qua từng món ở từng màn,
## xem có gì ra ngoài màn hình, ra ngoài khung hay bị cắt chữ. Đẹp hay xấu thì vẫn phải nhìn. Chạy thêm
## --fixed-fps 60.

## Hai cỡ vùng nhìn của giao diện: hẹp nhất (tỉ lệ 4:3) và 16:9.
const SCREENS: Array[Vector2i] = [Vector2i(1600, 1080), Vector2i(1920, 1080)]
const PREFIXES: Array[String] = [
	"wpn_", "arm_", "tsm_", "cat_", "tool_", "art_", "spl_", "con_", "add_", "mat_",
]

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
	GameState.start_new(&"org_dao_si", &"tsm_huyet_ngoc", GameState.DEFAULT_PALETTE, "")
	for prefix: String in PREFIXES:
		for id: StringName in Database.ids(prefix):
			GameState.give_item(id, 5)
	for id: StringName in Database.ids("key_"):
		GameState.give_item(id)
	# Mở hết ô ngọc bội, Tâm Khiếu; đồ nặng nhất để bảng so sánh dài nhất
	while GameState.next_realm() != null:
		GameState.realm_id = GameState.next_realm().id
	wear(&"weapon_1", &"wpn_hoang_tho_con", {"affinity": Database.ids("aff_")[0]})
	wear(&"body", &"arm_thiet_giap_than")
	for screen: Vector2i in SCREENS:
		root.size = screen
		await _frames(2)
		print("Bố cục ở %d×%d, túi có %d món" % [screen.x, screen.y, GameState.inventory.items.size()])
		await _measure_equipment()
		await _measure_inventory()
		await _measure_rest_menus()
		await _measure_crafting()
		await _measure_others()


func _measure_equipment() -> void:
	_pause.open()
	_pause.open_child(_gear)
	var problems := {}
	var tallest := 0.0
	var count := 0
	for row: ItemRow in _gear.get_node("%Rows").get_children():
		if not row.visible:
			continue
		row.grab_focus()
		await _frames(2)
		tallest = maxf(tallest, _inspect(_gear, problems))
		for slot: Control in _gear.get_node("%Candidates").get_children():
			slot.grab_focus()
			await _frames(2)
			tallest = maxf(tallest, _inspect(_gear, problems))
			count += 1
		_gear._go_back()
	_report("Trang bị, %d món" % count, problems, tallest)
	_gear.close()
	_pause.close()


func _measure_inventory() -> void:
	_pause.open()
	_pause.open_child(_bag)
	var problems := {}
	var tallest := 0.0
	var count := 0
	for tab: ItemSlot in _bag.get_node("%Tabs").get_children():
		tab.pressed.emit()
		await _frames(2)
		tallest = maxf(tallest, _inspect(_bag, problems))
		for i: int in _bag.get_node("%Grid").get_child_count():
			var slot := _bag.get_node("%Grid").get_child(i) as ItemSlot
			slot.grab_focus()
			slot.pressed.emit()
			await _frames(2)
			tallest = maxf(tallest, _inspect(_bag, problems))
			count += 1
	_bag._open_tab(&"consumable")
	_bag._chosen = GameState.inventory.sorted(&"consumable")[0]
	_bag._open_assign_page()
	await _frames(2)
	tallest = maxf(tallest, _inspect(_bag, problems))
	_report("Túi Càn Khôn, %d món" % count, problems, tallest)
	_bag.close()
	_pause.close()


func _measure_rest_menus() -> void:
	player.start_rest("Linh Đài Vong Xuyên")
	await _frames(3)
	var problems := {}
	_report("menu Linh Đài đủ nút", problems, _inspect(_rest, problems))
	for menu: GameMenu in [_spells, _arts]:
		problems = {}
		_rest.open_child(menu)
		var tallest := 0.0
		for box: String in ["%Rows", "%Weapons"]:
			if not menu.has_node(box):
				continue
			for i: int in menu.get_node(box).get_child_count():
				(menu.get_node(box).get_child(i) as Control).grab_focus()
				await _frames(2)
				tallest = maxf(tallest, _inspect(menu, problems))
				if menu != _arts:
					continue
				for j: int in _arts.get_node("%Arts").get_child_count():
					(_arts.get_node("%Arts").get_child(j) as Control).grab_focus()
					await _frames(2)
					tallest = maxf(tallest, _inspect(menu, problems))
				_arts._go_back()
		_report(String(menu.name), problems, tallest)
		menu.close()
	player.end_rest()
	await wait_state(["Idle"], 100)


## Lò Rèn, Đan Phòng, cửa hàng, hồ lô, Vạn Thú Lục: đứng vào từng dòng, rồi sang cột phải.
func _measure_crafting() -> void:
	GameState.set_flag(&"f_hd_thiet_ty")
	# Mọi trang Vạn Thú Lục mở đủ ba mốc: trang chưa mở chỉ có "???" nên không đo được gì
	for id: StringName in Database.ids("enm_") + Database.ids("boss_"):
		GameState.add_kills(id, 1000)
	GameState.give_item(&"wpn_song_doan_dao", 1, {"grade": 4, "enhance": 15, "affinity": Database.ids("aff_")[0]})
	GameState.give_item(&"wpn_truy_hon_thuong", 1, {"grade": 3, "enhance": 12})
	GameState.set_additive(0, &"add_cuong_luc")
	player.start_rest("Thử")
	await _frames(3)
	await _measure_list(_rest.get_node("%FlaskMenu") as ListMenu)
	player.end_rest()
	await wait_state(["Idle"], 100)
	_pause.open()
	await _measure_list(_pause.get_node("%BestiaryMenu") as ListMenu)
	_pause.close()
	for stones: int in [0, 9999999]:
		GameState.spend_linh_thach(GameState.linh_thach)
		GameState.add_linh_thach(stones)
		for station: Station in arena.get_node("Stations").get_children():
			player.open_station(station)
			for menu: ListMenu in arena.get_node("CraftingMenus").get_children():
				if not menu.visible:
					continue
				await _measure_list(menu)
				# Danh sách bán không đổi theo số tiền, nên đo một lượt
				if menu is ShopMenu and stones > 0:
					menu.open()
					await _frames(25)
					press_pad(JOY_BUTTON_RIGHT_SHOULDER)
					await _frames(1)
					check((menu.get_node("%TabName") as Label).text == "Bán", "đo tab Bán")
					await _measure_list(menu)
				menu.close()


func _measure_list(menu: ListMenu) -> void:
	if not menu.visible:
		menu.open()
	await _frames(2)
	var problems := {}
	var tallest := 0.0
	var rows := menu.get_node("%Rows")
	for i: int in rows.get_child_count():
		(rows.get_child(i) as Control).grab_focus()
		await _frames(2)
		tallest = maxf(tallest, _inspect(menu, problems))
		(rows.get_child(i) as Button).pressed.emit()
		if menu._action.visible and GameState.linh_thach == 0:
			# Thiếu đủ thứ thì câu báo dài nhất
			menu._action.pressed.emit()
		await _frames(2)
		tallest = maxf(tallest, _inspect(menu, problems))
		if menu._working:
			menu._go_back()
	_report("%s, %d dòng" % [menu.name, rows.get_child_count()], problems, tallest)


func _measure_others() -> void:
	_pause.open()
	await _frames(2)
	var problems := {}
	_report("Tạm dừng", problems, _inspect(_pause, problems))
	var settings_menu := _pause.get_node("%SettingsMenu") as SettingsMenu
	_pause.open_child(settings_menu)
	await _frames(2)
	problems = {}
	_report("Cài đặt", problems, _inspect(settings_menu, problems))
	var keys := settings_menu.get_node("%KeyBindMenu") as KeyBindMenu
	settings_menu.open_child(keys)
	(keys.get_node("%SwapBox") as Control).show()
	await _frames(2)
	problems = {}
	_report("Đổi phím, đang hỏi đổi chỗ", problems, _inspect(keys, problems))
	(keys.get_node("%SwapBox") as Control).hide()
	keys.close()
	settings_menu.close()
	_pause.close()
	# HUD: vòng chọn đủ tám ô, tên dài nhất
	for i: int in GameState.RADIAL_SIZE:
		GameState.assign_radial(i, [&"con_hoi_xuan_dan", &"con_tu_linh_dan", &"tool_ho_tam_kinh"][i % 3])
	var ring := arena.get_node("HUD/%RadialMenu") as Control
	ring.show()
	await _frames(2)
	problems = {}
	_find_problems(ring, root.get_visible_rect(), problems)
	_report("vòng chọn", problems, ring.size.y)
	ring.hide()


func _report(title: String, problems: Dictionary, height: float) -> void:
	check(problems.is_empty(), "%s: cao nhất %.0f px%s" % [title, height, "" if problems.is_empty() else "; " + "; ".join(problems.keys().slice(0, 6))])


## Tìm chỗ hỏng trong một menu đang mở; trả về chiều cao của khung.
func _inspect(menu: GameMenu, problems: Dictionary) -> float:
	var panel := menu.find_child("Panel") as Control
	_find_problems(panel, root.get_visible_rect(), problems)
	return panel.size.y


func _find_problems(node: Control, room: Rect2, problems: Dictionary) -> void:
	if not node.is_visible_in_tree():
		return
	var area := node.get_global_rect()
	if not room.grow(0.5).encloses(area) and area.has_area():
		problems["%s ra ngoài khung %s" % [node.name, area]] = true
	if node is Label:
		var label := node as Label
		var font := label.get_theme_font(&"font")
		var font_size := label.get_theme_font_size(&"font_size")
		if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var width := font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			if width > label.size.x + 1.0 and label.text != "":
				problems["\"%s\" cần %.0f, có %.0f" % [label.text, width, label.size.x]] = true
		elif label.get_visible_line_count() < label.get_line_count():
			problems["\"%s\" mất dòng" % label.text] = true
	var inside := room
	if node is ScrollContainer:
		# Cuộn dọc được nên chỉ xét bề ngang
		inside = Rect2(area.position.x, -100000.0, area.size.x, 200000.0)
	elif node is ItemRow or node is PanelContainer:
		inside = area
	for child: Node in node.get_children():
		if child is Control and not child is ScrollBar:
			_find_problems(child as Control, inside, problems)


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame
