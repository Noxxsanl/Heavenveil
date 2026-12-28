extends "kit.gd"
## Lên cấp, cảnh giới, sáu Thiên Phú đầu, tẩy tủy (S8-03 đến S8-06; docs/dac-ta/nhan-vat-va-tien-trien.md,
## mục 5 đến 9): luật ở GameState, tác dụng trong trận, rồi các màn hình bằng tay cầm. Chạy thêm --fixed-fps 60.

const BANDIT := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")
## Con này có Thế, Thủy tặc thường thì không.
const ELITE := preload("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn")
const QUIET := Vector3(-3.0, 0.0, 34.0)
const HA_BA_TALENTS: Array[StringName] = [&"tln_ho_lo_du_tuu", &"tln_ngo_dao_ne", &"tln_tiet_linh"]

var _levels: Array[int] = []
var _realms: Array[StringName] = []


func scene_path() -> String:
	return "res://levels/test/test_boss_ha_ba.tscn"


func run() -> void:
	EventBus.level_up.connect(func(level: int) -> void: _levels.append(level))
	EventBus.realm_advanced.connect(func(id: StringName) -> void: _realms.append(id))
	_check_start()
	_check_raise()
	_check_realm()
	_check_respec()
	_check_restart()
	await _check_talents()
	await _check_star_chart()
	await _check_draft_kept()
	await _check_notice_queue()
	await _check_breakthrough_menu()
	await _check_console_while_resting()
	await _check_respec_menu()


func _check_start() -> void:
	print("Nhân vật mặc định")
	GameState.reset()
	check(GameState.level() == 8 and player.stats.level() == 8, "Kiếm Khách cấp 8")
	check(GameState.realm_id == &"rlm_diem_tinh" and GameState.attribute_cap() == 30, "Điểm Tinh, trần 30")
	check(GameState.spell_slots() == 2 and GameState.talisman_slots() == 1, "2 Tâm Khiếu, 1 ô ngọc bội")
	check(GameState.flask_max == 3 and GameState.flask_charges == 3, "hồ lô 3 lượt")


func _check_raise() -> void:
	print("Thắp sao: giá, trần")
	GameState.reset()
	var before := GameState.attributes.duplicate()
	check(GameState.cost_to(_with({&"can_cot": 1})) == 638, "cấp 8 lên 9: %d" % GameState.cost_to(_with({&"can_cot": 1})))
	var target := _with({&"can_cot": 1, &"nai_luc": 1})
	GameState.add_linh_thach(1339)
	check(not GameState.raise_attributes(target) and GameState.attributes == before and GameState.linh_thach == 1339,
			"thiếu 1 Linh Thạch: không đổi gì")
	GameState.add_linh_thach(1)
	_levels.clear()
	check(GameState.raise_attributes(target) and GameState.linh_thach == 0, "8 lên 10 trừ đúng 1.340")
	check(GameState.level() == 10 and _levels == ([10] as Array[int]), "cấp 10, báo một lần %s" % str(_levels))
	check(player.stats.level() == 10 and player.stats.points() == target, "Player đọc lại ngay")
	check(player.health.max_health == player.stats.value(&"max_health") and player.stats.points()[&"can_cot"] == 13, "Khí Huyết tối đa theo điểm mới")
	GameState.add_linh_thach(1_000_000)
	check(not GameState.raise_attributes(GameState.attributes.duplicate()), "không thêm điểm nào thì thôi")
	check(not GameState.raise_attributes(_with({&"can_cot": -1, &"nai_luc": 3})), "không bớt được điểm cũ")
	check(GameState.linh_thach == 1_000_000, "các lần bị từ chối không trừ tiền")
	check(GameState.raise_attributes(_with({&"than_phap": 14})) and GameState.attributes[&"than_phap"] == 30, "lên tới đúng 30")
	check(not GameState.raise_attributes(_with({&"than_phap": 1})), "31 thì vượt trần Điểm Tinh")
	check(GameState.raise_attributes(_with({&"luc_dao": 1})), "thuộc tính khác vẫn cộng được")


func _check_realm() -> void:
	print("Đột phá: cảnh giới, Thiên Phú, trần mới")
	GameState.reset()
	GameState.add_linh_thach(1_000_000)
	check(GameState.next_realm().id == &"rlm_lien_tu" and GameState.next_realm().required_item == &"key_tinh_hach_ha_ba", "kế tiếp là Liên Tú, cần Tinh Hạch Hà Bá")
	check(GameState.talent_options(GameState.next_realm()) == HA_BA_TALENTS, "ba Thiên Phú của Liên Tú")
	_realms.clear()
	check(not GameState.advance_realm(&"") and not GameState.advance_realm(&"tln_tai_tinh") and GameState.realm_id == &"rlm_diem_tinh" and GameState.talents.is_empty(),
			"chưa chọn, chọn cái của cảnh giới khác: không đổi gì")
	check(GameState.advance_realm(&"tln_ngo_dao_ne") and _realms == ([&"rlm_lien_tu"] as Array[StringName]), "lên Liên Tú, báo một lần")
	check(GameState.attribute_cap() == 40 and GameState.spell_slots() == 3 and GameState.talisman_slots() == 1, "trần 40, 3 Tâm Khiếu, 1 ô ngọc bội")
	check(GameState.talents == ([&"tln_ngo_dao_ne"] as Array[StringName]), "nhận đúng Thiên Phú đã chọn")
	check(GameState.raise_attributes(_with({&"than_phap": 24})) and not GameState.raise_attributes(_with({&"than_phap": 1})), "cộng được tới 40, 41 thì không")
	check(GameState.next_realm() == null and not GameState.advance_realm(&"tln_tai_tinh"), "chưa có Ngưng Hà")
	check(not GameState.learn_talent(&"tln_ngo_dao_ne") and not GameState.learn_talent(&"tln_khong_co"), "đã có, không có thật thì không nhận")


func _check_respec() -> void:
	print("Tẩy tủy: giữ tổng điểm")
	GameState.reset()
	GameState.add_linh_thach(20_000)
	GameState.raise_attributes(_with({&"can_cot": 5, &"luc_dao": 3}))
	var level := GameState.level()
	var stones := GameState.linh_thach
	var base := GameState.origin().attributes()
	check(not GameState.respec(base), "bỏ phí điểm thì không cho")
	var low := base.duplicate()
	low[&"co_duyen"] -= 1
	low[&"than_phap"] += 9
	check(not GameState.respec(low), "dưới mức xuất thân thì không cho")
	var high := base.duplicate()
	high[&"than_phap"] += 15
	GameState.add_linh_thach(1_000_000)
	GameState.raise_attributes(_with({&"nai_luc": 7}))
	check(not GameState.respec(high), "vượt trần thì không cho")
	var target := base.duplicate()
	target[&"than_phap"] += 14
	target[&"than_thuc"] += 1
	level = GameState.level()
	stones = GameState.linh_thach
	check(GameState.respec(target) and GameState.level() == level and GameState.linh_thach == stones, "chia lại: cấp %d và Linh Thạch giữ nguyên" % level)
	check(player.stats.points() == target, "Player đọc lại ngay")


func _check_restart() -> void:
	print("Chơi lại khu: giữ nhân vật và Linh Thạch")
	GameState.start_new(&"org_vo_phu", &"key_linh_qua_tu", &"pal_ngoc_bich", "  Hàn Mặc ")
	check(GameState.player_name == "Hàn Mặc" and GameState.level() == 9 and GameState.flask_max == 4 and GameState.flask_charges == 4, "Võ Phu cấp 9, Linh Quả Tử cho 4 lượt")
	GameState.add_linh_thach(1000)
	GameState.raise_attributes(_with({&"luc_dao": 1}))
	GameState.set_flag(&"boss_ha_ba")
	GameState.rest_at(&"ld_test_01")
	GameState.drop_tan_niem("res://x.tscn", Vector3.ZERO)
	GameState.add_linh_thach(50)
	GameState.restart()
	check(GameState.origin_id == &"org_vo_phu" and GameState.level() == 10 and GameState.flask_max == 4, "nhân vật, cấp còn nguyên")
	check(GameState.linh_thach == 1000 - 702 + 50,
			"Linh Thạch còn %d, kể cả phần trong Tàn Niệm" % GameState.linh_thach)
	check(not GameState.has_flag(&"boss_ha_ba") and GameState.last_linh_dai == &"" and GameState.tan_niem_amount == 0, "boss, Linh Đài về ban đầu")
	GameState.reset()
	check(GameState.player_name == "Vô Danh" and GameState.flask_max == 3 and GameState.keepsake == &"", "reset: lại là nhân vật mặc định")


func _check_talents() -> void:
	print("Sáu Thiên Phú có tác dụng ngay")
	await reset_player(QUIET, Vector3.RIGHT)
	# Hồ Lô Dư Tửu
	GameState.use_flask()
	GameState.learn_talent(&"tln_ho_lo_du_tuu")
	check(GameState.flask_max == 4 and GameState.flask_charges == 4, "Hồ Lô Dư Tửu: 4 lượt, đầy")
	GameState.reset()
	check(GameState.flask_max == 3 and GameState.flask_charges == 3 and not player.stats.has_source(&"talent:tln_ho_lo_du_tuu"), "nhân vật mới thì không còn")
	# Ngộ Đạo Né
	var plain := await _measure_window()
	GameState.learn_talent(&"tln_ngo_dao_ne")
	var longer := await _measure_window()
	check(is_equal_approx(player.perfect_window(), 0.195) and plain == 9 and longer == 12, "Ngộ Đạo Né: cửa sổ %.3f giây, %d nhịp thành %d" % [player.perfect_window(), plain, longer])
	# Tiết Linh
	GameState.reset()
	GameState.learn_talent(&"tln_tiet_linh")
	await reset_player(QUIET, Vector3.RIGHT)
	var mana := player.mana.current
	await tap(&"art")
	check(near(mana - player.mana.current, 16.0, 0.01), "Tiết Linh: Bí Kỹ tốn %.0f" % (mana - player.mana.current))
	check((arena.get_node("HUD/%ArtSlot").get_node("%Number") as Label).text == "16", "ô Bí Kỹ ghi 16")
	await wait_state(["Idle"])
	# Bộ Pháp Nhẹ
	GameState.reset()
	GameState.learn_talent(&"tln_bo_phap_nhe")
	await reset_player(QUIET, Vector3.RIGHT)
	var stamina := player.stamina.current
	await tap(&"dodge", 2)
	check(near(stamina - player.stamina.current, 16.0, 0.01), "Bộ Pháp Nhẹ: né tốn %.0f" % (stamina - player.stamina.current))
	await wait_state(["Idle"])
	# Phá Thế Hồi Nguyên, Tài Tinh
	GameState.reset()
	GameState.learn_talent(&"tln_pha_the_hoi_nguyen")
	GameState.learn_talent(&"tln_tai_tinh")
	await reset_player(QUIET, Vector3.RIGHT)
	player.health.apply_damage(info(200.0))
	var health := player.health.current
	await _break_poise()
	check(near(player.health.current - health, player.health.max_health * 0.05, 0.01), "Phá Thế Hồi Nguyên: hồi %.1f trên %.0f" % [player.health.current - health, player.health.max_health])
	var enemy := await spawn_enemy(BANDIT, QUIET + Vector3(3, 0, 0), Vector3.LEFT)
	enemy.hurtbox.receive(info(9999.0))
	await ticks(2)
	check(GameState.linh_thach == 46, "Tài Tinh: Thủy tặc rơi %d Linh Thạch thay vì 40" % GameState.linh_thach)
	await clear_enemies()
	GameState.reset()
	player.revive()
	player.health.apply_damage(info(200.0))
	health = player.health.current
	await _break_poise()
	check(player.health.current == health, "nhân vật mới: Phá Thế không hồi nữa")


## Dựng một con tinh anh, đánh vỡ Thế của nó rồi dọn đi.
func _break_poise() -> void:
	var enemy := await spawn_enemy(ELITE, QUIET + Vector3(3, 0, 0), Vector3.LEFT)
	freeze(enemy)
	var blow := info(1.0)
	blow.poise_damage = 10000.0
	enemy.hurtbox.receive(blow)
	check(enemy.poise.is_broken(), "địch bị Phá Thế")
	await clear_enemies()


## Chờ HUD báo hết các dòng của phần thử trước.
func _drain_notices() -> void:
	var hud := arena.get_node("HUD") as Hud
	var gone := func() -> bool: return hud._notices.is_empty() and (hud.get_node("%Notice") as Label).modulate.a == 0.0
	check(await wait_until(gone), "HUD báo hết rồi tự tan")


func _check_star_chart() -> void:
	print("Màn Tinh Đồ bằng tay cầm")
	await _drain_notices()
	GameState.reset()
	GameState.add_linh_thach(1400)
	await reset_player(QUIET)
	_rest()
	await ticks(3)
	var menu := arena.get_node("RestMenu") as RestMenu
	var chart := menu.get_node("%StarChart") as StarChart
	await _pad(JOY_BUTTON_A)
	check(chart.visible and not menu.visible and root.gui_get_focus_owner() is AttributeRow, "A ở Thắp sao: mở Tinh Đồ, menu mẹ ẩn")
	check(_line(chart, "Cấp") == "8" and _line(chart, "Tổng giá") == "0" and (chart.get_node("%Confirm") as Button).disabled, "chưa cộng gì thì chưa xác nhận được")
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_A)
	check(_line(chart, "Cấp") == "8 → 10 ↑" and _line(chart, "Tổng giá") == "1.340" and _line(chart, "Linh Thạch còn lại") == "60", "→ và A: mỗi lần một điểm; giá %s" % _line(chart, "Tổng giá"))
	check(_line(chart, "Khí Huyết").ends_with("↑") and _line(chart, "Phòng ngự") == "34 → 36 ↑" and not _line(chart, "Linh Lực").contains("→"), "Khí Huyết %s, Phòng ngự %s, Linh Lực %s" % [_line(chart, "Khí Huyết"), _line(chart, "Phòng ngự"), _line(chart, "Linh Lực")])
	check(GameState.level() == 8 and player.stats.level() == 8 and GameState.linh_thach == 1400, "chưa xác nhận thì chưa đổi gì")
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_message(chart) == "Còn thiếu %d Linh Thạch để lên cấp kế." % (StatScaling.level_cost(10, GameState.BALANCE) - 60) and _line(chart, "Cấp") == "8 → 10 ↑", "thiếu tiền: %s" % _message(chart))
	await _pad(JOY_BUTTON_DPAD_LEFT)
	check(_line(chart, "Tổng giá") == "638", "← bớt một điểm: %s" % _line(chart, "Tổng giá"))
	await _pad(JOY_BUTTON_DPAD_LEFT)
	await _pad(JOY_BUTTON_DPAD_LEFT)
	check(_line(chart, "Cấp") == "8", "không bớt được dưới mức đang có")
	# Thân Pháp: dòng thứ năm
	for i: int in 4:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	check((chart.get_node("%Effect") as Label).text.contains("kiếm"), "xuống bốn dòng là Thân Pháp: %s" % (chart.get_node("%Effect") as Label).text)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_line(chart, "Công").ends_with("↑"), "công của kiếm đổi theo: %s" % _line(chart, "Công"))
	await _pad(JOY_BUTTON_B)
	check(menu.visible and not chart.visible and GameState.linh_thach == 1400 and GameState.level() == 8, "B: về menu Linh Đài, không mất gì")
	check(root.gui_get_focus_owner().name == &"StarChartButton", "focus về Thắp sao")
	await _pad(JOY_BUTTON_A)
	check(_line(chart, "Cấp") == "8", "mở lại thì bản nháp sạch")
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	for i: int in 8:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	check(root.gui_get_focus_owner().name == &"Confirm", "xuống hết các dòng là nút Xác nhận: %s" % root.gui_get_focus_owner().name)
	await _pad(JOY_BUTTON_A)
	check(GameState.level() == 10 and GameState.linh_thach == 60 and _message(chart) == "Đã lên cấp 10.", "xác nhận: %s" % _message(chart))
	check(player.health.current == player.health.max_health and player.stats.points()[&"can_cot"] == 14, "đang nghỉ nên Khí Huyết đầy theo mức mới")
	check(root.gui_get_focus_owner() is AttributeRow, "focus về các dòng để cộng tiếp")
	# Chạm trần
	GameState.set_attribute(&"can_cot", 30)
	GameState.add_linh_thach(1_000_000)
	chart.close()
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_message(chart) == "Điểm Tinh chỉ cho tới 30 điểm mỗi thuộc tính.", "chạm trần: %s" % _message(chart))
	# Giữ phím mũi tên
	await _pad(JOY_BUTTON_DPAD_DOWN)
	for i: int in 4:
		await _key_event(KEY_RIGHT, i > 0)
	check(chart._draft[&"than_thuc"] == 14, "giữ phím →: cộng liên tục tới %d" % chart._draft[&"than_thuc"])
	# Đẩy cần rồi giữ
	for value: float in [0.3, 0.6, 1.0, 0.9, 1.0, 0.0]:
		await _axis(JOY_AXIS_LEFT_X, value)
	check(chart._draft[&"than_thuc"] == 15, "đẩy cần một lần: thêm đúng một điểm")
	var notice := arena.get_node("HUD/%Notice") as Label
	check(notice.modulate.a == 0.0, "đang nghỉ thì HUD chưa báo")
	await _key_event(KEY_ESCAPE, false)
	await _key_event(KEY_ESCAPE, false)
	await ticks(3)
	check(not menu.visible and not chart.visible and state() == "Idle", "Esc hai lần thì đứng dậy")
	check(notice.modulate.a > 0.9 and notice.text == "Cấp 10", "đứng dậy thì HUD báo: %s" % notice.text)
	# Đang mở Tinh Đồ mà bị dựng dậy thì cả hai cùng đóng
	_rest()
	await ticks(3)
	await _pad(JOY_BUTTON_A)
	player.end_rest()
	await ticks(2)
	check(not menu.visible and not chart.visible, "đứng dậy từ ngoài: Tinh Đồ cũng đóng")


func _check_draft_kept() -> void:
	print("Buff hết giờ trong lúc mở Tinh Đồ")
	await _drain_notices()
	GameState.reset()
	GameState.add_linh_thach(100000)
	await reset_player(QUIET)
	var pill := Database.get_data(&"con_kim_cuong_dan") as ConsumableData
	var chart := arena.get_node("RestMenu/%StarChart") as StarChart
	player.effects.apply(pill, pill.effect, pill.magnitude, 1.0, pill.modifiers)
	_rest()
	await ticks(3)
	await _pad(JOY_BUTTON_A)
	for i: int in 3:
		await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_line(chart, "Cấp") == "8 → 11 ↑" and player.effects.has(&"buff"), "dồn ba điểm khi buff còn chạy: %s" % _line(chart, "Cấp"))
	check(await wait_until(func() -> bool: return not player.effects.has(&"buff")), "buff hết giờ")
	await ticks(2)
	check(chart.visible and _line(chart, "Cấp") == "8 → 11 ↑", "ba điểm vẫn còn: %s" % _line(chart, "Cấp"))
	GameState.set_attribute(&"can_cot", 15)
	await ticks(2)
	check(_line(chart, "Cấp") == str(GameState.level()), "thuộc tính thật đổi thì bản nháp mới dựng lại: %s" % _line(chart, "Cấp"))
	player.end_rest()
	await ticks(2)
	# Tẩy tủy: ba điểm vừa có là điểm tự do
	player.effects.apply(pill, pill.effect, pill.magnitude, 1.0, pill.modifiers)
	_rest()
	await ticks(3)
	(arena.get_node("RestMenu") as RestMenu)._open_star_chart(StarChart.Mode.RESPEC)
	await ticks(2)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(chart.free_points() == 1 and player.effects.has(&"buff"), "tẩy tủy: chia hai trong ba điểm")
	await wait_until(func() -> bool: return not player.effects.has(&"buff"))
	await ticks(2)
	check(chart.free_points() == 1, "buff hết giờ: vẫn còn %d điểm chưa chia" % chart.free_points())
	player.end_rest()
	await ticks(2)


func _check_notice_queue() -> void:
	print("Nghỉ rồi đứng dậy khi HUD còn đang báo")
	await _drain_notices()
	var notice := arena.get_node("HUD/%Notice") as Label
	EventBus.level_up.emit(8)
	GameState.change_dao_tam(5)
	await ticks(90)
	_rest()
	await ticks(5)
	player.end_rest()
	await ticks(2)
	check(notice.text == "Cấp 8" and notice.modulate.a > 0.9, "dòng đầu báo nốt: %s" % notice.text)
	check(await wait_until(func() -> bool: return notice.text == "Đạo Tâm +5"), "rồi tới dòng sau")
	var clear := 0
	while notice.modulate.a > 0.9 and clear < 600:
		clear += 1
		await physics_frame
	check(clear >= 140, "dòng sau hiện rõ đủ lâu: %.2f giây" % (clear / 60.0))


func _check_breakthrough_menu() -> void:
	print("Màn đột phá, mở bằng console")
	await _drain_notices()
	GameState.reset()
	await reset_player(QUIET)
	press_key(KEY_QUOTELEFT)
	await process_frame
	var keys := arena.get_node("DebugKeys")
	var console := keys._console as DebugConsole
	console.execute("breakthrough")
	await process_frame
	var menu := _child_of_type(keys._console.get_parent(), "BreakthroughMenu") as BreakthroughMenu
	check(menu != null and menu.visible and not console.visible and get_tree().paused, "console đóng, màn đột phá mở, game dừng")
	check((menu.get_node("%Title") as Label).text == "Đột phá Liên Tú", "tiêu đề")
	await _pad(JOY_BUTTON_A)
	var cards := menu.get_node("%Talents").get_children()
	check(cards.size() == 3 and (cards[0] as Button).text == "Hồ Lô Dư Tửu\nHồ lô thêm 1 lượt." and (cards[1] as Button).text.contains("30%"), "ba Thiên Phú: %s" % str(cards.map(func(card: Button) -> String: return card.text)))
	await _pad(JOY_BUTTON_A)
	check(GameState.realm_id == &"rlm_diem_tinh", "bấm liền tay thì chưa chọn nhầm")
	await _pad(JOY_BUTTON_B)
	check(menu.visible and GameState.realm_id == &"rlm_diem_tinh" and root.gui_get_focus_owner().name == &"Accept", "B: lùi về câu hỏi, chưa đổi gì")
	# Lùi rồi đồng ý lại ngay: bộ đếm của lần trước không được mở khóa sớm cho lần này
	await get_tree().create_timer(0.3, true, false, true).timeout
	await _pad(JOY_BUTTON_A)
	await get_tree().create_timer(0.2, true, false, true).timeout
	check((menu.get_node("%Talents").get_child(0) as Button).disabled, "đồng ý lại thì khóa đủ 0,4 giây")
	await get_tree().create_timer(0.4, true, false, true).timeout
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(GameState.realm_id == &"rlm_lien_tu" and GameState.talents == ([&"tln_ngo_dao_ne"] as Array[StringName]), "chọn cái thứ hai: %s" % str(GameState.talents))
	await ticks(3)
	check(not is_instance_valid(menu) and not get_tree().paused, "màn đóng, game chạy tiếp")
	check((arena.get_node("HUD/%Notice") as Label).text == "Đột phá: Liên Tú", "HUD báo đột phá")
	check(console.execute("breakthrough").contains("chưa có dữ liệu"), "đột phá nữa thì báo hết")


## Ngồi ở Linh Đài mà dùng console: đóng console, đóng màn nó mở, hay thêm tiền thì menu vẫn dùng được.
func _check_console_while_resting() -> void:
	print("Console mở đè lên menu Linh Đài")
	GameState.reset()
	await reset_player(QUIET)
	_rest()
	await ticks(3)
	var chart := arena.get_node("RestMenu/%StarChart") as StarChart
	await _key_event(KEY_QUOTELEFT, false)
	await _key_event(KEY_ESCAPE, false)
	check(_focus_name() == "StarChartButton", "đóng console: focus về %s" % _focus_name())
	await _key_event(KEY_QUOTELEFT, false)
	var console := arena.get_node("DebugKeys")._console as DebugConsole
	console._on_submitted("breakthrough")
	await process_frame
	await process_frame
	check(_focus_name() == "Accept", "gõ breakthrough: focus ở %s" % _focus_name())
	await _pad(JOY_BUTTON_B)
	check(_focus_name() == "StarChartButton", "đóng màn đột phá: focus về %s" % _focus_name())
	await _pad(JOY_BUTTON_A)
	check(_line(chart, "Linh Thạch còn lại") == "0", "mở Tinh Đồ khi chưa có tiền")
	GameState.add_linh_thach(10000)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_line(chart, "Cấp") == "8 → 9 ↑" and _line(chart, "Linh Thạch còn lại") == "9.362", "thêm tiền lúc đang mở: cộng được ngay, còn %s" % _line(chart, "Linh Thạch còn lại"))
	GameState.set_attribute(&"can_cot", 20)
	check(_line(chart, "Cấp") == "16", "thuộc tính đổi từ ngoài: bản nháp dựng lại, cấp %s" % _line(chart, "Cấp"))
	var columns := chart.get_node("Columns") as Control
	check(columns.get_combined_minimum_size().x - columns.offset_right + columns.offset_left <= Settings.DESIGN_WIDTH, "Tinh Đồ vừa màn hình hẹp nhất: %.0f px" % (columns.get_combined_minimum_size().x + 48.0))
	player.end_rest()
	await wait_state(["Idle"])
	GameState.learn_talent(&"tln_tiet_linh")
	GameState.advance_realm(&"tln_tiet_linh")
	check(GameState.talents == ([&"tln_tiet_linh"] as Array[StringName]), "chọn lại Thiên Phú đã có thì không ghi hai lần")


func _focus_name() -> String:
	var focused := root.gui_get_focus_owner()
	return String(focused.name) if focused != null else "không có"


func _check_respec_menu() -> void:
	print("Màn tẩy tủy, mở bằng console")
	GameState.reset()
	GameState.add_linh_thach(1340)
	GameState.raise_attributes(_with({&"can_cot": 2}))
	var keys := arena.get_node("DebugKeys")
	(keys._console as DebugConsole).execute("respec")
	await process_frame
	var chart := _child_of_type(keys, "StarChart") as StarChart
	check(chart != null and _line(chart, "Điểm chưa chia") == "2" and (chart.get_node("%Confirm") as Button).disabled, "trả về 2 điểm, chưa chia hết thì chưa xác nhận được")
	check(_line(chart, "Khí Huyết").ends_with("↓"), "chưa chia thì Khí Huyết giảm: %s" % _line(chart, "Khí Huyết"))
	await _pad(JOY_BUTTON_DPAD_LEFT)
	check(_line(chart, "Điểm chưa chia") == "2", "không bớt được dưới mức xuất thân")
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_message(chart) == "Đã chia hết điểm.", "chia quá thì báo: %s" % _message(chart))
	(chart.get_node("%Confirm") as Button).pressed.emit()
	await ticks(2)
	check(GameState.attributes[&"can_cot"] == 13 and GameState.attributes[&"than_thuc"] == 11 and GameState.level() == 10, "chia lại xong, cấp giữ nguyên")
	check(not is_instance_valid(chart) and not get_tree().paused, "màn đóng, game chạy tiếp")
	GameState.reset()


## Thuộc tính đang có cộng thêm chừng này điểm.
func _with(added: Dictionary) -> Dictionary[StringName, int]:
	var result := GameState.attributes.duplicate()
	for attribute: StringName in added:
		result[attribute] += added[attribute]
	return result


## Số nhịp vật lý cửa sổ Né Chuẩn mở trong một cú né.
func _measure_window() -> int:
	await reset_player(QUIET, Vector3.RIGHT)
	send(&"dodge", true)
	var open := 0
	for i: int in 40:
		await physics_frame
		if player.hurtbox.perfect_window:
			open += 1
	send(&"dodge", false)
	await wait_state(["Idle"])
	return open


func _rest() -> void:
	player.start_rest("Thử")


## Giá trị ở dòng có tên này trong cột xem trước.
func _line(chart: StarChart, title: String) -> String:
	var labels := chart.get_node("%Summary").get_children()
	for i: int in range(0, labels.size(), 2):
		if (labels[i] as Label).text == title:
			return (labels[i + 1] as Label).text
	return "không có dòng " + title


func _message(chart: StarChart) -> String:
	return (chart.get_node("%Message") as Label).text


func _child_of_type(parent: Node, type_name: String) -> Node:
	for child: Node in parent.get_children():
		var script := child.get_script() as Script
		if script != null and script.get_global_name() == type_name:
			return child
	return null


## Điều hướng menu của Godot chỉ nhận phím tới ngoài nhịp vật lý.
func _pad(button: JoyButton) -> void:
	await process_frame
	press_pad(button)


func _key_event(code: Key, echo: bool) -> void:
	await process_frame
	var event := _key(code)
	event.keycode = code
	event.pressed = true
	event.echo = echo
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _axis(axis: JoyAxis, value: float) -> void:
	await process_frame
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()
