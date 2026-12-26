extends "kit.gd"
## Cấp, giá lên cấp, chỉ số dẫn xuất, công vũ khí, modifier, hệ; và thay đồ trên người chơi thật
## (docs/kiem-thu.md, mục 2). Phần công thức dùng bộ số v0 ghi ngay ở đây, nên chỉnh cân bằng trong bảng
## tính không làm hỏng bài thử này; đổi công thức thì phải sửa cả hai.

const TOLERANCE := 0.01

var _balance: BalanceConfig


func run() -> void:
	_balance = _v0_balance()
	_check_level()
	_check_derived()
	_check_curve()
	_check_weapon_power()
	_check_modifiers()
	_check_element()
	_check_reward()
	await _check_equip()
	await _check_element_in_fight()


## Bộ số v0 của docs/du-lieu.md, mục 5.
func _v0_balance() -> BalanceConfig:
	var balance := BalanceConfig.new()
	balance.level_base = 79
	balance.level_cost = [2, 30, 270]
	balance.attribute_max = 99
	balance.attribute_neutral = 10
	balance.can_cot_soft_caps = [25, 45]
	balance.attr_soft_caps = [20, 40]
	balance.health_growth = [150.0, 30.0, 20.0, 5.0]
	balance.mana_growth = [50.0, 5.0, 3.0, 1.0]
	balance.stamina_growth = [70.0, 3.0, 1.5, 0.5]
	balance.equip_load_growth = [30.0, 2.0, 1.2, 0.4]
	balance.base_defense = 20.0
	balance.cast_speed_growth = 0.01
	balance.cast_speed_growth_cap = 0.4
	balance.item_drop_growth = 0.01
	balance.scaling_letters = {&"E": 0.25, &"D": 0.5, &"C": 0.75, &"B": 0.95, &"A": 1.2, &"S": 1.5}
	balance.scaling_curve = [0.5, 0.85, 1.0]
	balance.grade_mult = [1.0, 1.3, 1.7, 2.2, 2.9, 3.8]
	balance.max_enhance = [5, 7, 9, 12, 15, 15]
	balance.enhance_bonus = 0.08
	balance.unmet_power_mult = 0.6
	balance.element_bonus = 1.25
	balance.resist_cap = 0.8
	return balance


func _attributes(points: Array[int]) -> Dictionary[StringName, int]:
	var result: Dictionary[StringName, int] = {}
	for i: int in StatNames.ATTRIBUTES.size():
		result[StatNames.ATTRIBUTES[i]] = points[i]
	return result


func _swordsman() -> Dictionary[StringName, int]:
	return _attributes([12, 10, 12, 11, 16, 9, 8, 9])


func _check_level() -> void:
	print("Cấp và giá lên cấp")
	check(StatScaling.level(_swordsman(), _balance) == 8, "Kiếm Khách, tổng 87 → cấp 8")
	check(StatScaling.level(_attributes([10, 10, 10, 10, 10, 10, 10, 10]), _balance) == 1, "Vô Căn, tổng 80 → cấp 1")
	for row: Array in [[1, 302], [30, 2970], [60, 9270]]:
		var cost := StatScaling.level_cost(row[0], _balance)
		check(cost == row[1], "C(%d) = %d" % [row[0], cost])
	for row: Array in [[8, 20, 12760], [20, 32, 28312], [32, 44, 50776], [44, 54, 64460], [54, 62, 68944]]:
		var cost := StatScaling.levels_cost(row[0], row[1], _balance)
		check(cost == row[2], "cấp %d → %d: %d Linh Thạch" % [row[0], row[1], cost])
	check(StatScaling.levels_cost(8, 8, _balance) == 0, "không lên cấp nào thì không tốn gì")


func _check_derived() -> void:
	print("Chỉ số dẫn xuất (docs/can-bang.md, mục 1.2)")
	var rows: Array[Array] = [
		[10, 450.0, 100.0, 100.0, 50.0], [15, 600.0, 125.0, 115.0, 60.0], [20, 750.0, 150.0, 130.0, 70.0],
		[25, 900.0, 165.0, 137.5, 76.0], [30, 1000.0, 180.0, 145.0, 82.0], [40, 1200.0, 210.0, 160.0, 94.0],
		[45, 1300.0, 215.0, 162.5, 96.0], [60, 1375.0, 230.0, 170.0, 102.0], [99, 1570.0, 269.0, 189.5, 117.6],
	]
	for row: Array in rows:
		var points: int = row[0]
		var stats := StatScaling.base_stats(
				_attributes([points, points, points, points, points, points, points, points]), 1, _balance)
		var found := [stats[&"max_health"], stats[&"max_mana"], stats[&"max_stamina"], stats[&"max_equip_load"]]
		var ok := true
		for i: int in 4:
			ok = ok and near(found[i], row[i + 1], TOLERANCE)
		check(ok, "%d điểm: Khí Huyết, Linh Lực, Thể Lực, tải trọng %s" % [points, found])
	var swordsman := StatScaling.base_stats(_swordsman(), 8, _balance)
	check(near(swordsman[&"max_health"], 510.0, TOLERANCE) and near(swordsman[&"max_mana"], 100.0, TOLERANCE)
			and near(swordsman[&"max_stamina"], 106.0, TOLERANCE) and near(swordsman[&"max_equip_load"], 54.0, TOLERANCE)
			and near(swordsman[&"defense"], 28.0, TOLERANCE), "Kiếm Khách: 510, 100, 106, 54, phòng ngự 28 chưa có giáp")
	check(near(swordsman[&"cast_speed_mult"], 1.06, 0.001) and swordsman[&"item_drop_mult"] == 1.0,
			"Thân Pháp 16: niệm nhanh hơn 6%; Cơ Duyên 9: tỉ lệ rơi không dưới 1")
	var extreme := StatScaling.base_stats(_attributes([10, 10, 10, 10, 80, 10, 10, 60]), 1, _balance)
	check(near(extreme[&"cast_speed_mult"], 1.4, 0.001) and near(extreme[&"item_drop_mult"], 1.5, 0.001),
			"Thân Pháp 80: nhiều nhất 40%; Cơ Duyên 60: rơi đồ gấp rưỡi")


func _check_curve() -> void:
	print("Đường cong ăn theo")
	for row: Array in [[0, 0.0], [10, 0.25], [16, 0.4], [20, 0.5], [21, 0.5175], [30, 0.675], [40, 0.85], [60, 0.90085], [99, 1.0], [120, 1.0]]:
		var value := StatScaling.curve(row[0], _balance)
		check(near(value, row[1], 0.0001), "%d điểm → %.4f" % [row[0], value])


func _weapon(power: float, scaling: Dictionary[StringName, StringName], requirements: Dictionary[StringName, int]) -> WeaponData:
	var weapon := WeaponData.new()
	weapon.base_attack = power
	weapon.scaling = scaling
	weapon.requirements = requirements
	return weapon


func _check_weapon_power() -> void:
	print("Công vũ khí")
	var sword := _weapon(100.0, {&"than_phap": &"D", &"luc_dao": &"E"}, {&"than_phap": 12})
	for row: Array in [[0, 0, 126.875], [0, 5, 177.625], [0, 9, 177.625], [1, 5, 261.625], [5, 15, 1682.45]]:
		var power := StatScaling.weapon_power(sword, _swordsman(), _balance, row[0], row[1])
		check(near(power, row[2], TOLERANCE), "Thanh Phong Kiếm, phẩm %d, +%d: %.3f" % [row[0], row[1], power])
	var saber := _weapon(130.0, {&"luc_dao": &"D"}, {&"luc_dao": 16})
	check(near(StatScaling.weapon_power(saber, _swordsman(), _balance), 78.0, TOLERANCE),
			"Khai Sơn Đao, Lực Đạo 11 thiếu 16: mất phần ăn theo, còn 60% → 78")
	var staff := _weapon(110.0, {&"luc_dao": &"E", &"tin_niem": &"D"}, {&"luc_dao": 12, &"tin_niem": 10})
	var weak_faith := _attributes([10, 10, 10, 12, 10, 10, 9, 10])
	check(near(StatScaling.weapon_power(staff, weak_faith, _balance), 110.0 * 1.075 * 0.6, TOLERANCE),
			"thiếu một trong hai yêu cầu: chỉ mất phần ăn theo của thuộc tính thiếu")
	var broken := _weapon(90.0, {&"cao_nhat": &"D"}, {})
	check(near(StatScaling.weapon_power(broken, _swordsman(), _balance), 90.0 * 1.2, TOLERANCE),
			"cao_nhat lấy thuộc tính cao nhất (Thân Pháp 16)")
	check(StatScaling.raised(&"A", 1) == &"S" and StatScaling.raised(&"S", 3) == &"S" and StatScaling.raised(&"E", 0) == &"E",
			"thăng phẩm nâng một nấc, cao nhất là S")
	sword.grade = 1
	check(near(StatScaling.weapon_power(sword, _swordsman(), _balance), 126.875 * 1.3, TOLERANCE),
			"nhặt được sẵn phẩm Linh: nhân hệ số phẩm, bậc ăn theo giữ như trong bảng")


func _check_modifiers() -> void:
	print("Modifier: cộng phẳng trước, phần trăm sau; gỡ theo nguồn")
	var stats := StatsComponent.new()
	stats.balance = _balance
	add_child(stats)
	var emitted: Array[int] = [0]
	stats.stats_changed.connect(func() -> void: emitted[0] += 1)
	stats.setup(_attributes([10, 10, 10, 10, 10, 10, 10, 10]))
	check(near(stats.value(&"max_mana"), 100.0, TOLERANCE), "gốc 100")
	stats.set_modifiers(&"equip:body", [StatModifier.create(&"max_mana", 10.0)])
	stats.set_modifiers(&"equip:talisman_1", [StatModifier.create(&"max_mana", 0.2, StatModifier.Kind.PERCENT)])
	stats.set_modifiers(&"talent:thu", [StatModifier.create(&"max_mana", 0.3, StatModifier.Kind.PERCENT)])
	check(near(stats.value(&"max_mana"), 165.0, TOLERANCE), "+10, +20%%, +30%% → %.1f" % stats.value(&"max_mana"))
	check(emitted[0] == 4, "mỗi lần đổi báo đúng một lần")
	stats.remove_modifiers(&"equip:talisman_1")
	check(near(stats.value(&"max_mana"), 143.0, TOLERANCE), "gỡ nguồn +20%%: còn %.1f" % stats.value(&"max_mana"))
	stats.remove_modifiers(&"equip:talisman_1")
	check(emitted[0] == 5, "gỡ nguồn đã gỡ rồi thì không báo gì")
	stats.set_modifiers(&"talent:thu", [StatModifier.create(&"max_mana", 0.1, StatModifier.Kind.PERCENT)])
	check(near(stats.value(&"max_mana"), 121.0, TOLERANCE), "đặt lại cùng nguồn thì thay, không cộng dồn")
	stats.set_modifiers(&"talent:thu", [])
	stats.set_modifiers(&"equip:body", [])
	check(near(stats.value(&"max_mana"), 100.0, TOLERANCE) and not stats.has_source(&"equip:body"), "gỡ hết: về đúng gốc")
	var before := stats.level()
	stats.set_modifiers(&"blood", [StatModifier.create(&"can_cot", 2.0)])
	check(stats.value(&"can_cot") == 12.0 and near(stats.value(&"max_health"), 510.0, TOLERANCE),
			"+2 Căn Cốt: Khí Huyết tối đa tăng theo")
	check(stats.level() == before and stats.points()[&"can_cot"] == 10, "nhưng cấp và điểm đã cộng không đổi")
	stats.set_attribute(&"can_cot", 200)
	check(stats.points()[&"can_cot"] == 99, "thuộc tính nhiều nhất 99")
	check(stats.value(&"damage_mult") == 1.0 and stats.value(&"resist_hoa") == 0.0 and stats.value(&"flask_max") == 0.0,
			"hệ số gốc 1, kháng gốc 0, lượt hồ lô cộng thêm gốc 0")
	stats.queue_free()


func _check_element() -> void:
	print("Kháng hệ và khắc hệ")
	for row: Array in [
		[&"hoa", &"", 0.0, 100.0, 10.0], [&"hoa", &"hoa", 0.0, 125.0, 12.5], [&"hoa", &"", 0.2, 80.0, 10.0],
		[&"hoa", &"hoa", 0.2, 100.0, 12.5], [&"hoa", &"", 0.95, 20.0, 10.0], [&"thuy", &"hoa", 0.2, 100.0, 10.0],
	]:
		var hit := info(100.0)
		hit.poise_damage = 10.0
		hit.element = row[0]
		DamageCalculator.apply_element(hit, row[1], {&"hoa": row[2]}, _balance)
		check(near(hit.amount, row[3], TOLERANCE) and near(hit.poise_damage, row[4], TOLERANCE),
				"đòn hệ %s, bị khắc bởi \"%s\", kháng Hỏa %d%%: sát thương %.0f, Thế %.1f" % [
				row[0], row[1], roundi(row[2] * 100.0), hit.amount, hit.poise_damage])


func _check_reward() -> void:
	print("Linh Thạch rơi")
	_balance.linh_thach_by_act = [40, 40, 90, 170, 210, 230]
	_balance.role_mult = {&"thuong": 1, &"tinh_anh": 5, &"thu_vuong": 15, &"boss": 40}
	for row: Array in [[1, &"thuong", 40], [1, &"boss", 1600], [3, &"tinh_anh", 850]]:
		var enemy := EnemyData.new()
		enemy.act = row[0]
		enemy.role = row[1]
		check(enemy.linh_thach_reward(_balance) == row[2], "Hồi %d, %s: %d" % row)
	check(near(DamageCalculator.after_defense(160.0, 34.0), 131.96, TOLERANCE), "Hà Bá quật đuôi vào phòng ngự 34: 131,96")


## Từ đây dùng số thật trong data/, nên chỉ so tương quan, không ghi số cứng.
func _check_equip() -> void:
	print("Thay đồ trên người chơi")
	var stats := player.stats
	var sword := Database.get_data(&"wpn_thanh_phong_kiem") as WeaponData
	var robe := Database.get_data(&"arm_tu_tu_than") as ArmorData
	check(player.weapon() == sword and player.equipment[&"body"] == robe, "vào cảnh đã mặc đồ của xuất thân")
	check(player.health.max_health == stats.value(&"max_health") and player.stamina.max_stamina == stats.value(&"max_stamina")
			and player.mana.max_mana == stats.value(&"max_mana") and player.hurtbox.defense == stats.value(&"defense"),
			"Khí Huyết %.0f, Thể Lực %.0f, Linh Lực %.0f, phòng ngự %.0f" % [player.health.max_health,
			player.stamina.max_stamina, player.mana.max_mana, player.hurtbox.defense])
	var dressed := player.hurtbox.defense
	player.equip(&"body", null)
	check(near(player.hurtbox.defense, dressed - robe.defense, TOLERANCE), "cởi áo: phòng ngự giảm đúng %.0f" % robe.defense)
	player.equip(&"body", robe)
	check(player.hurtbox.defense == dressed, "mặc lại: về đúng số cũ")
	var padded := robe.duplicate() as ArmorData
	padded.resists = {&"hoa": 0.1}
	player.equip(&"body", padded)
	check(near(player.hurtbox.resists[&"hoa"], 0.1, 0.001), "áo kháng Hỏa: vùng nhận đòn có kháng")
	player.equip(&"body", robe)
	check(player.hurtbox.resists[&"hoa"] == 0.0, "đổi áo: hết kháng")
	var power := player.attack_power()
	player.equip(&"weapon_1", Database.get_data(&"wpn_kiem_ngan") as ItemData)
	check(player.attack_power() < power, "Đoản Kiếm yếu hơn: %.1f so với %.1f" % [player.attack_power(), power])
	player.equip(&"weapon_1", null)
	check(player.attack_power() == 0.0 and player.weapon() == null, "bỏ vũ khí: công 0, không lỗi")
	player.equip(&"weapon_1", sword)
	check(player.attack_power() == power, "cầm lại: về đúng số cũ")

	print("Đổi Khí Huyết tối đa: máu đang có giữ nguyên, chỉ cắt phần vượt")
	var full := player.health.max_health
	var jade := Database.get_data(&"tsm_huyet_ngoc") as TalismanData
	player.health.apply_damage(info(100.0))
	player.equip(&"talisman_1", jade)
	check(player.health.max_health > full and near(player.health.current, full - 100.0, TOLERANCE),
			"đeo Huyết Ngọc Bội: tối đa %.1f, đang có vẫn %.0f" % [player.health.max_health, player.health.current])
	player.revive()
	check(player.health.current == player.health.max_health and player.health.max_health > full, "nghỉ thì hồi tới mức mới")
	var changes: Array[float] = []
	var note := func(current: float, _maximum: float) -> void: changes.append(current)
	player.health.changed.connect(note)
	player.equip(&"talisman_1", jade.duplicate() as TalismanData)
	player.health.changed.disconnect(note)
	check(changes.min() == player.health.max_health, "đổi sang ngọc khác cùng tăng máu: không bị cắt máu giữa chừng")
	player.equip(&"talisman_1", null)
	check(player.health.current == full and player.health.max_health == full, "tháo ra: cắt về %.0f" % full)
	stats.set_attribute(&"can_cot", stats.points()[&"can_cot"] + 5)
	check(player.health.max_health > full, "cộng Căn Cốt: Khí Huyết tối đa tăng ngay")
	stats.set_attribute(&"can_cot", stats.points()[&"can_cot"] - 5)
	player.revive()
	await ticks(1)


func _check_element_in_fight() -> void:
	print("Vũ khí đúng hệ khắc: đòn thật mạnh hơn đúng hệ số trong BalanceConfig")
	var scene := load("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn") as PackedScene
	var amounts: Array[float] = []
	var poises: Array[float] = []
	for weakness: StringName in [&"", &"tho"]:
		await reset_player(Vector3.ZERO, Vector3.FORWARD)
		player.equip(&"weapon_1", Database.get_data(&"wpn_hoang_tho_con") as ItemData)
		var enemy := await spawn_enemy(scene, Vector3(0.0, 0.05, -1.4))
		freeze(enemy)
		enemy.hurtbox.weakness = weakness
		var hits: Array[DamageInfo] = []
		enemy.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void: hits.append(hit))
		await tap(&"attack")
		await wait_until(func() -> bool: return not hits.is_empty(), 60)
		check(hits.size() == 1 and hits[0].element == &"tho", "đòn mang hệ của vũ khí")
		amounts.append(hits[0].amount)
		poises.append(hits[0].poise_damage)
		await wait_state(["Idle"])
		await clear_enemies()
	player.equip(&"weapon_1", Database.get_data(&"wpn_thanh_phong_kiem") as ItemData)
	var bonus := player.balance.element_bonus
	check(near(amounts[1], amounts[0] * bonus, TOLERANCE) and near(poises[1], poises[0] * bonus, TOLERANCE),
			"sát thương %.1f → %.1f, Thế %.1f → %.1f" % [amounts[0], amounts[1], poises[0], poises[1]])
