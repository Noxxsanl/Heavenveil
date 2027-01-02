extends "kit.gd"
## Sáu loài của Hồi 1 và sáu tinh anh (S14-02 đến S14-07): từng chiêu có chớp báo đúng mốc, đánh trúng đúng lúc, đúng
## tầm; độc và hàn băng; Liên Hoàn, ba mũi tên xòe, vòng báo, vồ tới đúng chỗ, ma thú hồi máu; Thế và Đoạt Mệnh của
## tinh anh; trang Vạn Thú Lục và bảng rơi. Chạy thêm --fixed-fps 60.

const FOLDER := "res://actors/enemies/%s/%s.tscn"
const SPECIES: Array[String] = ["thuy_tac", "linh_chap_phap", "lau_lang", "doc_thiem", "thuy_mang", "thuy_quy"]
## Chớp báo phải sớm hơn lúc trúng chừng này khung: 0,15 giây, kịp bấm né.
const WARNING_F := 9
## Đòn nào cũng phải giơ tay ít nhất chừng này khung, 0,4 giây, mới tới lúc trúng.
const WINDUP_F := 24
const ACTIONS: Array[StringName] = [&"hurt", &"dead", &"stagger", &"executed"]

## Mốc ghi được trong một lần ra đòn, tính bằng khung của đòn.
var _flash_at := -1
var _hit_at := -1
var _lost := 0.0


func run() -> void:
	arena.get_node("Training").free()
	for id: String in SPECIES:
		for suffix: String in ["", "_tinh_anh"]:
			await _check_enemy(id, suffix)
	await _check_stagger()
	await _check_poison()
	await _check_chill()
	await _check_chain()
	await _check_fan()
	await _check_ring()
	await _check_pounce()
	await _check_heal()
	await _check_coil()
	_check_numbers()
	_check_pages()


func _scene(id: String, suffix := "") -> PackedScene:
	return load(FOLDER % [id, id + suffix]) as PackedScene


func _attack(id: String) -> AttackData:
	return Database.get_data(StringName(id)) as AttackData


## Mọi chiêu của một kẻ địch: animation dài đúng bảng, chớp đúng mốc, trúng người chơi trong khung hiệu lực.
func _check_enemy(id: String, suffix: String) -> void:
	var probe := await spawn_enemy(_scene(id, suffix), Vector3(0, 0, 20))
	print(probe.data.name)
	var actions := ACTIONS.filter(func(action: StringName) -> bool: return not probe.action.has_animation(action))
	check(actions.is_empty(), "đủ động tác trúng đòn, choáng, bị Đoạt Mệnh, chết %s" % str(actions))
	check((probe.data.role == &"tinh_anh") == (suffix != "") and probe.data.attacks.size() >= (3 if suffix != "" else 2), "%d chiêu" % probe.data.attacks.size())
	var attacks := probe.data.attacks.duplicate() as Array[AttackData]
	await clear_enemies()
	for attack: AttackData in attacks:
		await _check_attack(id, suffix, attack)


func _check_attack(id: String, suffix: String, attack: AttackData) -> void:
	# Đứng giữa quãng chiêu này hay dùng; đòn lao thì tới sát mới trúng
	var reach := clampf((attack.range_min + attack.range_max) * 0.5, 1.2, attack.range_max)
	var enemy := await spawn_enemy(_scene(id, suffix), Vector3(0, 0, 6), Vector3.FORWARD)
	freeze(enemy)
	await reset_player(Vector3(0, 0, 6.0 - reach), Vector3.BACK)
	enemy.target = player
	await _play(enemy, attack)
	var parts: Array[String] = []
	if absi(_flash_at - (attack.startup_f - attack.flash_before_f)) > 1:
		parts.append("chớp ở khung %d, cần %d" % [_flash_at, attack.startup_f - attack.flash_before_f])
	if attack.flash_before_f < WARNING_F:
		parts.append("chớp chỉ sớm %d khung" % attack.flash_before_f)
	if attack.startup_f < WINDUP_F:
		parts.append("giơ tay có %d khung" % attack.startup_f)
	var clip := enemy.action.get_animation(attack.animation)
	if not near(clip.length * 60.0, attack.total_f(), 1.5):
		parts.append("động tác dài %.0f khung, bảng %d" % [clip.length * 60.0, attack.total_f()])
	if _hit_at < attack.startup_f - 1:
		parts.append("trúng ở khung %d, cần từ %d" % [_hit_at, attack.startup_f])
	elif attack.projectile == null and _hit_at > attack.startup_f + attack.active_f + 1:
		parts.append("trúng muộn, khung %d" % _hit_at)
	check(parts.is_empty(), "%s: chớp khung %d, trúng khung %d, mất %.0f máu %s" % [attack.id, _flash_at, _hit_at, _lost, "; ".join(parts)])
	await clear_enemies()


## Bắt kẻ địch ra đúng chiêu này, ghi lúc chớp và lúc người chơi trúng.
func _play(enemy: EnemyBase, attack: AttackData) -> void:
	_flash_at = -1
	_hit_at = -1
	_lost = 0.0
	var clock := [0]
	var note := func(hit: DamageInfo) -> void:
		if _hit_at < 0:
			_hit_at = clock[0]
		_lost += hit.amount
	player.hurtbox.hit_received.connect(note)
	unfreeze(enemy)
	enemy.machine.transition_to(&"Attack", {"attack": attack})
	var limit := attack.total_f() + (60 if attack.projectile != null else 0)
	while clock[0] < limit:
		await physics_frame
		# Lúc khựng hình thì đồng hồ của đòn cũng đứng
		if Engine.time_scale >= 0.9:
			clock[0] += 1
		if _flash_at < 0 and enemy.telegraph.is_flashing():
			_flash_at = clock[0]
	player.hurtbox.hit_received.disconnect(note)
	if is_instance_valid(enemy):
		freeze(enemy)


## Tinh anh: Thế đầy thì choáng, nhấn Đánh thì Đoạt Mệnh, mỗi loài có động tác riêng, không kẹt.
func _check_stagger() -> void:
	print("Choáng và Đoạt Mệnh")
	for id: String in SPECIES:
		var elite := await spawn_enemy(_scene(id, "_tinh_anh"), Vector3(0, 0, 2), Vector3.FORWARD)
		await reset_player(Vector3(0, 0, 0.4), Vector3.BACK)
		player.hurtbox.iframes = true
		var blow := info(1.0)
		blow.poise_damage = elite.poise.max_poise
		elite.hurtbox.hit_received.emit(blow)
		await ticks(3)
		var stunned := elite.machine.current.name
		var clip := elite.action.assigned_animation
		var before := elite.health.current
		await tap(&"attack")
		await ticks(20)
		var executing := state() == "Execution" and elite.executed
		await wait_state(["Idle", "Move"])
		check(stunned == &"Stagger" and clip == &"stagger" and executing and elite.health.current < before, "%s: %s, động tác %s, Đoạt Mệnh mất %.0f máu" % [elite.data.name, stunned, clip, before - elite.health.current])
		await ticks(60)
		check(elite.machine.current.name in [&"Chase", &"Attack", &"Recover", &"Stagger"], "rồi đánh tiếp (%s)" % elite.machine.current.name)
		player.hurtbox.iframes = false
		await clear_enemies()
		await ticks(5)


func _check_poison() -> void:
	print("Nọc của Độc Thiềm dồn thanh Trúng độc")
	var toad := await spawn_enemy(_scene("doc_thiem"), Vector3(0, 0, 6), Vector3.FORWARD)
	freeze(toad)
	await reset_player(Vector3(0, 0, 0), Vector3.BACK)
	toad.target = player
	player.statuses.clear()
	await _play(toad, _attack("atk_doc_thiem_phun"))
	var gauge := player.statuses.gauge_of(&"sta_trung_doc")
	check(gauge != null and gauge.points > 10.0, "một bãi nọc dồn %.0f điểm" % (gauge.points if gauge != null else 0.0))
	var shots := 1
	while not player.statuses.is_active(&"sta_trung_doc") and shots < 8:
		player.health.heal(1000.0)
		await _play(toad, _attack("atk_doc_thiem_phun"))
		shots += 1
	check(player.statuses.is_active(&"sta_trung_doc") and shots >= 2 and shots <= 5, "trúng liền %d bãi thì phát độc" % shots)
	check(toad.hurtbox.resists.get(&"moc", 0.0) >= 0.5 or toad.data.resists.get(&"moc", 0.0) >= 0.5, "chính nó kháng Mộc")
	player.statuses.clear()
	await clear_enemies()


func _check_chill() -> void:
	print("Hơi lạnh của Thủy Mãng vảy đen")
	var serpent := await spawn_enemy(_scene("thuy_mang", "_tinh_anh"), Vector3(0, 0, 6), Vector3.FORWARD)
	freeze(serpent)
	await reset_player(Vector3(0, 0, 0), Vector3.BACK)
	serpent.target = player
	player.statuses.clear()
	var shots := 0
	while not player.statuses.is_active(&"sta_han_bang") and shots < 6:
		player.health.heal(1000.0)
		await _play(serpent, _attack("atk_thuy_mang_han_thuy"))
		shots += 1
	check(player.statuses.is_active(&"sta_han_bang") and shots >= 1 and shots <= 3, "trúng %d luồng thì hàn băng" % shots)
	player.statuses.clear()
	await clear_enemies()


## Chiêu hai nhát: nhát sau ra liền, có chớp báo riêng; né nhát đầu rồi đứng yên thì vẫn trúng nhát sau.
func _check_chain() -> void:
	print("Chiêu hai nhát")
	for row: Array in [["lau_lang", "atk_lau_lang_lien_vo", 4.0], ["thuy_tac", "atk_thuy_tac_lien_hoan", 2.0]]:
		var first := _attack(row[1])
		var second := first.chain_next
		var enemy := await spawn_enemy(_scene(row[0], "_tinh_anh"), Vector3(0, 0, 6), Vector3.FORWARD)
		freeze(enemy)
		var reach: float = row[2]
		await reset_player(Vector3(0, 0, 6.0 - reach), Vector3.BACK)
		enemy.target = player
		player.hurtbox.iframes = true
		var flashes := [0]
		var was := [false]
		var struck: Array[StringName] = []
		var note := func(hit: DamageInfo) -> void: struck.append(hit.attack.id)
		player.hurtbox.hit_received.connect(note)
		unfreeze(enemy)
		enemy.machine.transition_to(&"Attack", {"attack": first})
		for i: int in first.startup_f + first.active_f + second.startup_f + second.active_f + 20:
			await physics_frame
			if i == first.startup_f + first.active_f + 2:
				player.hurtbox.iframes = false
				player.counter_left = 0.0
			var on := enemy.telegraph.is_flashing()
			if on and not was[0]:
				flashes[0] += 1
			was[0] = on
		player.hurtbox.hit_received.disconnect(note)
		player.hurtbox.iframes = false
		check(flashes[0] == 2, "%s: chớp %d lần" % [first.id, flashes[0]])
		check(struck == ([second.id] as Array[StringName]), "bất tử qua nhát đầu, đứng yên thì trúng nhát hai: %s" % str(struck))
		await clear_enemies()


## Tam Liên Tiễn: mũi giữa nhắm người, hai mũi bên lệch đều; đứng yên chỉ trúng một mũi.
func _check_fan() -> void:
	print("Ba mũi xòe quạt")
	var attack := _attack("atk_chap_phap_tam_tien")
	var archer := await spawn_enemy(_scene("linh_chap_phap", "_tinh_anh"), Vector3(0, 0, 8), Vector3.FORWARD)
	freeze(archer)
	await reset_player(Vector3(0, 0, 0), Vector3.BACK)
	archer.target = player
	var struck := [0]
	var note := func(_hit: DamageInfo) -> void: struck[0] += 1
	player.hurtbox.hit_received.connect(note)
	unfreeze(archer)
	archer.machine.transition_to(&"Attack", {"attack": attack})
	await ticks(attack.startup_f + 8)
	var angles: Array[float] = []
	for shot: Node in archer.find_children("*", "Projectile", true, false):
		if (shot as Projectile).is_flying():
			var flown := (shot as Node3D).global_position - archer.global_position
			angles.append(snappedf(rad_to_deg(Vector3.FORWARD.signed_angle_to(Vector3(flown.x, 0, flown.z), Vector3.UP)), 0.1))
	angles.sort()
	check(angles.size() == 3 and near(angles[0], -18.0, 1.5) and near(angles[1], 0.0, 1.0) and near(angles[2], 18.0, 1.5), "ba mũi bay lệch %s độ" % str(angles))
	await ticks(50)
	check(struck[0] == 1, "đứng yên trúng %d mũi" % struck[0])
	# Áp sát thì cả ba mũi cùng chạm người, vẫn chỉ tính một
	struck[0] = 0
	freeze(archer)
	await reset_player(Vector3(0, 0, 7.0), Vector3.BACK)
	unfreeze(archer)
	archer.machine.transition_to(&"Attack", {"attack": attack})
	await ticks(attack.startup_f + 30)
	check(struck[0] == 1, "áp sát 1 m trúng %d mũi" % struck[0])
	player.hurtbox.hit_received.disconnect(note)
	await clear_enemies()


## Đòn đỏ quanh mình: có vòng báo đúng tầm, trúng cả kẻ đứng sau lưng, ra khỏi vòng thì thoát.
func _check_ring() -> void:
	print("Vòng báo trên đất")
	for row: Array in [["doc_thiem", "atk_doc_thiem_no_doc"], ["thuy_quy", "atk_thuy_quy_sao"]]:
		var attack := _attack(row[1])
		for spot: Array in [[Vector3(0, 0, 1.0), true, "sát sau lưng"], [Vector3(0, 0, -1.0), true, "sát trước mặt"], [Vector3(0, 0, -1.0 - attack.hit_range), false, "ngoài vòng 1 m"]]:
			var enemy := await spawn_enemy(_scene(row[0], "_tinh_anh"), Vector3(0, 0, 4), Vector3.FORWARD)
			freeze(enemy)
			var offset: Vector3 = spot[0]
			# Đủ xa để hai thân không chồng nhau
			await reset_player(Vector3(0, 0, 4) + offset * (1.4 if offset.length() < 2.0 else 1.0), Vector3.BACK)
			enemy.target = player
			unfreeze(enemy)
			enemy.machine.transition_to(&"Attack", {"attack": attack})
			var hurt := [false]
			var note := func(_hit: DamageInfo) -> void: hurt[0] = true
			player.hurtbox.hit_received.connect(note)
			await ticks(attack.startup_f - 10)
			var ring: WarningRing = null
			for node: Node in enemy.find_children("*", "WarningRing", true, false):
				ring = node
			var shown := ring != null and ring.visible and not ring.is_striking()
			var width := ring.get_aabb().size.x * 0.5 if ring != null else 0.0
			await ticks(30)
			check(shown and near(width, attack.hit_range, 0.05) and hurt[0] == spot[1], "%s, %s: vòng %.1f m, %s" % [attack.id, spot[2], width, "trúng" if hurt[0] else "không trúng"])
			await ticks(30)
			check(ring != null and not ring.visible, "đánh xong vòng tan")
			player.hurtbox.hit_received.disconnect(note)
			await clear_enemies()
		await _check_ring_place(row[0], attack)


## Đang chạy mà ra đòn thì vòng vẫn nằm đúng dưới chân nó lúc đánh; cạnh nước sâu thì vòng không dựng lên theo khối
## chặn đường.
func _check_ring_place(id: String, attack: AttackData) -> void:
	var block := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.0, 1.0, 2.0)
	shape.shape = box
	block.add_child(shape)
	block.position = Vector3(2.2, 0.5, 4.0)
	arena.add_child(block)
	await ticks(2)
	var enemy := await spawn_enemy(_scene(id, "_tinh_anh"), Vector3(0, 0, 4), Vector3.FORWARD)
	freeze(enemy)
	await reset_player(Vector3(0, 0, 0), Vector3.BACK)
	enemy.target = player
	unfreeze(enemy)
	enemy.velocity = Vector3.FORWARD * enemy.data.run_speed
	enemy.machine.transition_to(&"Attack", {"attack": attack})
	await ticks(attack.startup_f - 4)
	var ring := enemy.find_children("*", "WarningRing", true, false)[0] as WarningRing
	var apart := ring.global_position.distance_to(enemy.global_position)
	check(ring.visible and apart < 0.05, "%s lúc đang chạy: vòng lệch chỗ đánh %.2f m" % [attack.id, apart])
	check(ring.get_aabb().size.y < 0.3, "cạnh khối chặn nước: vòng nhô cao %.2f m" % ring.get_aabb().size.y)
	block.free()
	await clear_enemies()


## Đòn vồ: người chơi đứng ở hai đầu quãng dùng đòn thì đều tới nơi, không vọt qua người.
func _check_pounce() -> void:
	print("Vồ tới đúng chỗ")
	for row: Array in [["lau_lang", "atk_lau_lang_vo"], ["thuy_quy", "atk_thuy_quy_nhao"]]:
		var attack := _attack(row[1])
		for distance: float in [maxf(attack.range_min, 1.8), attack.range_max] as Array[float]:
			var enemy := await spawn_enemy(_scene(row[0]), Vector3(0, 0, 7), Vector3.FORWARD)
			freeze(enemy)
			await reset_player(Vector3(0, 0, 7.0 - distance), Vector3.BACK)
			enemy.target = player
			await _play(enemy, attack)
			check(_hit_at > 0 and enemy.global_position.z > player.global_position.z, "%s từ %.1f m: trúng, còn đứng trước mặt" % [attack.id, distance])
			await clear_enemies()
		# Né được mà vẫn đứng đó: lao tới sát người thì dừng, không chui qua
		var dodged := await spawn_enemy(_scene(row[0]), Vector3(0, 0, 7), Vector3.FORWARD)
		freeze(dodged)
		await reset_player(Vector3(0, 0, 4.4), Vector3.BACK)
		player.hurtbox.iframes = true
		dodged.target = player
		await _play(dodged, attack)
		player.hurtbox.iframes = false
		var gap := dodged.global_position.z - player.global_position.z
		check(_hit_at < 0 and gap > attack.lunge_stop - 0.1, "%s bị né: dừng cách người %.2f m" % [attack.id, gap])
		await clear_enemies()


## Ma thú đánh trúng thì hồi máu; trượt thì không; loài khác không hồi.
func _check_heal() -> void:
	print("Ma thú hút máu")
	for row: Array in [["thuy_quy", "atk_thuy_quy_cao", true], ["lau_lang", "atk_lau_lang_can", false]]:
		var attack := _attack(row[1])
		var enemy := await spawn_enemy(_scene(row[0]), Vector3(0, 0, 4), Vector3.FORWARD)
		freeze(enemy)
		await reset_player(Vector3(0, 0, 2.7), Vector3.BACK)
		enemy.target = player
		enemy.health.pay(enemy.health.max_health * 0.5)
		var before := enemy.health.current
		await _play(enemy, attack)
		var gained := (enemy.health.current - before) / enemy.health.max_health
		check(_hit_at > 0 and near(gained, enemy.balance.ma_thu_heal if row[2] else 0.0, 0.001), "%s trúng một nhát: hồi %.0f%%" % [enemy.data.name, gained * 100.0])
		# Người chơi đứng xa: đòn trượt
		before = enemy.health.current
		await reset_player(Vector3(0, 0, -6), Vector3.BACK)
		await _play(enemy, attack)
		check(_hit_at < 0 and is_equal_approx(enemy.health.current, before), "đánh trượt thì không hồi")
		# Đỡ bằng Nghịch Triều Kiếm: đòn chạm vào thế đỡ, không lấy được máu
		await reset_player(enemy.global_position + Vector3.FORWARD * 1.3, Vector3.BACK)
		var blocked := [0]
		var count := func(_hit: DamageInfo) -> void: blocked[0] += 1
		player.hurtbox.parried.connect(count)
		player.hurtbox.parrying = true
		await _play(enemy, attack)
		player.hurtbox.parrying = false
		player.hurtbox.parried.disconnect(count)
		check(blocked[0] == 1 and is_equal_approx(enemy.health.current, before), "bị đỡ thì không hồi")
		await clear_enemies()


## Chém vào khúc thân phía sau của Thủy Mãng cũng trúng, và chỉ tính một lần.
func _check_coil() -> void:
	print("Chém vào thân Thủy Mãng")
	var serpent := await spawn_enemy(_scene("thuy_mang"), Vector3(0, 0, 0), Vector3.FORWARD)
	serpent.data.detect_range = 0.1
	freeze(serpent)
	await ticks(20)
	var struck := [0]
	serpent.hurtbox.hit_received.connect(func(_hit: DamageInfo) -> void: struck[0] += 1)
	# Thân duỗi ra sau lưng nó, tức là về phía +Z
	await reset_player(Vector3(1.5, 0, 1.4), Vector3.LEFT)
	await tap(&"attack")
	await ticks(40)
	check(struck[0] == 1, "đứng cạnh thân, cách đầu 1,4 m, chém trúng %d lần" % struck[0])
	await clear_enemies()


## Số của tinh anh so với con thường (docs/dac-ta/ke-dich-va-boss.md, mục 4).
func _check_numbers() -> void:
	print("Số liệu")
	for id: String in SPECIES:
		var plain := Database.get_data(StringName("enm_" + id)) as EnemyData
		var elite := Database.get_data(StringName("enm_%s_tinh_anh" % id)) as EnemyData
		check(near(elite.health / plain.health, 2.5, 0.01) and near(elite.attack_power / plain.attack_power, 1.3, 0.01) and elite.poise >= 60.0 and plain.poise == 0.0,
				"%s: Khí Huyết ×%.1f, công ×%.1f, Thế %.0f" % [elite.name, elite.health / plain.health, elite.attack_power / plain.attack_power, elite.poise])
		var fresh := elite.attacks.filter(func(attack: AttackData) -> bool: return not plain.attacks.has(attack))
		check(fresh.size() == 1 and elite.attacks.size() == plain.attacks.size() + 1, "thêm một chiêu: %s" % fresh[0].id)


func _check_pages() -> void:
	print("Trang Vạn Thú Lục, bảng rơi")
	var icons: Dictionary[Texture2D, bool] = {}
	for id: String in SPECIES:
		for suffix: String in ["", "_tinh_anh"]:
			var data := Database.get_data(StringName("enm_" + id + suffix)) as EnemyData
			icons[data.icon] = true
			var table := Database.get_data(data.loot_table) as LootTableData
			check(data.icon != null and data.bestiary_text.length() > 40 and table != null and not table.entries.is_empty(),
					"%s: hình, lời, %d món rơi" % [data.name, table.entries.size() if table != null else 0])
	check(icons.size() == 12, "mười hai hình khác nhau")
