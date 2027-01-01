extends "kit.gd"
## Bốn tâm pháp và màn Tâm Pháp ở Linh Đài (S12B-06; docs/dac-ta/cong-phap.md, mục 5). Chạy thêm --fixed-fps
## 60.

const ELITE := preload("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn")
const ARTS: Array[StringName] = [&"inn_tuy_phong", &"inn_ban_thach", &"inn_tich_van", &"inn_nhien_huyet"]

# Chỗ đứng lúc mở cảnh, ngoài đấu trường: vào trong là Hà Bá đánh
var _home := Vector3.ZERO


func scene_path() -> String:
	return "res://levels/test/test_boss_ha_ba.tscn"


func run() -> void:
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "")
	for id: StringName in ARTS:
		GameState.give_item(id)
	await ticks(2)
	_home = player.global_position
	await _check_wind()
	await _check_rock()
	await _check_cloud()
	await _check_blood()
	await _check_swap()
	await _check_menu()


func _check_wind() -> void:
	print("Tùy Phong")
	await _use(&"")
	var health := player.health.max_health
	var counter := _bonus(Loadout.BASIC, true)
	await _use(&"inn_tuy_phong")
	check(near(player.health.max_health, health * 0.9, 1.0), "Khí Huyết tối đa %.0f → %.0f" % [health, player.health.max_health])
	check(near(_bonus(Loadout.BASIC, true) / counter, 1.25, 0.001), "Phản kích nhân 1,25")
	await _stand()
	player.mana.try_spend(50.0)
	player.stamina.try_spend(60.0)
	await tap(&"dodge", 1, "pad")
	await ticks(1)
	var stamina := player.stamina.current
	var mana := player.mana.current
	player.hurtbox.receive(info())
	check(player.counter_left > 0.0 and near(player.stamina.current - stamina, 20.0, 0.5) and near(player.mana.current - mana, 10.0, 0.5), "Né Chuẩn: +%.0f Thể Lực, +%.0f Linh Lực" % [player.stamina.current - stamina, player.mana.current - mana])
	await game_time(1.5)


func _check_rock() -> void:
	print("Bàn Thạch")
	await _use(&"")
	var cost := player.dodge_cost()
	var taken := player.hurtbox.damage_taken_mult
	await _use(&"inn_ban_thach")
	check(near(player.dodge_cost(), cost * 1.25, 0.01), "né tốn %.1f → %.1f Thể Lực" % [cost, player.dodge_cost()])
	check(near(player.hurtbox.damage_taken_mult, taken * 0.92, 0.001), "nhận sát thương nhân 0,92")
	check(await _state_after_hit(&"attack", false) == "Attack", "đang đánh thường: trúng đòn không choáng")
	check(await _state_after_hit(&"art", false) == "Art", "đang ra Bí Kỹ: không choáng")
	check(await _state_after_hit(&"attack", true) == "Hurt", "đòn chớp đỏ: vẫn choáng")
	check(await _state_after_hit(&"", false) == "Hurt", "đứng yên: vẫn choáng")
	await _use(&"")
	check(await _state_after_hit(&"attack", false) == "Hurt", "không có tâm pháp: đang đánh vẫn choáng")


func _check_cloud() -> void:
	print("Tích Vân")
	await _use(&"")
	var basic := _bonus(Loadout.BASIC)
	var skill := _bonus(Loadout.SKILL)
	var execution := _bonus(Loadout.EXECUTION)
	var gain := await _mana_from_hit()
	await _use(&"inn_tich_van")
	check(near(_bonus(Loadout.BASIC) / basic, 0.85, 0.001), "đòn thường nhân 0,85")
	check(near(_bonus(Loadout.SKILL) / skill, 1.1, 0.001), "Bí Kỹ, phép nhân 1,1")
	check(_bonus(Loadout.EXECUTION) == execution, "Đoạt Mệnh giữ nguyên")
	var more := await _mana_from_hit()
	check(gain > 0.0 and near(more, gain * 2.0, 0.01), "mỗi nhát hồi %.0f → %.0f Linh Lực" % [gain, more])


func _check_blood() -> void:
	print("Nhiên Huyết")
	await _use(&"")
	var base := _bonus(Loadout.BASIC)
	var heal := player.stats.value(&"flask_heal_mult")
	await _use(&"inn_nhien_huyet")
	var shares := {1.0: 1.0, 0.65: 1.15, 0.3: 1.3, 0.1: 1.3}
	for part: float in shares:
		player.health.current = player.health.max_health * part
		check(near(_bonus(Loadout.BASIC) / base, shares[part], 0.002), "còn %d%% Khí Huyết: đòn nhân %.2f" % [part * 100, _bonus(Loadout.BASIC) / base])
	check(near(player.stats.value(&"flask_heal_mult"), heal - 0.25, 0.001), "hồ lô hồi ít hơn 25%")
	await _stand()


func _check_swap() -> void:
	print("Đổi tâm pháp: cái cũ hết hẳn")
	await _use(&"")
	var before := _all_stats()
	for id: StringName in ARTS:
		await _use(id)
		check(player.inner.art.id == id and _all_stats() != before, "%s có tác dụng" % id)
	await _use(&"")
	check(player.inner.art == null and _all_stats() == before, "thôi vận dụng: mọi chỉ số về như cũ")
	check(not GameState.set_inner_art(&"inn_khong_co") and not GameState.set_inner_art(&"art_phong_bo"), "ID lạ, Bí Kỹ: từ chối")


func _check_menu() -> void:
	print("Màn Tâm Pháp bằng tay cầm")
	var rest := arena.get_node("RestMenu") as RestMenu
	var menu := rest.get_node("%InnerArtMenu") as InnerArtMenu
	await _stand()
	player.start_rest("Thử")
	await ticks(5)
	(rest.get_node("%InnerArtButton") as Control).grab_focus()
	await _pad(JOY_BUTTON_A)
	var rows := menu.get_node("%Rows") as Container
	check(menu.visible and rows.get_child_count() == 4 and root.gui_get_focus_owner() == rows.get_child(0), "bốn tâm pháp, đứng ở cái đầu")
	check((menu.get_node("%Current") as Label).text == "Chưa vận dụng tâm pháp nào", "ghi đang dùng gì")
	await _pad(JOY_BUTTON_A)
	var first := GameState.inner_art
	check(first != &"" and (menu.get_node("%Current") as Label).text.begins_with("Đang vận dụng"), "A: %s" % (menu.get_node("%Message") as Label).text)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(GameState.inner_art != first and GameState.inner_art != &"", "xuống, A: thay bằng cái kia")
	await _pad(JOY_BUTTON_A)
	check(GameState.inner_art == &"", "A lần nữa: thôi vận dụng")
	await _pad(JOY_BUTTON_B)
	check(rest.visible and root.gui_get_focus_owner().name == "InnerArtButton", "B: về menu Linh Đài")
	player.end_rest()
	await wait_state(["Idle"])


## Vận dụng tâm pháp này, rồi đứng đầy máu ở chỗ cũ.
func _use(id: StringName) -> void:
	check(GameState.set_inner_art(id), "đổi sang %s" % (id if id != &"" else &"không có gì"))
	await _stand()


func _stand() -> void:
	await reset_player(_home, Vector3.BACK)


func _bonus(kind: StringName, is_counter := false) -> float:
	return player.loadout.strike_bonus(&"vat_ly", kind, is_counter, true).damage_mult


func _all_stats() -> Dictionary:
	var result := {}
	for stat: StringName in StatNames.all_stats():
		result[stat] = snappedf(player.stats.value(stat), 0.0001)
	return result


## Trúng một đòn giữa lúc đang làm việc này: sau đó ở trạng thái nào.
func _state_after_hit(action: StringName, red: bool) -> String:
	await _stand()
	if action != &"":
		await tap(action, 1, "pad")
		await wait_until(func() -> bool: return state() in ["Attack", "Art"], 20)
		await ticks(4)
	var blow := info()
	blow.red = red
	player.hurtbox.receive(blow)
	await ticks(1)
	return state()


func _mana_from_hit() -> float:
	await _stand()
	var enemy := await spawn_enemy(ELITE, _home + Vector3(0, 0, 1.3))
	freeze(enemy)
	player.mana.try_spend(60.0)
	var before := player.mana.current
	await tap(&"attack", 2, "pad")
	await wait_state(["Attack"], 10)
	await wait_state(["Idle"])
	var gained := player.mana.current - before
	await clear_enemies()
	return gained


func _pad(button: JoyButton) -> void:
	await process_frame
	press_pad(button)
	await ticks(1)
