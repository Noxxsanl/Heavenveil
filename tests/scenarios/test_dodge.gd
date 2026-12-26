extends "kit.gd"
## Né: quãng, hướng, khung bất tử, Thể Lực; trúng đòn; chết và sống lại; vùng thử né.


func keeps_zone() -> bool:
	return true


func run() -> void:
	var zone := arena.get_node("Training/VungThuNe") as PulseZone
	print("Quãng né")
	var directions := {
		"lên": [[&"move_up"], Vector3(-1, 0, -1)], "phải": [[&"move_right"], Vector3(1, 0, -1)],
		"xuống trái": [[&"move_down", &"move_left"], Vector3(-1, 0, 0) + Vector3(0, 0, 1) + Vector3(1, 0, 1)]}
	for label: String in directions:
		await reset_player(Vector3(0.5, 0, 6.5) if label == "lên" else Vector3(0.5, 0, 0.5))
		var from := player.global_position
		for action: StringName in directions[label][0]:
			send(action, true)
		send(&"dodge", true)
		await physics_frame
		for action: StringName in directions[label][0]:
			send(action, false)
		send(&"dodge", false)
		var took := 1 + await wait_state(["Idle", "Move"])
		var moved := player.global_position - from
		moved.y = 0.0
		var off := rad_to_deg(moved.angle_to(directions[label][1]))
		check(near(moved.length(), 3.5, 0.05) and off < 2.0 and near(took, 30, 2),
				"né %s: %.2f m, lệch hướng %.1f°, %d nhịp" % [label, moved.length(), off, took])
	await reset_player(Vector3(0.5, 0, 0.5), Vector3(1, 0, 0))
	var start := player.global_position
	await tap(&"dodge", 1)
	await wait_state(["Idle"])
	var back := player.global_position - start
	check(near(back.length(), 2.45, 0.05) and back.normalized().distance_to(Vector3(-1, 0, 0)) < 0.05 and player.facing.is_equal_approx(Vector3(1, 0, 0)),
			"không bấm hướng: lùi %.2f m, mặt vẫn nhìn hướng cũ" % back.length())

	print("Khung bất tử, đo từng nhịp")
	await reset_player(Vector3(0.5, 0, 0.5))
	send(&"dodge", true)
	var safe := ""
	for i: int in 33:
		await physics_frame
		if i == 1:
			send(&"dodge", false)
		if state() == "Dodge":
			safe += "■" if player.hurtbox.iframes else "·"
	print("        ", safe)
	check(safe.count("■") == 18 and near(safe.find("■"), 6, 1), "bất tử %d nhịp (0,3 giây = 18), từ nhịp %d" % [safe.count("■"), safe.find("■")])
	check(not player.hurtbox.iframes, "né xong hết bất tử")

	print("Hết Thể Lực")
	await reset_player(Vector3(0.5, 0, 0.5))
	var refused := [0]
	player.stamina.refused.connect(func() -> void: refused[0] += 1)
	var dodges := 0
	for i: int in 7:
		await tap(&"dodge", 1)
		await ticks(1)
		if state() == "Dodge":
			dodges += 1
		await wait_state(["Idle"])
	check(dodges == 5 and refused[0] == 2, "106 Thể Lực: né %d lần, bị từ chối %d lần" % [dodges, refused[0]])
	var hud := arena.get_node("HUD") as Hud
	check(hud._stamina_blink_left > 0.0, "thanh Thể Lực nháy")
	var low := player.stamina.current
	await game_time(0.5)
	check(near(player.stamina.current, low, 30.0), "hồi sau khi nghỉ")
	await game_time(3.0)
	check(is_equal_approx(player.stamina.current, player.stamina.max_stamina), "đầy lại sau 3,5 giây")

	print("Đứng trong vùng thử né: không né thì trúng")
	var hits := [0]
	player.hurtbox.hit_received.connect(func(_i: DamageInfo) -> void: hits[0] += 1)
	await reset_player(zone.global_position)
	while zone._time > 0.1:
		await physics_frame
	hits[0] = 0
	var full := player.health.current
	await game_time(1.2)
	check(hits[0] == 1 and near(full - player.health.current, 74.63, 0.5), "trúng %d lần, mất %.1f" % [hits[0], full - player.health.current])
	print("Né ở các thời điểm trước khung hiệu lực (khung 48)")
	var table: Array[String] = []
	for lead: int in [2, 4, 6, 8, 10, 14, 18, 22, 26]:
		await reset_player(zone.global_position + Vector3(0.9, 0, 0.9), Vector3(1, 0, 1))
		while zone._time > 0.1:
			await physics_frame
		hits[0] = 0
		while zone._time * 60.0 < 48 - lead:
			await physics_frame
		# Né vào phía tâm vùng, nên vẫn còn trong vùng lúc đánh: chỉ khung bất tử cứu được
		send(&"move_up", true)
		send(&"dodge", true)
		await physics_frame
		send(&"move_up", false)
		send(&"dodge", false)
		await game_time(0.7)
		var perfect := player.counter_left > 0.0
		table.append("%d:%s" % [lead, "chuẩn" if perfect else "trúng" if hits[0] > 0 else "tránh"])
	print("        né trước n khung → ", "  ".join(table))
	check(table.has("14:tránh") and table.has("18:tránh"), "né trước 14–18 khung thì xuyên qua đòn nhờ khung bất tử")
	check(table.has("2:chuẩn") and table.has("6:chuẩn"), "né sát lúc đòn tới thì là Né Chuẩn")
	zone.queue_free()

	print("Trúng đòn: đẩy lùi, choáng, miễn choáng")
	await reset_player(Vector3(0.5, 0, 0.5))
	var hurt_from := player.global_position
	player.hurtbox.receive(info(10.0, Vector3(1, 0, 0), 0.6))
	check(state() == "Hurt", "vào Hurt")
	var spent := 0.0
	while state() == "Hurt" and spent < 2.0:
		await physics_frame
		spent += Engine.time_scale / 60.0
	check(near(spent, 0.3, 0.04), "choáng %.2f giây game" % spent)
	check(near(player.global_position.distance_to(hurt_from), 0.6, 0.05), "bị đẩy lùi %.2f m" % player.global_position.distance_to(hurt_from))
	var before := player.health.current
	player.hurtbox.receive(info(10.0))
	check(state() != "Hurt" and near(before - player.health.current, 10.0, 0.01), "trúng tiếp trong 0,5 giây: mất máu, không choáng")
	await game_time(0.6)
	player.hurtbox.receive(info(10.0))
	check(state() == "Hurt", "sau 0,5 giây thì choáng lại được")
	print("Trúng đòn lúc đang chém: tắt hitbox")
	await reset_player(Vector3(0.5, 0, 0.5))
	await tap(&"attack", 1)
	while player.action.frame() < 9:
		await physics_frame
	var hitbox := player.get_node("%Hitbox") as Hitbox
	var was_on := not hitbox.shape_node.disabled
	player.hurtbox.receive(info(10.0))
	check(was_on and hitbox.shape_node.disabled and state() == "Hurt", "hitbox bật rồi tắt ngay khi bị cắt ngang")
	await ticks(20)
	check(hitbox.shape_node.disabled, "hitbox không tự bật lại")

	print("Khí Huyết về 0")
	await reset_player(Vector3(0.5, 0, 0.5))
	player.hurtbox.receive(info(9999.0))
	check(state() == "Dead" and player.health.is_dead(), "vào Dead")
	check(not player.hurtbox.receive(info(10.0)), "đã chết thì không nhận đòn")
	await tap(&"attack", 2)
	await tap(&"dodge", 2)
	check(state() == "Dead", "đã chết thì không nhận phím")
	await game_time(2.6)
	check(state() == "Idle" and player.health.current == player.health.max_health, "sống lại sau 2,5 giây với %d Khí Huyết" % player.health.current)
	check(player.hurtbox.receive(info(1.0)), "sống lại thì nhận đòn như thường")
	print("F4 bất tử")
	await reset_player(Vector3(0.5, 0, 0.5))
	player.set_invincible(true)
	check(not player.hurtbox.receive(info(10.0)), "bật: không nhận đòn")
	player.set_invincible(false)
	check(player.hurtbox.receive(info(10.0)), "tắt: nhận lại")
