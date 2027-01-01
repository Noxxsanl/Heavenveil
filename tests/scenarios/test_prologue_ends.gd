extends "test_prologue.gd"
## Mở đầu, những đường còn lại (S12C; docs/dac-ta/mo-dau.md): thắng Đao Phủ, thua rồi tắt ngang, chết giữa chừng, tải
## lại ở từng mốc, sáu xuất thân. Chạy thêm --fixed-fps 60.

## Cờ đã có khi đứng ở từng mốc, theo thứ tự đường đi.
const ROAD: Array[StringName] = [
	&"f_h0_dut_cong", &"f_h0_lay_vu_khi", &"f_h0_ha_mot", &"f_h0_san_trong", &"f_h0_qua_cau", &"f_h0_ho_lo",
	&"f_h0_toi_dai_chem",
]
const NO_FLAG := &""


func run() -> void:
	root.size = Vector2i(1600, 1080)
	EventBus.line_spoken.connect(func(speaker: String, text: String) -> void: _heard.append("%s: %s" % [speaker, text]))
	EventBus.title_shown.connect(func(title: String, _text: String) -> void: _titles.append(title))
	await _test_lose_and_cut_power()
	await _test_win()
	await _test_no_flask()
	await _test_die_on_the_way()
	await _test_resume_everywhere()
	await _test_origins()


## Vào Trảm Tiên Đài với mọi cờ tới hết mốc này.
func _enter_at(last: StringName, origin := &"org_kiem_khach", gender := &"nam") -> void:
	GameState.start_new(origin, &"key_linh_qua_tu", GameState.DEFAULT_PALETTE, "", GameState.DEFAULT_DIFFICULTY, gender)
	GameState.start_prologue(PLATFORM)
	for flag: StringName in ROAD.slice(0, ROAD.find(last) + 1):
		if flag == &"f_h0_lay_vu_khi":
			GameState.take_back_gear()
		if flag == &"f_h0_ho_lo":
			GameState.receive_flask()
		GameState.set_flag(flag)
	SaveManager.begin(1)
	SceneManager.load_level(PLATFORM)
	await ticks(2)
	await _wait_arrival()


func _wait_arrival() -> void:
	await wait_until(func() -> bool: return not SceneManager.is_busy, 400)
	await ticks(40)


## Như mất điện rồi mở lại game: không lưu thêm gì, nạp lại ô 1.
func _cut_power() -> void:
	get_tree().change_scene_to_file("res://ui/menus/main_menu.tscn")
	await wait_scene(func() -> bool: return get_tree().current_scene is MainMenu)
	GameState.reset()
	await ticks(2)
	await _pad(JOY_BUTTON_A)
	await wait_main()
	_box = arena.get_node("DialogueBox")
	await _wait_arrival()


func _at(path: String) -> bool:
	return player.global_position.distance_to(_node(path).global_position) < 0.3


func _step_into_arena() -> BossArena:
	player.place(Vector3(52.0, 0.1, -19.0), Vector3.FORWARD)
	await ticks(10)
	return (Level.active as TramTienDai).arena


func _test_lose_and_cut_power() -> void:
	print("Thua Đao Phủ rồi tắt ngang ngay lúc ngã")
	await _enter_at(&"f_h0_toi_dai_chem")
	check(_at("Checkpoints/BanRuou"), "đứng ở bàn rượu")
	check(_enemy("NgucTot05") == null and _enemy("NgucTot01") == null and _enemy("LinhChapPhap01") == null, "lính các chặng đã qua không đứng dậy lại")
	var fight := await _step_into_arena()
	check(fight.in_fight, "vào trận")
	player.hurtbox.invulnerable = false
	player.hurtbox.receive(info(99999.0))
	check(SaveManager.save_now(), "ghi ô lưu đúng lúc vừa gục")
	await _cut_power()
	check(Level.active is PhuQuanTrach and state() == "Held" and not player.health.is_dead(), "mở lại: nằm trong quan tài")
	check(GameState.tan_niem_amount == 0 and GameState.flask_charges == GameState.flask_max, "không rơi gì, hồ lô đầy")
	await _cut_power()
	check(Level.active is PhuQuanTrach and state() == "Held", "mở lại lần nữa khi chưa đẩy nắp: vẫn trong quan tài")
	await tap(&"interact", 3, "key")
	await ticks(150)
	check(SaveManager.save_now(), "đẩy nắp rồi lưu")
	await _cut_power()
	check(_at("Markers/Start") and state() == "Idle", "mở lại: đứng trên bờ")


func _test_win() -> void:
	print("Thắng Đao Phủ")
	await _enter_at(&"f_h0_toi_dai_chem")
	var stones := GameState.linh_thach
	var fight := await _step_into_arena()
	var boss := fight.boss
	player.set_invincible(true)
	var blow := info(boss.health.max_health * 0.55)
	blow.knockback = 0.0
	boss.health.apply_damage(blow)
	check(_heard[-1].contains("đều nhắm mắt"), "còn nửa máu: %s" % _heard[-1])
	await kill(boss)
	check(_heard[-1].contains("không có đường xuống"), _heard[-1])
	check(GameState.has_flag(&"boss_dao_phu") and GameState.has_flag(&"f_h0_qua_dao_phu") and GameState.has_item(&"tsm_nghich_menh"), "cờ thắng, Nghịch Mệnh Bội")
	check(GameState.linh_thach == stones + 1600, "1.600 Linh Thạch vào thẳng túi")
	var story := (arena as Main).story
	check(await wait_until(func() -> bool: return story.is_playing(), 600), "vài giây sau: cảnh sao rơi")
	await _pad(JOY_BUTTON_START)
	await wait_scene(func() -> bool: return Level.active is PhuQuanTrach)
	await _wait_arrival()
	check(state() == "Held" and GameState.linh_thach == stones + 1600, "cũng tới Phù Quan Trạch")
	await _cut_power()
	check(Level.active is PhuQuanTrach and GameState.has_flag(&"boss_dao_phu") and GameState.has_item(&"tsm_nghich_menh"), "mở lại: còn đủ")


func _test_no_flask() -> void:
	print("Chạy qua bàn rượu, không nhặt hồ lô")
	await _enter_at(&"f_h0_qua_cau")
	check(not GameState.has_flask, "lên đài chém khi chưa có hồ lô")
	await _step_into_arena()
	player.hurtbox.invulnerable = false
	player.hurtbox.receive(info(99999.0))
	var story := (arena as Main).story
	check(await wait_until(func() -> bool: return story.is_playing(), 900), "gục: cảnh sao rơi")
	check(AudioManager.current_music() == story._reel.music, "có tiếng ngân")
	await _pad(JOY_BUTTON_START)
	await wait_scene(func() -> bool: return Level.active is PhuQuanTrach)
	await ticks(6)
	check((arena.get_node("Subtitle") as Subtitle).current != "Đừng trách ta. Trách trời.", "lời Đao Phủ không theo sang Phù Quan Trạch")
	await _wait_arrival()
	check(AudioManager.current_music() == null, "hết phim thì tiếng ngân tắt")
	check(GameState.has_flask and GameState.flask_max > 0 and GameState.flask_charges == GameState.flask_max, "tới Phù Quan Trạch thì vẫn có hồ lô, %d lượt" % GameState.flask_charges)


func _test_die_on_the_way() -> void:
	print("Chết giữa chừng")
	await _enter_at(&"f_h0_lay_vu_khi")
	GameState.add_linh_thach(77)
	player.place(Vector3(20.0, 0.1, 0.5), Vector3.RIGHT)
	await ticks(5)
	await kill(_enemy("NgucTot01"))
	var stones := GameState.linh_thach
	player.hurtbox.invulnerable = false
	player.hurtbox.receive(info(99999.0))
	check(state() == "Dead", "gục ở sân canh")
	await wait_state(["Idle"], 900)
	await ticks(60)
	check(_at("Checkpoints/GiaTangVat"), "đứng dậy ở giá tang vật")
	check(GameState.linh_thach == stones and GameState.tan_niem_amount == 0, "không mất Linh Thạch")
	check(_enemy("NgucTot01") != null and _enemy("NgucTot02") != null and not GameState.has_flag(&"f_h0_san_trong"), "lính ở sân đứng dậy lại")
	check(player.health.current == player.health.max_health and GameState.weapon_in_hand() != null, "đầy máu, còn vũ khí")


func _test_resume_everywhere() -> void:
	print("Tắt game ở từng mốc rồi Tiếp tục")
	var places: Dictionary[StringName, String] = {
		NO_FLAG: "DauDai", &"f_h0_dut_cong": "DauDai", &"f_h0_lay_vu_khi": "GiaTangVat", &"f_h0_san_trong": "DauCau",
		&"f_h0_qua_cau": "DauCau", &"f_h0_ho_lo": "BanRuou",
	}
	for flag: StringName in places:
		await _enter_at(flag)
		check(SaveManager.save_now(), "lưu ở %s" % (flag if flag != NO_FLAG else &"đầu khu"))
		await _cut_power()
		check(Level.active is TramTienDai and _at("Checkpoints/" + places[flag]), "  mở lại: đứng ở %s" % places[flag])
		check((state() == "Held") == (flag == NO_FLAG), "  %s" % state())
		var armed := ROAD.find(flag) >= ROAD.find(&"f_h0_lay_vu_khi")
		check((GameState.weapon_in_hand() != null) == armed and GameState.has_flask == (flag == &"f_h0_ho_lo"), "  vũ khí %s, hồ lô %s" % [GameState.weapon_in_hand() != null, GameState.has_flask])


func _test_origins() -> void:
	print("Sáu xuất thân: món trên giá, đồ lấy lại")
	var shapes: Dictionary[StringName, String] = {
		&"org_kiem_khach": "kiem", &"org_vo_phu": "dai_dao", &"org_dao_si": "kiem", &"org_tang_nhan": "con",
		&"org_tho_san_yeu": "kiem", &"org_vo_can": "con",
	}
	for id: StringName in shapes:
		await _enter_at(NO_FLAG, id, &"nu")
		var shown: Array[String] = []
		for shape: Node3D in _node("Prizes/VuKhi").get_children():
			if shape.visible:
				shown.append(shape.name)
		check(shown == [shapes[id]], "%s: trên giá là %s" % [GameState.origin().name, shown])
		var start := GameState.origin().start_equipment
		check(GameState.equipped(&"weapon_1") == null and GameState.equipped(&"catalyst") == null and GameState.equipped(&"body") != null, "  tay không, còn áo")
		if id == &"org_dao_si":
			await wait_state(["Idle"], 1500)
			check(_heard[-1].contains("nha đầu"), "  nhân vật nữ: %s" % _heard[-1])
		GameState.take_back_gear()
		check(GameState.equipped(&"weapon_1").data_id == start[&"weapon_1"] and (GameState.equipped(&"catalyst") != null) == start.has(&"catalyst"), "  lấy lại đủ vũ khí, pháp khí")
