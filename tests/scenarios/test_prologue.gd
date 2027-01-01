extends "test_loop.gd"
## Trọn Mở đầu như người chơi mới, đường thua (S12C; docs/dac-ta/mo-dau.md): màn hình chính → phim → tạo nhân vật →
## Trảm Tiên Đài, đánh thật từng tên lính → gục dưới đao Đao Phủ → cảnh sao rơi → Phù Quan Trạch → thắp sao → lên đò
## → Gò Hoang. Người chơi bất tử trong lúc đánh lính vì máy đánh vụng. Chạy thêm --fixed-fps 60.

const PLATFORM := "res://levels/prologue/tram_tien_dai.tscn"
const SWAMP := "res://levels/prologue/phu_quan_trach.tscn"
const ESCAPE := &"qst_chinh_h0_thoat_dai"

# Các câu đã nghe, "ai: câu"
var _heard: Array[String] = []
var _titles: Array[String] = []


func run() -> void:
	root.size = Vector2i(1600, 1080)
	EventBus.line_spoken.connect(func(speaker: String, text: String) -> void: _heard.append("%s: %s" % [speaker, text]))
	EventBus.title_shown.connect(func(title: String, _text: String) -> void: _titles.append(title))
	await _start_new_game()
	await _hear_verdict()
	await _take_gear()
	await _clear_yard()
	await _cross_bridge()
	await _take_flask()
	await _lose_to_headsman()
	await _leave_coffin()
	await _light_star()
	await _take_ferry()
	# Máy đi thẳng, bỏ qua phim và lời thoại, không ngập ngừng: đây là mức ngắn nhất
	print("Máy đi hết Mở đầu trong %.1f phút giờ game" % (Engine.get_physics_frames() / 3600.0))


func _start_new_game() -> void:
	print("Chơi mới, phim mở đầu, tạo nhân vật")
	arena.queue_free()
	await ticks(3)
	var title := (load("res://ui/menus/main_menu.tscn") as PackedScene).instantiate() as MainMenu
	root.add_child(title)
	get_tree().current_scene = title
	await ticks(3)
	var story := title.get_node("%StoryPlayer") as StoryPlayer
	var menu := title.get_node("%CharacterMenu") as CharacterMenu
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	await ticks(2)
	check(story.is_playing() and not menu.visible and get_tree().paused, "chọn ô xong: phim chạy")
	for i: int in 6:
		await _pad(JOY_BUTTON_A)
		await ticks(4)
	check(story.is_playing(), "bấm A là sang câu, phim chưa hết")
	await _pad(JOY_BUTTON_START)
	await ticks(2)
	check(not story.is_playing() and menu.visible and not get_tree().paused, "Start: bỏ qua, sang tạo nhân vật")
	var intro := menu.get_node("%Intro") as Label
	check(intro.visible and intro.text.contains("không khai tên"), intro.text)
	for column: String in ["Left", "Middle", "Right"]:
		var box := (menu.get_node("Columns/" + column) as Control).get_global_rect()
		check(Rect2(Vector2.ZERO, Vector2(root.size)).encloses(box), "cột %s vừa màn hình: %s" % [column, box])
	(menu.get_node("%Start") as Button).grab_focus()
	await _pad(JOY_BUTTON_A)
	await wait_main()
	_box = arena.get_node("DialogueBox")
	check(Level.active is TramTienDai and SaveManager.slot == 1, "vào Trảm Tiên Đài, ô 1")


func _hear_verdict() -> void:
	print("Pháp trường: nghe đọc án, sao rơi, còng đứt")
	check(state() == "Held", "bị giữ tại chỗ")
	check(GameState.realm_id == &"rlm_pham_thai" and GameState.weapon_in_hand() == null and not GameState.has_flask, "Phàm Thai, tay không, chưa có hồ lô")
	check(not (arena.get_node("HUD/%FlaskSlot") as Control).visible, "HUD không có ô hồ lô")
	check(QuestManager.is_at(ESCAPE, &"s1") and QuestManager.tracked == ESCAPE, "tự nhận Thoát Trảm Tiên Đài")
	check(_titles == ["Mở đầu"], "thẻ tên: %s" % [_titles])
	var from := player.global_position
	hold_move(Vector2.RIGHT)
	await ticks(40)
	hold_move(Vector2.ZERO)
	check(player.global_position.distance_to(from) < 0.05, "chưa đi được")
	var waited := await wait_state(["Idle"], 1500)
	check(waited > 0 and GameState.has_flag(&"f_h0_dut_cong"), "sao rơi sau %.1f giây, còng đứt" % (waited / 60.0))
	check(_heard.size() == 3 and _heard[2].contains("tiểu tử"), "\n          ".join(_heard))
	var hints := arena.get_node("ControlHints") as ControlHints
	check(hints.current_lesson() == &"move", "dạy đi")
	await walk_to(Vector3(4.0, 0.0, 0.5), 0.4)
	await walk_to(Vector3(0.0, 0.0, 2.0), 0.4)
	check(hints.current_lesson() != &"move", "đi một đoạn thì thôi dạy")
	await _meet("LaoTu", [0])


func _take_gear() -> void:
	print("Giá tang vật")
	check(await walk_to(Vector3(11.5, 0.0, -2.9), 0.4), "đi bộ tới giá")
	check(_lesson() == &"interact", "dạy Tương tác")
	await walk_to(Vector3(8.5, 0.0, 1.0), 0.4)
	await tap(&"interact", 3, "key")
	check(_lesson() == &"interact", "bấm khi chưa tới giá: vẫn còn dạy")
	var prize := _node("Prizes/VuKhi")
	check((prize.get_node("kiem") as Node3D).visible and not (prize.get_node("con") as Node3D).visible, "trên giá là kiếm của Kiếm Khách")
	check(await walk_to(Vector3(14.9, 0.0, 0.5), 0.5), "ra trước cổng sân canh")
	check(not await walk_to(Vector3(18.5, 0.0, 0.5), 0.5, 120), "chưa lấy đồ: cổng đóng")
	await walk_to(Vector3(11.5, 0.0, -2.9), 0.4)
	await _interact("LayVuKhi")
	check(GameState.weapon_in_hand() != null and GameState.weapon_in_hand().data_id == &"wpn_thanh_phong_kiem", "cầm lại Thanh Phong Kiếm")
	check(_lesson() == &"", "lấy được đồ thì thôi dạy")
	check(not prize.visible and QuestManager.is_at(ESCAPE, &"s2"), "giá trống, sang bước 2")
	check(_heard[-1].contains("sổng còng"), _heard[-1])
	await ticks(60)
	check(_saved().section("world").dictionary("flags").has("f_h0_lay_vu_khi"), "mốc đã ghi vào ô lưu")


func _clear_yard() -> void:
	print("Sân canh")
	player.set_invincible(true)
	check(await walk_to(Vector3(18.6, 0.0, 0.5), 0.5), "cổng mở, vào sân")
	check(_lesson() == &"attack", "dạy đánh: %s" % _heard[-1])
	await _fight("NgucTot01")
	check(_heard[-1].contains("Hai đứa một lượt"), _heard[-1])
	check(_enemy("NgucTot02").target == player and _enemy("NgucTot03").target == player, "hai tên còn lại cùng xông vào")
	await _fight("NgucTot02")
	await _fight("NgucTot03")
	check(GameState.has_flag(&"f_h0_san_trong") and GameState.linh_thach == 120, "hạ hết, được %d Linh Thạch" % GameState.linh_thach)
	check(_lesson() != &"attack", "đánh ba lần thì thôi dạy")


func _cross_bridge() -> void:
	print("Cầu đá")
	check(await walk_to(Vector3(34.0, 0.0, 0.5), 0.5), "cổng mở, lên cầu")
	check(_lesson() == &"dodge" and _heard[-1].contains("Bắn"), "dạy né: %s" % _heard[-1])
	for i: int in 2:
		await tap(&"dodge")
		await wait_state(["Idle", "Move"])
		await ticks(20)
	check(_lesson() != &"dodge", "né hai lần thì thôi dạy")
	await walk_to(Vector3(40.0, 0.0, 0.5), 0.5)
	check(_enemy("LinhChapPhap01").has_clear_line(player) and _enemy("LinhChapPhap02").has_clear_line(player), "hai cung thủ nhìn suốt được cầu")
	await _fight("NgucTot04")
	check(_enemy("NgucTot05") != null and _enemy("NgucTot05").target == null, "hai tên canh trên kia chưa biết gì: %s" % _where("NgucTot05"))
	await _fight("LinhChapPhap01")
	await _fight("LinhChapPhap02")
	check(GameState.has_flag(&"f_h0_qua_cau") and QuestManager.is_at(ESCAPE, &"s3"), "qua cầu, sang bước 3")


func _take_flask() -> void:
	print("Bàn rượu, hồ lô, lối lên đài chém")
	check(await walk_to(_node("Persistent/NhatHoLo").global_position, 0.5), "tới bàn rượu")
	await _interact("NhatHoLo")
	check(GameState.has_flask and GameState.flask_charges == GameState.flask_max and GameState.flask_max > 0, "có hồ lô, %d lượt" % GameState.flask_charges)
	check((arena.get_node("HUD/%FlaskSlot") as Control).visible, "HUD hiện ô hồ lô")
	await ticks(5)
	check(_lesson() == &"flask", "dạy uống")
	player.health.current = player.health.max_health * 0.5
	await tap(&"flask")
	await wait_state(["Idle", "Move"])
	check(_lesson() != &"flask" and player.health.current > player.health.max_health * 0.6, "uống một lần: hồi máu, thôi dạy")
	await _fight("NgucTot05")
	await _fight("NgucTot06")
	check(await walk_to(Vector3(49.0, 0.0, -11.7), 0.6), "tới sổ trảm")
	await tap(&"interact", 3, "key")
	check(_heard[-1].contains("vô danh"), _heard[-1])


func _lose_to_headsman() -> void:
	print("Đao Phủ: thua")
	var fight := (Level.active as TramTienDai).arena
	check(await walk_to(Vector3(52.0, 0.0, -14.6), 0.4), "lên lối vào")
	check(_heard[-1].contains("Gọi Đao Phủ") and GameState.has_flag(&"f_h0_toi_dai_chem"), _heard[-1])
	await walk_to(Vector3(52.0, 0.0, -19.0), 0.6, 200)
	check(fight.in_fight and fight.boss != null, "qua cửa sương: vào trận")
	check(_heard[-1].contains("Ba mươi năm"), _heard[-1])
	await ticks(200)
	var stones := GameState.linh_thach
	player.set_invincible(false)
	player.hurtbox.invulnerable = false
	player.hurtbox.receive(info(99999.0))
	check(state() == "Dead" and _heard[-1].contains("Trách trời"), _heard[-1])
	var story := (arena as Main).story
	await wait_until(func() -> bool: return story.is_playing(), 900)
	check(story.is_playing(), "màn tối, cảnh sao rơi")
	check(GameState.linh_thach == stones and GameState.tan_niem_amount == 0 and not GameState.has_flag(&"boss_dao_phu"), "không mất gì, chưa tính là thắng")
	check(_saved().section("world").text("wake_level") == SWAMP, "ô lưu ghi chỗ thức dậy mới")
	await _pad(JOY_BUTTON_B)
	await wait_scene(func() -> bool: return Level.active is PhuQuanTrach)
	await wait_scene(func() -> bool: return not SceneManager.is_busy)


func _leave_coffin() -> void:
	print("Phù Quan Trạch: trong quan tài")
	var level := Level.active as PhuQuanTrach
	check(state() == "Held" and not player.health.is_dead() and is_equal_approx(player.health.current, player.health.max_health), "nằm trong quan tài, đầy máu")
	check(_lesson() == ControlHints.LID and level.darkness.color.a > 0.9 and absf(level.lid.rotation.x) < 0.01, "tối, nắp đóng, dạy đẩy nắp")
	check(level.linh_dai.get_node("%Interactable").enabled == false, "Linh Đài chưa dùng được")
	await tap(&"interact", 3, "key")
	await ticks(150)
	check(state() == "Idle" and _lesson() == &"" and level.darkness.color.a < 0.01, "nắp bật, đứng trên bờ")
	check(level.lid.rotation.x < -1.5 and _titles[-1] == "Phù Quan Trạch", "thẻ tên %s" % _titles[-1])
	await walk_to(_node("Persistent/DoanKiem").global_position + Vector3(0.0, 0.0, 0.4), 0.3)
	await _interact("DoanKiem")
	check(GameState.equipped(&"weapon_2") != null and GameState.equipped(&"weapon_2").data_id == &"wpn_doan_kiem" and GameState.weapon_in_hand().data_id == &"wpn_thanh_phong_kiem", "Đoạn Kiếm vào ô thứ hai, tay vẫn cầm kiếm cũ")
	check(QuestManager.is_at(ESCAPE, &"s4"), "bước 4: tới chỗ người cầm đèn")


func _light_star() -> void:
	print("Đăng Nhi, Linh Đài đầu tiên")
	await _meet("DangNhi", [0, 1])
	var level := Level.active as PhuQuanTrach
	check(GameState.has_flag(&"f_h0_gap_dang_nhi") and QuestManager.is_at(ESCAPE, &"s5"), "nói xong, sang bước 5")
	check(await walk_to(level.linh_dai.spawn_point(), 0.3), "tới Linh Đài")
	check(_heard[-1].contains("trời không giết nổi"), _heard[-1])
	GameState.spend_linh_thach(GameState.linh_thach)
	var level_before := GameState.level()
	await tap(&"interact", 3, "key")
	await ticks(5)
	var menu := arena.get_node("RestMenu") as RestMenu
	check(menu.visible and GameState.realm_id == &"rlm_diem_tinh", "nghỉ: lên Điểm Tinh")
	check(GameState.linh_thach == GameState.cost_to(_with_one(&"can_cot")), "được bù %d Linh Thạch, vừa đủ một cấp" % GameState.linh_thach)
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	(menu.get_node("%StarChart/%Confirm") as Button).grab_focus()
	await _pad(JOY_BUTTON_A)
	check(GameState.level() == level_before + 1 and GameState.has_flag(&"f_h0_ngoi_sao_dau"), "thắp sao: cấp %d" % GameState.level())
	for i: int in 4:
		if state() != "Rest":
			break
		await _pad(JOY_BUTTON_B)
		await ticks(5)
	await wait_state(["Idle"])
	check(QuestManager.is_at(ESCAPE, &"s6") and GameState.last_linh_dai == &"ld_h0_01", "bước 6, chỗ hồi sinh là Linh Đài Phù Quan")
	await _meet("DangNhi", [1])
	check(GameState.has_flag(&"f_h0_chia_tay"), "chia tay")


func _take_ferry() -> void:
	print("Lên đò")
	check(await walk_to(Vector3(44.0, 0.0, 1.2), 0.5), "đi bộ tới bến")
	await _interact("ConDo")
	await wait_scene(func() -> bool: return Level.active != null and Level.active.scene_file_path == MainMenu.WORLD_SCENE)
	await wait_scene(func() -> bool: return not SceneManager.is_busy)
	check(GameState.has_flag(&"f_h0_xong") and QuestManager.is_completed(ESCAPE), "tới Gò Hoang, nhiệm vụ Mở đầu đã xong")
	check(_titles[-1] == "Hết Mở đầu" and QuestManager.is_at(MAIN, &"s1"), "thẻ %s; tự nhận Gò Hoang" % _titles[-1])
	check(state() == "Idle", "đi tiếp được")


func _lesson() -> StringName:
	return (arena.get_node("ControlHints") as ControlHints).current_lesson()


func _where(post: String) -> String:
	var enemy := _enemy(post)
	return "không có" if enemy == null else "%s ở %.1v, người chơi ở %.1v" % [enemy.machine.current.name, enemy.global_position, player.global_position]
