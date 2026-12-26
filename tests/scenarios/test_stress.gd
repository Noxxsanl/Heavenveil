extends "kit.gd"
## Bấm loạn trong nhiều phút giờ game, soi các điều phải luôn đúng; rồi bù nhìn hồi máu, đổ, dựng lại.


func keeps_zone() -> bool:
	return true


func run() -> void:
	print("Bấm ngẫu nhiên 6 phút giờ game")
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var hitbox := player.get_node("%Hitbox") as Hitbox
	var hum := player.get_node("%ChargeSound") as AudioStreamPlayer3D
	var actions: Array[StringName] = [&"attack", &"attack", &"attack", &"dodge", &"move_up", &"move_down", &"move_left", &"move_right", &"heavy_attack"]
	var down: Dictionary[StringName, bool] = {}
	var visits: Dictionary[String, int] = {}
	var problems: Dictionary[String, int] = {}
	var pairs: Dictionary[String, int] = {}
	var stuck := [0.0]
	player.machine.state_changed.connect(func(from: StringName, to: StringName) -> void:
		visits[String(to)] = visits.get(String(to), 0) + 1
		pairs["%s→%s" % [from, to]] = pairs.get("%s→%s" % [from, to], 0) + 1
		stuck[0] = 0.0)
	var longest: Dictionary[String, float] = {}
	var game := 0.0
	var tick := 0
	while game < 360.0:
		tick += 1
		if random.randf() < 0.16:
			var action := actions[random.randi() % actions.size()]
			var now: bool = not down.get(action, false)
			down[action] = now
			send(action, now)
		if random.randf() < 0.006:
			player.hurtbox.receive(info(random.randf_range(20.0, 160.0), Vector3(random.randf_range(-1, 1), 0, random.randf_range(-1, 1)).normalized()))
		if tick % 3000 == 0:
			player.separate_heavy_button = not player.separate_heavy_button
		if tick % 1500 == 0:
			# Kéo về giữa sân, gần bù nhìn và vùng thử né
			player.global_position = Vector3(random.randf_range(-4, 4), 0, random.randf_range(-4, 4))
		await physics_frame
		var delta := Engine.time_scale / 60.0
		game += delta
		stuck[0] += delta
		var name_now := state()
		longest[name_now] = maxf(longest.get(name_now, 0.0), stuck[0])
		var bad: Array[String] = []
		# Trạng thái đọc ở đây là của cuối nhịp trước
		if name_now != "Attack" and not hitbox.shape_node.disabled:
			bad.append("hitbox bật ngoài Attack")
		if name_now != "Dodge" and player.hurtbox.iframes:
			bad.append("bất tử ngoài Dodge")
		if name_now != "Charge" and (player.model.strafing or hum.playing):
			bad.append("còn dấu tụ lực ngoài Charge")
		if name_now != "Attack" and player.action.speed_scale != 1.0:
			bad.append("animation bị đứng ngoài Attack")
		if player.stamina.current < 0.0 or player.stamina.current > player.stamina.max_stamina:
			bad.append("Thể Lực ngoài khoảng")
		if player.global_position.y < -0.1 or player.global_position.y > 0.6:
			bad.append("rơi khỏi mặt đất y=%.2f" % player.global_position.y)
		if not is_equal_approx(player.facing.length(), 1.0) or absf(player.facing.y) > 0.001:
			bad.append("hướng nhìn hỏng")
		if not player.global_position.is_finite():
			bad.append("vị trí hỏng")
		for text: String in bad:
			problems[text] = problems.get(text, 0) + 1
	for action: StringName in down:
		if down[action]:
			send(action, false)
	player.separate_heavy_button = false
	print("        lượt vào: ", visits)
	print("        lâu nhất (giây): ", longest)
	print("        các lần chuyển: ", pairs)
	check(problems.is_empty(), "không vi phạm điều nào: %s" % [problems])
	check(longest.get("Attack", 0.0) < 1.6 and longest.get("Dodge", 0.0) < 0.6 and longest.get("Hurt", 0.0) < 0.4 and longest.get("Dead", 0.0) < 2.7, "không kẹt ở trạng thái có thời hạn")
	for needed: String in ["Idle", "Move", "Attack", "Charge", "Dodge", "Hurt", "Dead"]:
		check(visits.get(needed, 0) > 0, "có vào %s: %d lần" % [needed, visits.get(needed, 0)])
	await ticks(20)
	# Chậm lúc Né Chuẩn tính bằng giờ thực, còn --fixed-fps chạy 20 nhịp chỉ mất vài chục mili giây
	var limit := Time.get_ticks_msec() + int(player.balance.perfect_slow_duration * 1000.0) + 500
	while Engine.time_scale < 1.0 and Time.get_ticks_msec() < limit:
		await physics_frame
	check(is_equal_approx(Engine.time_scale, 1.0), "tốc độ thời gian về 1")

	print("Bù nhìn")
	var target := dummy("BuNhinRom")
	var health := target.get_node("%Health") as HealthComponent
	var hurtbox := target.get_node("%Hurtbox") as Hurtbox
	arena.get_node("Training/VungThuNe").queue_free()
	await reset_player(Vector3(5, 0, 5))
	await game_time(6.0)
	check(is_equal_approx(health.current, 450.0), "để yên thì đầy máu")
	hurtbox.receive(info(100.0))
	await game_time(2.8)
	check(is_equal_approx(health.current, 350.0), "2,8 giây chưa hồi")
	await game_time(0.4)
	check(is_equal_approx(health.current, 450.0), "quá 3 giây thì hồi đầy")
	hurtbox.receive(info(500.0))
	check(health.is_dead() and hurtbox.invulnerable, "hết máu thì đổ, không nhận đòn")
	await game_time(1.0)
	var lean := rad_to_deg((target.get_node("%Body") as Node3D).global_basis.y.angle_to(Vector3.UP))
	check(near(lean, 82.0, 6.0), "nằm nghiêng %.0f°" % lean)
	await game_time(1.6)
	lean = rad_to_deg((target.get_node("%Body") as Node3D).global_basis.y.angle_to(Vector3.UP))
	check(health.current == 450.0 and not hurtbox.invulnerable and lean < 12.0, "2 giây sau dựng lại, đầy máu (nghiêng %.0f°)" % lean)
