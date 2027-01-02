extends "kit.gd"
## Sáu hiệu ứng trạng thái (S13-07; docs/dac-ta/chien-dau.md, mục 16): đòn hệ nào thì dồn thanh tích hệ đó, đầy
## thì phát tác; tác dụng lên quái thường, tinh anh và người chơi; cạn thanh, kháng, hệ khắc, chỗ hiện trên màn
## hình. Trận boss thì ở test_status_boss. Chạy thêm --fixed-fps 60.

const THUY_TAC := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")
const ELITE := preload("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn")
const SLASH := preload("res://data/attacks/atk_thuy_tac_chem.tres")
const STEP := 1.0 / 60.0

const ARMOR_BREAK := &"sta_pha_giap"
const POISON := &"sta_trung_doc"
const CHILL := &"sta_han_bang"
const BURN := &"sta_thieu_dot"
const QUAKE := &"sta_chan_dong"
const BLEED := &"sta_chay_mau"
## Phú Linh → hiệu ứng mà kiếm dồn.
const AFFINITIES: Dictionary[StringName, StringName] = {
	&"aff_kim": ARMOR_BREAK, &"aff_moc": POISON, &"aff_thuy": CHILL,
	&"aff_hoa": BURN, &"aff_tho": QUAKE, &"aff_huyet": BLEED,
}


func run() -> void:
	await _check_console()
	arena.get_node("Training").free()
	await _check_strikes()
	_check_own_element()
	await _check_drains()
	await _check_armor_break()
	await _check_chill()
	await _check_quake()
	await _check_bleed()
	await _check_thresholds()
	await _check_decay()
	await _check_resist()
	await _check_player_hit()
	await _check_player_effects()
	await _check_player_survives()
	await _check_frozen()
	await _check_shown()
	await _check_arts()
	_check_texts()


func _check_console() -> void:
	print("Lệnh console status: đang khóa bù nhìn thì lên bù nhìn, không lên mình")
	var target := dummy("BuNhinRom")
	await reset_player(target.global_position + Vector3(0, 0, 2.5), Vector3.FORWARD)
	await tap(&"lock_on", 2)
	await ticks(2)
	press_key(KEY_QUOTELEFT)
	await ticks(2)
	var console: DebugConsole = null
	for node: Node in arena.find_children("*", "DebugConsole", true, false):
		console = node
	var answer := console.execute("status thieu_dot")
	press_key(KEY_QUOTELEFT)
	await ticks(2)
	check(player.targeting.target == target.get_node("%Hurtbox") and answer.contains(target.data.name)
			and (target.get_node("%Statuses") as StatusEffectComponent).is_active(BURN)
			and player.statuses.gauges().is_empty(), "%s" % answer)


func _check_strikes() -> void:
	print("Kiếm mang hệ nào thì dồn hiệu ứng hệ đó, quái thường ba nhát là phát tác")
	var sword := await _hold(&"wpn_thanh_phong_kiem")
	for affinity: StringName in AFFINITIES:
		GameState.set_affinity(sword.uid, affinity)
		var target := await _target(THUY_TAC, Vector3(0, 0, 1.7))
		target.hurtbox.weakness = &""
		var fired := _fired_on(target.statuses)
		var hits := _hits_on(target)
		await _swing(hits, 1)
		var id := AFFINITIES[affinity]
		var gauge := target.statuses.gauge_of(id)
		check(target.statuses.gauges().size() == 1 and gauge != null and near(gauge.part(), 20.0 / 60.0, 0.001),
				"%s: nhát đầu đầy một phần ba thanh %s" % [affinity, _status(id).name])
		await _swing(hits, 3)
		check(hits.size() == 3 and fired == ([id] as Array[StringName]), "nhát thứ ba thì phát tác: %s" % str(fired))
		await clear_enemies()
	for affinity: StringName in [&"aff_cuong", &"aff_thanh"]:
		GameState.set_affinity(sword.uid, affinity)
		var target := await _target(THUY_TAC, Vector3(0, 0, 1.7))
		var hits := _hits_on(target)
		await _swing(hits, 3)
		check(hits.size() == 3 and target.statuses.gauges().is_empty(), "%s: không dồn gì" % affinity)
		await clear_enemies()
	GameState.set_affinity(sword.uid, &"")


func _check_own_element() -> void:
	print("Đòn có hệ riêng thì hệ số sát thương tính theo hệ đó, không theo hệ của vũ khí")
	var slash := player.loadout.moveset.combo[0].duplicate() as AttackData
	player.stats.set_modifiers(&"thu", [
			StatModifier.create(&"physical_damage_mult", 1.0, StatModifier.Kind.PERCENT)] as Array[StatModifier])
	player.start_attack(slash, 0.0)
	var plain := player._hitbox.bonus.damage_mult
	slash.element = &"hoa"
	player.start_attack(slash, 0.0)
	check(player._hitbox.element == &"hoa" and near(plain, player._hitbox.bonus.damage_mult * 2.0, 0.001),
			"vật lý + 100%%: nhát vật lý × %.2f, nhát hệ Hỏa × %.2f" % [plain, player._hitbox.bonus.damage_mult])
	player.end_attack()
	player.stats.remove_modifiers(&"thu")


func _check_drains() -> void:
	print("Trúng độc, thiêu đốt: mất máu từng nhịp nửa giây, không làm khựng, giết được")
	for id: StringName in [POISON, BURN]:
		for scene: PackedScene in [THUY_TAC, ELITE]:
			var target := await _target(scene, Vector3(0, 0, 3))
			var status := _status(id)
			var steps: Array[float] = []
			target.health.damaged.connect(func(loss: DamageInfo) -> void: steps.append(loss.amount))
			target.statuses.trigger(status)
			check(target.statuses.is_active(id) and steps.is_empty(), "%s vừa phát tác thì chưa mất gì" % status.name)
			await game_time(status.duration + 0.1)
			var part: float = status.health_loss[target.data.role]
			var lost := target.health.max_health - target.health.current
			check(near(lost, target.health.max_health * part, 0.5) and steps.size() == int(status.duration * 2.0),
					"%s lên %s: mất %.0f%% trong %.0f giây, %d nhịp" % [
					status.name, target.data.name, lost / target.health.max_health * 100.0, status.duration, steps.size()])
			check(target.machine.current.name == &"Idle" and not target.statuses.is_active(id)
					and target.poise.current == 0.0, "không khựng, không đầy Thế, hết giờ thì thôi")
			await clear_enemies()
	var victim := await _target(THUY_TAC, Vector3(0, 0, 3))
	victim.health.current = 1.0
	victim.statuses.trigger(_status(BURN))
	victim.statuses.trigger(_status(POISON))
	await game_time(0.6)
	check(victim.health.is_dead() and victim.machine.current.name == &"Dead" and victim.statuses.gauges().is_empty(),
			"còn 1 máu thì chết cháy, hết mọi hiệu ứng")
	await clear_enemies()


func _check_armor_break() -> void:
	print("Phá giáp: phòng ngự còn một nửa trong 12 giây")
	var target := await _target(ELITE, Vector3(0, 0, 3))
	target.statuses.trigger(_status(ARMOR_BREAK))
	check(target.hurtbox.defense == target.data.defense * 0.5, "phòng ngự %.0f còn %.0f" % [target.data.defense, target.hurtbox.defense])
	await game_time(11.9)
	var late := target.hurtbox.defense
	await game_time(0.2)
	check(late == target.data.defense * 0.5 and target.hurtbox.defense == target.data.defense, "12 giây thì lành lại")
	target.statuses.trigger(_status(ARMOR_BREAK))
	target.restore()
	check(target.hurtbox.defense == target.data.defense and target.statuses.gauges().is_empty(), "quái về chỗ thì cũng lành")
	await clear_enemies()


func _check_chill() -> void:
	print("Hàn băng: đi, xoay và hồi chiêu chậm còn 70% trong 8 giây")
	await reset_player(Vector3(0, 0, 8))
	var target := await spawn_enemy(THUY_TAC, Vector3(0, 0, -7), Vector3.BACK)
	target.data.detect_range = 30.0
	target.notice(player)
	await wait_until(func() -> bool: return target.machine.current.name == &"Chase", 60)
	await game_time(0.6)
	var normal := _speed(target)
	target.statuses.trigger(_status(CHILL))
	await game_time(0.5)
	check(near(_speed(target), normal * 0.7, 0.05), "đang chạy %.2f m/giây còn %.2f" % [normal, _speed(target)])
	freeze(target)
	target._cooldowns[&"thu"] = 1.0
	await game_time(0.5)
	check(near(target._cooldowns[&"thu"], 0.65, 0.02), "nửa giây thì hồi chiêu được %.2f giây" % (1.0 - target._cooldowns[&"thu"]))
	var before := target.facing
	target.turn_toward(-before, STEP)
	check(near(before.angle_to(target.facing), target.turn_speed * 0.7 * STEP, 0.001), "xoay chậm còn 70%")
	await game_time(8.0)
	before = target.facing
	target.turn_toward(-before, STEP)
	check(target.statuses.speed_mult() == 1.0 and near(before.angle_to(target.facing), target.turn_speed * STEP, 0.001),
			"8 giây thì hết")
	await clear_enemies()


func _check_quake() -> void:
	print("Chấn động: quái thường choáng 1,2 giây; có Thế thì đầy thêm 30%, đủ thì Phá Thế luôn")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var target := await spawn_enemy(THUY_TAC, Vector3(0, 0, 3), Vector3.FORWARD)
	target.statuses.trigger(_status(QUAKE))
	var first := target.machine.current.name
	await game_time(0.6)
	# Trúng thêm một đòn thường không được làm nó tỉnh sớm
	target.hurtbox.receive(info(1.0, Vector3.BACK, 0.0))
	await game_time(0.5)
	var still := target.machine.current.name
	await game_time(0.25)
	check(first == &"Hurt" and still == &"Hurt" and target.machine.current.name != &"Hurt", "choáng đủ 1,2 giây dù trúng thêm đòn")
	check(target.statuses.gauges().is_empty() and target.health.current == target.health.max_health - 1.0, "xảy ra một lần, không mất máu")
	await clear_enemies()
	target = await spawn_enemy(THUY_TAC, Vector3(0, 0, 3), Vector3.FORWARD)
	var from := target.global_position
	var shove := info(1.0, Vector3.BACK, 1.5)
	shove.status = _status(QUAKE)
	shove.status_points = target.statuses.threshold_of(QUAKE)
	target.hurtbox.receive(shove)
	await game_time(0.5)
	var moved := target.global_position.distance_to(from)
	check(target.machine.current.name == &"Hurt" and near(moved, 1.5, 0.05), "đòn vừa làm nó choáng vẫn đẩy lùi đủ 1,5 m: %.2f" % moved)
	await clear_enemies()
	var elite := await _target(ELITE, Vector3(0, 0, 3))
	elite.statuses.trigger(_status(QUAKE))
	check(near(elite.poise.current, elite.data.poise * 0.3, 0.01) and elite.machine.current.name == &"Idle",
			"tinh anh: Thế %.0f/%.0f, không khựng" % [elite.poise.current, elite.poise.max_poise])
	elite.poise.add(elite.data.poise * 0.45)
	var blow := info(1.0)
	blow.status = _status(QUAKE)
	blow.status_points = elite.statuses.threshold_of(QUAKE)
	elite.hurtbox.receive(blow)
	check(elite.poise.is_broken() and elite.machine.current.name == &"Stagger" and blow.broke_poise,
			"Thế đã 75% mà dính chấn động thì Phá Thế")
	await clear_enemies()


func _check_bleed() -> void:
	print("Chảy máu: mất ngay một khoảng Khí Huyết")
	for scene: PackedScene in [THUY_TAC, ELITE]:
		var target := await _target(scene, Vector3(0, 0, 3))
		target.statuses.trigger(_status(BLEED))
		var part: float = _status(BLEED).health_loss[target.data.role]
		check(near(target.health.current, target.health.max_health * (1.0 - part), 0.5) and target.statuses.gauges().is_empty(),
				"%s: mất %.0f%%" % [target.data.name, part * 100.0])
		await clear_enemies()


func _check_thresholds() -> void:
	print("Ngưỡng theo vai; kẻ địch mỗi lần phát tác thì ngưỡng lần sau nhân 1,3, người chơi thì không")
	var target := await _target(THUY_TAC, Vector3(0, 0, 3))
	var elite := await _target(ELITE, Vector3(0, 0, 6))
	check(target.statuses.threshold_of(BLEED) == 60.0 and elite.statuses.threshold_of(BLEED) == 120.0
			and player.statuses.threshold_of(BLEED) == 60.0, "quái thường 60, tinh anh 120, người chơi 60")
	var fired := _fired_on(elite.statuses)
	elite.statuses.add(_status(BLEED), 119.0)
	check(fired.is_empty(), "119 điểm: chưa")
	elite.statuses.add(_status(BLEED), 1.0)
	check(fired.size() == 1 and near(elite.statuses.threshold_of(BLEED), 156.0, 0.01), "120 điểm: phát tác, lần sau cần 156")
	elite.statuses.add(_status(BLEED), 155.0)
	elite.statuses.add(_status(BLEED), 1.1)
	check(fired.size() == 2 and near(elite.statuses.threshold_of(BLEED), 202.8, 0.01) and elite.statuses.threshold_of(BURN) == 120.0,
			"lần ba cần 202,8; hiệu ứng khác vẫn 120")
	elite.statuses.add(_status(BURN), 120.0)
	elite.statuses.add(_status(BURN), 50.0)
	check(elite.statuses.is_active(BURN) and elite.statuses.gauge_of(BURN).points == 0.0, "đang phát tác thì không tích thêm")
	elite.restore()
	check(elite.statuses.threshold_of(BLEED) == 120.0 and not elite.statuses.is_active(BURN), "về chỗ thì tính lại từ đầu")
	player.statuses.trigger(_status(BLEED))
	check(player.statuses.threshold_of(BLEED) == 60.0, "người chơi: luôn là 60")
	await clear_enemies()


func _check_decay() -> void:
	print("Ngừng trúng 3 giây thì thanh cạn dần, mỗi giây một phần mười")
	var target := await _target(ELITE, Vector3(0, 0, 3))
	target.statuses.add(_status(POISON), 60.0)
	await game_time(2.9)
	check(target.statuses.gauge_of(POISON).points == 60.0, "2,9 giây: còn nguyên")
	target.statuses.add(_status(POISON), 12.0)
	await game_time(2.9)
	check(target.statuses.gauge_of(POISON).points == 72.0, "trúng thêm thì đếm lại từ đầu")
	await game_time(3.1)
	check(near(target.statuses.gauge_of(POISON).points, 36.0, 0.5), "3 giây cạn: 72 còn %.1f" % target.statuses.gauge_of(POISON).points)
	await game_time(3.1)
	check(target.statuses.gauges().is_empty(), "cạn hết thì thanh biến mất")
	await clear_enemies()


func _check_resist() -> void:
	print("Kháng hệ, Căn Cốt làm chậm tích; đúng hệ khắc, Cơ Duyên làm nhanh")
	var target := await _target(ELITE, Vector3(0, 0, 1.7))
	var sword := await _hold(&"wpn_thanh_phong_kiem")
	GameState.set_affinity(sword.uid, &"aff_huyet")
	var hits := _hits_on(target)
	target.hurtbox.weakness = &""
	await _swing(hits, 1)
	target.hurtbox.weakness = &"huyet"
	await _swing_again(hits)
	target.hurtbox.weakness = &""
	target.hurtbox.resists = {&"huyet": 0.25}
	await _swing_again(hits)
	target.hurtbox.resists = {&"huyet": 2.0}
	await _swing_again(hits)
	check(near(hits[0].status_points, 20.0, 0.01) and near(hits[1].status_points, 25.0, 0.01),
			"chiêu 1 cộng %.0f điểm, đúng hệ khắc cộng %.0f" % [hits[0].status_points, hits[1].status_points])
	check(near(hits[2].status_points, 15.0, 0.01) and near(hits[3].status_points, 4.0, 0.01),
			"kháng 25%% còn %.0f, kháng hết cỡ vẫn còn %.0f" % [hits[2].status_points, hits[3].status_points])
	target.hurtbox.resists = {}
	var luck := GameState.attributes[&"co_duyen"]
	GameState.set_attribute(&"co_duyen", 30)
	await _swing_again(hits)
	check(near(hits[4].status_points, 24.0, 0.01), "Cơ Duyên 30: chảy máu cộng %.0f" % hits[4].status_points)
	GameState.set_attribute(&"co_duyen", 90)
	check(near(player.stats.value(&"status_build_huyet"), 1.5, 0.001) and near(player.stats.value(&"status_build_moc"), 1.5, 0.001)
			and player.stats.value(&"status_build_hoa") == 1.0, "nhiều nhất × 1,5, chỉ với chảy máu và trúng độc")
	GameState.set_attribute(&"co_duyen", luck)
	GameState.set_affinity(sword.uid, &"")
	await clear_enemies()
	var bone := GameState.attributes[&"can_cot"]
	GameState.set_attribute(&"can_cot", 30)
	await ticks(1)
	check(near(player.hurtbox.status_resist(&"hoa"), 0.2, 0.001) and near(player.hurtbox.status_resist(&"moc"), 0.2, 0.001)
			and player.hurtbox.status_resist(&"thuy") == 0.0, "Căn Cốt 30: trúng độc, thiêu đốt tích chậm 20%")
	check(player.hurtbox.resists.get(&"hoa", 0.0) == 0.0, "mà sát thương hệ Hỏa thì không giảm")
	GameState.set_attribute(&"can_cot", 90)
	await ticks(1)
	check(near(player.hurtbox.status_resist(&"hoa"), 0.4, 0.001), "nhiều nhất 40%")
	GameState.set_attribute(&"can_cot", bone)
	await ticks(1)


func _check_player_hit() -> void:
	print("Quái đánh bằng đòn có hệ thì người chơi cũng bị dồn thanh, ba nhát là phát tác")
	var slash := SLASH.duplicate() as AttackData
	slash.element = &"hoa"
	# Căn Cốt khởi đầu đã giảm được chút ít
	var bone := GameState.attributes[&"can_cot"]
	GameState.set_attribute(&"can_cot", 10)
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var enemy := await spawn_enemy(THUY_TAC, Vector3(0, 0, 1.2), Vector3.FORWARD, [slash] as Array[AttackData])
	enemy.target = player
	enemy.last_seen = player.global_position
	var fired := _fired_on(player.statuses)
	var hits: Array[DamageInfo] = []
	var on_hit := func(hit: DamageInfo) -> void: hits.append(hit)
	player.hurtbox.hit_received.connect(on_hit)
	while hits.size() < 3:
		var count := hits.size()
		player.health.heal(1000.0)
		enemy.machine.transition_to(&"Attack", {"attack": slash})
		if not await wait_until(func() -> bool: return hits.size() > count, 200):
			break
	check(hits.size() == 3 and hits[0].element == &"hoa" and fired == ([BURN] as Array[StringName]), "trúng %d nhát hệ Hỏa: %s" % [hits.size(), str(fired)])
	player.hurtbox.hit_received.disconnect(on_hit)
	await clear_enemies()
	await wait_state(["Idle"], 60)
	var plain := info(1.0)
	player.hurtbox.receive(plain)
	check(player.statuses.gauges().size() == 1, "đòn vật lý thì không dồn gì")
	GameState.set_attribute(&"can_cot", bone)
	await wait_state(["Idle"], 60)


func _check_player_effects() -> void:
	print("Người chơi: mất máu theo độ khó, hở phòng ngự, chậm chân, hụt Thể Lực")
	for id: StringName in [BURN, POISON, BLEED]:
		await reset_player(Vector3.ZERO, Vector3.BACK)
		var status := _status(id)
		player.statuses.trigger(status)
		await game_time(status.duration + 0.1)
		var lost := player.health.max_health - player.health.current
		check(near(lost, player.health.max_health * status.health_loss[&"nguoi_choi"], 0.5) and state() == "Idle",
				"%s: mất %.0f%% trong %.0f giây, không khựng" % [status.name, lost / player.health.max_health * 100.0, status.duration])
	GameState.difficulty = &"nghich_thien"
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.statuses.trigger(_status(BLEED))
	check(near(player.health.current, player.health.max_health * (1.0 - 0.1 * 1.4), 0.5), "Nghịch Thiên: chảy máu mất %.0f%%" % (
			(1.0 - player.health.current / player.health.max_health) * 100.0))
	GameState.difficulty = &"tu_si"
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var defense := player.hurtbox.defense
	player.statuses.trigger(_status(ARMOR_BREAK))
	check(near(player.hurtbox.defense, defense * 0.5, 0.01), "phá giáp: phòng ngự %.0f còn %.0f" % [defense, player.hurtbox.defense])
	await game_time(12.1)
	check(near(player.hurtbox.defense, defense, 0.01), "12 giây thì lành")
	var speed := player.run_speed()
	var normal := await _run_distance()
	var regen := await _stamina_back()
	player.statuses.trigger(_status(CHILL))
	var slow := await _run_distance()
	var slow_regen := await _stamina_back()
	check(near(slow / normal, 0.7, 0.03), "hàn băng: chạy 1 giây được %.1f m thay vì %.1f" % [slow, normal])
	check(near(slow_regen / regen, 0.5, 0.05), "Thể Lực hồi %.0f thay vì %.0f" % [slow_regen, regen])
	await game_time(8.0)
	check(player.run_speed() == speed, "8 giây thì chạy lại như thường")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	defense = player.hurtbox.defense
	var rate := player.stamina.regen_mult
	player.stats.set_modifiers(&"thu", [
			StatModifier.create(&"defense", 0.2, StatModifier.Kind.PERCENT),
			StatModifier.create(&"stamina_regen_mult", 0.4, StatModifier.Kind.PERCENT)] as Array[StatModifier])
	var dressed := player.hurtbox.defense
	var quick := player.stamina.regen_mult
	player.statuses.trigger(_status(ARMOR_BREAK))
	player.statuses.trigger(_status(CHILL))
	check(dressed > defense and near(player.hurtbox.defense, dressed * 0.5, 0.01)
			and quick > rate and near(player.stamina.regen_mult, quick * 0.5, 0.001),
			"đồ cộng thêm phòng ngự, tốc độ hồi thì vẫn còn đúng một nửa: %.1f/%.1f, %.2f/%.2f" % [
			player.hurtbox.defense, dressed, player.stamina.regen_mult, quick])
	player.stats.remove_modifiers(&"thu")
	check(near(player.hurtbox.defense, defense * 0.5, 0.01), "cởi đồ lúc đang dính thì vẫn đang dính")
	player.revive()
	check(near(player.hurtbox.defense, defense, 0.01) and near(player.stamina.regen_mult, rate, 0.001), "hết hiệu ứng thì về như cũ")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.statuses.trigger(_status(QUAKE))
	check(near(player.stamina.current, player.stamina.max_stamina * 0.7, 0.01) and state() == "Idle",
			"chấn động: còn %.0f/%.0f Thể Lực" % [player.stamina.current, player.stamina.max_stamina])
	player.stamina.lose(1000.0)
	player.statuses.trigger(_status(QUAKE))
	check(player.stamina.current == 0.0, "hết Thể Lực thì thôi, không âm")


func _check_player_survives() -> void:
	print("Hiệu ứng không tự nó giết người chơi; nghỉ hay chết thì hết")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.health.current = 3.0
	player.statuses.trigger(_status(BLEED))
	player.statuses.trigger(_status(POISON))
	await game_time(2.0)
	check(player.health.current == 1.0 and state() == "Idle", "còn 1 máu, vẫn đứng")
	player.statuses.trigger(_status(ARMOR_BREAK))
	var broken := player.hurtbox.defense
	player.revive()
	check(player.statuses.gauges().is_empty() and player.hurtbox.defense > broken, "ngồi nghỉ thì hết mọi hiệu ứng")
	player.statuses.trigger(_status(ARMOR_BREAK))
	player.statuses.add(_status(BURN), 10.0)
	player.hurtbox.receive(info(100000.0))
	check(state() == "Dead" and player.statuses.gauges().is_empty() and player.hurtbox.defense > broken, "chết thì hết mọi hiệu ứng")
	player.respawn(Vector3.ZERO, Vector3.BACK)
	await ticks(2)


func _check_frozen() -> void:
	print("Đang bất tử thì hiệu ứng đứng yên")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.statuses.trigger(_status(POISON))
	player.statuses.add(_status(BURN), 30.0)
	player.hurtbox.invulnerable = true
	await game_time(4.0)
	check(player.health.current == player.health.max_health and player.statuses.gauge_of(POISON).time_left == 12.0
			and player.statuses.gauge_of(BURN).points == 30.0, "bất tử 4 giây: không mất máu, không trôi giờ")
	player.hurtbox.invulnerable = false
	player.hurtbox.iframes = true
	await game_time(1.1)
	player.hurtbox.iframes = false
	check(player.health.current < player.health.max_health, "hết bất tử thì chạy tiếp, đang lăn né cũng chạy")
	player.revive()


func _check_shown() -> void:
	print("Thanh tích hiện trên đầu kẻ địch và ở góc trái HUD")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var target := await _target(THUY_TAC, Vector3(0, 0, 3))
	var bars := target.get_node("EnemyBars") as EnemyBars
	var above := bars.get_node("%Gauges") as StatusGauges
	var box := bars.get_node("%Box") as Control
	check(not box.visible and not above.visible, "chưa dính gì thì không hiện")
	target.statuses.add(_status(BURN), 20.0)
	target.statuses.add(_status(CHILL), 20.0)
	await ticks(3)
	check(box.visible and above.is_visible_in_tree() and above.shown() == ([_status(BURN), _status(CHILL)] as Array[StatusData]),
			"hai thanh trên đầu kẻ địch")
	check(above.custom_minimum_size.x > above.custom_minimum_size.y * 3.0 and above.size.x >= above.custom_minimum_size.x,
			"xếp hàng ngang, vừa chỗ: %.0f × %.0f" % [above.custom_minimum_size.x, above.custom_minimum_size.y])
	var life := bars.get_node("%HealthBar") as Control
	var before := life.get_global_rect()
	target.statuses.add(_status(POISON), 20.0)
	await ticks(3)
	check(above.size.x > before.size.x and above.get_global_rect().end.y <= before.position.y
			and life.get_global_rect().is_equal_approx(before),
			"ba thanh rộng %.0f, nằm trên thanh máu; thanh máu vẫn rộng %.0f, không nhảy chỗ" % [above.size.x, life.size.x])
	target.statuses.clear()
	target.statuses.add(_status(BURN), 20.0)
	target.statuses.add(_status(CHILL), 20.0)
	target.statuses.trigger(_status(BLEED))
	await ticks(2)
	check(above.shown().has(_status(BLEED)), "chảy máu xảy ra rồi hết ngay, biểu tượng vẫn nảy lên cho thấy")
	await game_time(1.0)
	check(not above.shown().has(_status(BLEED)) and above.shown().size() == 2, "0,8 giây sau thì thôi")
	target.statuses.clear()
	await game_time(4.5)
	check(not box.visible, "hết thanh thì ẩn")
	await clear_enemies()
	var hud := _hud_gauges()
	check(hud != null and not hud.visible, "HUD: chưa dính gì thì không hiện")
	player.statuses.add(_status(POISON), 20.0)
	player.statuses.trigger(_status(CHILL))
	await ticks(3)
	check(hud.is_visible_in_tree() and hud.shown().size() == 2 and hud.custom_minimum_size.y > hud.icon_size * 2.0,
			"HUD: hai dòng, xếp từ trên xuống")
	player.statuses.clear()
	await game_time(1.0)
	check(not hud.visible, "hết thì ẩn")


func _check_arts() -> void:
	print("Huyết Ảnh dồn chảy máu, Kim Cang Quyền dồn chấn động, dù vũ khí không mang hệ")
	await _hold(&"wpn_song_doan_dao")
	var target := await _target(ELITE, Vector3(0, 0, 1.6))
	target.hurtbox.weakness = &""
	var hits := _hits_on(target)
	await _use_art()
	var gauge := target.statuses.gauge_of(BLEED)
	var points := 80.0 * player.stats.value(&"status_build_huyet")
	check(hits.size() == 4 and hits[0].element == &"vat_ly" and gauge != null and near(gauge.points, points, 0.5),
			"Huyết Ảnh: %d nhát, chảy máu %.0f/120" % [hits.size(), 0.0 if gauge == null else gauge.points])
	await clear_enemies()
	await _hold(&"wpn_thien_truong")
	var plain := await _target(THUY_TAC, Vector3(0, 0, 1.6))
	var fired := _fired_on(plain.statuses)
	await _use_art()
	check(fired == ([QUAKE] as Array[StringName]), "Kim Cang Quyền: một đòn đủ làm quái thường choáng")
	await clear_enemies()
	teach(&"spl_hoa_phu")
	target = await _target(ELITE, Vector3(0, 0, 5))
	target.hurtbox.weakness = &""
	hits = _hits_on(target)
	await tap(&"cast", 1, "pad")
	await wait_until(func() -> bool: return not hits.is_empty(), 120)
	check(hits.size() == 1 and near(hits[0].status_points, 20.0 * 1.3 * 1.5, 0.01) and hits[0].status == _status(BURN),
			"Hỏa Phù: thiêu đốt %.0f điểm" % (0.0 if hits.is_empty() else hits[0].status_points))
	await clear_enemies()


func _check_texts() -> void:
	print("Dữ liệu và chữ")
	for id: StringName in AFFINITIES.values():
		var status := _status(id)
		check(status.icon != null and status.sound != null and status.name != "" and status.description != ""
				and Database.status_of(status.element) == status, "%s: đủ tên, mô tả, biểu tượng, tiếng" % id)
	check(Database.status_of(&"vat_ly") == null and Database.status_of(&"thanh") == null, "vật lý và Thánh không có hiệu ứng")


func _status(id: StringName) -> StatusData:
	return Database.get_data(id) as StatusData


func _speed(enemy: EnemyBase) -> float:
	return Vector2(enemy.velocity.x, enemy.velocity.z).length()


## ID các hiệu ứng phát tác từ lúc này, theo thứ tự.
func _fired_on(statuses: StatusEffectComponent) -> Array[StringName]:
	var fired: Array[StringName] = []
	statuses.status_triggered.connect(func(status: StatusData) -> void: fired.append(status.id))
	return fired


func _hits_on(enemy: EnemyBase) -> Array[DamageInfo]:
	var hits: Array[DamageInfo] = []
	enemy.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void: hits.append(hit))
	return hits


## Cầm vũ khí này, cộng đủ thuộc tính nó đòi.
func _hold(id: StringName) -> ItemInstance:
	var item := wear(&"weapon_1", id)
	var weapon := item.data() as WeaponData
	for attribute: StringName in weapon.requirements:
		if GameState.attributes[attribute] < weapon.requirements[attribute]:
			GameState.set_attribute(attribute, weapon.requirements[attribute])
	await physics_frame
	return item


## Bia đứng yên trước mặt người chơi.
func _target(scene: PackedScene, at: Vector3) -> EnemyBase:
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var enemy := await spawn_enemy(scene, at, Vector3.BACK)
	freeze(enemy)
	return enemy


## Bấm đánh thường tới khi trúng đủ chừng này nhát tính từ đầu, rồi đợi thu đòn.
func _swing(hits: Array[DamageInfo], count: int) -> void:
	for i: int in 60:
		if hits.size() >= count:
			break
		await tap(&"attack", 2)
		await ticks(8)
	player.buffer.clear()
	await wait_state(["Idle"], 200)


## Thêm đúng một nhát chiêu 1.
func _swing_again(hits: Array[DamageInfo]) -> void:
	await _swing(hits, hits.size() + 1)


func _use_art() -> void:
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await tap(&"art", 1, "pad")
	await wait_state(["Art"], 10)
	await wait_state(["Idle"], 200)


## Chạy 1 giây trên bãi trống được bao xa.
func _run_distance() -> float:
	player.global_position = Vector3(-4, 0, 0)
	hold_move(Vector2(1, 0))
	await game_time(0.3)
	var from := player.global_position
	await game_time(1.0)
	var distance := player.global_position.distance_to(from)
	hold_move(Vector2.ZERO)
	await wait_state(["Idle"], 60)
	return distance


## Tiêu hết Thể Lực rồi đợi: sau 1 giây kể từ lúc bắt đầu hồi thì được bao nhiêu.
func _stamina_back() -> float:
	player.stamina.lose(1000.0)
	await game_time(player.balance.stamina_regen_delay + 1.0)
	return player.stamina.current


func _hud_gauges() -> StatusGauges:
	for node: Node in arena.find_children("*", "StatusGauges", true, false):
		if (node as StatusGauges).stacked:
			return node
	return null
