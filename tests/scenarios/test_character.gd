extends "kit.gd"
## Tạo nhân vật (S8-01, S8-02, S12A; docs/dac-ta/nhan-vat-va-tien-trien.md, mục 1, 2 và 9): sáu xuất thân, tín
## vật, vẻ ngoài nam nữ, bộ màu, tên, rồi dùng màn tạo bằng tay cầm, bàn phím và chuột. Chạy thêm --fixed-fps 60.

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
	await _check_outfits()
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
	check(not CharacterMenu.KEEPSAKES.has(&"key_chia_da_co") and not CharacterMenu.KEEPSAKES.has(&"key_lenh_bai_tan_tu"), "hai tín vật chưa có tác dụng thì màn tạo không đưa ra")


func _check_outfits() -> void:
	print("Vẻ ngoài theo xuất thân và dáng người")
	var original := _shown_parts(player.model)
	var shapes: Array[String] = []
	var materials := _material_names()
	for id: StringName in ORIGINS:
		for gender: StringName in GameState.GENDERS:
			GameState.start_new(id, &"", GameState.DEFAULT_PALETTE, "", GameState.DEFAULT_DIFFICULTY, gender)
			await ticks(1)
			var parts := _shown_parts(player.model)
			var shape := _shape(parts)
			check(Outfit.of(id, gender) != null and not shapes.has(shape) and parts.size() >= 12, "%s %s: %d mảnh, không giống ai" % [id, gender, parts.size()])
			check(parts.all(func(part: MeshInstance3D) -> bool: return materials.has(StringName(part.material_override.resource_name))), "vật liệu đều là của mô hình gốc, nên bộ màu đổi được")
			check(player.model.is_ancestor_of(player.weapon_model) if &"weapon_model" in player else true, "vũ khí còn trong tay")
			shapes.append(shape)
	# Đi, chạy trong vẻ ngoài cao nhất: chân vẫn chạm đất, không lún
	GameState.start_new(&"org_vo_phu", &"", GameState.DEFAULT_PALETTE, "")
	var model := player.model as HumanModel
	for i: int in 60:
		model.update_motion(Vector3.BACK * 5.0, Vector3.BACK, 1.0 / 60.0)
	var lowest := INF
	for part: MeshInstance3D in _shown_parts(model):
		lowest = minf(lowest, (part.global_transform * part.mesh.get_aabb()).position.y - model.global_position.y)
	check(lowest > -0.12 and lowest < 0.1, "đang chạy, điểm thấp nhất cách đất %.2f m" % lowest)
	model.wear(null)
	check(_shown_parts(model).size() == original.size() or original.size() > 0 and _shape(_shown_parts(model)) != shapes[2], "cởi ra thì về mô hình gốc")
	GameState.reset()
	await ticks(1)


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
	for gender: StringName in GameState.GENDERS:
		check(CharacterMenu.NAMES[gender].all(func(text: String) -> bool: return text.length() <= GameState.NAME_MAX), "tên gợi ý của %s cái nào cũng vừa" % CharacterMenu.GENDER_NAMES[gender])


func _check_with_pad() -> void:
	print("Tạo nhân vật bằng tay cầm")
	await _open_menu()
	check(_focus() == "Kiếm Khách" and _text("%OriginName") == "Kiếm Khách", "mở ra đứng ở Kiếm Khách")
	check((_menu.get_node("%Attributes") as Node).get_child_count() == 24, "đủ tám thuộc tính kèm icon")
	var done: Array[bool] = []
	_menu.created.connect(func() -> void: done.append(true))
	await _pad(JOY_BUTTON_A)
	check(_focus_name() == "Start" and done.is_empty(), "A ở xuất thân: tới Bắt đầu, chưa vào game")
	await _pad(JOY_BUTTON_A)
	check(done.size() == 1 and not _menu.visible, "A nữa: xong, không phải chọn gì thêm")
	check(
			GameState.origin_id == GameState.DEFAULT_ORIGIN and GameState.gender == &"nam" and GameState.keepsake == &"key_linh_qua_tu"
			and GameState.palette_id == GameState.DEFAULT_PALETTE and GameState.player_name == "Vô Danh", "đồ chọn sẵn vào đủ GameState")
	await _close_menu()
	GameState.reset()
	await _open_menu()
	var stage := _menu.get_node("%Stage/View/Model") as HumanModel
	var first := _shape(_shown_parts(stage))
	await _pad(JOY_BUTTON_DPAD_UP)
	check(_focus() == "Vô Căn", "lên từ đầu danh sách: vòng xuống cuối")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	for i: int in 3:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus() == "Tăng Nhân" and _shape(_shown_parts(stage)) != first, "xuống ba dòng: %s, nhân vật ở giữa đổi theo" % _focus())
	check(_text("%OriginNote") == "Côn, hồi máu, buff" and _pair("%Derived", "Cấp") == "7" and _pair("%Derived", "Phòng ngự") == "33", "chỉ số đổi theo: cấp %s, Phòng ngự %s" % [_pair("%Derived", "Cấp"), _pair("%Derived", "Phòng ngự")])
	check(_text("%Gear").contains("Thiền Trượng") and _text("%Gear").contains("Áo Tử Tù"), _text("%Gear"))
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_focus_name() == "Start" and _chosen("%Origins") == "Tăng Nhân", "→: Bắt đầu, vẫn là %s" % _chosen("%Origins"))
	await _pad(JOY_BUTTON_DPAD_LEFT)
	await _pad(JOY_BUTTON_DPAD_LEFT)
	check(_focus() == "Tăng Nhân", "← qua nút Hủy, về đúng xuất thân đang chọn: %s" % _focus())
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_focus_name() == "Gender" and _focus().contains("Nam"), "→ từ Bắt đầu: dáng người, đang là %s" % _focus())
	var man := _shape(_shown_parts(stage))
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_focus().contains("Nữ") and _shape(_shown_parts(stage)) != man, "→: %s, nhân vật đổi dáng" % _focus())
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus_name() == "Palette" and _focus().contains("Màu gốc"), "xuống: bộ màu, đang là %s" % _focus())
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	var shown := Database.get_data(&"pal_nghe_vang") as PaletteData
	check(_focus().contains(shown.name) and _albedo_of(stage, &"robe") == shown.colors[&"robe"], "→ hai lần: mô hình đổi sang %s" % shown.name)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_focus().contains("Huyết Ngọc Bội") and _text("%KeepsakeNote").contains("5%"), "tín vật: %s" % _text("%KeepsakeNote"))
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus_name() == "Difficulty" and _focus().contains("Tu Sĩ") and _text("%DifficultyNote").contains("Mức chuẩn"), "độ khó: %s" % _text("%DifficultyNote"))
	await _pad(JOY_BUTTON_DPAD_LEFT)
	check(_text("%DifficultyNote").contains("70%"), _text("%DifficultyNote"))
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus_name() == "Start", "hết cột thì tới Bắt đầu")
	await _pad(JOY_BUTTON_DPAD_UP)
	check(_focus_name() == "OtherName", "lên: Tên khác")
	await _pad(JOY_BUTTON_A)
	check(_name() == "Mộ Dung Tuyết", "A: tên gợi ý của nữ: %s" % _name())
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(
			GameState.origin_id == &"org_tang_nhan" and GameState.gender == &"nu" and GameState.keepsake == &"tsm_huyet_ngoc"
			and GameState.palette_id == &"pal_nghe_vang" and GameState.player_name == "Mộ Dung Tuyết"
			and GameState.difficulty == &"pham_nhan", "ghi đủ vào GameState")
	await ticks(1)
	check(_shape(_shown_parts(player.model)) == _shape(_shown_parts(stage)), "nhân vật ngoài cảnh đúng như đã xem")
	await _close_menu()
	await _open_menu()
	check((_menu.get_node("%Gender") as Button).text.contains("Nam") and _name().is_empty() and _focus() == "Kiếm Khách", "mở lại thì về từ đầu")
	await _pad(JOY_BUTTON_B)
	check(not _menu.visible, "B: hủy")
	await _close_menu()


func _check_with_keyboard() -> void:
	print("Gõ tên bằng bàn phím")
	await _open_menu()
	await _press(KEY_ENTER)
	await _press(KEY_UP)
	check(_focus_name() == "OtherName", "↑ từ Bắt đầu: Tên khác")
	await _press(KEY_LEFT)
	var edit := _menu.get_node("%NameEdit") as LineEdit
	check(edit.has_focus() and edit.is_editing(), "đi tới ô tên là gõ được ngay")
	for letter: String in "Nguyễn Ưu":
		await _type(letter)
	check(edit.text == "Nguyễn Ưu", "chữ có dấu vào ô: %s" % edit.text)
	for i: int in 20:
		await _type("a")
	check(edit.text.length() == 16, "tối đa 16 chữ cái")
	edit.select_all()
	for letter: String in "Hà Mặc":
		await _type(letter)
	await _press(KEY_DOWN)
	check(_focus_name() == "Start", "↓: thoát khỏi ô tên, xuống Bắt đầu")
	edit.grab_focus()
	await _press(KEY_ENTER)
	check(_focus_name() == "Start" and edit.text == "Hà Mặc", "Enter: tới Bắt đầu, tên còn đó")
	# Esc ở ô chữ có thể chỉ là thôi gõ, Esc sau mới hủy
	for i: int in 3:
		if not _menu.visible:
			break
		await _press(KEY_ESCAPE)
	check(not _menu.visible, "Esc thì hủy")
	await _close_menu()


## Con trỏ chuột nằm trên một nút trong lúc gõ tên: chữ, dấu cách vẫn phải vào ô.
func _check_with_mouse() -> void:
	print("Dùng chuột")
	# Cửa sổ lúc chạy --headless nhỏ xíu, chuột không chạm tới nút nào
	var small := root.size
	root.size = Vector2i(1920, 1080)
	await _open_menu()
	var edit := _menu.get_node("%NameEdit") as LineEdit
	var other := _menu.get_node("%OtherName") as Button
	var monk := (_menu.get_node("%Origins") as Node).get_child(3) as Button
	await _hover(monk)
	check(monk.is_hovered() and _chosen("%Origins") == "Kiếm Khách", "rê qua Tăng Nhân: chưa đổi xuất thân")
	await _click(monk)
	check(_chosen("%Origins") == "Tăng Nhân" and _text("%OriginName") == "Tăng Nhân", "bấm vào thì đổi")
	var gender := _menu.get_node("%Gender") as Button
	await _click(gender)
	check(gender.text.contains("Nữ"), "bấm vào dáng người: %s" % gender.text)
	await _click(edit)
	check(edit.has_focus() and edit.is_editing(), "bấm vào ô tên là gõ được")
	await _type_key(KEY_H, "H")
	await _type_key(KEY_A, "à")
	for button: Button in [other, _menu.get_node("%Back") as Button, monk]:
		await _hover(edit)
		await _hover(button)
		check(button.is_hovered() and edit.has_focus() and edit.is_editing(), "chuột rê lên nút %s: ô tên vẫn đang gõ" % button.name)
	await _type_key(KEY_SPACE, " ")
	await _type_key(KEY_M, "M")
	check(edit.text == "Hà M", "dấu cách vào ô tên: \"%s\"" % edit.text)
	await _click(other)
	check(edit.text == "Mộ Dung Tuyết", "Tên khác: %s" % edit.text)
	for i: int in 4:
		await _click(other)
	check(edit.text == "Hà M", "bấm hết một vòng thì về tên đã gõ: %s" % edit.text)
	await _hover(edit)
	await _hover(_menu.get_node("%Start") as Button)
	check(_focus_name() == "Start", "không gõ thì chuột rê vẫn chọn nút như cũ")
	move_mouse(Vector2(2, 2))
	await _close_menu()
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
	var story := main.get_node("%StoryPlayer") as StoryPlayer
	check(story.is_playing() and not _menu.visible, "chọn ô xong thì chiếu phim mở đầu")
	await _pad(JOY_BUTTON_START)
	await process_frame
	check(_menu.visible and not story.is_playing() and not (main.get_node("%Panel") as Control).visible, "bỏ qua phim thì mở màn tạo")
	await _pad(JOY_BUTTON_B)
	check((main.get_node("%Panel") as Control).visible and _focus_name() == "NewGame", "Hủy: về đúng nút")
	check(SaveManager.read(1).state == SaveManager.State.EMPTY, "chưa tạo xong thì chưa ghi gì vào ô")
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	check(_menu.visible and not story.is_playing(), "chọn lại ô: không chiếu phim lần nữa")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus() == "Võ Phu", "chọn Võ Phu")
	_menu.get_node("%Palette").call(&"grab_focus")
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	_menu.get_node("%Start").call(&"grab_focus")
	await _pad(JOY_BUTTON_A)
	check(await _wait_scene(SceneManager.MAIN_SCENE) and Level.active.scene_file_path == MainMenu.PROLOGUE_SCENE, "vào Trảm Tiên Đài, trong main.tscn")
	await ticks(10)
	var someone := get_tree().get_first_node_in_group(Player.GROUP) as Player
	check(someone.stats.level() == 9 and GameState.origin_id == &"org_vo_phu" and GameState.flask_max == 0, "là Võ Phu cấp %d vừa tạo, hồ lô %d lượt" % [someone.stats.level(), GameState.flask_max])
	check(GameState.weapon_in_hand() == null and GameState.inventory.first(&"wpn_khai_son_dao") == null, "tay không: đại đao còn trên giá tang vật")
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


func _close_menu() -> void:
	_menu.queue_free()
	await ticks(2)


func _hover(control: Control) -> void:
	move_mouse(control.get_global_rect().get_center())
	await ticks(2)


func _click(control: Control) -> void:
	await _hover(control)
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = control.get_global_rect().get_center()
		event.global_position = event.position
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	await ticks(1)


## Các mảnh đang hiện của một mô hình, không tính vật cầm tay.
func _shown_parts(model: Node3D) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		if part.visible and (part.owner == null or part.owner == model) and part.material_override != null:
			result.append(part)
	return result


## Dấu nhận dạng của một bộ mảnh: khớp và khung bao của từng mảnh.
func _shape(parts: Array[MeshInstance3D]) -> String:
	var lines: PackedStringArray = []
	for part: MeshInstance3D in parts:
		lines.append("%s %s %s" % [part.get_parent().name, part.mesh.get_aabb(), part.position])
	return "\n".join(lines)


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
		if (node as MeshInstance3D).visible and used != null and used.resource_name == material:
			return used.get_shader_parameter(&"albedo")
	return Color.MAGENTA


## Nút đang được chọn trong một nhóm.
func _chosen(path: String) -> String:
	for button: Node in _menu.get_node(path).get_children():
		if (button as Button).button_pressed:
			return (button as Button).text
	return "không có"


func _name() -> String:
	return (_menu.get_node("%NameEdit") as LineEdit).text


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
