extends "kit.gd"
## Ba độ khó (S12-02; docs/du-lieu.md, mục 5.11): sát thương nhận vào, Khí Huyết của địch, cửa sổ Né Chuẩn, trần
## hồ lô, Linh Thạch rơi khi chết; đổi giữa trận có hiệu lực ngay. Kèm các cài đặt thêm ở S12: tốc độ game, FPS,
## gợi ý nút. Chạy thêm --fixed-fps 60.

const EASY := &"pham_nhan"
const NORMAL := &"tu_si"
const HARD := &"nghich_thien"
const ENEMY := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")

var _balance := GameState.BALANCE


func run() -> void:
	await _test_damage()
	await _test_enemy_health()
	await _test_perfect_window()
	_test_flask()
	_test_death()
	await _test_game_speed()
	await _test_prompts()


func _test_damage() -> void:
	print("Sát thương nhận vào")
	var taken: Dictionary[StringName, float] = {}
	await reset_player()
	var enemy := await spawn_enemy(ENEMY, Vector3(0, 0, -1.2))
	freeze(enemy)
	var hitbox := enemy.get_node("%Hitbox") as Hitbox
	for id: StringName in StatNames.DIFFICULTIES:
		GameState.set_difficulty(id)
		await reset_player()
		var before := player.health.current
		hitbox.begin(enemy.data.attacks[0], enemy.data.attack_power)
		hitbox.shape_node.disabled = false
		await ticks(4)
		hitbox.end()
		taken[id] = before - player.health.current
		await game_time(1.2)
	await clear_enemies()
	check(taken[NORMAL] > 1.0, "Tu Sĩ: mất %.2f" % taken[NORMAL])
	check(near(taken[EASY] / taken[NORMAL], _balance.difficulty_enemy_damage[EASY], 0.01), "Phàm Nhân: ×%.2f" % (taken[EASY] / taken[NORMAL]))
	check(near(taken[HARD] / taken[NORMAL], _balance.difficulty_enemy_damage[HARD], 0.01), "Nghịch Thiên: ×%.2f" % (taken[HARD] / taken[NORMAL]))


func _test_enemy_health() -> void:
	print("Khí Huyết của địch")
	GameState.set_difficulty(NORMAL)
	await reset_player()
	var enemy := await spawn_enemy(ENEMY, Vector3(6, 0, 0))
	freeze(enemy)
	var normal := enemy.health.max_health
	enemy.health.apply_damage(info(normal * 0.5))
	GameState.set_difficulty(HARD)
	check(near(enemy.health.max_health, normal * _balance.difficulty_enemy_health[HARD], 0.1), "đổi giữa trận: %.0f thành %.0f" % [normal, enemy.health.max_health])
	check(near(enemy.health.current / enemy.health.max_health, 0.5, 0.01), "con đang đánh dở vẫn còn một nửa")
	var another := await spawn_enemy(ENEMY, Vector3(-6, 0, 0))
	check(near(another.health.max_health, enemy.health.max_health, 0.1) and another.health.current == another.health.max_health, "con mới hiện ra cũng vậy, và còn đầy")
	GameState.set_difficulty(EASY)
	check(near(enemy.health.max_health, normal, 0.1), "Phàm Nhân: bằng Tu Sĩ")
	await clear_enemies()


func _test_perfect_window() -> void:
	print("Cửa sổ Né Chuẩn")
	# Đòn tới lúc đã né được 0,2 giây: quá 0,15 giây của mức chuẩn, trong 0,3 giây của Phàm Nhân
	for id: StringName in [NORMAL, EASY, HARD]:
		GameState.set_difficulty(id)
		TimeScale.release(&"perfect_dodge")
		player.machine.transition_to(&"Idle")
		await reset_player(Vector3(4, 0, 0))
		var perfects: Array[int] = [0]
		var count := func(_info: DamageInfo) -> void: perfects[0] += 1
		player.hurtbox.perfect_dodged.connect(count)
		await tap(&"dodge")
		await wait_state(["Dodge"], 10)
		await game_time(0.16)
		player.hurtbox.receive(info())
		player.hurtbox.perfect_dodged.disconnect(count)
		check((perfects[0] == 1) == (id == EASY), "%s: cửa sổ %.2f giây, đòn tới muộn thì %s" % [id, player.perfect_window(), "vẫn là Né Chuẩn" if perfects[0] == 1 else "không tính"])
	TimeScale.release(&"perfect_dodge")


func _test_flask() -> void:
	print("Trần hồ lô")
	GameState.set_difficulty(NORMAL)
	GameState.give_item(&"key_linh_qua_tu", 20)
	while GameState.upgrade_flask(&"key_linh_qua_tu"):
		pass
	var most := GameState.flask_max
	check(most == _balance.difficulty_flask_cap[NORMAL], "Tu Sĩ: %d lượt" % most)
	GameState.set_difficulty(HARD)
	check(GameState.flask_max == _balance.difficulty_flask_cap[HARD] and GameState.flask_charges <= GameState.flask_max, "Nghịch Thiên: còn %d" % GameState.flask_max)
	GameState.set_difficulty(NORMAL)
	check(GameState.flask_max == most, "đổi lại thì đủ như cũ, không mất Linh Quả Tử đã dùng")


func _test_death() -> void:
	print("Linh Thạch rơi khi chết")
	var spot := Vector3(1, 0, 2)
	GameState.set_difficulty(HARD)
	GameState.add_linh_thach(500)
	var carried := GameState.linh_thach
	GameState.drop_tan_niem("res://levels/test/test_systems.tscn", spot)
	check(GameState.linh_thach == 0 and GameState.tan_niem_amount == carried, "Nghịch Thiên: rơi hết %d" % carried)
	GameState.set_difficulty(EASY)
	GameState.add_linh_thach(70)
	GameState.drop_tan_niem("res://levels/test/test_systems.tscn", Vector3.ZERO)
	check(GameState.linh_thach == 70 and GameState.tan_niem_amount == carried and GameState.tan_niem_position == spot, "Phàm Nhân: không rơi, Tàn Niệm cũ vẫn còn đó")
	GameState.set_difficulty(NORMAL)


func _test_game_speed() -> void:
	print("Tốc độ game")
	Settings.change("gameplay", "game_speed", 80)
	check(near(Engine.time_scale, 0.8, 0.001), "80%%: thời gian chạy ×%.2f" % Engine.time_scale)
	TimeScale.request(&"thu", 0.5)
	check(near(Engine.time_scale, 0.4, 0.001), "chồng với khựng hình: ×%.2f" % Engine.time_scale)
	TimeScale.release(&"thu")
	Settings.use_file(settings_path())
	check(Settings.value("gameplay", "game_speed") == 80, "đọc lại file vẫn là 80")
	Settings.change("gameplay", "game_speed", 100)
	check(Engine.time_scale == 1.0, "về 100%")
	await physics_frame


func _test_prompts() -> void:
	print("Gợi ý nút, FPS")
	var hints := (load("res://ui/hud/control_hints.tscn") as PackedScene).instantiate() as ControlHints
	hints.player = player
	arena.add_child(hints)
	var panel := hints.get_node("%Panel") as Control
	var key := arena.get_node("HUD/%FlaskSlot/%Key") as Control
	check(panel.visible and key.visible, "mặc định: có bảng gợi ý và tên phím")
	Settings.change("gameplay", "button_prompts", false)
	check(not panel.visible and not key.visible, "tắt: ẩn cả hai")
	Settings.change("gameplay", "button_prompts", true)
	check(panel.visible and key.visible, "bật lại")
	var fps := arena.get_node("HUD/Fps") as Label
	check(not fps.visible, "FPS: mặc định ẩn")
	Settings.change("video", "show_fps", true)
	for i: int in 3:
		await process_frame
	check(fps.visible and fps.text.ends_with(" FPS"), "bật: \"%s\"" % fps.text)
	Settings.change("video", "show_fps", false)
	check(not fps.visible, "tắt")
