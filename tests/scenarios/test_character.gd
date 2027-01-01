extends "kit.gd"
## Tạo nhân vật (S8-01, S8-02; docs/dac-ta/nhan-vat-va-tien-trien.md, mục 1, 2 và 9): sáu xuất thân, tín vật,
## bộ màu, tên, rồi đi trọn màn tạo bằng tay cầm và bằng bàn phím. Chạy thêm --fixed-fps 60.

const PLAYER := preload("res://actors/player/player.tscn")
const BANDIT := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")
## Xuất thân → cấp, Phòng ngự, vũ khí (bảng ở mục 1 của đặc tả).
const ORIGINS := {
	&"org_kiem_khach": [8, 34, &"wpn_thanh_phong_kiem"], &"org_vo_phu": [9, 35, &"wpn_khai_son_dao"],
	&"org_dao_si": [6, 32, &"wpn_kiem_ngan"], &"org_tang_nhan": [7, 33, &"wpn_thien_truong"],
	&"org_tho_san_yeu": [5, 31, &"wpn_song_doan_dao"], &"org_vo_can": [1, 27, &"wpn_gay_go"],
}

var _menu: CharacterMenu


func run() -> void:
	await _check_origins()
	await _check_keepsakes()
	await _check_palettes()
	_check_names()
	await _check_with_pad()
	await _check_with_keyboard()
	await _check_with_mouse()
	await _check_from_main_menu()


func _check_origins() -> void:
	print("Sáu xuất thân vào game đúng bảng")
	check(Database.ids("org_").size() == ORIGINS.size(), "đủ %d xuất thân" % ORIGINS.size())
	for id: StringName in ORIGINS:
		GameState.start_new(id, &"", GameState.DEFAULT_PALETTE, "")
		var someone := await _new_player()
		var origin := Database.get_data(id) as OriginData
		check(
				someone.stats.level() == ORIGINS[id][0] and someone.hurtbox.defense == ORIGINS[id][1]
				and someone.loadout.weapon.id == ORIGINS[id][2] and someone.stats.points() == origin.attributes(),
				"%s: cấp %d, Phòng ngự %.0f, %s, Khí Huyết %.0f, công %.1f" % [
					origin.name, someone.stats.level(), someone.hurtbox.defense, someone.loadout.weapon.name,
					someone.health.max_health, someone.attack_power()])
		check(someone.health.current == someone.health.max_health and someone.mana.current == someone.mana.max_mana, "vào cảnh thì đầy")
		someone.free()


func _check_keepsakes() -> void:
	print("Tín vật")
	for id: StringName in CharacterMenu.KEEPSAKES:
		check(Database.has_data(id), "%s có dữ liệu" % id)
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "")
	var plain := player.health.max_health
	GameState.start_new(&"org_kiem_khach", &"tsm_huyet_ngoc", GameState.DEFAULT_PALETTE, "")
	var someone := await _new_player()
	check(near(someone.health.max_health, plain * 1.05, 0.01) and GameState.equipped(&"talisman_1").data_id == &"tsm_huyet_ngoc", "Huyết Ngọc Bội: Khí Huyết %.0f → %.0f" % [plain, someone.health.max_health])
	check(someone.health.current == someone.health.max_health and GameState.flask_max == 3, "vào cảnh thì đầy; hồ lô vẫn 3")
	someone.free()
	GameState.start_new(&"org_kiem_khach", &"key_linh_qua_tu", GameState.DEFAULT_PALETTE, "")
	check(GameState.flask_max == 4 and GameState.flask_charges == 4, "Linh Quả Tử: hồ lô 4 lượt")
	GameState.start_new(&"org_kiem_khach", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")
	check(GameState.keepsake == &"key_chia_da_co" and GameState.flask_max == 3, "Chìa Đá Cổ: chỉ ghi nhớ")


func _check_palettes() -> void:
	print("Bộ màu")
	var ids := Database.ids("pal_")
	check(ids.size() == 6, "có %d bộ màu" % ids.size())
	GameState.reset()
	var original := _albedo(player, &"robe")
	var enemy := await spawn_enemy(BANDIT, Vector3(4, 0, 4))
	var enemy_skin := _albedo(enemy, &"skin")
	var seen: Array[Color] = []
	var names: Array[StringName] = _material_names()
	for id: StringName in ids:
		var palette := Database.get_data(id) as PaletteData
		GameState.start_new(&"org_kiem_khach", &"", id, "")
		var robe := _albedo(player, &"robe")
		check(robe == palette.colors.get(&"robe", original) and not seen.has(robe), "%s: áo %s" % [palette.name, robe])
		check(palette.colors.keys().all(func(key: StringName) -> bool: return names.has(key)), "tên vật liệu đều có trong mô hình")
		seen.append(robe)
	check(_albedo(enemy, &"skin") == enemy_skin, "quái dùng chung mô hình không đổi màu theo")
	GameState.reset()
	check(_albedo(player, &"robe") == original, "về bộ đầu thì đúng màu gốc")
	await clear_enemies()


func _check_names() -> void:
	print("Tên")
	for pair: Array in [["", "Vô Danh"], ["   ", "Vô Danh"], ["  Lý Thanh Vân ", "Lý Thanh Vân"], ["Nguyễn Đường Ưu Ổi Ặc", "Nguyễn Đường Ưu"], ["Mộ Dung Tuyết", "Mộ Dung Tuyết"]]:
		check(GameState.clean_name(pair[0]) == pair[1], "\"%s\" → \"%s\"" % [pair[0], GameState.clean_name(pair[0])])
	check(CharacterMenu.NAMES.all(func(text: String) -> bool: return text.length() <= GameState.NAME_MAX), "tên gợi ý nào cũng vừa")


func _check_with_pad() -> void:
	print("Đi trọn màn tạo bằng tay cầm")
	await _open_menu()
	check(_focus() == "Kiếm Khách" and _page() == "OriginPage", "mở ra ở xuất thân, đứng ở Kiếm Khách: %s" % _focus())
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus() == "Tăng Nhân", "xuống một dòng: %s" % _focus())
	check(_text("%OriginNote") == "Côn, hồi máu, buff" and _pair("%Derived", "Cấp") == "7" and _pair("%Derived", "Phòng ngự") == "33", "xem trước đổi theo: cấp %s, Phòng ngự %s" % [_pair("%Derived", "Cấp"), _pair("%Derived", "Phòng ngự")])
	check(_text("%Gear").contains("Thiền Trượng") and _text("%Gear").contains("Áo Tử Tù"), _text("%Gear"))
	check((_menu.get_node("%Attributes") as Node).get_child_count() == 24, "đủ tám thuộc tính kèm icon")
	await _pad(JOY_BUTTON_A)
	check(_page() == "KeepsakePage" and _focus() == "Linh Quả Tử", "A: sang tín vật")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus() == "Túi Linh Thạch" and not _text("%KeepsakeNote").contains("chưa dùng được"), "Túi Linh Thạch đã dùng được nên không ghi là chưa: %s" % _text("%KeepsakeNote").replace("\n", " / "))
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus() == "Lệnh Bài Tán Tu" and _text("%KeepsakeNote").contains("chưa dùng được"), "tín vật chưa có tác dụng thì ghi rõ: %s" % _text("%KeepsakeNote").replace("\n", " / "))
	await _pad(JOY_BUTTON_B)
	check(_page() == "OriginPage" and _focus() == "Tăng Nhân", "B: lùi, con trỏ ở cái đã chọn")
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(_page() == "LookPage" and _focus() == "Vải Thô", "chọn Huyết Ngọc Bội, sang ngoại hình")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	var stage := _menu.get_node("%Stage/View/Model") as HumanModel
	var shown := Database.get_data(&"pal_nghe_vang") as PaletteData
	check(_focus() == shown.name and _albedo_of(stage, &"robe") == shown.colors[&"robe"], "mô hình xem trước đổi sang %s" % _focus())
	await _pad(JOY_BUTTON_B)
	check(_page() == "KeepsakePage" and _albedo_of(stage, &"robe") != shown.colors[&"robe"], "lùi khi chưa chọn thì về màu cũ")
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(_page() == "NamePage" and _focus_name() == "Suggestion", "sang tên, tay cầm đứng ở tên gợi ý: %s" % _focus_name())
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check((_menu.get_node("%NameEdit") as LineEdit).text == "Lý Thanh Vân", "→: tên gợi ý vào ô")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(_page() == "ReviewPage" and _pair("%Review", "Tên") == "Lý Thanh Vân" and _pair("%Review", "Ngoại hình") == "Nghệ Vàng", "xem lại đủ lựa chọn")
	var done: Array[bool] = []
	_menu.created.connect(func() -> void: done.append(true))
	GameState.reset()
	await _pad(JOY_BUTTON_A)
	check(done.size() == 1 and not _menu.visible, "Bắt đầu: xong")
	check(GameState.origin_id == &"org_tang_nhan" and GameState.keepsake == &"tsm_huyet_ngoc" and GameState.palette_id == &"pal_nghe_vang" and GameState.player_name == "Lý Thanh Vân", "ghi đủ vào GameState")
	_menu.queue_free()
	await ticks(2)


func _check_with_keyboard() -> void:
	print("Gõ tên bằng bàn phím")
	await _open_menu()
	await _press(KEY_ENTER)
	await _press(KEY_ENTER)
	await _press(KEY_ENTER)
	var edit := _menu.get_node("%NameEdit") as LineEdit
	check(_page() == "NamePage" and edit.has_focus() and edit.is_editing(), "bàn phím: con trỏ nằm sẵn trong ô tên")
	for letter: String in "Nguyễn Ưu":
		await _type(letter)
	check(edit.text == "Nguyễn Ưu", "chữ có dấu vào ô: %s" % edit.text)
	for i: int in 20:
		await _type("a")
	check(edit.text.length() == 16, "tối đa 16 chữ cái")
	edit.text = "Nguyễn Ưu"
	await _press(KEY_ENTER)
	check(_page() == "ReviewPage" and _pair("%Review", "Tên") == "Nguyễn Ưu", "Enter: sang xem lại")
	await _press(KEY_ESCAPE)
	check(_page() == "NamePage" and edit.text == "Nguyễn Ưu", "Esc: lùi, tên còn đó")
	# Esc đầu thôi gõ, Esc sau mới lùi; tùy Godot nhận Esc ở ô chữ thế nào
	for i: int in 6:
		if not _menu.visible:
			break
		await _press(KEY_ESCAPE)
	check(not _menu.visible, "Esc nữa thì lùi dần rồi hủy")
	_menu.queue_free()
	await ticks(2)


## Con trỏ chuột nằm trên một nút trong lúc gõ tên: chữ, dấu cách vẫn phải vào ô.
func _check_with_mouse() -> void:
	print("Gõ tên khi chuột đang nằm trên nút")
	# Cửa sổ lúc chạy --headless nhỏ xíu, chuột không chạm tới nút nào
	var small := root.size
	root.size = Vector2i(1920, 1080)
	await _open_menu()
	for i: int in 3:
		await _press(KEY_ENTER)
	var edit := _menu.get_node("%NameEdit") as LineEdit
	var suggestion := _menu.get_node("%Suggestion") as Button
	await _type_key(KEY_H, "H")
	await _type_key(KEY_A, "à")
	for button: Button in [suggestion, _menu.get_node("%Back") as Button]:
		move_mouse(edit.get_global_rect().get_center())
		await ticks(1)
		move_mouse(button.get_global_rect().get_center())
		await ticks(2)
		check(button.is_hovered() and edit.has_focus() and edit.is_editing(), "chuột rê lên nút %s: ô tên vẫn đang gõ" % button.name)
	await _type_key(KEY_SPACE, " ")
	await _type_key(KEY_M, "M")
	check(edit.text == "Hà M" and _page() == "NamePage", "dấu cách vào ô tên: \"%s\"" % edit.text)
	await _press(KEY_DOWN)
	check(suggestion.has_focus() and suggestion.text.contains("Hà M"), "mũi tên xuống: sang tên gợi ý, tên vừa gõ đứng đầu: %s" % suggestion.text)
	await _press(KEY_ENTER)
	check(edit.text == "Vô Danh", "Enter: đổi sang tên gợi ý đầu")
	await _press(KEY_LEFT)
	check(edit.text == "Hà M", "←: lấy lại tên đã gõ")
	(_menu.get_node("%NameDone") as Button).grab_focus()
	move_mouse(edit.get_global_rect().get_center())
	await ticks(2)
	move_mouse(suggestion.get_global_rect().get_center())
	await ticks(2)
	check(suggestion.has_focus(), "không gõ thì chuột rê vẫn chọn nút như cũ")
	move_mouse(Vector2(2, 2))
	_menu.queue_free()
	root.size = small
	await ticks(2)


func _check_from_main_menu() -> void:
	print("Từ màn hình chính vào cảnh chơi")
	arena.queue_free()
	await ticks(3)
	var main := (load("res://ui/menus/main_menu.tscn") as PackedScene).instantiate()
	root.add_child(main)
	get_tree().current_scene = main
	await ticks(3)
	_menu = main.get_node("%CharacterMenu") as CharacterMenu
	await _pad(JOY_BUTTON_A)
	check((main.get_node("%SlotMenu") as SlotMenu).visible, "Chơi mới: hỏi dùng ô nào")
	await _pad(JOY_BUTTON_A)
	check(_menu.visible and not (main.get_node("%Panel") as Control).visible, "chọn ô xong thì mở màn tạo")
	await _pad(JOY_BUTTON_B)
	check((main.get_node("%Panel") as Control).visible and _focus_name() == "NewGame", "Hủy: về đúng nút")
	check(SaveManager.read(1).state == SaveManager.State.EMPTY, "chưa tạo xong thì chưa ghi gì vào ô")
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	check(await _wait_scene(SceneManager.MAIN_SCENE) and Level.active.scene_file_path == MainMenu.WORLD_SCENE, "vào Gò Hoang, trong main.tscn")
	await ticks(10)
	var someone := get_tree().get_first_node_in_group(Player.GROUP) as Player
	check(someone.stats.level() == 9 and someone.loadout.weapon.id == &"wpn_khai_son_dao" and GameState.flask_max == 4, "là Võ Phu cấp %d vừa tạo, hồ lô %d lượt" % [someone.stats.level(), GameState.flask_max])
	check(_albedo(someone, &"robe") == (Database.get_data(&"pal_khoi_lam") as PaletteData).colors[&"robe"], "mặc đúng bộ màu đã chọn")
	MainMenu.enter(get_tree(), MainMenu.BOSS_SCENE)
	await ticks(10)
	check(GameState.origin_id == &"org_vo_phu", "đánh lại thì vẫn là nhân vật đó")
	GameState.reset()
	GameState.add_linh_thach(5000)
	GameState.set_attribute(&"can_cot", 20)
	MainMenu.enter(get_tree(), MainMenu.BOSS_SCENE)
	await ticks(10)
	check(GameState.level() == 8 and GameState.linh_thach == 0, "nhân vật mặc định đánh lại thì về cấp 8, không mang tiền")


func _wait_scene(path: String) -> bool:
	for i: int in 600:
		await process_frame
		if get_tree().current_scene != null and get_tree().current_scene.scene_file_path == path:
			return true
	return false


func _new_player() -> Player:
	var someone := PLAYER.instantiate() as Player
	someone.position = Vector3(6, 0, 0)
	arena.add_child(someone)
	await ticks(1)
	return someone


func _open_menu() -> void:
	_menu = (load("res://ui/menus/character_menu.tscn") as PackedScene).instantiate() as CharacterMenu
	arena.add_child(_menu)
	await process_frame
	_menu.open()
	await process_frame


func _material_names() -> Array[StringName]:
	var result: Array[StringName] = []
	for node: Node in player.model.find_children("*", "MeshInstance3D", true, false):
		var material := (node as MeshInstance3D).material_override
		if material != null:
			result.append(StringName(material.resource_name))
	return result


func _albedo(actor: Node, material: StringName) -> Color:
	return _albedo_of(actor.get(&"model"), material)


func _albedo_of(model: Node, material: StringName) -> Color:
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var used := (node as MeshInstance3D).material_override as ShaderMaterial
		if used != null and used.resource_name == material:
			return used.get_shader_parameter(&"albedo")
	return Color.MAGENTA


func _page() -> String:
	for page: String in ["OriginPage", "KeepsakePage", "LookPage", "NamePage", "ReviewPage"]:
		if (_menu.get_node("%" + page) as Control).visible:
			return page
	return "không có"


func _text(path: String) -> String:
	return (_menu.get_node(path) as Label).text


## Giá trị đứng sau tên này trong một bảng hai cột.
func _pair(path: String, title: String) -> String:
	var labels := _menu.get_node(path).get_children()
	for i: int in range(0, labels.size(), 2):
		if (labels[i] as Label).text == title:
			return (labels[i + 1] as Label).text
	return "không có " + title


func _focus() -> String:
	var focused := root.gui_get_focus_owner() as Button
	return focused.text if focused != null else "không có"


func _focus_name() -> String:
	var focused := root.gui_get_focus_owner()
	return String(focused.name) if focused != null else "không có"


func _pad(button: JoyButton) -> void:
	await process_frame
	press_pad(button)


func _press(code: Key) -> void:
	await process_frame
	press_key(code)


## Gõ một phím thật: có cả mã phím lẫn chữ.
func _type_key(code: Key, letter: String) -> void:
	await process_frame
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.unicode = letter.unicode_at(0)
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()


## Gõ một chữ như bộ gõ tiếng Việt gửi vào: chỉ có mã Unicode.
func _type(letter: String) -> void:
	await process_frame
	var event := InputEventKey.new()
	event.unicode = letter.unicode_at(0)
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
