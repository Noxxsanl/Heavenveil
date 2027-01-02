extends "kit.gd"
## NPC và khung thoại trong main.tscn: bắt chuyện, hiện chữ, chọn câu trả lời, mọi file thoại có trong game
## (S11-03, S11-07, S11-09; docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 6 và 10). Chạy thêm --fixed-fps 60.

const FILES := "res://dialogue/test"
## Mỗi khung thoại nhiều nhất chừng này dòng chữ, mỗi câu trả lời một dòng.
const MAX_LINES := 2

var _box: DialogueBox
var _lao_ngu: Npc


func scene_path() -> String:
	return "res://main.tscn"


func run() -> void:
	root.size = Vector2i(1920, 1080)
	_box = arena.get_node("DialogueBox")
	_clear_spawns()
	_lao_ngu = _npc("LaoNgu")
	await _test_meet()
	await _test_typing()
	await _test_choice()
	await _test_no_way_out()
	await _test_mouse()
	await _test_menus_wait()
	await _test_hud()
	await _test_presence()
	await _test_all_texts()
	await _test_all_routes()


func _test_meet() -> void:
	print("Bắt chuyện")
	_start()
	EventBus.area_entered.emit(&"test_systems")
	await _stand_by(_lao_ngu, Vector3(1.2, 0.0, 0.5))
	var target := player.interactor.target
	check(target != null and target.owner == _lao_ngu and target.prompt == "Nói chuyện", "đứng gần: nhắc \"%s\"" % (target.prompt if target != null else "không có"))
	var before := _model(_lao_ngu).global_basis.z
	await tap(&"interact", 3, "key")
	check(state() == "Talk" and _box.visible and _box.line != null, "bấm tương tác: mở khung thoại")
	check(QuestManager.is_at(&"qst_chinh_h1_go_hoang", &"s2"), "nhiệm vụ biết là đã gặp")
	await ticks(40)
	var toward := (player.global_position - _lao_ngu.global_position) * Vector3(1.0, 0.0, 1.0)
	check(_facing(_lao_ngu).dot(toward.normalized()) > 0.97, "Lão Ngư quay mặt về người chơi")
	check(player.facing.dot(-toward.normalized()) > 0.97, "người chơi quay mặt về ông")
	check((_box.get_node("%SpeakerName") as Label).text == "Lão Ngư", "ghi tên người nói")
	var portrait := _box.get_node("%Portrait") as TextureRect
	check(portrait.is_visible_in_tree() and portrait.texture.resource_path.contains("chan_dung_lao_ngu"), "có chân dung của ông")
	var spot := player.global_position
	send(&"move_left", true, "key")
	await tap(&"dodge", 3, "key")
	await tap(&"attack", 3, "pad")
	await ticks(20)
	send(&"move_left", false, "key")
	check(state() == "Talk" and player.global_position.distance_to(spot) < 0.05, "đang nói chuyện thì không đi, không né, không đánh")
	var health := player.health.current
	player.hurtbox.receive(info(50.0))
	check(player.hurtbox.invulnerable and player.health.current == health, "và không mất máu")
	await _finish_talk()
	check(state() == "Idle" and not _box.visible, "hết lời: khung đóng, đi tiếp được")
	await ticks(60)
	check(_model(_lao_ngu).global_basis.z.dot(before) > 0.97, "ông quay về hướng cũ")
	await ticks(10)
	check(state() == "Idle", "phím bấm cuối không thành hành động khác: %s" % state())


func _test_typing() -> void:
	print("Chữ hiện dần")
	_start()
	await _talk(_lao_ngu, false)
	var text := _box.get_node("%Text") as DialogueLabel
	await ticks(12)
	check(text.is_typing and text.visible_ratio < 1.0 and text.visible_ratio > 0.0, "sau 0,2 giây hiện được %d%%" % roundi(text.visible_ratio * 100.0))
	check(not (_box.get_node("%Next") as Control).visible, "chưa hết câu thì chưa mời bấm tiếp")
	var first := _box.line.text
	await tap(&"interact", 3, "key")
	check(not text.is_typing and _box.line.text == first, "bấm giữa chừng: hiện hết câu, chưa sang câu sau")
	var next := _box.get_node("%Next") as Label
	check(next.visible and next.text != "", "mời bấm tiếp: %s" % next.text)
	await tap(&"interact", 3, "key")
	check(_box.line.text != first, "bấm nữa: sang câu sau")
	await ticks(400)
	check(not text.is_typing and _box.line.responses.size() == 2, "để yên thì tự hiện hết, rồi hiện câu trả lời")
	await _finish_talk()


func _test_choice() -> void:
	print("Câu trả lời")
	_start()
	var ghost := _npc("HonCoGai")
	GameState.rest_at(&"")
	await ticks(5)
	check(not ghost.is_present() and not _model(ghost).is_visible_in_tree(), "chưa hạ thủy quỷ: không thấy hồn, nghỉ rồi cũng vậy")
	for each: Array in [["tieng_sao_giai_thoat", 0, 10], ["tieng_sao_hap_thu", 1, -10]]:
		_start()
		_reach_ghost()
		await _talk(ghost)
		await _press_until_choices()
		var buttons := _buttons()
		check(buttons.size() == 2 and _focus() == buttons[0], "hai câu, đứng ở câu đầu")
		var before := GameState.dao_tam
		await _pad(JOY_BUTTON_A)
		check(_box.line != null and not _box.line.responses.is_empty() and GameState.choices.is_empty(), "bấm A ngay lúc vừa hiện: chưa nhận, khỏi chọn nhầm")
		await ticks(24)
		if each[1] == 1:
			await _pad(JOY_BUTTON_DPAD_DOWN)
			check(_focus() == buttons[1], "D-pad xuống câu sau")
		await _pad(JOY_BUTTON_A)
		await ticks(4)
		check(GameState.has_choice(StringName(each[0] as String)) and GameState.choices.size() == 1, "ghi lại %s" % each[0])
		check(GameState.dao_tam - before == each[2], "Đạo Tâm %+d" % (GameState.dao_tam - before))
		check(ghost.is_present(), "hồn còn ở đó tới khi nói xong")
		await _finish_talk()
		await ticks(60)
		check(not ghost.is_present() and not _model(ghost).is_visible_in_tree(), "nói xong thì tan đi")
		GameState.rest_at(&"")
		await ticks(5)
		check(not _model(ghost).is_visible_in_tree(), "nghỉ rồi cũng không hiện lại")
		check(GameState.dao_tam - before == each[2] and GameState.choices.size() == 1, "không cộng thêm lần nào")
	check(GameState.has_item(&"spl_phe_huyet_trao") and GameState.linh_thach == 1500, "hấp thu: được phép và Linh Thạch")


## Lỗi của người viết thoại: hết câu trả lời nào được phép thì đóng khung, không giam người chơi.
func _test_no_way_out() -> void:
	print("Không còn câu trả lời nào")
	_start()
	var usual := _lao_ngu.dialogue
	_lao_ngu.dialogue = DialogueManager.create_resource_from_text(
			"~ start\nLão Ngư: Chọn đi.\n- Không bao giờ hiện [if false /]\n\tLão Ngư: Sai rồi.\n=> END\n") as DialogueResource
	await _talk(_lao_ngu, false)
	(_box.get_node("%Text") as DialogueLabel).skip_typing()
	await ticks(10)
	check(state() == "Idle" and not _box.visible, "khung đóng, đi tiếp được (%s)" % state())
	_lao_ngu.dialogue = usual


func _test_mouse() -> void:
	print("Chuột")
	_start()
	var dan_chai := _npc("DanChai")
	await _talk(dan_chai, false)
	await ticks(8)
	var first := _box.line.text
	await _click(Vector2(960, 300))
	check(not (_box.get_node("%Text") as DialogueLabel).is_typing and _box.line.text == first, "bấm chuột trái chỗ nào cũng được: hiện hết câu")
	await _click(Vector2(960, 300))
	check(_box.line.text != first, "bấm nữa: sang câu")
	await _press_until_choices()
	await ticks(24)
	await _click(Vector2(200, 200))
	check(_box.line != null and not _box.line.responses.is_empty(), "bấm ra ngoài lúc đang chọn: không chọn gì")
	await _click(_buttons()[0].get_global_rect().get_center())
	check(QuestManager.is_active(&"qst_phu_h1_tieng_sao"), "bấm vào câu trả lời: nhận nhiệm vụ")
	await _finish_talk()


func _test_menus_wait() -> void:
	print("Menu trong lúc nói chuyện")
	_start()
	await _talk(_lao_ngu)
	var pause := arena.get_node("PauseMenu") as PauseMenu
	press_key(KEY_ESCAPE)
	await _frames(3)
	check(not pause.visible and not get_tree().paused and state() == "Talk", "Esc không mở Tạm dừng")
	await _finish_talk()
	press_key(KEY_ESCAPE)
	await _frames(3)
	check(pause.visible and get_tree().paused, "nói xong thì mở được")
	press_key(KEY_ESCAPE)
	await _frames(3)
	# Bị đưa đi chỗ khác giữa chừng: khung thoại phải đóng theo
	await _talk(_lao_ngu)
	player.place(Vector3(1.0, 0.0, 10.0), Vector3.FORWARD)
	await ticks(3)
	check(state() == "Idle" and not _box.visible and not player.hurtbox.invulnerable, "bị dời chỗ giữa chừng: khung đóng, nhận đòn lại như thường")
	await _talk(_lao_ngu)
	check(_box.visible and _box.line != null, "bắt chuyện lại được")
	await _finish_talk()


func _test_hud() -> void:
	print("HUD")
	_start()
	var hud := arena.get_node("HUD")
	var status := hud.get_node("Status") as Control
	var tracker := hud.get_node("Status/Side/QuestTracker") as QuestTracker
	# Các phép thử trước còn để lại vài dòng báo, mỗi dòng 3 giây: đợi báo hết
	var notice := hud.get_node("%Notice") as Label
	check(await wait_until(func() -> bool: return hud._notices.is_empty() and notice.modulate.a == 0.0), "các dòng báo cũ đã hết")
	check(not tracker.visible, "chưa nhận gì thì không có dòng nhiệm vụ")
	EventBus.area_entered.emit(&"test_systems")
	await ticks(2)
	var title := tracker.get_node("%QuestTitle") as Label
	var goal := tracker.get_node("%QuestGoal") as Label
	check(tracker.visible and title.text == "Gò Hoang" and goal.text == "Nói chuyện với Lão Ngư", "nhận xong: %s — %s" % [title.text, goal.text])
	check(notice.text == "Nhiệm vụ mới: Gò Hoang" and notice.modulate.a > 0.9, "báo \"%s\"" % notice.text)
	await ticks(260)
	await _talk(_npc("DanChai"))
	check(not status.visible, "đang nói chuyện: HUD ẩn, nhường chỗ khung thoại")
	await _press_until_choices()
	await ticks(24)
	await _pad(JOY_BUTTON_A)
	await ticks(10)
	check(notice.text != "Nhiệm vụ mới: Tiếng Sáo Trong Lau", "đang nói chuyện thì chưa báo")
	await _finish_talk()
	await ticks(3)
	check(status.visible and notice.text == "Nhiệm vụ mới: Tiếng Sáo Trong Lau", "nói xong mới báo: %s" % notice.text)
	var width := notice.get_theme_font(&"font").get_string_size(notice.text, HORIZONTAL_ALIGNMENT_LEFT, -1, notice.get_theme_font_size(&"font_size")).x
	check(width <= notice.size.x, "dòng báo vừa khung: %d / %d" % [width, notice.size.x])
	EventBus.npc_talked.emit(&"npc_lao_ngu")
	EventBus.area_entered.emit(&"area_test_go_hoang")
	EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")
	check(goal.text == "Hạ lính Chấp Pháp 1/3", "tiến độ hiện ngay: %s" % goal.text)
	QuestManager.track(&"")
	check(not tracker.visible, "thôi theo dõi thì ẩn")


func _test_presence() -> void:
	print("Có mặt theo điều kiện")
	_start()
	var market := _npc("ThietTyCho")
	var camp := _npc("ThietTyTrai")
	await _stand_by(market, Vector3(0.0, 0.0, 1.2))
	check(market.is_present() and not camp.is_present(), "chưa mời: ở chợ")
	GameState.set_flag(&"f_hd_thiet_ty")
	await ticks(5)
	check(market.is_present(), "vừa mời xong, còn đứng trước mặt: chưa biến mất")
	check(camp.is_present(), "trên gò, ngoài tầm mắt: đã có mặt")
	await reset_player(Vector3(-12.0, 0.0, -9.0))
	await ticks(5)
	check(not market.is_present() and not _model(market).is_visible_in_tree(), "đi khuất rồi thì chợ vắng y")
	await reset_player(market.global_position + Vector3(0.0, 0.0, 1.2))
	await ticks(5)
	check(player.interactor.target == null or player.interactor.target.owner != market, "vắng mặt thì không bắt chuyện được")
	await _stand_by(camp, Vector3(0.0, 0.0, 1.2))
	check(player.interactor.target != null and player.interactor.target.owner == camp, "lên trại thì gặp")


## Mọi câu trong mọi file thoại: tên người nói có trong bảng npcs, câu không quá hai dòng, font có đủ ký tự.
func _test_all_texts() -> void:
	print("Mọi câu thoại vừa khung")
	_start()
	await _talk(_lao_ngu)
	var names: PackedStringArray = []
	for id: StringName in Database.ids("npc_"):
		names.append((Database.get_data(id) as NpcData).name)
	var text := _box.get_node("%Text") as RichTextLabel
	var width := text.size.x
	var font := text.get_theme_font(&"normal_font")
	var font_size := text.get_theme_font_size(&"normal_font_size")
	for file: String in DirAccess.get_files_at(FILES):
		if not file.ends_with(".dialogue"):
			continue
		var resource := load(FILES.path_join(file)) as DialogueResource
		var wrong: PackedStringArray = []
		var count := 0
		for key: String in resource.lines:
			var data: Dictionary = resource.lines[key]
			var words: String = data.get("text", "")
			if words == "":
				continue
			count += 1
			var is_reply: bool = data["type"] == "response"
			var room := width if not is_reply else 1100.0
			var tall := font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, room, font_size).y
			var lines := roundi(tall / font.get_height(font_size))
			if lines > (1 if is_reply else MAX_LINES):
				wrong.append("%d dòng: %s" % [lines, words])
			if not is_reply and not names.has(data.get("character", "")):
				wrong.append("người nói \"%s\"" % data.get("character", ""))
			if _missing(font, words) != "":
				wrong.append("font thiếu %s: %s" % [_missing(font, words), words])
		check(wrong.is_empty() and count > 3, "%s: %d câu %s" % [file, count, " | ".join(wrong)])
	var unread: PackedStringArray = []
	for id: StringName in Database.ids("qst_"):
		var quest := QuestManager.quest(id)
		var texts: PackedStringArray = [quest.title, quest.summary]
		for stage: QuestStage in quest.stages:
			texts.append(stage.journal_text)
			for objective: QuestObjective in stage.objectives:
				texts.append(objective.hint)
		for words: String in texts:
			if _missing(font, words) != "":
				unread.append("%s: %s" % [id, words])
	check(unread.is_empty(), "lời nhiệm vụ: font đủ ký tự %s" % " | ".join(unread))
	await _finish_talk()


## Bấm qua mọi lối trong mọi file, ở mọi bước của nhiệm vụ: lối nào cũng tới được chỗ hết lời.
func _test_all_routes() -> void:
	print("Mọi lối thoại đều kết thúc")
	var prepare: Array = [
		["LaoNgu", "", func() -> void: EventBus.area_entered.emit(&"test_systems")],
		["LaoNgu", "đã gặp", func() -> void:
			EventBus.area_entered.emit(&"test_systems")
			GameState.set_flag(&"f_h1_gap_lao_ngu")],
		["LaoNgu", "đã xong", func() -> void: QuestManager.force_complete(&"qst_chinh_h1_go_hoang")],
		["LaoNgu", "đã báo tin", func() -> void:
			QuestManager.force_complete(&"qst_chinh_h1_go_hoang")
			GameState.set_flag(&"f_h1_bao_tin")],
		["DanChai", "", func() -> void: pass],
		["DanChai", "đang làm", func() -> void: QuestManager.start(&"qst_phu_h1_tieng_sao")],
		["DanChai", "đã xong", func() -> void: QuestManager.force_complete(&"qst_phu_h1_tieng_sao")],
		["DanChai", "đã kể", func() -> void:
			QuestManager.force_complete(&"qst_phu_h1_tieng_sao")
			GameState.set_flag(&"f_h1_ke_tieng_sao")],
		["HonCoGai", "", _reach_ghost],
		["ThietTyCho", "", func() -> void: pass],
		["ThietTyCho", "có sẵn sắt", func() -> void: GameState.give_item(&"mat_hac_thiet", 3)],
		["ThietTyCho", "đang gom", func() -> void: QuestManager.start(&"qst_hd_thiet_ty")],
		["ThietTyCho", "chưa có trại", func() -> void:
			GameState.give_item(&"mat_hac_thiet", 3)
			QuestManager.start(&"qst_hd_thiet_ty")
			QuestManager.deliver(&"qst_hd_thiet_ty")],
		["ThietTyCho", "đã có trại", func() -> void:
			GameState.set_flag(&"f_h1_trai_da_chiem")
			GameState.give_item(&"mat_hac_thiet", 3)
			QuestManager.start(&"qst_hd_thiet_ty")
			QuestManager.deliver(&"qst_hd_thiet_ty")],
		["ThietTyTrai", "", func() -> void: GameState.set_flag(&"f_hd_thiet_ty")],
	]
	for each: Array in prepare:
		# Mỗi lượt chọn một câu khác nhau: lượt đầu luôn câu đầu, lượt hai luôn câu cuối
		for last: bool in [false, true]:
			_start()
			(each[2] as Callable).call()
			await _talk(_npc(each[0]))
			var said := 0
			while state() == "Talk" and said < 30:
				said += 1
				await _press_once(last)
			check(state() == "Idle" and said >= 1, "%s %s, chọn câu %s: %d lần bấm thì hết" % [each[0], each[1], "cuối" if last else "đầu", said])


# --- Hàm phụ ---

## Những ký tự font không vẽ được, bỏ qua dấu xuống dòng.
func _missing(font: Font, words: String) -> String:
	var missing := ""
	for letter: String in words.replace("\n", ""):
		if not font.has_char(letter.unicode_at(0)):
			missing += letter
	return missing



func _start() -> void:
	GameState.start_new(&"org_kiem_khach", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")


func _reach_ghost() -> void:
	QuestManager.start(&"qst_phu_h1_tieng_sao")
	EventBus.area_entered.emit(&"area_test_bai_lau")
	EventBus.enemy_killed.emit(&"enm_thuy_quy_tinh_anh", &"tinh_anh")


## Quái đứng gần thì đánh vào giữa câu chuyện.
func _clear_spawns() -> void:
	for spawner: Node in Level.active.get_node("Spawns").get_children():
		spawner.free()


func _npc(node_name: String) -> Npc:
	return Level.active.get_node("Npcs/" + node_name) as Npc


func _model(npc: Npc) -> HumanModel:
	return npc.get_node("%Model") as HumanModel


func _facing(npc: Npc) -> Vector3:
	return -_model(npc).global_basis.z


func _stand_by(npc: Npc, offset: Vector3) -> void:
	await reset_player(npc.global_position + offset, -offset)
	await ticks(6)


## Đứng cạnh rồi bắt chuyện. wait: chờ khung thoại hiện câu đầu cho xong.
func _talk(npc: Npc, wait := true) -> void:
	await ticks(3)
	await _stand_by(npc, Vector3(0.3, 0.0, 1.2))
	await wait_until(func() -> bool: return player.interactor.target != null and player.interactor.target.owner == npc, 90)
	await tap(&"interact", 3, "key")
	check(state() == "Talk" and _box.line != null, "bắt chuyện với %s" % npc.name)
	if wait and _box.line != null:
		(_box.get_node("%Text") as DialogueLabel).skip_typing()
		await ticks(1)


## Bấm một lần: hiện hết câu, sang câu, hoặc chọn câu đầu (câu cuối nếu last).
func _press_once(last := false) -> void:
	if _box.line == null:
		await ticks(1)
		return
	if (_box.get_node("%Text") as DialogueLabel).is_typing:
		(_box.get_node("%Text") as DialogueLabel).skip_typing()
	await ticks(1)
	if _box.line.responses.is_empty():
		await tap(&"interact", 2, "key")
		return
	await ticks(24)
	var buttons := _buttons()
	buttons[buttons.size() - 1 if last else 0].grab_focus()
	await tap(&"interact", 2, "key")
	await ticks(1)


func _press_until_choices() -> void:
	for i: int in 20:
		if _box.line == null or not _box.line.responses.is_empty():
			break
		await _press_once()
	(_box.get_node("%Text") as DialogueLabel).skip_typing()


func _finish_talk() -> void:
	for i: int in 40:
		if state() != "Talk":
			return
		await _press_once()
	check(false, "bấm 40 lần mà chưa hết lời")


func _buttons() -> Array[Button]:
	var result: Array[Button] = []
	for button: Node in _box.get_node("%Choices").get_children():
		result.append(button as Button)
	return result


func _focus() -> Control:
	return root.gui_get_focus_owner()


func _pad(button: JoyButton) -> void:
	await process_frame
	press_pad(button)
	await _frames(2)


func _click(at: Vector2) -> void:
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
	await _frames(2)


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame
