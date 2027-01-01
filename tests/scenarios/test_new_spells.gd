extends "kit.gd"
## Ba phép của S12B: Ngự Kiếm Thuật, Độn Thổ, Phục Địa Phù (S12B-05; docs/dac-ta/cong-phap.md, mục 4). Chạy
## thêm --fixed-fps 60.

const ELITE := preload("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn")


func run() -> void:
	arena.get_node("Training").free()
	await _check_common()
	await _check_blades()
	await _check_blades_end()
	await _check_burrow()
	await _check_burrow_places()
	await _check_mine()
	await _check_mine_limit()


func _check_common() -> void:
	print("Tốn đúng Linh Lực, thiếu thì báo, né hủy được")
	for id: StringName in [&"spl_ngu_kiem_thuat", &"spl_don_tho", &"spl_phuc_dia_phu"]:
		var spell := teach(id)
		await reset_player(Vector3.ZERO, Vector3.BACK)
		var full := player.mana.current
		await tap(&"cast", 1, "pad")
		await wait_state(["Cast", "Burrow"], 10)
		while state() in ["Cast", "Burrow"] and player.action.frame() < spell.attack.cancel_from_f:
			await physics_frame
		var spent := full - player.mana.current
		await tap(&"dodge", 1)
		await ticks(2)
		check(spent == spell.mana_cost and state() == "Dodge", "%s: tốn %d, né hủy từ khung %d" % [spell.name, spent, spell.attack.cancel_from_f])
		await reset_player(Vector3.ZERO, Vector3.BACK)
		player.mana.current = spell.mana_cost - 1.0
		await tap(&"cast", 1, "pad")
		await ticks(4)
		check(state() == "Idle", "%s: thiếu 1 Linh Lực thì không niệm" % spell.name)
	player.skills.stop_shots()


func _check_blades() -> void:
	print("Ngự Kiếm Thuật: ba thanh, từng thanh lao vào địch")
	var spell := teach(&"spl_ngu_kiem_thuat")
	var target := await _target(Vector3(0, 0, 9.5))
	var hits := _hits_on(target)
	await _cast()
	check(player.orbit.count() == 3 and player.effects.has(EffectsComponent.ORBIT), "ba thanh bay quanh người, HUD có hiệu ứng")
	await game_time(1.5)
	check(player.orbit.count() == 3 and hits.is_empty(), "địch ở 9,5 m: kiếm chờ")
	target.global_position = Vector3(5, 0, -5)
	var times: Array[float] = []
	var clock := 0.0
	while times.size() < 3 and clock < 6.0:
		await physics_frame
		clock += get_physics_process_delta_time()
		if hits.size() > times.size():
			times.append(clock)
	check(times.size() == 3 and near(times[1] - times[0], 0.6, 0.08) and near(times[2] - times[1], 0.6, 0.08), "địch ở 7 m, phía sau: trúng lúc %s giây" % str(times.map(func(at: float) -> String: return "%.2f" % at)))
	var power := player.loadout.spell_power(spell)
	check(hits[0].element == &"kim" and hits[0].poise_damage == 10.0 and near(hits[0].amount, _expected(power, target, hits[0]), 0.5), "mỗi thanh công %.0f, hệ Kim, Thế 10: %.1f máu" % [power, hits[0].amount])
	check(player.orbit.count() == 0 and not player.effects.has(EffectsComponent.ORBIT), "hết kiếm thì hiệu ứng hết")
	await clear_enemies()


func _check_blades_end() -> void:
	print("Ngự Kiếm Thuật: gọi lại, hết giờ, đổi khu")
	await _cast()
	var target := await spawn_enemy(ELITE, player.global_position + Vector3(0, 0, 4))
	freeze(target)
	await wait_until(func() -> bool: return player.orbit.count() == 2)
	target.queue_free()
	await ticks(2)
	await _cast()
	check(player.orbit.count() == 3, "dùng lại lúc còn hai thanh: đủ ba")
	await game_time(11.0)
	var late := player.orbit.count()
	await game_time(1.5)
	check(late == 3 and player.orbit.count() == 0 and not player.orbit.visible, "12 giây không có ai thì tan")
	await _cast()
	player.skills.stop_shots()
	check(player.orbit.count() == 0, "đổi khu thì mất")


func _check_burrow() -> void:
	print("Độn Thổ: hiện ra sau lưng mục tiêu")
	teach(&"spl_don_tho")
	var target := await _target(Vector3(0, 0, 5), Vector3.FORWARD)
	target.facing = Vector3.FORWARD
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await tap(&"cast", 1, "pad")
	await wait_state(["Burrow"], 10)
	var hidden := 0
	var safe := 0
	while state() == "Burrow":
		hidden += int(not player.model.visible)
		safe += int(player.hurtbox.iframes)
		await physics_frame
	var at := player.global_position
	check(near(at.z, 6.0, 0.3) and near(at.x, 0.0, 0.3), "hiện ra ở %.1f, sau lưng kẻ đứng ở 5,0" % at.z)
	check(player.facing.dot(Vector3.FORWARD) > 0.95, "mặt quay về phía nó")
	check(near(hidden, 24, 2) and near(safe, 24, 2), "dưới đất %d khung, không trúng đòn %d khung" % [hidden, safe])
	check(player.model.visible and not player.hurtbox.iframes and near(at.y, 0.0, 0.1), "lên rồi thì như thường")
	await clear_enemies()
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var full := player.mana.current
	await tap(&"cast", 1, "pad")
	await wait_state(["Burrow"], 10)
	await ticks(5)
	player.hurtbox.receive(info())
	check(state() == "Hurt" and player.mana.current == full and player.model.visible, "bị đánh lúc chưa chìm: không mất Linh Lực")


func _check_burrow_places() -> void:
	print("Độn Thổ: không có ai, vướng vách")
	await _dig(Vector3.ZERO, Vector3.BACK)
	check(near(player.global_position.z, 5.0, 0.3), "tới trước %.1f m" % player.global_position.z)
	# Trụ đá ở x −6,5, z 6 đến 7
	await _dig(Vector3(-6.5, 0, 1.6), Vector3.BACK)
	var map := player.get_world_3d().navigation_map
	var stands := NavigationServer3D.map_get_closest_point(map, player.global_position)
	check(player.global_position.z > 3.0 and player.global_position.distance_to(stands) < 0.6, "chỗ rơi đúng vào trụ đá: lên ở z %.1f, đứng được" % player.global_position.z)
	check(not player.test_move(player.global_transform.translated(Vector3.UP * 0.1), Vector3(0.01, 0, 0)), "không kẹt trong vách")


func _check_mine() -> void:
	print("Phục Địa Phù: chôn, chờ, nổ")
	var spell := teach(&"spl_phuc_dia_phu")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await _cast()
	check(_mines().size() == 1, "một lá dưới chân")
	await reset_player(Vector3(0, 0, -6), Vector3.FORWARD)
	await game_time(0.5)
	var far := await spawn_enemy(ELITE, Vector3(1.8, 0, 0))
	freeze(far)
	far.health.setup(100000.0)
	var far_hits := _hits_on(far)
	await game_time(0.3)
	check(_mines().size() == 1, "kẻ ở 1,8 m: chưa nổ")
	var near_enemy := await spawn_enemy(ELITE, Vector3(0, 0, 6.0))
	freeze(near_enemy)
	near_enemy.health.setup(100000.0)
	var hits := _hits_on(near_enemy)
	near_enemy.global_position.z = 1.0
	await game_time(0.5)
	check(_mines().is_empty() and hits.size() == 1 and far_hits.size() == 1, "kẻ tới 1,0 m: nổ, trúng cả kẻ ở 1,8 m (%d, %d)" % [hits.size(), far_hits.size()])
	if hits.size() == 1:
		check(hits[0].element == &"tho" and hits[0].poise_damage == 30.0 and near(hits[0].amount, _expected(player.loadout.spell_power(spell), near_enemy, hits[0]), 0.5), "hệ Thổ, Thế 30: %.1f máu" % hits[0].amount)
	await clear_enemies()
	var target := await _target(Vector3(0, 0, 0.9))
	hits = _hits_on(target)
	await tap(&"cast", 1, "pad")
	await wait_until(func() -> bool: return _mines().size() == 1, 60)
	await game_time(0.4)
	var early := hits.size()
	await game_time(0.4)
	check(early == 0 and hits.size() == 1, "chôn ngay cạnh địch: nửa giây sau mới nổ")
	await wait_state(["Idle"])
	await clear_enemies()


func _check_mine_limit() -> void:
	print("Phục Địa Phù: nhiều nhất ba lá, mỗi lá 30 giây")
	for i: int in 4:
		await reset_player(Vector3(i * 2.5 - 4.0, 0, 0), Vector3.BACK)
		await _cast()
	var mines := _mines()
	check(mines.size() == 3 and near(mines[0].global_position.x, -1.5, 0.2), "chôn lá thứ tư: lá cũ nhất nổ, còn %d" % mines.size())
	await game_time(26.0)
	var late := _mines().size()
	await game_time(4.5)
	check(late == 3 and _mines().is_empty(), "sau 30 giây thì hết tác dụng")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await _cast()
	player.skills.stop_shots()
	await ticks(2)
	check(_mines().is_empty(), "đổi khu thì mất")


func _cast() -> void:
	player.mana.current = 150.0
	await wait_state(["Idle"])
	await tap(&"cast", 1, "pad")
	await wait_state(["Cast"], 10)
	await wait_state(["Idle"])


func _dig(from: Vector3, facing: Vector3) -> void:
	await reset_player(from, facing)
	await tap(&"cast", 1, "pad")
	await wait_state(["Burrow"], 10)
	await wait_state(["Idle"])


func _mines() -> Array[TalismanMine]:
	var result: Array[TalismanMine] = []
	for node: Node in player.skills.get_children():
		if node is TalismanMine and (node as TalismanMine).is_planted():
			result.append(node)
	return result


## Sát thương phải có, tính cả kháng hệ của mục tiêu.
func _expected(power: float, target: EnemyBase, hit: DamageInfo) -> float:
	var copy := info(DamageCalculator.after_defense(power, target.data.defense))
	copy.element = hit.element
	DamageCalculator.apply_element(copy, target.hurtbox.weakness, target.hurtbox.resists, GameState.BALANCE)
	return copy.amount


func _hits_on(enemy: EnemyBase) -> Array[DamageInfo]:
	var hits: Array[DamageInfo] = []
	enemy.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void: hits.append(hit))
	return hits


## Bia đứng yên, máu không cạn.
func _target(at: Vector3, facing := Vector3.BACK) -> EnemyBase:
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var enemy := await spawn_enemy(ELITE, at, facing)
	freeze(enemy)
	enemy.health.setup(100000.0)
	return enemy
