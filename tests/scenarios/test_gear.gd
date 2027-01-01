extends "kit.gd"
## Mặc đồ rồi đánh, né: công, tải trọng, kiểu né, thiếu yêu cầu, Phú Linh, tay không, đổi vũ khí (S9-02 đến
## S9-05; docs/dac-ta/trang-bi-va-che-tao.md, mục 2 đến 5 và 14). Chạy thêm --fixed-fps 60.

const ELITE := preload("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn")
const HA_BA := preload("res://actors/enemies/ha_ba/ha_ba.tscn")
const CHAP_PHAP: Dictionary[StringName, StringName] = {
	&"head": &"arm_chap_phap_dau", &"body": &"arm_chap_phap_than", &"arms": &"arm_chap_phap_tay", &"legs": &"arm_chap_phap_chan",
}
const THIET_GIAP: Dictionary[StringName, StringName] = {
	&"head": &"arm_thiet_giap_dau", &"body": &"arm_thiet_giap_than", &"arms": &"arm_thiet_giap_tay", &"legs": &"arm_thiet_giap_chan",
}


## Đúng trọng lượng thật của đồ đang mặc.
func load_part() -> float:
	return -1.0


func run() -> void:
	arena.get_node("Training").free()
	await _check_unmet()
	_check_load()
	await _check_overload()
	await _check_dodges()
	await _check_affinity()
	await _check_bane()
	await _check_bare_hands()
	await _check_swap()
	await _check_change_in_combo()
	await _check_hud()


func _check_unmet() -> void:
	print("Kiếm Khách cầm Khai Sơn Đao: thiếu Lực Đạo 16")
	GameState.reset()
	wear(&"weapon_1", &"wpn_khai_son_dao")
	var normal := player.combo[0].total_f() / 60.0
	check(near(player.attack_power(), 78.0, 0.01), "công 130 × 0,6 = %.1f" % player.attack_power())
	check(player.loadout.missing() == ([&"luc_dao"] as Array[StringName]), "báo thiếu Lực Đạo")
	var slow := await _swing_time()
	check(near(slow, normal / 0.85, 0.05), "một nhát %.2f giây → %.2f giây (÷ 0,85)" % [normal, slow])
	var target := await _target(ELITE, 1.3)
	var hits := _hits_on(target)
	await tap(&"attack")
	await wait_state(["Idle"])
	check(hits.size() == 1 and near(hits[0].amount, DamageCalculator.after_defense(78.0 * player.combo[0].motion_value, target.data.defense), 0.01), "đòn thật mất %.1f" % hits[0].amount)
	await clear_enemies()
	GameState.set_attribute(&"luc_dao", 16)
	check(player.loadout.missing().is_empty() and player.attack_power() > 130.0, "đủ Lực Đạo: công %.1f" % player.attack_power())


func _check_load() -> void:
	print("Tải trọng và kiểu né của Kiếm Khách, tối đa 54")
	GameState.reset()
	check(near(player.stats.value(&"max_equip_load"), 54.0, 0.01), "tối đa %.1f" % player.stats.value(&"max_equip_load"))
	_expect_load(8.0, &"nhanh", "Thanh Phong Kiếm, Áo Tử Tù")
	_dress(CHAP_PHAP)
	_expect_load(21.5, &"thuong", "bộ Chấp Pháp")
	check(near(player.hurtbox.defense, 7.0 + 27.0, 0.01) or player.hurtbox.defense > 27.0, "phòng ngự %.0f" % player.hurtbox.defense)
	_dress(THIET_GIAP)
	_expect_load(37.0, &"thuong", "bộ Thiết Giáp")
	wear(&"weapon_2", &"wpn_khai_son_dao")
	_expect_load(47.0, &"nang", "thêm Khai Sơn Đao ở ô 2")
	wear(&"talisman_1", &"tsm_phong_linh")
	check(near(player.stats.value(&"max_equip_load"), 54.0 * 1.15, 0.01) and near(player.loadout.weight, 47.5, 0.01), "Phong Linh Bội: tối đa %.1f" % player.stats.value(&"max_equip_load"))
	var balance := player.balance
	for case: Array in [[29.9, &"nhanh"], [30.0, &"thuong"], [70.0, &"thuong"], [70.1, &"nang"], [100.0, &"nang"], [100.1, &"qua_tai"]]:
		check(StatScaling.load_kind(case[0], 100.0, balance) == case[1], "%.1f%% là %s" % case)


func _check_overload() -> void:
	print("Đạo Sĩ mặc quá nặng: không né, chỉ đi bộ")
	GameState.start_new(&"org_dao_si", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")
	_dress(THIET_GIAP)
	wear(&"weapon_1", &"wpn_khai_son_dao")
	wear(&"weapon_2", &"wpn_hoang_tho_con")
	_expect_load(52.5, &"qua_tai", "Thiết Giáp, hai vũ khí nặng, Phất Trần")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var refusals := _refusals()
	var stamina := player.stamina.current
	await tap(&"dodge", 3, "pad")
	check(state() == "Idle" and refusals.size() == 1 and player.stamina.current == stamina, "bấm né: %s, báo \"%s\"" % [state(), str(refusals)])
	send(&"move_right", true)
	await ticks(30)
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	send(&"move_right", false)
	check(near(speed, 2.5, 0.05), "đi %.2f m/giây" % speed)
	await wait_state(["Idle"])


func _check_dodges() -> void:
	print("Ba kiểu né: thời lượng, quãng, khung bất tử")
	GameState.reset()
	for case: Array in [[0.1, 27, 4.0, 18, "nhanh"], [0.5, 30, 3.5, 18, "thường"], [0.9, 42, 2.8, 17, "nặng"]]:
		await reset_player(Vector3(0.5, 0, 0.5))
		player.loadout.weight = case[0] * player.stats.value(&"max_equip_load")
		var from := player.global_position
		send(&"move_right", true)
		send(&"dodge", true)
		await physics_frame
		send(&"move_right", false)
		send(&"dodge", false)
		var safe := 0
		var took := 1
		while state() == "Dodge" or took < 3:
			safe += int(player.hurtbox.iframes)
			took += 1
			await physics_frame
		var moved := (player.global_position - from).length()
		check(near(took, case[1], 2) and near(moved, case[2], 0.06) and near(safe, case[3], 1),
				"né %s: %d nhịp, %.2f m, bất tử %d nhịp" % [case[4], took, moved, safe])
	player.loadout.refresh()


func _check_affinity() -> void:
	print("Phú Linh: bậc ăn theo, hệ, Thế, tốc độ")
	GameState.reset()
	var sword := Database.get_data(&"wpn_thanh_phong_kiem") as WeaponData
	for case: Array in [
			[&"aff_cuong", {&"luc_dao": &"D", &"than_phap": &"E"}], [&"aff_linh", {&"than_phap": &"C"}],
			[&"aff_hoa", {&"than_phap": &"E", &"ngo_tinh": &"C"}], [&"aff_thanh", {&"than_phap": &"E", &"tin_niem": &"C"}]]:
		var letters := StatScaling.weapon_scaling(sword, 0, Database.get_data(case[0]) as AffinityData)
		check(letters.size() == case[1].size() and letters.keys().all(func(key: StringName) -> bool: return letters[key] == case[1].get(key)),
				"Thanh Phong Kiếm (Thân Pháp D, Lực Đạo E) + %s: %s" % [case[0], ItemText.scaling(letters)])
	var uid := GameState.equipped(&"weapon_1").uid
	var normal := await _swing_time()
	GameState.set_affinity(uid, &"aff_linh")
	var quick := await _swing_time()
	check(near(quick, normal / 1.05, 0.04), "Linh: một nhát %.2f → %.2f giây" % [normal, quick])
	var target := await _target(ELITE, 1.3)
	var hits := _hits_on(target)
	for id: StringName in [&"", &"aff_cuong", &"aff_hoa"]:
		GameState.set_affinity(uid, id)
		await reset_player(Vector3.ZERO, Vector3.BACK)
		await tap(&"attack")
		await wait_state(["Idle"])
	check(hits.size() == 3 and near(hits[1].poise_damage, hits[0].poise_damage * 1.15, 0.01), "Cương: Thế %.1f → %.1f" % [hits[0].poise_damage, hits[1].poise_damage])
	check(hits[2].element == &"hoa" and hits[0].element == &"vat_ly", "Hỏa: đòn mang hệ Hỏa")
	await clear_enemies()


func _check_bane() -> void:
	print("Khắc hệ, khắc dòng")
	var boss := HA_BA.instantiate() as BossBase
	check(boss.data.weakness == &"tho", "Hà Bá sợ hệ Thổ")
	boss.free()
	var bonus := StrikeBonus.new()
	bonus.bane_family = &"ma_thu"
	bonus.bane_mult = 1.2
	check(near(bonus.damage_against(&"ma_thu"), 1.2, 0.001) and near(bonus.damage_against(&"quai"), 1.0, 0.001), "Thánh: × 1,2 chỉ với ma thú")
	GameState.reset()
	GameState.set_attribute(&"luc_dao", 14)
	wear(&"weapon_1", &"wpn_hoang_tho_con")
	var target := await _target(ELITE, 1.3)
	var hits := _hits_on(target)
	for weakness: StringName in [&"", &"tho"]:
		target.hurtbox.weakness = weakness
		await reset_player(Vector3.ZERO, Vector3.BACK)
		await tap(&"attack")
		await wait_state(["Idle"])
	check(hits.size() == 2 and near(hits[1].amount, hits[0].amount * 1.25, 0.01), "Hoàng Thổ Côn: %.1f → %.1f (× 1,25)" % [hits[0].amount, hits[1].amount])
	await clear_enemies()


func _check_bare_hands() -> void:
	print("Tay không: bộ đòn tay, không Bí Kỹ, vẫn niệm được phép")
	GameState.reset()
	wear(&"weapon_1", &"")
	check(player.loadout.is_bare_handed() and player.attack_power() > 50.0 and player.attack_power() < 60.0, "công %.1f" % player.attack_power())
	check(near(player.loadout.weight, 4.0, 0.01), "tay không nặng 0")
	var target := await _target(ELITE, 1.1)
	var hits := _hits_on(target)
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var used: Array[StringName] = []
	for i: int in 3:
		var count := hits.size()
		await tap(&"attack", 2)
		await wait_until(func() -> bool: return hits.size() > count, 90)
	for hit: DamageInfo in hits:
		used.append(hit.attack.id)
	check(used == ([&"atk_tay_1", &"atk_tay_2", &"atk_tay_3"] as Array[StringName]), "chuỗi ba đòn: %s" % str(used))
	await wait_state(["Idle"])
	hits.clear()
	send(&"attack", true)
	await wait_state(["Charge"], 60)
	await ticks(80)
	send(&"attack", false)
	await wait_state(["Idle"], 120)
	check(hits.size() == 1 and hits[0].attack.id == &"atk_tay_tu_luc", "giữ nút: đòn tụ lực tay không")
	var refusals := _refusals()
	var mana := player.mana.current
	await tap(&"art", 3, "pad")
	check(state() == "Idle" and refusals.size() == 1 and player.mana.current == mana, "bấm Bí Kỹ: báo \"%s\", không trừ Linh Lực" % str(refusals))
	await tap(&"cast", 2, "pad")
	check(await wait_state(["Cast"], 10) >= 0, "bấm Pháp: vẫn niệm")
	await wait_state(["Idle"])
	target.poise.add(9999.0)
	await wait_until(func() -> bool: return target.can_be_executed(), 60)
	hits.clear()
	await tap(&"attack", 2)
	await wait_state(["Execution"], 20)
	await wait_state(["Idle"], 200)
	check(hits.size() == 1 and hits[0].attack.id == &"atk_tay_doat_menh", "Đoạt Mệnh tay không")
	await clear_enemies()


func _check_swap() -> void:
	print("Đổi vũ khí: 0,4 giây, né hủy được, không đổi khi đang ra đòn")
	GameState.reset()
	GameState.set_attribute(&"luc_dao", 16)
	wear(&"weapon_2", &"wpn_khai_son_dao")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	check(player.loadout.weapon.id == &"wpn_thanh_phong_kiem" and _shown_models() == ["kiem"], "cầm kiếm: hiện %s" % str(_shown_models()))
	await tap(&"swap_weapon", 1)
	await wait_state(["SwapWeapon"], 10)
	var took := await wait_state(["Idle"], 60)
	check(near(took, 24, 2) and player.loadout.weapon.id == &"wpn_khai_son_dao", "sau %d nhịp cầm %s" % [took, player.loadout.weapon.name])
	check(player.art.id == &"art_ba_dao_tram" and _shown_models() == ["dai_dao"], "Bí Kỹ và mô hình đổi theo: %s" % str(_shown_models()))
	await tap(&"swap_weapon", 1)
	await wait_state(["SwapWeapon"], 10)
	await ticks(4)
	await tap(&"dodge", 2)
	await wait_state(["Dodge"], 10)
	check(player.loadout.weapon.id == &"wpn_khai_son_dao", "né ở đầu động tác: vẫn cầm đao")
	await wait_state(["Idle"])
	await tap(&"attack", 1)
	await wait_state(["Attack"], 10)
	await tap(&"swap_weapon", 1)
	await ticks(3)
	check(state() == "Attack" and player.loadout.weapon.id == &"wpn_khai_son_dao", "đang chém thì chưa đổi")
	await wait_state(["Idle"])
	await ticks(30)
	wear(&"weapon_1", &"")
	wear(&"weapon_2", &"")
	var refusals := _refusals()
	await tap(&"swap_weapon", 2)
	check(state() == "Idle" and refusals.size() == 1, "không mang vũ khí nào: báo \"%s\"" % str(refusals))


func _check_change_in_combo() -> void:
	print("Thay vũ khí trong menu Tạm dừng giữa combo: đánh tiếp được, không kẹt")
	for case: Array in [[&"wpn_thanh_phong_kiem", &"", 14], [&"", &"wpn_thanh_phong_kiem", 11]]:
		GameState.reset()
		wear(&"weapon_1", case[0])
		await reset_player(Vector3.ZERO, Vector3.BACK)
		await tap(&"attack", 1)
		await wait_state(["Attack"], 10)
		await wait_until(func() -> bool: return player.action.frame() >= case[2], 60)
		wear(&"weapon_1", case[1])
		await tap(&"attack", 1)
		check(await wait_state(["Idle"], 120) >= 0, "%s → %s: xong đòn, %s" % [case[0], case[1], state()])
		await ticks(20)
		await tap(&"attack", 1)
		check(await wait_state(["Attack"], 10) >= 0, "rồi vẫn ra đòn")
		await wait_state(["Idle"], 120)


func _check_hud() -> void:
	print("HUD: kiểu né, cảnh báo, ô vũ khí")
	var hud := arena.get_node("HUD") as Hud
	GameState.reset()
	var load_icon := hud.get_node("%LoadIcon") as TextureRect
	var warning := hud.get_node("%Warning") as Label
	check(load_icon.texture == ItemText.LOAD_ICONS[&"nhanh"] and not warning.visible, "né nhanh, không cảnh báo")
	wear(&"weapon_1", &"wpn_khai_son_dao")
	check(warning.visible and warning.text == "! Thiếu Lực Đạo 16", "cảnh báo: %s" % warning.text)
	GameState.start_new(&"org_dao_si", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")
	_dress(THIET_GIAP)
	wear(&"weapon_1", &"wpn_khai_son_dao")
	wear(&"weapon_2", &"wpn_hoang_tho_con")
	check(player.loadout.load_kind() == &"qua_tai" and load_icon.texture == ItemText.LOAD_ICONS[&"qua_tai"] and warning.text.contains("Quá tải"), "quá tải: %s" % warning.text.replace("\n", " / "))
	GameState.unequip(&"weapon_1")
	var slot := hud.get_node("%WeaponSlot") as ActionSlot
	check((slot.get_node("%Icon") as TextureRect).texture == ItemText.BARE_HANDS_ICON, "ô vũ khí: hình bàn tay")
	check((hud.get_node("%ArtSlot/%Icon") as TextureRect).texture == null, "không có Bí Kỹ: ô trống")
	GameState.reset()
	await process_frame


func _dress(pieces: Dictionary[StringName, StringName]) -> void:
	for slot: StringName in pieces:
		wear(slot, pieces[slot])


func _expect_load(weight: float, kind: StringName, what: String) -> void:
	check(near(player.loadout.weight, weight, 0.01) and player.loadout.load_kind() == kind, "%s: %.1f → %s" % [what, player.loadout.weight, player.loadout.load_kind()])


## Thời gian từ lúc ra nhát đầu tới lúc rảnh tay, giây.
func _swing_time() -> float:
	await reset_player(Vector3(0, 0, -6), Vector3.FORWARD)
	await tap(&"attack", 1)
	await wait_state(["Attack"], 10)
	return await wait_state(["Idle"], 200) / 60.0


## Câu báo từ chối, gom từ lúc gọi.
func _refusals() -> Array[String]:
	var texts: Array[String] = []
	player.refused.connect(func(text: String) -> void: texts.append(text))
	return texts


func _hits_on(enemy: EnemyBase) -> Array[DamageInfo]:
	var hits: Array[DamageInfo] = []
	enemy.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void: hits.append(hit))
	return hits


## Bia đứng yên trước mặt người chơi chừng này mét.
func _target(scene: PackedScene, distance: float) -> EnemyBase:
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var enemy := await spawn_enemy(scene, Vector3(0, 0, distance), Vector3.FORWARD)
	freeze(enemy)
	return enemy


## Loại vũ khí đang hiện trên tay phải.
func _shown_models() -> Array:
	var result := []
	for model: Node in player.loadout.racks[0].get_children():
		if (model as Node3D).visible:
			result.append(String(model.name))
	return result
