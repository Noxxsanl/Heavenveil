extends "kit.gd"
## Sáu Bí Kỹ, tám phép, pháp bảo và đan (S9-05, S9-06, S9-08; docs/dac-ta/trang-bi-va-che-tao.md, mục 6 và
## 13). Nhất Thiểm và Hỏa Phù đã thử kỹ ở test_skills. Chạy thêm --fixed-fps 60.

const THUY_TAC := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")
const ELITE := preload("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn")
const SLASH := preload("res://data/attacks/atk_thuy_tac_chem.tres")


func run() -> void:
	arena.get_node("Training").free()
	await _check_heavy_arts()
	await _check_flurry()
	await _check_backstep()
	await _check_sword_waves()
	await _check_art_with_affinity()
	await _check_lightning()
	await _check_buffs()
	await _check_roar()
	await _check_claw()
	await _check_darts()
	await _check_stealth()
	await _check_requirements()
	await _check_bind()
	await _check_death_ward()
	await _check_pills()
	await _check_from_bag()


func _check_heavy_arts() -> void:
	print("Bá Đao Trảm, Kim Cang Quyền")
	await _hold(&"wpn_khai_son_dao")
	var target := await _target(ELITE, Vector3(0, 0, 2.2))
	var hits := _hits_on(target)
	await _use_art()
	check(hits.size() == 1 and hits[0].attack.id == &"atk_ba_dao_tram" and player.mana.current == 125.0, "Bá Đao Trảm trúng %d nhát, tốn 25" % hits.size())
	check(near(hits[0].amount, DamageCalculator.after_defense(player.attack_power() * 2.0, target.data.defense), 0.01) and hits[0].poise_damage == 60.0, "hệ số 2,0, Thế 60")
	await clear_enemies()
	await _hold(&"wpn_hoang_tho_con")
	var around: Array[EnemyBase] = []
	var count: Array[int] = [0]
	for at: Vector3 in [Vector3(0, 0, 1.6), Vector3(1.6, 0, 0), Vector3(0, 0, -1.6), Vector3(0, 0, 3.4)]:
		var enemy := await _target(ELITE, at)
		enemy.hurtbox.hit_received.connect(func(_hit: DamageInfo) -> void: count[0] += 1)
		around.append(enemy)
	await _use_art()
	check(count[0] == 3 and player.mana.current == 128.0, "Kim Cang Quyền trúng %d kẻ quanh người, kẻ ở 3,4 m thì không" % count[0])
	await clear_enemies()


func _check_flurry() -> void:
	print("Huyết Ảnh: bốn nhát")
	await _hold(&"wpn_song_doan_dao")
	var target := await _target(ELITE, Vector3(0, 0, 1.6))
	var hits := _hits_on(target)
	await _use_art()
	check(hits.size() == 4 and player.mana.current == 132.0, "trúng %d nhát" % hits.size())
	check(hits.all(func(hit: DamageInfo) -> bool: return is_equal_approx(hit.amount, hits[0].amount) and hit.poise_damage == 10.0), "nhát nào cũng bằng nhau")
	await clear_enemies()


func _check_backstep() -> void:
	print("Phong Bộ: lùi 3 m, bất tử 0,25 giây")
	await _hold(&"wpn_kiem_ngan")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var safe := 0
	await tap(&"art", 1, "pad")
	await wait_state(["Art"], 10)
	while state() == "Art":
		safe += int(player.hurtbox.iframes)
		await physics_frame
	check(near(player.global_position.z, -3.0, 0.1) and player.facing.is_equal_approx(Vector3.BACK), "lùi %.2f m, mặt vẫn nhìn phía trước" % -player.global_position.z)
	check(near(safe, 15, 1) and not player.hurtbox.iframes and player.mana.current == 140.0, "bất tử %d nhịp" % safe)


func _check_sword_waves() -> void:
	print("Lưu Vân Kiếm Ý: ba luồng kiếm khí hệ Thủy bay 8 m")
	GameState.set_attribute(&"than_phap", 16)
	await _hold(&"wpn_lam_thuy_kiem")
	var target := await _target(ELITE, Vector3(0, 0, 6))
	var hits := _hits_on(target)
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await tap(&"art", 1, "pad")
	await wait_until(func() -> bool: return _flying().size() == 3, 60)
	var waves := _flying()
	check(waves.size() == 3, "ba luồng cùng bay")
	await wait_until(func() -> bool: return _flying().is_empty(), 120)
	check(hits.size() == 1 and hits[0].element == &"thuy" and near(hits[0].amount, DamageCalculator.after_defense(player.attack_power() * 0.8, target.data.defense), 0.01), "luồng giữa trúng: hệ %s, %.1f máu" % [hits[0].element, hits[0].amount])
	target.global_position.z = 9.5
	await wait_state(["Idle"])
	await reset_player(Vector3.ZERO, Vector3.BACK)
	hits.clear()
	await tap(&"art", 1, "pad")
	await game_time(1.5)
	check(hits.is_empty(), "kẻ ở 9,5 m thì không tới")
	await clear_enemies()


func _check_art_with_affinity() -> void:
	print("Bí Kỹ dùng công, hệ, Phú Linh của vũ khí đang cầm")
	var sword := await _hold(&"wpn_thanh_phong_kiem")
	GameState.set_affinity(sword.uid, &"aff_cuong")
	var target := await _target(ELITE, Vector3(0, 0, 2.0))
	var hits := _hits_on(target)
	await _use_art()
	check(hits.size() == 1 and near(hits[0].poise_damage, 30.0 * 1.15, 0.01), "Nhất Thiểm + Cương: Thế %.1f" % hits[0].poise_damage)
	GameState.set_affinity(sword.uid, &"")
	await clear_enemies()


func _check_lightning() -> void:
	print("Chưởng Tâm Lôi: sét xuống chỗ mục tiêu, không cần đường bay")
	teach(&"spl_chuong_tam_loi")
	wear(&"catalyst", &"cat_phat_tran")
	var target := await _target(ELITE, Vector3(0, 0, 6))
	var hits := _hits_on(target)
	var power := player.loadout.spell_power(GameState.selected_item() as SkillData)
	check(power > 140.0, "có Phất Trần: công %.1f trên gốc 140" % power)
	await _use_item()
	await game_time(0.5)
	check(hits.size() == 1 and hits[0].element == &"kim" and near(hits[0].amount, DamageCalculator.after_defense(power * 1.3, target.data.defense), 0.01), "trúng một lần, hệ %s, %.1f máu" % [hits[0].element, hits[0].amount])
	check(player.mana.current == 122.0, "tốn 28")
	await clear_enemies()
	await _use_item()
	await game_time(0.5)
	check(player.mana.current == 94.0, "không có ai vẫn đánh xuống trước mặt")


func _check_buffs() -> void:
	print("Kim Quang Hộ Thể, Hồi Xuân Ấn")
	teach(&"spl_kim_quang_ho_the")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await _use_item()
	check(near(player.stats.value(&"damage_taken_mult"), 0.8, 0.001) and player.effects.active().size() == 1, "sát thương nhận × 0,8")
	var row := arena.get_node("HUD/%Buffs") as BuffRow
	await process_frame
	check(row.get_child_count() == 2 and (row.get_child(1) as Label).text.to_int() in [19, 20], "HUD hiện hình và %s giây" % (row.get_child(1) as Label).text)
	var shielded := await _damage_taken()
	for running: EffectsComponent.ActiveEffect in player.effects.active():
		running.time_left = 0.05
	await ticks(6)
	check(player.effects.active().is_empty() and near(player.stats.value(&"damage_taken_mult"), 1.0, 0.001), "hết giờ thì hết tác dụng")
	var plain := await _damage_taken()
	check(near(shielded, plain * 0.8, 0.01), "đòn thật của quái: %.1f, có buff thì %.1f" % [plain, shielded])
	teach(&"spl_hoi_xuan_an")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.health.apply_damage(info(250.0))
	var before := player.health.current
	await _use_item()
	await game_time(3.2)
	check(near(player.health.current - before, player.health.max_health * 0.3, 1.0), "hồi %.0f, 30%% của %.0f" % [player.health.current - before, player.health.max_health])


func _check_roar() -> void:
	print("Sư Tử Hống: cần Đạo Tâm 30, đẩy bật kẻ trong 3 m")
	teach(&"spl_su_tu_hong")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var texts := _refusals()
	await tap(&"cast", 2, "pad")
	await ticks(3)
	check(state() == "Idle" and texts == (["Đạo Tâm chưa hợp với phép này"] as Array[String]), "Đạo Tâm 0: %s" % str(texts))
	GameState.change_dao_tam(30)
	var near_one := await _target(THUY_TAC, Vector3(0, 0, -2.0))
	var far_one := await _target(THUY_TAC, Vector3(0, 0, 4.5))
	var hits := _hits_on(near_one)
	var misses := _hits_on(far_one)
	await _use_item()
	check(hits.size() == 1 and hits[0].poise_damage == 50.0 and hits[0].element == &"thanh" and misses.is_empty(), "Thế 50 cho kẻ sau lưng, kẻ ở 4,5 m không sao")
	GameState.change_dao_tam(-30)
	await clear_enemies()


func _check_claw() -> void:
	print("Phệ Huyết Trảo: đốt 5% Khí Huyết, hút lại 20% sát thương")
	teach(&"spl_phe_huyet_trao")
	var target := await _target(ELITE, Vector3(0, 0, 1.6))
	var hits := _hits_on(target)
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.health.apply_damage(info(200.0))
	var before := player.health.current
	var full := player.health.max_health
	await _use_item()
	check(hits.size() == 1 and hits[0].element == &"huyet", "trúng %d nhát" % hits.size())
	check(near(player.health.current, before - full * 0.05 + hits[0].amount * 0.2, 0.1), "Khí Huyết %.1f → %.1f" % [before, player.health.current])
	check(player.mana.current == 150.0, "không tốn Linh Lực")
	await wait_state(["Idle"])
	player.health.current = full * 0.04
	var texts := _refusals()
	await tap(&"cast", 2, "pad")
	await ticks(3)
	check(state() == "Idle" and texts.size() == 1 and player.health.current > 0.0, "quá ít máu thì không dùng được: %s" % str(texts))
	await clear_enemies()


func _check_darts() -> void:
	print("Phi Tiêu Phù: ba phi tiêu, công không theo pháp khí Đạo Thuật")
	teach(&"spl_phi_tieu_phu")
	var target := await _target(ELITE, Vector3(0, 0, 1.2))
	var hits := _hits_on(target)
	await _use_item()
	await wait_until(func() -> bool: return _flying().is_empty(), 120)
	check(hits.size() >= 1 and hits[0].element == &"vat_ly" and player.mana.current == 142.0, "sát mặt trúng %d chiếc, tốn 8" % hits.size())
	await clear_enemies()


func _check_stealth() -> void:
	print("Ẩn Thân Phù: quái ở xa hơn 4 m không thấy, boss không bị lừa")
	teach(&"spl_an_than_phu")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var enemy := await _target(THUY_TAC, Vector3(0, 0, 6), Vector3.FORWARD)
	check(enemy.can_see(player), "chưa ẩn: thấy ở 6 m")
	await _use_item()
	check(not enemy.can_see(player), "ẩn rồi: không thấy ở 6 m")
	enemy.global_position.z = 3.5
	await ticks(2)
	check(enemy.can_see(player), "lại gần 3,5 m thì thấy")
	player.effects.clear()
	await clear_enemies()


func _check_requirements() -> void:
	print("Thiếu yêu cầu thuộc tính: không niệm được, có dòng chữ")
	teach(&"spl_hoa_phu")
	GameState.set_attribute(&"ngo_tinh", 9)
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var texts := _refusals()
	await tap(&"cast", 2, "pad")
	await ticks(3)
	var label := arena.get_node("HUD/%Refusal") as Label
	check(state() == "Idle" and texts == (["Chưa đủ Ngộ Tính"] as Array[String]) and label.text == texts[0] and label.modulate.a > 0.9, "HUD ghi \"%s\"" % label.text)
	check(player.mana.current == 150.0, "không mất Linh Lực")
	GameState.set_attribute(&"ngo_tinh", 12)


func _check_bind() -> void:
	print("Định Thân Phù")
	_pick(&"tool_dinh_than_phu")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var texts := _refusals()
	await tap(&"cast", 2, "pad")
	await ticks(3)
	check(state() == "Idle" and texts.size() == 1 and player.skills.cooldown_left(&"tool_dinh_than_phu") == 0.0, "không có ai: báo \"%s\", không mất hồi chiêu" % str(texts))
	var enemy := await spawn_enemy(THUY_TAC, Vector3(0, 0, 4), Vector3.FORWARD)
	await _use_item()
	check(enemy.machine.current.name == &"Bound", "quái: %s" % enemy.machine.current.name)
	var from := enemy.global_position
	var held := 0.0
	while enemy.machine.current.name == &"Bound" and held < 6.0:
		await physics_frame
		held += Engine.time_scale / 60.0
	check(near(held, 2.5, 0.4) and enemy.global_position.distance_to(from) < 0.05, "đứng yên hết 3 giây kể từ lúc dán bùa (còn thấy %.2f giây)" % held)
	check(player.skills.cooldown_left(&"tool_dinh_than_phu") > 20.0, "đang hồi chiêu, còn %.0f giây" % player.skills.cooldown_left(&"tool_dinh_than_phu"))
	var slot := arena.get_node("HUD/%ItemSlot") as ActionSlot
	await process_frame
	await process_frame
	check((slot.get_node("%Cooldown") as Control).visible, "HUD che ô, ghi %s" % (slot.get_node("%CooldownTime") as Label).text)
	texts = _refusals()
	await tap(&"cast", 2, "pad")
	await ticks(3)
	check(state() == "Idle" and texts.size() >= 1 and texts[-1].contains("giây"), "dùng lại: %s" % str(texts))
	await clear_enemies()
	player.skills.clear_cooldowns()
	# Mục tiêu biến mất trong lúc đang rút bùa
	var sound := player.get_node("ItemSound") as AudioStreamPlayer3D
	enemy = await _target(THUY_TAC, Vector3(0, 0, 4))
	sound.stop()
	texts = _refusals()
	await tap(&"cast", 1, "pad")
	await wait_state(["UseItem"], 10)
	await clear_enemies()
	var played := false
	while state() == "UseItem":
		played = played or sound.playing
		await physics_frame
	check(not played and texts == (["Không có ai trước mặt"] as Array[String]) and player.skills.cooldown_left(&"tool_dinh_than_phu") == 0.0, "mục tiêu mất giữa chừng: báo %s, không kêu, không mất hồi chiêu" % str(texts))
	# Lính gác quay lưng: bị giữ xong mới biết
	enemy = await spawn_enemy(THUY_TAC, Vector3(0, 0, 5), Vector3.BACK)
	check(enemy.target == null, "đang quay lưng, chưa thấy")
	await _use_item()
	check(enemy.machine.current.name == &"Bound" and enemy.target == null, "bị giữ mà vẫn chưa biết ai")
	await wait_until(func() -> bool: return enemy.machine.current.name != &"Bound", 300)
	await ticks(2)
	check(enemy.target == player and enemy.machine.current.name == &"Chase", "cử động lại được thì đuổi theo: %s" % enemy.machine.current.name)
	await clear_enemies()
	player.skills.clear_cooldowns()


func _check_death_ward() -> void:
	print("Hộ Tâm Kính: đòn chí mạng để lại 1 Khí Huyết, một lần")
	_pick(&"tool_ho_tam_kinh")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await _use_item()
	check(player.effects.has(&"death_ward"), "có hiệu ứng đỡ chết")
	player.hurtbox.receive(_blow(5000.0))
	check(not player.health.is_dead() and near(player.health.current, 1.0, 0.01) and not player.effects.has(&"death_ward"), "còn %.0f Khí Huyết, hết tác dụng" % player.health.current)
	await wait_state(["Idle"], 60)
	await game_time(0.6)
	player.hurtbox.receive(_blow(5000.0))
	check(player.health.is_dead(), "đòn sau thì chết")
	await wait_state(["Idle"], 400)
	player.respawn(Vector3.ZERO, Vector3.BACK)
	check(player.skills.cooldown_left(&"tool_ho_tam_kinh") == 0.0, "hồi sinh thì hết hồi chiêu")


func _check_pills() -> void:
	print("Đan: 0,8 giây, né trước 0,3 giây thì không mất")
	_pick(&"con_hoi_xuan_dan", 2)
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.health.apply_damage(info(200.0))
	var before := player.health.current
	await tap(&"cast", 1, "pad")
	await wait_state(["UseItem"], 10)
	await ticks(6)
	await tap(&"dodge", 2)
	await wait_state(["Dodge"], 10)
	check(GameState.count_of(&"con_hoi_xuan_dan") == 2, "né sớm: còn 2 viên")
	await wait_state(["Idle"])
	await tap(&"cast", 1, "pad")
	await wait_state(["UseItem"], 10)
	await ticks(22)
	await tap(&"dodge", 2)
	var took := 24 + await wait_state(["Idle"], 90)
	check(GameState.count_of(&"con_hoi_xuan_dan") == 1 and near(took, 48, 3), "quá mốc: mất một viên, làm hết %d nhịp mới xong" % took)
	await game_time(10.0)
	check(near(player.health.current - before, player.health.max_health * 0.2, 1.0), "hồi %.0f trong 10 giây" % (player.health.current - before))
	_pick(&"con_tu_linh_dan")
	player.mana.try_spend(130.0)
	await _use_item()
	check(player.mana.current == 60.0 and GameState.selected_item().id == &"con_tu_linh_dan" and not GameState.has_item(&"con_tu_linh_dan"), "Tụ Linh Đan hồi 40 Linh Lực; ô vẫn nhớ món")
	var texts := _refusals()
	await tap(&"cast", 2, "pad")
	await ticks(3)
	check(state() == "Idle" and texts == (["Đã hết Tụ Linh Đan"] as Array[String]), "hết thì báo: %s" % str(texts))


func _check_from_bag() -> void:
	print("Dùng từ túi đồ")
	GameState.give_item(&"con_tui_linh_thach", 2)
	var before := GameState.linh_thach
	player.skills.use(Database.get_data(&"con_tui_linh_thach") as ItemData)
	check(GameState.linh_thach == before + 2000 and GameState.count_of(&"con_tui_linh_thach") == 1, "Túi Linh Thạch: + 2.000")
	GameState.give_item(&"con_hoi_xuan_dan")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	check(player.use_from_bag(Database.get_data(&"con_hoi_xuan_dan") as ItemData) and state() == "UseItem", "đan: làm động tác")
	await wait_state(["Idle"], 90)
	player.effects.clear()


## Cầm vũ khí này, cộng đủ thuộc tính nó đòi.
func _hold(id: StringName) -> ItemInstance:
	var item := wear(&"weapon_1", id)
	var weapon := item.data() as WeaponData
	for attribute: StringName in weapon.requirements:
		if GameState.attributes[attribute] < weapon.requirements[attribute]:
			GameState.set_attribute(attribute, weapon.requirements[attribute])
	await physics_frame
	return item


## Cho món này và chọn sẵn cho nút Pháp.
func _pick(id: StringName, count := 1) -> void:
	GameState.give_item(id, count)
	GameState.assign_radial(7, id)
	GameState.select_radial(7)


func _use_art() -> void:
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await tap(&"art", 1, "pad")
	await wait_state(["Art"], 10)
	await wait_state(["Idle"], 200)


## Dùng món đang chọn rồi đợi xong động tác.
func _use_item() -> void:
	await wait_state(["Idle"], 200)
	await tap(&"cast", 1, "pad")
	await wait_state(["Cast", "UseItem"], 10)
	await wait_state(["Idle"], 200)


func _refusals() -> Array[String]:
	var texts: Array[String] = []
	player.refused.connect(func(text: String) -> void: texts.append(text))
	return texts


func _hits_on(enemy: EnemyBase) -> Array[DamageInfo]:
	var hits: Array[DamageInfo] = []
	enemy.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void: hits.append(hit))
	return hits


## Bia đứng yên.
func _target(scene: PackedScene, at: Vector3, facing := Vector3.BACK) -> EnemyBase:
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var enemy := await spawn_enemy(scene, at, facing)
	freeze(enemy)
	return enemy


## Khí Huyết mất vì một đòn thật của Thủy tặc.
func _damage_taken() -> float:
	await reset_player(player.global_position, Vector3.BACK)
	var enemy := await spawn_enemy(THUY_TAC, player.global_position + Vector3(0, 0, 1.2), Vector3.FORWARD)
	enemy.target = player
	enemy.last_seen = player.global_position
	var before := player.health.current
	enemy.machine.transition_to(&"Attack", {"attack": SLASH})
	await wait_until(func() -> bool: return player.health.current < before, 120)
	var lost := before - player.health.current
	await clear_enemies()
	await wait_state(["Idle"], 60)
	return lost


## Đòn thử từ phía trước, mạnh chừng này trước khi trừ phòng ngự.
func _blow(amount: float) -> DamageInfo:
	return info(amount, Vector3.FORWARD, 0.0)


func _flying() -> Array[Projectile]:
	var result: Array[Projectile] = []
	for node: Node in player.skills.get_children():
		if node is Projectile and (node as Projectile).is_flying():
			result.append(node)
	return result
