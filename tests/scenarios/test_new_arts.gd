extends "kit.gd"
## Sáu Bí Kỹ của S12B: Nghịch Triều Kiếm, Xuất Phong, Liệt Địa Trảm, Quyển Lãng Đao, Lạc Nham Côn, Bát Phương
## Côn (S12B-04; docs/dac-ta/cong-phap.md, mục 3). Chạy thêm --fixed-fps 60.

const THUY_TAC := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")
const ELITE := preload("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn")
const ARROW := preload("res://combat/arrow.tscn")
const SHOT := preload("res://data/attacks/atk_chap_phap_ban.tres")
const SLASH := preload("res://data/attacks/atk_thuy_tac_chem.tres")
## Bí Kỹ → vũ khí để thử.
const ARTS: Dictionary[StringName, StringName] = {
	&"art_nghich_trieu_kiem": &"wpn_thanh_phong_kiem", &"art_xuat_phong": &"wpn_thanh_phong_kiem",
	&"art_liet_dia_tram": &"wpn_khai_son_dao", &"art_quyen_lang_dao": &"wpn_khai_son_dao",
	&"art_lac_nham_con": &"wpn_hoang_tho_con", &"art_bat_phuong_con": &"wpn_hoang_tho_con",
}


func run() -> void:
	arena.get_node("Training").free()
	await _check_every_art()
	await _check_parry()
	await _check_parry_limits()
	await _check_sword_qi()
	await _check_crack()
	await _check_whirl()
	await _check_leap()
	await _check_spin_guard()


func _check_every_art() -> void:
	print("Tốn đúng Linh Lực, thiếu thì không ra, né hủy được")
	for id: StringName in ARTS:
		var art := await _equip(id)
		await reset_player(Vector3.ZERO, Vector3.BACK)
		var full := player.mana.current
		await tap(&"art", 1, "pad")
		await wait_state(["Art"], 10)
		var spent := full - player.mana.current
		while state() == "Art" and player.action.frame() < art.attack.cancel_from_f:
			await physics_frame
		await tap(&"dodge", 1)
		await ticks(2)
		check(spent == art.mana_cost and state() == "Dodge", "%s: tốn %d, né hủy từ khung %d" % [art.name, spent, art.attack.cancel_from_f])
		await reset_player(Vector3.ZERO, Vector3.BACK)
		player.mana.current = art.mana_cost - 1.0
		await tap(&"art", 1, "pad")
		await ticks(4)
		check(state() == "Idle" and player.mana.current >= art.mana_cost - 1.0, "%s: thiếu 1 Linh Lực thì không ra" % art.name)


func _check_parry() -> void:
	print("Nghịch Triều Kiếm: đỡ rồi chém trả")
	await _equip(&"art_nghich_trieu_kiem")
	var target := await _target(ELITE, Vector3(0, 0, -1.8))
	var hits := _hits_on(target)
	await _enter_art(Vector3.BACK)
	await _reach(10)
	var full := player.health.current
	check(player.hurtbox.receive(_blow(Vector3.BACK)), "đòn từ sau lưng chạm vào thế đỡ")
	check(player.health.current == full and state() == "Art", "không mất máu, không choáng")
	check(not player.hurtbox.receive(_blow(Vector3.RIGHT)), "đòn thứ hai trong lúc chém trả: không trúng")
	await wait_until(func() -> bool: return not hits.is_empty())
	check(player.facing.is_equal_approx(Vector3.FORWARD), "quay về phía kẻ đánh")
	check(hits.size() == 1 and near(hits[0].amount, DamageCalculator.after_defense(player.attack_power() * 2.2, target.data.defense), 0.01) and hits[0].poise_damage == 55.0, "chém trả hệ số 2,2, Thế 55")
	await wait_state(["Idle"])
	check(state() == "Idle" and not player.hurtbox.parrying and not player.hurtbox.iframes, "xong thì về đứng yên, nhận đòn như thường")
	await clear_enemies()
	# Đòn thật của quái
	var bandit := await _target(THUY_TAC, Vector3(0, 0, 1.3), Vector3.FORWARD)
	unfreeze(bandit)
	bandit.target = player
	bandit.last_seen = player.global_position
	hits = _hits_on(bandit)
	bandit.machine.transition_to(&"Attack", {"attack": SLASH})
	await wait_until(func() -> bool: return bandit.action.frame() >= SLASH.startup_f - 10, 200)
	full = player.health.current
	await tap(&"art", 1, "pad")
	await wait_until(func() -> bool: return not hits.is_empty())
	check(hits.size() == 1 and player.health.current == full, "đỡ nhát chém của Thủy tặc, trả lại %.0f máu" % (hits[0].amount if hits.size() > 0 else 0.0))
	await wait_state(["Idle"])
	await clear_enemies()


func _check_parry_limits() -> void:
	print("Nghịch Triều Kiếm: lúc nào không đỡ được")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await _enter_art(Vector3.BACK)
	await _reach(2)
	var full := player.health.current
	player.hurtbox.receive(_blow(Vector3.BACK))
	check(player.health.current < full and state() == "Hurt", "khung 2, chưa vào thế: trúng đòn")
	await _enter_art(Vector3.BACK)
	await _reach(10)
	full = player.health.current
	var red := _blow(Vector3.BACK)
	red.red = true
	player.hurtbox.receive(red)
	check(player.health.current < full and state() == "Hurt", "đòn chớp đỏ: xuyên qua thế đỡ")
	await _enter_art(Vector3.BACK)
	await _reach(36)
	full = player.health.current
	player.hurtbox.receive(_blow(Vector3.BACK))
	check(player.health.current < full, "hết thế đỡ thì trúng đòn")
	await _enter_art(Vector3.BACK)
	var frames := await wait_state(["Idle"])
	check(near(frames, 48, 2), "không ai đánh: hết thế sau %d khung" % frames)
	await _enter_art(Vector3.BACK)
	await _reach(6)
	full = player.health.current
	var arrow := _shoot(Vector3(0, 0, 4), Vector3.FORWARD)
	await wait_until(func() -> bool: return not arrow.is_flying(), 40)
	check(not arrow.is_flying() and player.health.current == full and state() == "Art", "đỡ được tên, tên rơi mất")
	arrow.queue_free()
	await wait_state(["Idle"])


func _check_sword_qi() -> void:
	print("Xuất Phong: 8 giây, mỗi nhát thường một luồng kiếm khí")
	await _equip(&"art_xuat_phong")
	wear(&"weapon_2", &"wpn_khai_son_dao")
	var target := await _target(ELITE, Vector3(0, 0, 4.6))
	target.health.setup(100000.0)
	var hits := _hits_on(target)
	await tap(&"attack", 2, "pad")
	await wait_state(["Idle"])
	check(hits.is_empty(), "chưa ra chiêu: kẻ ở 4,6 m không trúng gì")
	await _enter_art(Vector3.BACK)
	await wait_state(["Idle"])
	check(player.effects.has(EffectsComponent.SWORD_QI), "HUD có hiệu ứng Xuất Phong")
	# Vừa tiêu thì hai giây sau mới tự hồi
	player.mana.try_spend(1.0)
	var before := player.mana.current
	await _combo()
	await game_time(0.5)
	check(hits.size() == 3, "ba nhát combo: %d luồng trúng" % hits.size())
	check(hits.size() == 3 and hits.all(func(hit: DamageInfo) -> bool: return near(hit.amount, DamageCalculator.after_defense(player.attack_power() * 0.2, target.data.defense), 0.01) and hit.poise_damage == 0.0), "mỗi luồng hệ số 0,2, không tăng Thế")
	check(player.mana.current <= before + 0.01, "luồng trúng không hồi Linh Lực")
	hits.clear()
	await reset_player(Vector3.ZERO, Vector3.BACK)
	send(&"attack", true, "pad")
	await wait_state(["Charge"], 60)
	await ticks(20)
	send(&"attack", false, "pad")
	await wait_state(["Idle"])
	await game_time(0.3)
	check(hits.size() == 1, "đòn tụ lực: %d luồng" % hits.size())
	target.global_position.z = 7.5
	hits.clear()
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await tap(&"attack", 2, "pad")
	await game_time(0.8)
	check(hits.is_empty(), "kẻ ở 7,5 m thì không tới")
	GameState.swap_weapon()
	await ticks(2)
	check(not player.effects.has(EffectsComponent.SWORD_QI), "đổi vũ khí thì hết")
	GameState.swap_weapon()
	await ticks(2)
	check(not player.effects.has(EffectsComponent.SWORD_QI), "đổi lại cũng không có lại")
	await _enter_art(Vector3.BACK)
	await wait_state(["Idle"])
	await game_time(7.2)
	var late := player.effects.has(EffectsComponent.SWORD_QI)
	await game_time(0.8)
	check(late and not player.effects.has(EffectsComponent.SWORD_QI), "hết sau 8 giây")
	await clear_enemies()


func _check_crack() -> void:
	print("Liệt Địa Trảm: vết nứt chạy 7 m, xuyên mọi kẻ")
	await _equip(&"art_liet_dia_tram")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var counts: Array[int] = [0, 0, 0, 0, 0]
	var places: Array[Vector3] = [Vector3(0, 0, 1.2), Vector3(0.3, 0, 4), Vector3(0, 0, 6.8), Vector3(0, 0, 9), Vector3(1.7, 0, 4)]
	var poise := [0.0]
	for i: int in places.size():
		var enemy := await spawn_enemy(ELITE, places[i], Vector3.FORWARD)
		freeze(enemy)
		enemy.health.setup(100000.0)
		enemy.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void:
			counts[i] += 1
			poise[0] = hit.poise_damage)
	await _enter_art(Vector3.BACK)
	await wait_state(["Idle"])
	await game_time(0.5)
	check(counts == ([1, 1, 1, 0, 0] as Array[int]), "trúng ba kẻ trên đường, mỗi kẻ một lần; kẻ ở 9 m và kẻ lệch 1,7 m thì không: %s" % str(counts))
	check(poise[0] == 40.0, "Thế 40")
	await clear_enemies()
	# Trụ đá ở x −6,5, z 6 đến 7
	await reset_player(Vector3(-6.5, 0, 2.5), Vector3.BACK)
	await tap(&"art", 1, "pad")
	var crack: Array[Projectile] = []
	await wait_until(func() -> bool:
		crack.assign(_flying())
		return not crack.is_empty())
	var streak := crack[0].get_node("%Streak") as Node3D
	check(near(streak.global_position.y, 0.0, 0.05), "vết nứt nằm sát đất: cao %.2f m" % streak.global_position.y)
	await wait_until(func() -> bool: return not crack[0].is_flying(), 60)
	check(crack[0].global_position.z < 6.2, "gặp trụ đá thì dừng ở z %.1f" % crack[0].global_position.z)
	await wait_state(["Idle"])


func _check_whirl() -> void:
	print("Quyển Lãng Đao: bốn vòng, vừa quay vừa đi, trụ vững")
	await _equip(&"art_quyen_lang_dao")
	var target := await _target(ELITE, Vector3(0, 0, 1.8))
	target.health.setup(100000.0)
	var behind := await spawn_enemy(ELITE, Vector3(0, 0, -1.8))
	freeze(behind)
	behind.health.setup(100000.0)
	var hits := _hits_on(target)
	var hits_behind := _hits_on(behind)
	await _enter_art(Vector3.BACK)
	await wait_state(["Idle"])
	check(hits.size() == 4 and hits_behind.size() == 4, "trước mặt %d nhát, sau lưng %d nhát" % [hits.size(), hits_behind.size()])
	check(hits[0].poise_damage == 12.0 and near(hits[0].amount, DamageCalculator.after_defense(player.attack_power() * 0.55, target.data.defense), 0.01), "mỗi nhát hệ số 0,55, Thế 12")
	await clear_enemies()
	await _enter_art(Vector3.BACK)
	hold_move(Vector2(1, 0))
	await wait_state(["Idle", "Move"])
	hold_move(Vector2.ZERO)
	var gone := Vector2(player.global_position.x, player.global_position.z).length()
	check(near(gone, player.balance.move_speed * 0.5 * 1.2, 0.5), "giữ hướng thì vừa quay vừa đi %.1f m" % gone)
	await _enter_art(Vector3.BACK)
	await _reach(30)
	var full := player.health.current
	player.hurtbox.receive(_blow(Vector3.BACK))
	await ticks(2)
	check(player.health.current < full and state() == "Art", "trúng đòn giữa chừng: mất máu, không choáng")
	await _reach(86)
	player.hurtbox.receive(_blow(Vector3.BACK))
	check(state() == "Hurt" and not player.steady, "quay xong thì lại choáng như thường")


func _check_leap() -> void:
	print("Lạc Nham Côn: nhảy tới rồi nện")
	await _equip(&"art_lac_nham_con")
	var target := await _target(ELITE, Vector3(0, 0, 4.5))
	target.health.setup(100000.0)
	var hits := _hits_on(target)
	await _enter_art(Vector3.BACK)
	var safe := 0
	while state() == "Art":
		safe += int(player.hurtbox.iframes)
		await physics_frame
	check(near(safe, 18, 1) and not player.hurtbox.iframes, "trên không %d khung không trúng đòn" % safe)
	check(near(player.global_position.z, 4.5 - 0.9, 0.35), "rơi cách mục tiêu %.1f m" % (4.5 - player.global_position.z))
	check(hits.size() == 1 and hits[0].poise_damage == 50.0 and near(hits[0].amount, DamageCalculator.after_defense(player.attack_power() * 1.5, target.data.defense), 0.01), "nện trúng, hệ số 1,5, Thế 50")
	await clear_enemies()
	await _enter_art(Vector3.BACK)
	await wait_state(["Idle"])
	check(near(player.global_position.z, 4.0, 0.2), "không có ai: nhảy %.1f m" % player.global_position.z)
	# Kẻ đứng sát giữa đường thì bay qua đầu
	target = await _target(ELITE, Vector3(0.3, 0, 1.2))
	await _enter_art(Vector3.BACK)
	await wait_state(["Idle"])
	check(player.global_position.z < 1.0, "mục tiêu sát bên: chỉ nhảy %.1f m" % player.global_position.z)
	await clear_enemies()


func _check_spin_guard() -> void:
	print("Bát Phương Côn: năm nhát, gạt tên trước mặt")
	await _equip(&"art_bat_phuong_con")
	var target := await _target(ELITE, Vector3(0, 0, 1.6))
	target.health.setup(100000.0)
	var hits := _hits_on(target)
	await _enter_art(Vector3.BACK)
	await wait_state(["Idle"])
	check(hits.size() == 5 and hits[0].poise_damage == 8.0 and hits[0].knockback == 0.8, "%d nhát, Thế 8, đẩy lùi 0,8 m" % hits.size())
	await clear_enemies()
	await _enter_art(Vector3.BACK)
	await _reach(14)
	var full := player.health.current
	var arrow := _shoot(Vector3(0.5, 0, 6), Vector3.FORWARD)
	await wait_until(func() -> bool: return not arrow.is_flying(), 50)
	check(not arrow.is_flying() and arrow.global_position.z > 0.5 and player.health.current == full, "tên từ trước bị gạt ở cách %.1f m" % arrow.global_position.z)
	arrow.queue_free()
	arrow = _shoot(Vector3(0, 0, -5), Vector3.BACK)
	await wait_until(func() -> bool: return not arrow.is_flying(), 50)
	check(player.health.current < full, "tên từ sau lưng vẫn trúng")
	arrow.queue_free()
	await wait_state(["Idle"])


## Cầm đúng vũ khí, chỉ lắp Bí Kỹ này.
func _equip(id: StringName) -> SkillData:
	var item := wear(&"weapon_1", ARTS[id])
	var weapon := item.data() as WeaponData
	for attribute: StringName in weapon.requirements:
		if GameState.attributes[attribute] < weapon.requirements[attribute]:
			GameState.set_attribute(attribute, weapon.requirements[attribute])
	GameState.give_item(id)
	GameState.set_art(item.uid, id, 0)
	GameState.set_art(item.uid, &"", 1)
	await ticks(2)
	check(player.art != null and player.art.id == id and player.loadout.art_2 == null, "lắp %s" % id)
	return player.art


func _enter_art(facing: Vector3) -> void:
	await reset_player(Vector3.ZERO, facing)
	await tap(&"art", 1, "pad")
	await wait_state(["Art"], 10)


## Đợi chiêu chạy tới khung này.
func _reach(frame: int) -> void:
	while state() == "Art" and player.action.frame() < frame:
		await physics_frame


func _combo() -> void:
	for i: int in 200:
		if i % 6 == 0 and player.action.current_animation != player.combo[-1].animation:
			send(&"attack", true, "pad")
		elif i % 6 == 2:
			send(&"attack", false, "pad")
		await physics_frame
		if i > 10 and state() == "Idle":
			return


## Một đòn đánh vào người chơi theo hướng này.
func _blow(direction: Vector3) -> DamageInfo:
	var blow := info(20.0, direction)
	blow.position = player.hurtbox.global_position
	return blow


## Mũi tên bắn tới từ điểm này.
func _shoot(from: Vector3, direction: Vector3) -> Projectile:
	var arrow := ARROW.instantiate() as Projectile
	arena.add_child(arrow)
	arrow.launch(SHOT, 60.0, arena, from + Vector3.UP * 1.2, direction)
	return arrow


## Đạn của người chơi đang bay.
func _flying() -> Array[Projectile]:
	var result: Array[Projectile] = []
	for node: Node in get_tree().get_nodes_in_group(Projectile.GROUP):
		var projectile := node as Projectile
		if projectile.is_flying() and projectile.shooter() == player:
			result.append(projectile)
	return result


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
