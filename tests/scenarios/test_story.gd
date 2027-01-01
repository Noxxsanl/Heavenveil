extends "test_title.gd"
## Khung cảnh truyện: bỏ qua ở mọi lúc, bấm hết, để tự chạy hết; màn hỏi bắt đầu từ đâu, đi thẳng tới Gò Hoang; phụ
## đề, thẻ tên (S12C-02, S12C-03, S12C-08; docs/dac-ta/mo-dau.md, mục 1, 2 và 6). Chạy thêm --fixed-fps 60.

const REELS: Array[String] = ["res://data/story/rel_mo_dau.tres", "res://data/story/rel_roi_dai.tres"]


func run() -> void:
	root.size = Vector2i(1600, 1080)
	await _test_reels()
	await _test_subtitles()
	await _open_title()
	await _test_skip_prologue()


func _test_reels() -> void:
	var story := (load("res://ui/story/story_player.tscn") as PackedScene).instantiate() as StoryPlayer
	root.add_child(story)
	var ended := [0]
	story.finished.connect(func() -> void: ended[0] += 1)
	for path: String in REELS:
		var reel := load(path) as StoryReel
		print(path.get_file())
		var skipped := 0
		for wait: int in [0, 1, 10, 30, 36, 37, 60, 200, 500, 520, 540, 900]:
			ended[0] = 0
			story.play(reel)
			await _frames_passed(wait)
			await _pad(JOY_BUTTON_START if wait % 20 == 0 else JOY_BUTTON_B)
			skipped += 1 if ended[0] == 1 and not story.is_playing() and not story.visible and not get_tree().paused else 0
		check(skipped == 12, "bỏ qua ở 12 thời điểm: %d lần thoát ngay, game chạy lại" % skipped)
		ended[0] = 0
		story.play(reel)
		var presses := 0
		while story.is_playing() and presses < 200:
			await _pad(JOY_BUTTON_A)
			presses += 1
		var lines := 0
		for frame: StoryFrame in reel.frames:
			lines += frame.lines.size()
		check(ended[0] == 1 and presses >= lines, "%d tranh, %d câu, bấm liền tay %d lần thì hết" % [reel.frames.size(), lines, presses])
		ended[0] = 0
		story.play(reel)
		var frames := 0
		while story.is_playing() and frames < 60 * 150:
			await process_frame
			frames += 1
		check(ended[0] == 1, "để yên thì tự hết sau %.0f giây" % (frames / 60.0))
	await _test_device(story)
	# Chiếu dở mà cảnh bị bỏ: game không được dừng mãi
	story.play(load(REELS[0]) as StoryReel)
	await _frames_passed(20)
	story.free()
	check(not get_tree().paused, "bỏ cảnh giữa lúc chiếu: game chạy lại")


## Đổi từ bàn phím sang tay cầm giữa phim thì dòng nhắc đổi theo; mở khung báo lỗi thì phim đứng lại.
func _test_device(story: StoryPlayer) -> void:
	story.play(load(REELS[0]) as StoryReel)
	await _frames_passed(5)
	press_key(KEY_F)
	await _frames_passed(2)
	var hint := story.get_node("%Hint") as Label
	var keys := hint.text
	await _pad(JOY_BUTTON_DPAD_UP)
	check(Settings.with_pad and hint.text != keys, "cầm tay cầm giữa phim: \"%s\" → \"%s\"" % [keys, hint.text])
	press_key(KEY_F8)
	await _frames_passed(3)
	var before := story._frame_time
	await _frames_passed(120)
	check(BugReport.is_open() and story.is_playing() and is_equal_approx(story._frame_time, before), "mở báo lỗi: phim đứng lại")
	BugReport._close()
	await _frames_passed(30)
	check(not BugReport.is_open() and story._frame_time > before, "đóng báo lỗi: phim chạy tiếp")
	story._end()


func _test_subtitles() -> void:
	print("Phụ đề, thẻ tên")
	var main := (load("res://main.tscn") as PackedScene).instantiate() as Main
	arena.queue_free()
	await ticks(2)
	root.add_child(main)
	get_tree().current_scene = main
	arena = main
	player = main.player
	await ticks(30)
	var subtitle := main.get_node("Subtitle") as Subtitle
	var card := main.get_node("TitleCard") as TitleCard
	EventBus.line_spoken.emit("Ngục Tốt", "Một.")
	EventBus.line_spoken.emit("", "Hai.")
	EventBus.title_shown.emit("Phù Quan Trạch", "Đầm quan tài nổi")
	await ticks(20)
	check(subtitle.current.contains("Một") and card.is_showing() and card.current_title() == "Phù Quan Trạch", "câu đầu: %s; thẻ %s" % [subtitle.current, card.current_title()])
	await wait_until(func() -> bool: return subtitle.current.contains("Hai"), 400)
	check(subtitle.current.contains("Hai") and not get_tree().paused, "rồi tới câu sau, game không dừng")
	await wait_until(func() -> bool: return subtitle.current == "" and not card.is_showing(), 600)
	check(subtitle.current == "" and not card.is_showing(), "tự tắt hết")


func _test_skip_prologue() -> void:
	print("Đã có nhân vật đi hết Mở đầu: được hỏi bắt đầu từ đâu")
	GameState.start_new(&"org_vo_can", &"key_linh_qua_tu", GameState.DEFAULT_PALETTE, "Cố Dạ Vũ")
	GameState.set_flag(&"f_h0_xong")
	SaveManager.begin(1)
	SaveManager.close()
	GameState.reset()
	await _open_title()
	(_node("NewGame") as Button).grab_focus()
	await _pad(JOY_BUTTON_A)
	# Con trỏ đứng sẵn ở ô trống đầu tiên, ô 2
	await _pad(JOY_BUTTON_A)
	var asked := _title.get_node("%StartMenu") as StartMenu
	check(asked.visible and _focus() == "Prologue", "hỏi, con trỏ ở Từ Mở đầu")
	check(_fits(asked.get_node("Center/Panel") as Control), "vừa màn hình")
	await _pad(JOY_BUTTON_B)
	check(not asked.visible and _node("Panel").visible, "B: về màn hình chính")
	(_node("NewGame") as Button).grab_focus()
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus() == "Skip", "xuống một: %s" % _focus_text())
	await _pad(JOY_BUTTON_A)
	var menu := _title.get_node("%CharacterMenu") as CharacterMenu
	check(menu.visible and not (menu.get_node("%Intro") as Label).visible and not (_title.get_node("%StoryPlayer") as StoryPlayer).is_playing(), "không phim, không câu dẫn, vào thẳng tạo nhân vật")
	(menu.get_node("%Start") as Button).grab_focus()
	await _pad(JOY_BUTTON_A)
	await wait_main()
	check(Level.active.scene_file_path == MainMenu.WORLD_SCENE and SaveManager.slot == 2, "tới Gò Hoang, ô 2")
	check(GameState.realm_id == GameState.START_REALM and GameState.has_flask and GameState.weapon_in_hand() != null, "Điểm Tinh, có hồ lô, có vũ khí")
	check(not GameState.has_item(&"wpn_doan_kiem") and not GameState.has_item(&"tsm_nghich_menh") and QuestManager.state_of(&"qst_chinh_h0_thoat_dai") != QuestManager.ACTIVE, "không có Đoạn Kiếm, Nghịch Mệnh Bội, không có nhiệm vụ Mở đầu")


func _frames_passed(count: int) -> void:
	for i: int in count:
		await process_frame
