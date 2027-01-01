extends "kit.gd"
## Màn hình chính và ba ô lưu (S12-03; docs/dac-ta/luu-game-va-cai-dat.md, mục 8), đi bằng tay cầm như người
## chơi: Chơi mới, Tiếp tục, Tải, ghi đè, xóa, ô hỏng, Ghi công; rời game từ menu Tạm dừng thì tự lưu.
## Chạy thêm --fixed-fps 60.

const TITLE := "res://ui/menus/main_menu.tscn"

var _title: MainMenu


func run() -> void:
	# Cửa sổ lúc chạy --headless nhỏ xíu, không thấy được menu có tràn hay không
	root.size = Vector2i(1600, 1080)
	await _open_title()
	await _test_first_time()
	await _test_settings_in_game()
	await _test_leave_and_continue()
	await _test_failed_save()
	await _test_overwrite()
	await _test_delete()
	await _test_broken()
	await _test_credits()
	await _test_trial_has_no_slot()


func _test_first_time() -> void:
	print("Lần đầu mở game: Chơi mới, chọn ô, tạo nhân vật, vào game")
	check(not _node("Continue").visible and not _node("Load").visible, "chưa có ô nào: không có Tiếp tục, Tải")
	check(_focus() == "NewGame", "con trỏ ở Chơi mới")
	check(_fits(_node("Panel")), "menu vừa màn hình 1600×1080: cao %.0f" % _node("Panel").get_combined_minimum_size().y)
	await _pad(JOY_BUTTON_A)
	var slots := _slot_menu()
	check(slots.visible and _focus_text() == "Ô 1 · Trống", "hỏi dùng ô nào: %s" % _focus_text())
	check(_fits(slots.get_node("Center/Panel") as Control), "màn ô lưu vừa màn hình")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus_text() == "Ô 2 · Trống", "xuống: %s" % _focus_text())
	await _pad(JOY_BUTTON_A)
	var menu := _title.get_node("%CharacterMenu") as CharacterMenu
	check(await _skip_reel() and menu.visible and not slots.visible, "chọn ô 2: phim mở đầu, bỏ qua thì sang màn tạo nhân vật")
	check(_focus_text() == "Kiếm Khách", "đứng sẵn ở Kiếm Khách")
	await ticks(2)
	for column: String in ["Left", "Middle", "Right"]:
		check(_fits(menu.get_node("Columns/" + column) as Control), "màn tạo vừa màn hình: cột %s %s" % [column, (menu.get_node("Columns/" + column) as Control).get_global_rect()])
	(menu.get_node("%Difficulty") as Button).grab_focus()
	var choice := root.gui_get_focus_owner() as ChoiceButton
	check(choice != null and choice.text.contains("Tu Sĩ"), "độ khó, mặc định %s" % (choice.text if choice != null else "?"))
	var note := menu.get_node("%DifficultyNote") as Label
	check(note.text.contains("Mức chuẩn"), note.text)
	await _pad(JOY_BUTTON_DPAD_LEFT)
	check(choice.text.contains("Phàm Nhân") and note.text.contains("70%") and note.text.contains("chết không rơi Linh Thạch"), note.text)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(choice.text.contains("Nghịch Thiên") and note.text.contains("140%") and note.text.contains("6 lượt"), note.text)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	await wait_main()
	check(GameState.difficulty == &"nghich_thien" and SaveManager.slot == 2, "vào game ở ô 2, độ khó Nghịch Thiên")
	check(SaveManager.read(2).state == SaveManager.State.READY, "đã có file ngay từ đầu")


func _test_settings_in_game() -> void:
	print("Độ khó trong Cài đặt lúc đang chơi")
	var pause := arena.get_node("PauseMenu") as PauseMenu
	var settings := pause.get_node("%SettingsMenu") as SettingsMenu
	await _pad(JOY_BUTTON_START)
	check((pause.get_node("%Message") as Label).text.contains("tự lưu"), (pause.get_node("%Message") as Label).text)
	pause.open_child(settings)
	await ticks(1)
	check(_fits(settings.get_node("Center/Panel") as Control), "hai cột vừa màn hình: %s" % (settings.get_node("Center/Panel") as Control).size)
	# Xuống hết cột trái thì sang cột phải, rồi tới hàng nút dưới
	var seen: Array[String] = []
	for i: int in 30:
		var at := root.gui_get_focus_owner()
		if at == settings.get_node("%Keys"):
			break
		seen.append((at.get_parent().get_child(0) as Label).text)
		await _pad(JOY_BUTTON_DPAD_DOWN)
	check(seen.size() == 17 and seen[8] == "Hiện FPS" and seen[9] == "Độ khó", "đi xuống qua đủ %d ô: %s" % [seen.size(), ", ".join(seen)])
	for i: int in 8:
		await _pad(JOY_BUTTON_DPAD_UP)
	var choice := root.gui_get_focus_owner() as ChoiceButton
	check(choice != null and choice.text.contains("Nghịch Thiên"), "đi ngược lên: %s" % (choice.text if choice != null else "?"))
	await _pad(JOY_BUTTON_DPAD_LEFT)
	check(GameState.difficulty == &"tu_si" and (settings.get_node("%Note") as Label).text.contains("Mức chuẩn"), "đổi là có hiệu lực ngay")
	await _pad(JOY_BUTTON_B)
	await _pad(JOY_BUTTON_B)
	check(not get_tree().paused, "về game")


func _test_leave_and_continue() -> void:
	print("Về màn hình chính thì tự lưu; Tiếp tục thì vào lại")
	GameState.add_linh_thach(777)
	GameState.player_name = "Cố Dạ Vũ"
	var pause := arena.get_node("PauseMenu") as PauseMenu
	await _pad(JOY_BUTTON_START)
	(pause.get_node("%MainMenu") as Button).pressed.emit()
	await _wait_title()
	check(SaveManager.slot == SaveManager.NO_SLOT, "ở màn hình chính: không còn dùng ô nào")
	check(SaveReader.new(SaveManager.read(2).data).section("player").whole("linh_thach") == 777, "số tiền vừa nhặt đã vào file")
	check(_focus() == "Continue" and _node("Load").visible, "giờ có Tiếp tục, con trỏ đứng ở đó")
	check(_fits(_node("Panel")), "đủ tám nút vẫn vừa màn hình")
	GameState.reset()
	await _pad(JOY_BUTTON_A)
	await wait_main()
	check(GameState.linh_thach == 777 and GameState.difficulty == &"tu_si" and SaveManager.slot == 2, "Tiếp tục: đúng nhân vật, đúng ô")
	await _leave()
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(_slot_menu().visible and _focus_text().begins_with("Ô 2 · Cố Dạ Vũ\nKiếm Khách · Cấp 8 · Phàm Thai · Tu Sĩ · dưới 1 phút · "), "Tải: con trỏ ở ô có người: %s" % _focus_text().replace("\n", " / "))
	await _pad(JOY_BUTTON_DPAD_UP)
	await _pad(JOY_BUTTON_A)
	check(_slot_menu().visible and _message().contains("chưa có nhân vật"), "bấm ô trống: %s" % _message())
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	await wait_main()
	check(GameState.linh_thach == 777, "tải ô 2")


func _test_failed_save() -> void:
	print("Không lưu được lúc rời game")
	var pause := arena.get_node("PauseMenu") as PauseMenu
	var blocked := SaveManager.path_of(2) + ".tmp"
	DirAccess.make_dir_absolute(blocked)
	await _pad(JOY_BUTTON_START)
	var button := pause.get_node("%MainMenu") as Button
	button.pressed.emit()
	check(pause.visible and (pause.get_node("%Message") as Label).text.contains("Không lưu được"), (pause.get_node("%Message") as Label).text)
	button.pressed.emit()
	await _wait_title()
	check(true, "bấm lần nữa thì vẫn rời được")
	DirAccess.remove_absolute(blocked)

	print("Lưu hỏng, dọn đĩa, bấm lại thì lưu được")
	SaveManager.load_slot(2)
	SceneManager.resume()
	await wait_main()
	await wait_until(func() -> bool: return not SceneManager.is_busy, 400)
	GameState.add_linh_thach(23)
	pause = arena.get_node("PauseMenu") as PauseMenu
	DirAccess.make_dir_absolute(blocked)
	await _pad(JOY_BUTTON_START)
	(pause.get_node("%MainMenu") as Button).pressed.emit()
	DirAccess.remove_absolute(blocked)
	(pause.get_node("%MainMenu") as Button).pressed.emit()
	await _wait_title()
	check(SaveReader.new(SaveManager.read(2).data).section("player").whole("linh_thach") == 800, "ô 2 có 800 Linh Thạch")


func _test_overwrite() -> void:
	print("Ghi đè ô đang có người: hỏi hai lần")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus_text().begins_with("Ô 2 · Cố Dạ Vũ"), "ô 2 đang có người")
	await _pad(JOY_BUTTON_A)
	var confirm := _slot_menu().get_node("%ConfirmMenu") as ConfirmMenu
	var question := confirm.get_node("%Question") as Label
	check(confirm.visible and _focus() == "Refuse" and question.text.contains("Cố Dạ Vũ"), "hỏi lần một, đứng ở Thôi: %s" % question.text)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_A)
	check(confirm.visible and _focus() == "Refuse" and question.text.contains("mất hẳn"), "hỏi lần hai, lại đứng ở Thôi: %s" % question.text)
	await _pad(JOY_BUTTON_A)
	check(not confirm.visible and _slot_menu().visible and _focus_text().begins_with("Ô 2"), "Thôi: về đúng ô")
	await _pad(JOY_BUTTON_A)
	for i: int in 2:
		await _pad(JOY_BUTTON_DPAD_RIGHT)
		await _pad(JOY_BUTTON_A)
	check(await _skip_reel() and (_title.get_node("%CharacterMenu") as CharacterMenu).visible, "đồng ý cả hai lần: phim rồi sang màn tạo")
	await _pad(JOY_BUTTON_B)
	check(SaveManager.read(2).state == SaveManager.State.READY, "hủy giữa chừng: nhân vật cũ còn nguyên")


func _test_delete() -> void:
	print("Xóa ô")
	_node("Load").grab_focus()
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_focus_text() == "Xóa", "sang phải là nút Xóa")
	await _pad(JOY_BUTTON_A)
	for i: int in 2:
		await _pad(JOY_BUTTON_DPAD_RIGHT)
		await _pad(JOY_BUTTON_A)
	check(SaveManager.read(2).state == SaveManager.State.EMPTY and _message().contains("Đã xóa"), _message())
	check(_focus_text() == "Ô 2 · Trống", "con trỏ ở ô vừa xóa")
	await _pad(JOY_BUTTON_B)
	check(_focus() == "NewGame" and not _node("Load").visible, "hết ô: Tải ẩn đi, con trỏ về Chơi mới")


func _test_broken() -> void:
	print("Ô không đọc được, ô của bản mới hơn")
	_write(1, "{hỏng")
	_write(3, JSON.stringify({"save_version": SaveManager.SAVE_VERSION + 1, "player": {"origin": "org_kiem_khach"}}))
	_title.queue_free()
	await ticks(2)
	await _open_title()
	check(not _node("Continue").visible and _node("Load").visible, "không có gì để Tiếp tục, nhưng vẫn mở được Tải")
	_node("Load").grab_focus()
	await _pad(JOY_BUTTON_A)
	check(_focus_text() == "Ô 1 · Không đọc được", _focus_text())
	await _pad(JOY_BUTTON_A)
	check(_message().contains("Không đọc được ô lưu 1") and _focus_text() == "Ô 1 · Trống", _message())
	check(FileAccess.file_exists(SaveManager.path_of(1) + ".corrupt1"), "file hỏng vẫn còn")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(_message().contains("bản game mới hơn") and FileAccess.file_exists(SaveManager.path_of(3)), _message())
	SaveManager.erase(3)
	await _pad(JOY_BUTTON_B)


func _test_credits() -> void:
	print("Ghi công")
	_node("Credits").grab_focus()
	await _pad(JOY_BUTTON_A)
	var menu := _title.get_node("%CreditsMenu") as CreditsMenu
	var text := menu.get_node("%Text") as RichTextLabel
	check(menu.visible and _focus() == "Back" and _fits(menu.get_node("Center/Panel") as Control), "mở được, vừa màn hình")
	for i: int in 400:
		if text.is_finished():
			break
		await process_frame
	var all := text.get_parsed_text()
	for part: String in ["Galmuri11", "Lee Minseo", "Dialogue Manager", "Nathan Hoad", "SIL OPEN FONT LICENSE", "Permission is hereby granted", "Juan Linietsky", "FreeType"]:
		check(all.contains(part), "có \"%s\"" % part)
	check(not all.contains("Aseprite Wizard") and not all.contains("GdUnit4"), "thứ chưa đưa vào game thì không ghi")
	var listed := "\n".join(CreditsMenu.entries(FileAccess.get_file_as_string(CreditsMenu.SOURCE)))
	check(not listed.contains("`") and not listed.contains("|") and listed.count("https://") == 2, "đoạn ghi công không lọt dấu của markdown, có link")
	var bar := text.get_v_scroll_bar()
	send(&"ui_down", true, "key")
	for i: int in 30:
		await process_frame
	send(&"ui_down", false, "key")
	check(bar.value > 100.0 and bar.max_value > 5000.0, "giữ phím xuống thì cuộn: %.0f / %.0f" % [bar.value, bar.max_value])
	await _pad(JOY_BUTTON_B)
	check(_focus() == "Credits", "B về màn hình chính")


func _test_trial_has_no_slot() -> void:
	print("Thí Luyện, Đánh Hà Bá: không đụng tới ô lưu")
	_node("Boss").pressed.emit()
	await wait_scene(func() -> bool:
		var scene := get_tree().current_scene
		return scene != null and scene.scene_file_path == MainMenu.BOSS_SCENE)
	await ticks(5)
	check(SaveManager.slot == SaveManager.NO_SLOT and GameState.is_default_character(), "nhân vật mặc định, không có ô")
	EventBus.boss_defeated.emit(&"boss_ha_ba")
	await ticks(3)
	check(SaveManager.read_all().all(func(record: SaveManager.Record) -> bool: return record.state == SaveManager.State.EMPTY), "hạ boss cũng không ghi gì")


# --- Hàm phụ ---


## Phim đang chiếu thì bấm Start cho qua; trả về false nếu không có phim nào.
func _skip_reel() -> bool:
	var story := _title.get_node("%StoryPlayer") as StoryPlayer
	await process_frame
	var playing := story.is_playing()
	await _pad(JOY_BUTTON_START)
	await process_frame
	return playing and not story.is_playing()


func _open_title() -> void:
	if is_instance_valid(arena):
		arena.queue_free()
		await ticks(3)
	_title = (load(TITLE) as PackedScene).instantiate() as MainMenu
	root.add_child(_title)
	get_tree().current_scene = _title
	await ticks(3)


func _wait_title() -> void:
	await wait_scene(func() -> bool: return get_tree().current_scene is MainMenu)
	_title = get_tree().current_scene as MainMenu
	await ticks(3)


func _leave() -> void:
	await _pad(JOY_BUTTON_START)
	(arena.get_node("PauseMenu/%MainMenu") as Button).pressed.emit()
	await _wait_title()


func _write(slot: int, text: String) -> void:
	var file := FileAccess.open(SaveManager.path_of(slot), FileAccess.WRITE)
	file.store_string(text)


func _node(unique_name: String) -> Control:
	return _title.get_node("%" + unique_name) as Control


func _slot_menu() -> SlotMenu:
	return _title.get_node("%SlotMenu") as SlotMenu


func _message() -> String:
	return (_slot_menu().get_node("%Message") as Label).text


func _focus() -> String:
	var focused := root.gui_get_focus_owner()
	return String(focused.name) if focused != null else "không có"


func _focus_text() -> String:
	var focused := root.gui_get_focus_owner() as Button
	return focused.text if focused != null else "không có"


## Nằm trọn trong màn hình thiết kế.
func _fits(control: Control) -> bool:
	return Rect2(Vector2.ZERO, Vector2(1600, 1080)).encloses(control.get_global_rect())


func _pad(button: JoyButton) -> void:
	await process_frame
	press_pad(button)
