extends "kit.gd"
## Bộ đòn đại đao và côn (S12B-07, 08; docs/dac-ta/chien-dau.md, mục 4): nhịp nối đòn, vùng chém, tụ lực,
## Phản kích, Đoạt Mệnh, và chênh lệch với kiếm. Chạy thêm --fixed-fps 60.

const ELITE := preload("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn")

## Bộ đòn → vũ khí cầm để thử.
const WEAPONS: Dictionary[StringName, StringName] = {
	&"kiem": &"wpn_thanh_phong_kiem", &"dai_dao": &"wpn_khai_son_dao", &"con": &"wpn_thien_truong",
}


func run() -> void:
	arena.get_node("Training").free()
	_check_assignment()
	await _check_rhythm()
	await _check_strikes()
	await _check_round_sweep()
	await _check_charge()
	await _check_counter()
	await _check_execution()


func _check_assignment() -> void:
	print("Vũ khí nào dùng bộ nào")
	var wanted: Dictionary[StringName, StringName] = {
		&"wpn_khai_son_dao": &"dai_dao", &"wpn_thien_truong": &"con", &"wpn_gay_go": &"con",
		&"wpn_hoang_tho_con": &"con", &"wpn_thanh_phong_kiem": &"kiem", &"wpn_song_doan_dao": &"kiem",
		&"wpn_truy_hon_thuong": &"kiem",
	}
	for id: StringName in wanted:
		var moveset := (Database.get_data(id) as WeaponData).moveset
		check(moveset == wanted[id], "%s: bộ %s" % [id, moveset])
	for moveset: MovesetData in player.loadout.movesets:
		check(moveset.is_complete() and player.action.has_animation(moveset.charge_animation), "bộ %s đủ sáu đòn và động tác tụ lực" % moveset.id)


func _check_rhythm() -> void:
	print("Nhịp: một nhát, và cả chuỗi bấm liên tục vào chỗ trống")
	var chains: Dictionary[StringName, int] = {}
	for id: StringName in WEAPONS:
		await _hold(WEAPONS[id])
		await reset_player(Vector3.ZERO, Vector3.BACK)
		var single := await _measure(false)
		await reset_player(Vector3.ZERO, Vector3.BACK)
		var chain := await _measure(true)
		chains[id] = chain[0]
		check(near(single[0], player.combo[0].total_f(), 2), "%s: một nhát %d khung (bảng %d)" % [id, single[0], player.combo[0].total_f()])
		var wanted := player.combo[0].combo_from_f + player.combo[1].combo_from_f + player.combo[2].total_f()
		check(chain[1] == 3 and near(chain[0], wanted, 4), "%s: nối %d đòn, %d khung (bảng %d)" % [id, chain[1], chain[0], wanted])
	check(chains[&"dai_dao"] > chains[&"kiem"] * 1.4, "đại đao chậm hơn kiếm %.2f lần" % (float(chains[&"dai_dao"]) / chains[&"kiem"]))
	check(chains[&"con"] < chains[&"kiem"] * 1.2, "côn nhanh gần bằng kiếm: %.2f lần" % (float(chains[&"con"]) / chains[&"kiem"]))


func _check_strikes() -> void:
	print("Ba đòn vào một bia: hệ số đòn, Thế, đẩy lùi")
	for id: StringName in WEAPONS:
		await _hold(WEAPONS[id])
		var target := await _target(ELITE, Vector3(0, 0, 1.5))
		target.health.setup(100000.0)
		target.poise.setup(100000.0, 1.0)
		var hits := _hits_on(target)
		await _measure(true)
		check(hits.size() == 3, "%s: trúng %d đòn" % [id, hits.size()])
		for i: int in mini(hits.size(), 3):
			var attack := player.combo[i]
			var amount := DamageCalculator.after_defense(player.attack_power() * attack.motion_value, target.data.defense)
			check(hits[i].attack == attack and near(hits[i].amount, amount, 0.5) and hits[i].poise_damage == attack.poise_damage, "%s: %.0f máu, Thế %.0f" % [attack.id, hits[i].amount, hits[i].poise_damage])
		await clear_enemies()


func _check_round_sweep() -> void:
	print("Côn đòn 3 quét tròn: trúng cả kẻ sau lưng; đại đao đòn 1 rộng nhưng không tới sau lưng")
	await _hold(WEAPONS[&"con"])
	for case: Array in [[&"con", 1], [&"dai_dao", 0]]:
		await _hold(WEAPONS[case[0]])
		var behind := await _target(ELITE, Vector3(0, 0, -1.8))
		behind.health.setup(100000.0)
		behind.poise.setup(100000.0, 1.0)
		var hits := _hits_on(behind)
		player.facing = Vector3.BACK
		player.targeting.release()
		move_mouse(Vector2(10, 10))
		for attack: AttackData in player.combo:
			player.facing = Vector3.BACK
			player.start_attack(attack, 0.0)
			for i: int in attack.total_f():
				await physics_frame
			player.end_attack()
		check(hits.size() == case[1], "%s: kẻ sau lưng trúng %d lần" % [case[0], hits.size()])
		await clear_enemies()


func _check_charge() -> void:
	print("Tụ lực: động tác riêng, thả ra đúng đòn, Thế theo mức tụ")
	for id: StringName in WEAPONS:
		await _hold(WEAPONS[id])
		var target := await _target(ELITE, Vector3(0, 0, 1.8))
		target.health.setup(100000.0)
		target.poise.setup(100000.0, 1.0)
		var hits := _hits_on(target)
		var stamina := player.stamina.current
		send(&"attack", true, "pad")
		await wait_state(["Charge"], 90)
		await ticks(12)
		check(player.action.current_animation == player.loadout.moveset.charge_animation, "%s: tụ lực bằng %s" % [id, player.action.current_animation])
		await ticks(90)
		send(&"attack", false, "pad")
		await wait_state(["Attack"], 10)
		check(near(stamina - player.stamina.current, player.charged_attack.stamina_cost, 0.01), "%s: tốn %.0f Thể Lực" % [id, stamina - player.stamina.current])
		await wait_state(["Idle"], 120)
		check(hits.size() == 1 and hits[0].attack == player.charged_attack and near(hits[0].poise_damage, player.charged_attack.poise_damage_max, 0.5), "%s: Thế %.0f khi tụ đầy" % [id, hits[0].poise_damage if not hits.is_empty() else 0.0])
		await clear_enemies()


func _check_counter() -> void:
	print("Phản kích, rồi nối vào đòn 2")
	for id: StringName in WEAPONS:
		await _hold(WEAPONS[id])
		var target := await _target(ELITE, Vector3(0, 0, 1.6))
		target.health.setup(100000.0)
		target.poise.setup(100000.0, 1.0)
		var hits := _hits_on(target)
		player.counter_left = 0.9
		await _measure(true)
		check(hits.size() == 3 and hits[0].is_counter and hits[0].attack == player.counter_attack and hits[1].attack == player.combo[1], "%s: %s" % [id, hits.map(func(hit: DamageInfo) -> String: return hit.attack.id)])
		await clear_enemies()


func _check_execution() -> void:
	print("Đoạt Mệnh")
	for id: StringName in [&"dai_dao", &"con"] as Array[StringName]:
		await _hold(WEAPONS[id])
		var target := await _target(ELITE, Vector3(0, 0, 1.5))
		unfreeze(target)
		target.health.setup(100000.0)
		var hits := _hits_on(target)
		target.poise.add(1000.0)
		target.machine.transition_to(&"Stagger", {"info": info(1.0, Vector3.BACK, 0.0)})
		await ticks(4)
		await tap(&"attack", 2, "pad")
		await wait_state(["Execution"], 10)
		check(state() == "Execution" and player.action.current_animation == player.execution_attack.animation, "%s: động tác %s" % [id, player.action.current_animation])
		await wait_state(["Idle"], 200)
		check(hits.size() == 1 and hits[0].attack == player.execution_attack, "%s: trúng một nhát Đoạt Mệnh" % id)
		await clear_enemies()


## Đánh từ lúc đứng yên tới lúc đứng yên lại: [số khung, số đòn]. chained: bấm liên tục cho hết chuỗi.
func _measure(chained: bool) -> Array[int]:
	var seen: Array[StringName] = []
	var frames := 0
	for i: int in 400:
		if i == 0 or (chained and i % 6 == 0 and seen.size() < 3):
			send(&"attack", true, "pad")
		elif i % 6 == 2:
			send(&"attack", false, "pad")
		await physics_frame
		if state() == "Attack":
			frames += 1
			var id: StringName = player.machine.current._attack.id
			if seen.is_empty() or seen[-1] != id:
				seen.append(id)
		elif not seen.is_empty():
			break
	send(&"attack", false, "pad")
	return [frames, seen.size()]


func _hold(id: StringName) -> void:
	var weapon := wear(&"weapon_1", id).data() as WeaponData
	for attribute: StringName in weapon.requirements:
		if GameState.attributes[attribute] < weapon.requirements[attribute]:
			GameState.set_attribute(attribute, weapon.requirements[attribute])
	await physics_frame


func _hits_on(enemy: EnemyBase) -> Array[DamageInfo]:
	var hits: Array[DamageInfo] = []
	enemy.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void: hits.append(hit))
	return hits


## Bia đứng yên.
func _target(scene: PackedScene, at: Vector3) -> EnemyBase:
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var enemy := await spawn_enemy(scene, at, Vector3.FORWARD)
	freeze(enemy)
	return enemy
