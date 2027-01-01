extends "test_gear_layout.gd"
## Nhật ký nhiệm vụ và màn truyền tống: bấm bằng tay cầm, chuột; bố cục ở hai cỡ màn hình; khung thoại dài nhất
## (S11-02, S11-03, S11-06; docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 5, 6 và 9). Chạy thêm --fixed-fps 60.

const MAIN := &"qst_chinh_h1_go_hoang"
const FLUTE := &"qst_phu_h1_tieng_sao"
const SMITH := &"qst_hd_thiet_ty"
const ESCAPE := &"qst_chinh_h0_thoat_dai"

var _log: QuestLog


func scene_path() -> String:
	return "res://main.tscn"


func run() -> void:
	_pause = arena.get_node("PauseMenu")
	_rest = arena.get_node("RestMenu")
	_log = _pause.get_node("%QuestLog")
	root.size = Vector2i(1920, 1080)
	await _frames(2)
	await _use_log()
	for screen: Vector2i in SCREENS:
		root.size = screen
		await _frames(2)
		print("Bố cục ở %d×%d" % [screen.x, screen.y])
		await _measure_log()
		await _measure_travel()
		await _measure_dialogue()


func _use_log() -> void:
	print("Nhật ký nhiệm vụ")
	_start()
	await _pad(JOY_BUTTON_START)
	(_pause.get_node("%Quests") as Control).grab_focus()
	await _pad(JOY_BUTTON_A)
	check(_log.visible and _text("%Message") + _all_text() != "" and _all_text().contains("Chưa nhận nhiệm vụ nào."), "chưa nhận gì: ghi rõ")
	await _pad(JOY_BUTTON_B)
	await _pad(JOY_BUTTON_B)
	check(not get_tree().paused, "B hai lần: chơi tiếp")
	_start()
	EventBus.area_entered.emit(&"test_systems")
	EventBus.npc_talked.emit(&"npc_lao_ngu")
	EventBus.area_entered.emit(&"area_test_go_hoang")
	EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")
	QuestManager.start(FLUTE)
	QuestManager.force_complete(SMITH)
	await _pad(JOY_BUTTON_START)
	(_pause.get_node("%Quests") as Control).grab_focus()
	await _pad(JOY_BUTTON_A)
	var rows := _log.get_node("%Rows")
	check(rows.get_child_count() == 2 and root.gui_get_focus_owner() == rows.get_child(0), "hai việc đang làm, đứng ở dòng đầu")
	check(_all_text().contains("Hạ lính Chấp Pháp 1/3"), "đọc được tiến độ: Hạ lính Chấp Pháp 1/3")
	var font := (_log.get_node("%Title") as Label).get_theme_font(&"font")
	check(font.has_char(QuestLog.DONE_MARK.unicode_at(0)), "font có dấu đã xong %s" % QuestLog.DONE_MARK)
	check(_all_text().contains("1.000 Linh Thạch") and _all_text().contains("Lão Ngư"), "ghi người giao và phần thưởng")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_all_text().contains("Vào bãi lau phía tây"), "xuống dòng: sang việc của Dân Chài")
	await _pad(JOY_BUTTON_A)
	var action := _log.get_node("%Action") as Button
	check(root.gui_get_focus_owner() == action and action.text == "Theo dõi", "A: sang nút %s" % action.text)
	await _pad(JOY_BUTTON_A)
	check(QuestManager.tracked == FLUTE, "A: theo dõi Tiếng Sáo Trong Lau")
	check(_all_text().contains("Theo dõi") and rows.get_child_count() == 2, "danh sách ghi lại")
	await _pad(JOY_BUTTON_B)
	if not _log.visible:
		check(false, "B ở cột phải phải lùi về danh sách chứ không đóng")
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	check((_log.get_node("%TabName") as Label).text == "Đã xong" and rows.get_child_count() == 1 and _all_text().contains("Bàn Tay Sắt"), "RB: tab Đã xong có Bàn Tay Sắt")
	await _pad(JOY_BUTTON_A)
	check(QuestManager.tracked == FLUTE and _log.visible, "việc đã xong: A không làm gì")
	await _pad(JOY_BUTTON_LEFT_SHOULDER)
	check((_log.get_node("%TabName") as Label).text == "Đang làm", "LB: về Đang làm")
	for i: int in 3:
		if get_tree().paused:
			await _pad(JOY_BUTTON_B)
	check(not get_tree().paused and not _log.visible, "đóng hết, chơi tiếp")
	var goal := arena.get_node("HUD/Status/Side/QuestTracker/%QuestGoal") as Label
	check(goal.text == "Vào bãi lau phía tây", "HUD theo việc vừa chọn: %s" % goal.text)
	QuestManager.start(ESCAPE)
	await _pad(JOY_BUTTON_START)
	(_pause.get_node("%Quests") as Control).grab_focus()
	await _pad(JOY_BUTTON_A)
	check(rows.get_child_count() == 3 and _all_text().contains("Phụ tuyến · Bản đồ thử · bước 1/"), "việc đang theo dõi đứng đầu, ghi là bản đồ thử")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_all_text().contains("Chủ tuyến · Mở đầu · bước 1/6"), "rồi tới việc của truyện: Mở đầu, bước 1/6")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_all_text().contains("Chủ tuyến · Bản đồ thử · bước 3/"), "việc của bản đồ thử xếp cuối")
	check(QuestText.chapter(QuestManager.quest(ESCAPE)) == "Mở đầu" and not _all_text().contains("Hồi 1"), "không chỗ nào ghi Gò Hoang là Hồi 1")
	for i: int in 2:
		await _pad(JOY_BUTTON_B)


## Mỗi nhiệm vụ ở mỗi bước, rồi cả ba khi đã xong.
func _measure_log() -> void:
	var problems := {}
	var tallest := 0.0
	var count := 0
	for id: StringName in [MAIN, FLUTE, SMITH]:
		for stage: QuestStage in QuestManager.quest(id).stages:
			_start()
			var progress: Array[int] = []
			for objective: QuestObjective in stage.objectives:
				progress.append(maxi(objective.count - 1, 0))
			QuestManager.from_dict({String(id): {"state": "active", "stage": String(stage.id), "progress": progress}}, id)
			_pause.open()
			_pause.open_child(_log)
			await _frames(2)
			tallest = maxf(tallest, _inspect(_log, problems))
			count += 1
			_log.close()
			_pause.close()
	_start()
	for id: StringName in [MAIN, FLUTE, SMITH]:
		QuestManager.force_complete(id)
	_pause.open()
	_pause.open_child(_log)
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	for row: Control in _log.get_node("%Rows").get_children():
		row.grab_focus()
		await _frames(2)
		tallest = maxf(tallest, _inspect(_log, problems))
		count += 1
	_report("Nhật ký, %d trang" % count, problems, tallest)
	_log.close()
	problems = {}
	await _frames(2)
	_report("Tạm dừng, thêm nút Nhiệm vụ", problems, _inspect(_pause, problems))
	_pause.close()
	await _frames(2)


func _measure_travel() -> void:
	_start()
	for each: Array in [[&"ld_test_01", "Linh Đài Bến Lau"], [&"ld_test_02", "Linh Đài Bến Nước"], [&"ld_test_03", "Linh Đài Gò Hoang"]]:
		GameState.discover_linh_dai(each[0], each[1], "res://levels/test/test_systems.tscn")
	GameState.rest_at(&"ld_test_03")
	await _frames(2)
	player.start_rest("Linh Đài Gò Hoang")
	await _frames(3)
	var problems := {}
	check((_rest.get_node("%TravelButton") as Button).visible, "menu Linh Đài có nút Truyền tống")
	_report("menu Linh Đài đủ nút", problems, _inspect(_rest, problems))
	(_rest.get_node("%TravelButton") as Control).grab_focus()
	await _pad(JOY_BUTTON_A)
	var travel := _rest.get_node("%TravelMenu") as TravelMenu
	problems = {}
	check(travel.visible and not _rest.visible, "A: mở màn Truyền tống")
	_report("Truyền tống", problems, _inspect(travel, problems))
	await _pad(JOY_BUTTON_B)
	check(_rest.visible and not travel.visible, "B: về menu Linh Đài")
	await _pad(JOY_BUTTON_B)
	await wait_state(["Idle"], 200)


## Câu dài nhất có trong các file thoại, và ba câu trả lời dài nhất.
func _measure_dialogue() -> void:
	var box := arena.get_node("DialogueBox") as DialogueBox
	var longest := ""
	var replies: Array[String] = []
	for file: String in DirAccess.get_files_at("res://dialogue/test"):
		if not file.ends_with(".dialogue"):
			continue
		var lines: Dictionary = (load("res://dialogue/test/" + file) as DialogueResource).lines
		for key: String in lines:
			var words: String = lines[key].get("text", "")
			if lines[key]["type"] == "response":
				replies.append(words)
			elif words.length() > longest.length():
				longest = words
	replies.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	box.show()
	(box.get_node("%SpeakerName") as Label).text = "Hồn Cô Gái"
	(box.get_node("%Portrait") as TextureRect).texture = load("res://art/portraits/chan_dung_hon_co_gai.png")
	(box.get_node("%PortraitFrame") as Control).show()
	var text := box.get_node("%Text") as RichTextLabel
	text.text = longest
	text.visible_ratio = 1.0
	var choices := box.get_node("%Choices")
	for i: int in 3:
		var button := Button.new()
		button.text = replies[i]
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		choices.add_child(button)
	(box.get_node("%ChoicesPanel") as Control).show()
	await _frames(3)
	var problems := {}
	_find_problems(box.get_node("Column") as Control, root.get_visible_rect(), problems)
	if text.get_line_count() > 2:
		problems["%d dòng: %s" % [text.get_line_count(), longest]] = true
	_report("khung thoại, ba câu trả lời", problems, (box.get_node("Column") as Control).size.y)
	for button: Node in choices.get_children():
		button.queue_free()
	(box.get_node("%ChoicesPanel") as Control).hide()
	box.hide()
	await _frames(2)


func _start() -> void:
	GameState.start_new(&"org_kiem_khach", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")


func _text(path: String) -> String:
	return (_log.get_node(path) as Label).text


## Mọi chữ đang hiện trong nhật ký.
func _all_text() -> String:
	var texts: PackedStringArray = []
	for label: Node in _log.find_children("*", "Label", true, false):
		if (label as Label).is_visible_in_tree():
			texts.append((label as Label).text)
	return "\n".join(texts)


func _pad(button: JoyButton) -> void:
	await process_frame
	press_pad(button)
	await _frames(2)
