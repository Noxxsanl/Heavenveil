extends "kit.gd"
## Quái cận chiến (S4-04, S4-05, S4-06): phát hiện, báo tin, báo đòn rồi mới đánh, xoay và né, khựng, vé tấn
## công, về chỗ, chết và dựng lại. Chạy thêm --fixed-fps 60.

const THUY_TAC := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")
const SLASH := preload("res://data/attacks/atk_thuy_tac_chem.tres")
const STAB := preload("res://data/attacks/atk_thuy_tac_dam.tres")


func run() -> void:
	await _check_senses()
	await _check_far_away()
	await _check_alert()
	await _check_attack(SLASH, 1.6, 74.6)
	await _check_attack(STAB, 3.6, 103.0)
	await _check_lunge()
	await _check_sidestep()
	await _check_flinch()
	await _check_tickets()
	await _check_lost()
	await _check_leash()
	await _check_player_dead()
	await _check_death()
	await _check_post()


func _check_senses() -> void:
	print("Nhìn: trong 8 m, trong góc 120°, không bị vách che")
	var enemy := await _spawn(Vector3(0, 0, 1), Vector3.BACK)
	freeze(enemy)
	var cases: Array[Array] = [
		[Vector3(0, 0, 8.5), true, "trước mặt 7,5 m"],
		[Vector3(0, 0, 9.4), false, "trước mặt 8,4 m"],
		[Vector3(0, 0, 1) + Vector3.BACK.rotated(Vector3.UP, deg_to_rad(55)) * 5.0, true, "lệch 55°"],
		[Vector3(0, 0, 1) + Vector3.BACK.rotated(Vector3.UP, deg_to_rad(-65)) * 5.0, false, "lệch 65°"],
		[Vector3(0, 0, -1), false, "sau lưng 2 m"]]
	for case: Array in cases:
		await reset_player(case[0])
		check(enemy.can_see(player) == case[1], "%s: %s" % [case[2], "thấy" if case[1] else "không thấy"])
	check(enemy.can_see(player, true), "đang đánh nhau thì thấy cả phía sau")
	enemy.global_position = Vector3(-6.5, 0, 3)
	await reset_player(Vector3(-6.5, 0, 9.5))
	check(not enemy.can_see(player), "trụ đá 2 m che khuất")
	enemy.global_position = Vector3(6.5, 0, 3)
	await reset_player(Vector3(6.5, 0, 9.5))
	check(enemy.can_see(player), "nhìn qua được vách đá 1 m")
	await clear_enemies()


func _check_far_away() -> void:
	print("Xa người chơi thì tắt AI, kể cả khi ở xa ngay từ lúc vào cảnh")
	await reset_player(Vector3(-9.5, 0, 9.5))
	var enemy := THUY_TAC.instantiate() as EnemyBase
	enemy.balance = enemy.balance.duplicate() as BalanceConfig
	enemy.balance.enemy_active_range = 10.0
	enemy.patrol = [Vector3(-2, 0, 0), Vector3.ZERO] as Array[Vector3]
	enemy.position = Vector3(8, 0, -8)
	enemy.add_to_group(SPAWNED)
	arena.add_child(enemy)
	await game_time(3.5)
	check(not enemy.is_in_group(EnemyBase.ACTIVE_GROUP) and enemy.global_position.distance_to(enemy.home) < 0.01,
			"cách 25 m: không đi tuần, đã đi %.2f m" % enemy.global_position.distance_to(enemy.home))
	player.global_position = Vector3(8, 0, 1)
	await game_time(3.5)
	check(enemy.is_in_group(EnemyBase.ACTIVE_GROUP) and enemy.global_position.distance_to(enemy.home) > 1.0,
			"người chơi tới cách 9 m: đi tuần, đã đi %.2f m" % enemy.global_position.distance_to(enemy.home))
	player.global_position = Vector3(-9.5, 0, 9.5)
	await ticks(2)
	var stopped_at := enemy.global_position
	await game_time(1.0)
	check(not enemy.is_in_group(EnemyBase.ACTIVE_GROUP) and enemy.global_position.is_equal_approx(stopped_at), "đi xa lại: đứng im")
	enemy.hurtbox.receive(_blow(999.0))
	await ticks(2)
	check(not enemy.is_in_group(EnemyBase.ACTIVE_GROUP), "bị hạ khi đang ở xa: không tính là đang hoạt động")
	await game_time(2.7)
	check(not is_instance_valid(enemy), "và vẫn biến mất")


func _check_alert() -> void:
	print("Báo tin trong 6 m, nghe tiếng đánh nhau trong 4 m")
	await reset_player(Vector3(0, 0, 0))
	var first := await _spawn(Vector3(0, 0, 6), Vector3.BACK)
	var near_by := await _spawn(Vector3(4, 0, 8.5), Vector3.BACK)
	var far_away := await _spawn(Vector3(-6.5, 0, 9), Vector3.BACK)
	await ticks(20)
	check(first.target == null and near_by.target == null, "người chơi đứng sau lưng: chưa ai biết")
	first.notice(player)
	await ticks(2)
	check(near_by.target == player and near_by.machine.current.name == &"Chase", "con cách 4,7 m vào trận theo")
	check(far_away.target == null, "con cách 7,2 m thì không")
	await clear_enemies()
	var guard := await _spawn(Vector3(0, 0, 6), Vector3.BACK)
	EnemyDirector.active.make_noise(Vector3(0, 0, 1))
	await ticks(40)
	check(guard.facing.angle_to(Vector3.BACK) < 0.1, "tiếng động cách 5 m: không để ý")
	EnemyDirector.active.make_noise(Vector3(-3, 0, 6))
	await ticks(40)
	check(guard.facing.angle_to(Vector3.LEFT) < 0.2, "tiếng động cách 3 m: quay sang nhìn")
	await game_time(4.0)
	check(guard.facing.angle_to(Vector3.BACK) < 0.2, "hết 3 giây thì quay về hướng gác")
	await clear_enemies()


## Chớp trắng rồi mới đánh, đúng số khung và đúng sát thương.
func _check_attack(attack: AttackData, distance: float, damage: float) -> void:
	print("%s: báo đòn, khung hiệu lực, sát thương" % attack.id)
	var enemy := await _spawn(Vector3(0, 0, 4), Vector3.FORWARD, [attack])
	await reset_player(Vector3(0, 0, 4.0 - distance))
	enemy.notice(player)
	var full := player.health.current
	var flash_at := -1
	var hit_at := -1
	var active: Array[int] = []
	var hurt_at := -1
	for i: int in 240:
		await physics_frame
		if flash_at < 0 and enemy.telegraph.is_flashing():
			flash_at = enemy.action.frame()
		if not enemy.hitbox.shape_node.disabled:
			active.append(enemy.action.frame())
		if hurt_at < 0 and player.health.current < full:
			hurt_at = i
			hit_at = enemy.action.frame()
		if enemy.machine.current.name == &"Recover":
			break
	check(near(flash_at, attack.startup_f - attack.flash_before_f, 1), "chớp ở khung %d (cần %d)" % [
			flash_at, attack.startup_f - attack.flash_before_f])
	check(not active.is_empty() and near(active[0], attack.startup_f, 1),
			"hitbox bật ở khung %d (cần %d)" % [active[0] if not active.is_empty() else -1, attack.startup_f])
	check(hit_at >= attack.startup_f and hit_at <= attack.startup_f + attack.active_f + 1, "trúng ở khung %d" % hit_at)
	check(near(full - player.health.current, damage, 0.1), "mất %.1f máu (cần %.1f)" % [
			full - player.health.current, damage])
	check(near(enemy.cooldown_left(attack), attack.recovery_f / 60.0 + attack.cooldown, 0.1),
			"hồi chiêu còn %.2f giây" % enemy.cooldown_left(attack))
	await clear_enemies()


## Đứng sau lưng quái: nó xoay lại được rồi mới đánh, nhưng né ngang sau chớp trắng luôn tránh được.
func _check_lunge() -> void:
	print("Đánh hụt: lao đúng quãng trong bảng, không trượt thêm")
	for attack: AttackData in [SLASH, STAB]:
		var enemy := await _spawn(Vector3(0, 0, -5), Vector3.BACK, [attack])
		await reset_player(Vector3(0, 0, -5.0 + (attack.range_min + attack.range_max) * 0.5))
		enemy.notice(player)
		await wait_until(func() -> bool: return enemy.committed)
		player.global_position = Vector3(6, 0, 3)
		var from := enemy.global_position
		await wait_until(func() -> bool: return enemy.machine.current.name == &"Recover")
		await wait_until(func() -> bool: return enemy.machine.current.name != &"Recover")
		var gone := from.distance_to(enemy.global_position)
		check(near(gone, attack.lunge, 0.08), "%s: %.2f m, bảng ghi %.2f" % [attack.id, gone, attack.lunge])
		await clear_enemies()


func _check_sidestep() -> void:
	print("Đứng sau lưng: quái xoay lại đánh; né ngang sau chớp trắng thì tránh được")
	var turned := 0
	var avoided := 0
	var total := 0
	for attack: AttackData in [SLASH, STAB]:
		for wait: int in [2, 8, 13]:
			for side: float in [-1.0, 1.0]:
				total += 1
				var enemy := await _spawn(Vector3(0, 0, 4), Vector3.BACK, [attack])
				await reset_player(Vector3(0, 0, 4.0 - (1.4 if attack == SLASH else 3.4)))
				enemy.notice(player)
				while not enemy.telegraph.is_flashing():
					await physics_frame
				if enemy.facing.angle_to(enemy.offset_to_target()) < 0.2:
					turned += 1
				var full := player.health.current
				await ticks(wait)
				player.facing = enemy.facing.cross(Vector3.UP) * side
				# Không giữ hướng thì nhân vật lộn theo hướng đang nhìn là lùi lại, nên bấm kèm phím đi
				var keys := _keys_toward(player.facing)
				for key: StringName in keys:
					send(key, true)
				await tap(&"dodge")
				for key: StringName in keys:
					send(key, false)
				await game_time(1.0)
				if is_equal_approx(player.health.current, full):
					avoided += 1
				await clear_enemies()
	check(turned == total, "xoay kịp về phía người chơi trước chớp trắng: %d/%d" % [turned, total])
	check(avoided == total, "né ngang sau chớp trắng không mất máu: %d/%d" % [avoided, total])


func _check_flinch() -> void:
	print("Khựng: trước chớp và lúc hồi đòn thì khựng, từ chớp tới hết khung hiệu lực thì không")
	var cases: Array[Array] = [
		[8, &"Attack", true, "đang giơ đao, chưa chớp"],
		[20, &"Attack", false, "đã chớp trắng"],
		[33, &"Attack", false, "trong khung hiệu lực"],
		[50, &"Recover", true, "đang hồi đòn"]]
	for case: Array in cases:
		var enemy := await _spawn(Vector3(0, 0, 4), Vector3.FORWARD, [SLASH])
		await reset_player(Vector3(0, 0, 2.4))
		player.set_invincible(true)
		enemy.notice(player)
		while enemy.machine.current.name != case[1] or enemy.action.frame() < case[0]:
			await physics_frame
		var full := enemy.health.current
		var from := enemy.global_position
		enemy.hurtbox.receive(_blow(20.0))
		# Thời gian chậm của lần Né Chuẩn ở phép thử trước có thể chưa hết, nên tính theo giờ game
		var waited := 0.0
		for i: int in 2:
			waited += Engine.time_scale / 60.0
			await physics_frame
		var flinched := enemy.machine.current.name == &"Hurt"
		check(flinched == case[2] and enemy.health.current < full, "%s: mất máu, %s" % [
				case[3], "khựng" if case[2] else "không khựng"])
		if case[0] == 8:
			check(is_zero_approx(enemy.cooldown_left(SLASH)), "đòn bị cắt trước chớp thì không tính hồi chiêu")
		if flinched:
			while enemy.machine.current.name == &"Hurt":
				waited += Engine.time_scale / 60.0
				await physics_frame
			check(near(waited, 0.3, 0.05), "khựng %.2f giây" % waited)
			check(near(enemy.global_position.distance_to(from), 0.6, 0.12), "bị đẩy lùi %.2f m (cần 0,60)" %
					enemy.global_position.distance_to(from))
		player.set_invincible(false)
		await clear_enemies()


func _check_tickets() -> void:
	print("Ba Thủy tặc cùng đuổi 45 giây")
	await reset_player(Vector3(0, 0, 4))
	player.set_invincible(true)
	var enemies: Array[EnemyBase] = []
	for at: Vector3 in [Vector3(-3, 0, 6), Vector3(3, 0, 6), Vector3(0, 0, 9)]:
		var enemy := await _spawn(at, Vector3.FORWARD)
		enemies.append(enemy)
		enemy.notice(player)
	var most := 0
	var closest := 99.0
	var attacks: Dictionary[EnemyBase, int] = {}
	for enemy: EnemyBase in enemies:
		attacks[enemy] = 0
		enemy.machine.state_changed.connect(func(_from: StringName, to: StringName) -> void:
			if to == &"Attack":
				attacks[enemy] += 1)
	for i: int in 45 * 60:
		await physics_frame
		var busy := 0
		for enemy: EnemyBase in enemies:
			if enemy.machine.current.name in [&"Attack", &"Recover"]:
				busy += 1
			for other: EnemyBase in enemies:
				if other != enemy:
					closest = minf(closest, enemy.global_position.distance_to(other.global_position))
		most = maxi(most, busy)
	check(most == 2, "nhiều nhất %d con cùng ra đòn (cần 2)" % most)
	check(attacks.values().min() >= 4, "con nào cũng được đánh: %s lần" % str(attacks.values()))
	# Thân mỗi con rộng 0,6 m; lúc hai con xô vào nhau thì lún vài phân trong một nhịp rồi bộ vật lý đẩy ra
	check(closest > 0.5, "không con nào chồng lên con nào (gần nhất %.2f m)" % closest)
	player.set_invincible(false)
	await clear_enemies()


func _check_lost() -> void:
	print("Mất dấu 6 giây thì về chỗ")
	var enemy := await _spawn(Vector3(8, 0, -8), Vector3.FORWARD)
	await reset_player(Vector3(4, 0, -8))
	player.set_invincible(true)
	enemy.notice(player)
	await ticks(30)
	await reset_player(Vector3(-9.5, 0, 9.5))
	var waited := 0.0
	while enemy.machine.current.name != &"Return" and waited < 12.0:
		await physics_frame
		waited += 1.0 / 60.0
	check(near(waited, 6.0, 0.2), "bỏ cuộc sau %.1f giây" % waited)
	await game_time(4.0)
	check(enemy.machine.current.name == &"Idle" and enemy.global_position.distance_to(enemy.home) < 0.5,
			"đã về tới chỗ đứng, cách %.2f m" % enemy.global_position.distance_to(enemy.home))
	player.set_invincible(false)
	await clear_enemies()


func _check_leash() -> void:
	print("Kéo ra xa hơn 20 m: quay về, hồi đầy máu")
	var home := Vector3(9.5, 0, -9.5)
	var enemy := await _spawn(home, Vector3.LEFT)
	await reset_player(home + Vector3(-3, 0, 3))
	player.set_invincible(true)
	enemy.hurtbox.receive(_blow(200.0))
	check(enemy.health.current < enemy.health.max_health and enemy.target == player, "bị đánh thì biết ngay và mất máu")
	var farthest := 0.0
	var way := Vector3(-1, 0, 1).normalized()
	for i: int in 60 * 14:
		await physics_frame
		var pulled := enemy.global_position.distance_to(home)
		farthest = maxf(farthest, pulled)
		if enemy.machine.current.name == &"Return":
			break
		# Người chơi luôn chạy trước quái 5 m, dọc đường chéo sân
		player.global_position = home + way * minf(pulled + 5.0, 26.0)
	# Đang ra đòn thì đánh nốt: cú đâm bắt đầu ở mép 20 m còn lao thêm 3 m
	check(enemy.machine.current.name == &"Return" and farthest >= 20.0 and farthest < 24.0,
			"bỏ đuổi khi đã xa %.1f m" % farthest)
	await reset_player(Vector3(-9.5, 0, 9.5))
	await game_time(8.0)
	check(enemy.global_position.distance_to(home) < 0.5, "về tới chỗ đứng, cách %.2f m" %
			enemy.global_position.distance_to(home))
	check(is_equal_approx(enemy.health.current, enemy.health.max_health), "hồi đầy máu")
	check(enemy.facing.angle_to(Vector3.LEFT) < 0.2, "quay lại hướng gác")
	player.set_invincible(false)
	await clear_enemies()


func _check_player_dead() -> void:
	print("Người chơi gục thì quái về chỗ")
	var enemy := await _spawn(Vector3(0, 0, 6), Vector3.FORWARD)
	await reset_player(Vector3(0, 0, 3))
	enemy.notice(player)
	await ticks(10)
	player.hurtbox.receive(info(9999.0))
	await ticks(5)
	check(enemy.machine.current.name in [&"Return", &"Attack"], "đang %s" % enemy.machine.current.name)
	await game_time(1.7)
	check(enemy.target == null, "quên người chơi")
	await clear_enemies()


func _check_death() -> void:
	print("Chết: thôi cản đường, nằm 2 giây rồi biến mất")
	var enemy := await _spawn(Vector3(0, 0, 4), Vector3.FORWARD)
	await reset_player(Vector3(0, 0, 2.5))
	player.set_invincible(true)
	enemy.notice(player)
	await ticks(3)
	var deaths := [0]
	enemy.died.connect(func() -> void: deaths[0] += 1)
	enemy.hurtbox.receive(_blow(999.0))
	await ticks(2)
	check(enemy.machine.current.name == &"Dead" and deaths[0] == 1, "vào Dead, báo chết một lần")
	check(enemy.collision_layer == 0 and enemy.hurtbox.invulnerable, "không cản đường, không nhận thêm đòn")
	check(not enemy.is_in_group(EnemyBase.GROUP) and not enemy.is_in_group(EnemyBase.ACTIVE_GROUP), "rời các nhóm quái")
	await game_time(1.9)
	check(is_instance_valid(enemy), "còn xác lúc 1,9 giây")
	await game_time(0.8)
	check(not is_instance_valid(enemy), "biến mất sau 2,7 giây")
	player.set_invincible(false)


func _check_post() -> void:
	print("Chỗ đứng trong sân thử: chết thì dựng lại sau 3 giây, khi người chơi đã đi xa")
	await reset_player(Vector3(0, 0, 4))
	var post := EnemyPost.new()
	post.enemy_scene = THUY_TAC
	post.position = Vector3(0, 0, 9)
	arena.add_child(post)
	await ticks(3)
	post.enemy.hurtbox.receive(_blow(999.0))
	await game_time(4.0)
	check(not is_instance_valid(post.enemy), "người chơi còn đứng gần: chưa dựng lại")
	press_key(KEY_F1)
	await reset_player(Vector3(0, 0, -8))
	await ticks(5)
	check(is_instance_valid(post.enemy) and post.enemy.health.current == 450.0, "đi xa rồi: con mới đầy máu")
	post.enemy.hurtbox.receive(_blow(5.0))
	check(_visible_numbers(post.enemy) == 1, "bật F1 trước khi nó sinh ra: vẫn hiện số sát thương")
	press_key(KEY_F1)
	post.enemy.hurtbox.receive(_blow(5.0))
	check(_visible_numbers(post.enemy) == 1, "tắt F1 thì không hiện thêm")
	post.free()


## Số sát thương đang nổi trên đầu nó.
func _visible_numbers(enemy: EnemyBase) -> int:
	var labels := enemy.get_node("DamageNumbers").get_child(0).get_children()
	return labels.filter(func(label: Label) -> bool: return label.visible).size()


## Thả một con quái. attacks: chỉ cho dùng các chiêu này.
func _spawn(at: Vector3, facing: Vector3, attacks: Array[AttackData] = []) -> EnemyBase:
	return await spawn_enemy(THUY_TAC, at, facing, attacks)


func _blow(amount: float) -> DamageInfo:
	var result := info(amount, Vector3.BACK)
	result.source = player
	return result


## Các phím đi gần hướng này nhất, theo góc máy 45°.
func _keys_toward(direction: Vector3) -> Array[StringName]:
	var camera := root.get_camera_3d()
	var right := direction.dot(camera.global_basis.x)
	var up := direction.dot(camera.global_basis.x.rotated(Vector3.UP, PI * 0.5))
	var keys: Array[StringName] = []
	if absf(right) > 0.35:
		keys.append(&"move_right" if right > 0.0 else &"move_left")
	if absf(up) > 0.35:
		keys.append(&"move_up" if up > 0.0 else &"move_down")
	return keys
