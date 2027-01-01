extends "res://tests/scenarios/kit.gd"
## Menu Tạm dừng, Cài đặt, Đổi phím, màn hình chính, bằng bàn phím và tay cầm (S6-05).

var pause: PauseMenu
var settings_menu: SettingsMenu
var keys: KeyBindMenu


func scene_path() -> String:
	return "res://levels/test/test_boss_ha_ba.tscn"


func run() -> void:
	pause = arena.get_node("PauseMenu")
	settings_menu = pause.get_node("%SettingsMenu")
	keys = settings_menu.get_node("%KeyBindMenu")
	await _test_pause()
	await _test_settings()
	await _test_rebind()
	await _test_rest()
	_test_scroll_theme()
	await _test_main_menu()


## Khung giấy cuộn (S7-07): mọi menu dùng chung một Theme, và chữ đủ tương phản với nền của nó. 4,5 là mức
## tối thiểu WCAG AA cho chữ thường.
func _test_scroll_theme() -> void:
	print("Theme giấy cuộn")
	var scroll := load("res://ui/theme/scroll_theme.tres") as Theme
	for path: String in ["ui/menus/pause_menu", "ui/menus/settings_menu", "ui/menus/key_bind_menu", "ui/menus/result_menu", "ui/menus/rest_menu", "ui/menus/breakthrough_menu", "ui/star_chart/star_chart", "ui/inventory/inventory_menu", "ui/inventory/equipment_menu", "ui/inventory/spell_menu", "ui/inventory/art_menu", "ui/menus/bestiary_menu", "ui/crafting/forge_menu", "ui/crafting/alchemy_menu", "ui/crafting/shop_menu", "ui/crafting/flask_menu", "ui/quest/quest_log", "ui/menus/travel_menu", "ui/menus/slot_menu", "ui/menus/confirm_menu", "ui/menus/credits_menu", "tools/bug_report"]:
		var menu := (load("res://%s.tscn" % path) as PackedScene).instantiate()
		check((menu.find_child("Panel") as PanelContainer).theme == scroll, "%s dùng khung giấy cuộn" % path)
		menu.free()
	var paper := _middle_of(scroll.get_stylebox(&"panel", &"PanelContainer"))
	var rows: Dictionary[String, Array] = {
		"chữ thường": [scroll.get_color(&"font_color", &"Label"), paper],
		"đề mục": [scroll.get_color(&"font_color", &"HeadingLabel"), paper],
		"ghi chú": [scroll.get_color(&"font_color", &"NoteLabel"), paper],
		"dòng cần để ý": [scroll.get_color(&"font_color", &"StrongLabel"), paper],
		"chú thích": [scroll.get_color(&"font_color", &"TooltipLabel"), _middle_of(scroll.get_stylebox(&"panel", &"TooltipPanel"))],
		"chỉ số tăng": [StatText.UP_COLOR, paper],
		"chỉ số giảm": [StatText.DOWN_COLOR, paper],
	}
	var text_box := (scroll.get_stylebox(&"normal", &"LineEdit") as StyleBoxFlat).bg_color
	rows["ô nhập"] = [scroll.get_color(&"font_color", &"LineEdit"), text_box]
	var hint := scroll.get_color(&"font_placeholder_color", &"LineEdit")
	rows["ô nhập, chữ gợi ý"] = [text_box.lerp(Color(hint, 1.0), hint.a), text_box]
	# Chữ quanh vòng sao nằm trên đĩa và nền trời; lấy chỗ sáng nhất của nền
	for color: Color in [StarRing.TEXT_COLOR, StarRing.CHOSEN_COLOR, StarRing.RAISED_COLOR]:
		rows["Tinh Đồ #%s" % color.to_html(false)] = [color, _brightest_of("res://art/ui/nen_tinh_do.png", 0.99)]
	for style: String in ["normal", "hover", "focus", "pressed", "disabled"]:
		var font := &"font_color" if style == "normal" else StringName("font_%s_color" % style)
		rows["nút " + style] = [scroll.get_color(font, &"Button"), _middle_of(scroll.get_stylebox(style, &"Button"))]
	for row: String in rows:
		var ratio := _contrast(rows[row][0], rows[row][1])
		check(ratio >= 4.5, "%s: tương phản %.1f" % [row, ratio])


## Màu ở giữa ảnh của khung.
func _middle_of(box: StyleBox) -> Color:
	var path := (box as StyleBoxTexture).texture.resource_path
	var image := Image.load_from_file(ProjectSettings.globalize_path(path))
	return image.get_pixelv(Vector2i(image.get_size() * 0.5))


## Màu của ảnh mà chừng này phần điểm ảnh tối hơn hoặc bằng nó; bỏ phần còn lại vì là mấy chấm sao.
func _brightest_of(path: String, part: float) -> Color:
	var image := Image.load_from_file(ProjectSettings.globalize_path(path))
	var colors: Array[Color] = []
	for y: int in range(0, image.get_height(), 4):
		for x: int in range(0, image.get_width(), 4):
			colors.append(image.get_pixel(x, y))
	colors.sort_custom(func(a: Color, b: Color) -> bool: return a.get_luminance() < b.get_luminance())
	return colors[int(part * (colors.size() - 1))]


func _contrast(a: Color, b: Color) -> float:
	var bright := maxf(a.srgb_to_linear().get_luminance(), b.srgb_to_linear().get_luminance())
	var dark := minf(a.srgb_to_linear().get_luminance(), b.srgb_to_linear().get_luminance())
	return (bright + 0.05) / (dark + 0.05)


func _test_pause() -> void:
	print("Tạm dừng")
	await reset_player(player.global_position)
	await _press(KEY_ESCAPE)
	check(get_tree().paused and pause.visible, "Esc thì dừng game, hiện menu")
	check(focus_name() == "Resume", "focus ở nút đầu: %s" % focus_name())
	check(AudioManager.is_muffled(), "nhạc nghẹt đi")
	await _press(KEY_ESCAPE)
	check(not get_tree().paused and not pause.visible, "Esc lần nữa thì chơi tiếp")
	check(not AudioManager.is_muffled(), "nhạc trở lại")
	await _pad(JOY_BUTTON_START)
	check(get_tree().paused, "Start của tay cầm cũng mở")
	for button: String in ["Equipment", "Inventory", "Quests", "Bestiary", "Settings"]:
		await _pad(JOY_BUTTON_DPAD_DOWN)
		check(focus_name() == button, "D-pad xuống nút %s" % focus_name())
	await _pad(JOY_BUTTON_B)
	check(not get_tree().paused, "B thì đóng")
	await ticks(20)
	check(state() == "Idle", "B đóng menu không niệm phép: %s" % state())


func _test_settings() -> void:
	print("Cài đặt")
	await _pad(JOY_BUTTON_START)
	for i: int in 5:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(settings_menu.visible and not pause.visible, "A mở Cài đặt, menu mẹ ẩn đi")
	check(root.gui_get_focus_owner() is HSlider, "focus ở thanh trượt đầu")
	for i: int in 3:
		await _pad(JOY_BUTTON_DPAD_LEFT)
	check(Settings.value("audio", "master") == 65, "trái ba lần: 80 xuống %d" % Settings.value("audio", "master"))
	for i: int in 5:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	var choice := root.gui_get_focus_owner() as ChoiceButton
	var before: String = Settings.value("video", "preset")
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(choice != null and Settings.value("video", "preset") != before, "phải: đổi mức đồ họa")
	# Đẩy cần từ từ rồi giữ: cả chuỗi sự kiện chỉ là một lần
	for push: Array in [["sang phải", 1.0], ["sang trái", -1.0]]:
		before = Settings.value("video", "preset")
		for value: float in [0.3, 0.55, 0.8, 1.0, 0.95, 1.0, 0.2, 0.0]:
			await _axis(JOY_AXIS_LEFT_X, value * (push[1] as float))
		check(Settings.value("video", "preset") != before, "gạt cần %s một lần thì đổi đúng một nấc" % push[0])
	check(root.gui_get_focus_owner() == choice, "focus vẫn ở ô đó")
	await _pad(JOY_BUTTON_B)
	check(pause.visible and focus_name() == "Settings", "B về menu mẹ, focus về chỗ cũ")
	check(get_tree().paused, "vẫn đang dừng")


func _test_rebind() -> void:
	print("Đổi phím bằng giao diện")
	pause.open_child(settings_menu)
	settings_menu.open_child(keys)
	var first := root.gui_get_focus_owner() as Button
	check(first != null and first.text == "W", "focus ở ô đầu: %s" % (first.text if first != null else "không có"))
	var cell := _cell(&"flask", false)
	cell.grab_focus()
	await _press(KEY_ENTER)
	check(keys.is_waiting(), "Enter: chờ phím mới")
	await _press(KEY_F8)
	check(keys.is_waiting() and not BugReport.visible, "F8 không gán được, cũng không mở báo lỗi")
	await _pad(JOY_BUTTON_Y)
	check(keys.is_waiting(), "nút tay cầm không gán vào cột bàn phím")
	await _press(KEY_ESCAPE)
	check(not keys.is_waiting() and keys.visible and cell.text == "R", "Esc thì thôi, vẫn ở màn này")
	await _press(KEY_ENTER)
	await _press(KEY_V)
	check(cell.text == "V" and not keys.is_waiting(), "gán V: ô ghi %s" % cell.text)
	check(root.gui_get_focus_owner() == cell, "focus vẫn ở ô đó")
	await _press(KEY_ENTER)
	await _press(KEY_E)
	check(focus_name() == "Swap", "E đang dùng: hỏi đổi chỗ")
	check(cell.text != "E", "chưa đồng ý thì chưa đổi")
	await _press(KEY_ESCAPE)
	check(keys.visible and _cell(&"interact", false).text == "E", "Esc: giữ như cũ")
	await _press(KEY_ENTER)
	await _press(KEY_E)
	await _press(KEY_ENTER)
	check(
			cell.text == "E" and _cell(&"interact", false).text == "V",
			"đồng ý: Hồ lô %s, Tương tác %s" % [cell.text, _cell(&"interact", false).text])
	var pad_cell := _cell(&"flask", true)
	pad_cell.grab_focus()
	await _pad(JOY_BUTTON_A)
	await _axis(JOY_AXIS_TRIGGER_LEFT, 0.3)
	check(keys.is_waiting(), "bóp cò nhẹ thì chưa tính")
	await _axis(JOY_AXIS_TRIGGER_LEFT, 0.9)
	await _axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	check(focus_name() == "Swap", "cò trái đang dành cho Chiêu 2: hỏi đổi chỗ")
	await _pad(JOY_BUTTON_A)
	check(pad_cell.text == "LT", "gán cò trái: %s" % pad_cell.text)
	await _pad(JOY_BUTTON_A)
	await _axis(JOY_AXIS_RIGHT_X, 1.0)
	await _axis(JOY_AXIS_RIGHT_X, 0.0)
	check(keys.is_waiting(), "cần phải để dành cho đổi mục tiêu")
	await _seconds(KeyBindMenu.WAIT_TIME + 0.3)
	check(not keys.is_waiting() and pad_cell.text == "LT", "chờ 5 giây không nhấn thì thôi")
	(keys.get_node("%ResetPad") as Button).pressed.emit()
	(keys.get_node("%ResetKeys") as Button).pressed.emit()
	check(pad_cell.text == "LB" and cell.text == "R", "khôi phục mặc định cả hai cột")
	await _press(KEY_ESCAPE)
	await _press(KEY_ESCAPE)
	await _press(KEY_ESCAPE)
	check(not get_tree().paused and not pause.visible, "Esc ba lần thì ra tới trận")
	await ticks(5)


func _test_rest() -> void:
	print("Đang nghỉ ở Linh Đài")
	player.start_rest("Thử")
	await ticks(5)
	check(focus_name() == "StarChartButton", "focus ở Thắp sao: %s" % focus_name())
	# Tâm Khiếu, Bí Kỹ, Tâm Pháp, Hồ lô rồi tới Rời đi; Đột phá, Tẩy tủy ẩn vì chưa có vật phẩm
	for i: int in 5:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	check(focus_name() == "Leave", "xuống năm nút là Rời đi: %s" % focus_name())
	await _pad(JOY_BUTTON_A)
	check(await wait_state(["Idle"], 60) >= 0, "tay cầm: A ở nút Rời đi là đứng dậy")
	player.start_rest("Thử")
	await ticks(5)
	await _pad(JOY_BUTTON_B)
	check(await wait_state(["Idle"], 60) >= 0, "tay cầm: B cũng vậy")
	player.start_rest("Thử")
	await ticks(5)
	await _press(KEY_ESCAPE)
	check(not pause.visible and not get_tree().paused, "Esc là đứng dậy, không mở Tạm dừng")
	await wait_state(["Idle"])
	await _press(KEY_ESCAPE)
	check(pause.visible, "đứng dậy rồi thì Esc mở Tạm dừng")
	pause.close()


func _test_main_menu() -> void:
	print("Màn hình chính")
	arena.queue_free()
	await ticks(3)
	var menu := (load("res://ui/menus/main_menu.tscn") as PackedScene).instantiate()
	root.add_child(menu)
	await ticks(3)
	check(focus_name() == "NewGame", "focus ở Chơi mới: %s" % focus_name())
	for i: int in 3:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check((menu.get_node("%SettingsMenu") as SettingsMenu).visible, "mở được Cài đặt")
	await _pad(JOY_BUTTON_B)
	check(focus_name() == "Settings", "quay lại đúng nút")
	check(ResourceLoader.exists(MainMenu.ARENA_SCENE) and ResourceLoader.exists(MainMenu.BOSS_SCENE), "hai cảnh chơi có thật")


func focus_name() -> String:
	var focused := root.gui_get_focus_owner()
	return String(focused.name) if focused != null else "không có"


func _cell(action: StringName, with_pad: bool) -> Button:
	var row := Settings.ACTIONS.find(action)
	return keys.get_node("%Grid").get_child(row * 3 + (2 if with_pad else 1)) as Button


## Điều hướng menu của Godot chỉ nhận phím tới ngoài nhịp vật lý, như khi chơi thật.
func _press(code: Key) -> void:
	await process_frame
	press_key(code)


func _pad(button: JoyButton) -> void:
	await process_frame
	press_pad(button)


func _axis(axis: JoyAxis, value: float) -> void:
	await process_frame
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()


## Game đang dừng nên nhịp vật lý vẫn chạy mà giờ của menu tính theo khung hình.
func _seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout
