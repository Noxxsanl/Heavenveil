extends "kit.gd"
## Combo, bộ đệm, hủy bằng né, sát thương vào bù nhìn, khựng hình.

var log_states: Array[String] = []


func _attack_id() -> String:
	return String(player.machine.current._attack.id) if state() == "Attack" else ""


func run() -> void:
	player.machine.state_changed.connect(func(_from: StringName, to: StringName) -> void: log_states.append(String(to)))
	print("Một nhát (bấm nhanh)")
	await reset_player()
	log_states.clear()
	send(&"attack", true)
	var on := -1
	var off := -1
	var total := 0
	for i: int in 60:
		await physics_frame
		if i == 3:
			send(&"attack", false)
		var hot := not (player.get_node("%Hitbox") as Hitbox).shape_node.disabled
		if hot and on < 0:
			on = i
		if not hot and on >= 0 and off < 0:
			off = i
		if state() != "Attack":
			total = i
			break
	check(log_states == (["Attack", "Idle"] as Array[String]), "Idle → Attack → Idle: %s" % [log_states])
	check(near(on, 8, 1) and off - on == 4, "hitbox bật sau %d nhịp, bật %d nhịp" % [on, off - on])
	check(near(total, 27, 1), "cả đòn %d nhịp (bảng: 27)" % total)

	print("Bấm sớm trước cửa sổ nối đòn (mở ở khung 12)")
	for early: int in [1, 4, 8, 11]:
		await reset_player()
		await tap(&"attack", 1)
		# Bấm lần hai sớm hơn cửa sổ chừng này nhịp
		while state() != "Attack":
			await physics_frame
		while player.action.frame() < 12 - early:
			await physics_frame
			if player.action.frame() >= 12:
				break
		await tap(&"attack", 1)
		var got := ""
		for i: int in 60:
			await physics_frame
			if _attack_id() == "atk_kiem_2":
				got = "nối"
				break
			if state() == "Idle":
				got = "không nối"
				break
		check(got == "nối", "bấm sớm %d nhịp (%.2f giây): %s" % [early, early / 60.0, got])
	print("Đúng mép 0,2 giây: bấm lúc đang choáng, Idle xét bộ đệm khi hết choáng")
	for early: int in [11, 12, 13, 14]:
		await reset_player()
		player.stun_immunity_left = 0.0
		player.machine.transition_to(&"Hurt", {"info": info(1.0, Vector3.RIGHT, 0.0)})
		# Hurt dài 0,3 giây = 18 nhịp, hết là vào Idle và Idle xét bộ đệm ngay trong nhịp đó
		await ticks(18 - early)
		await tap(&"attack", 1)
		var got := false
		for i: int in 40:
			await physics_frame
			if state() == "Attack":
				got = true
				break
		check(got == (early <= 12), "bấm trước lúc hết choáng %d nhịp (%.3f giây): %s" % [early, early / 60.0, "có đánh" if got else "quên"])

	print("Combo 3 đòn vào bù nhìn, bấm liên tục")
	var target := dummy("BuNhinRom")
	var health := target.get_node("%Health") as HealthComponent
	health.setup(450.0)
	var amounts: Array[float] = []
	health.damaged.connect(func(hit: DamageInfo) -> void: amounts.append(hit.amount))
	await reset_player(target.global_position + Vector3(1.1, 0, 1.1), Vector3(-1, 0, -1))
	log_states.clear()
	var ids: Array[String] = []
	var slow_ticks := 0
	for i: int in 260:
		if i % 9 == 0 and i < 80:
			send(&"attack", true)
		if i % 9 == 3:
			send(&"attack", false)
		await physics_frame
		if Engine.time_scale < 0.5:
			slow_ticks += 1
		var id := _attack_id()
		if id != "" and (ids.is_empty() or ids[-1] != id):
			ids.append(id)
		if state() == "Idle" and ids.size() >= 3:
			break
	check(ids.slice(0, 3) == (["atk_kiem_1", "atk_kiem_2", "atk_kiem_3"] as Array[String]), "thứ tự đòn: %s" % [ids])
	check(amounts.size() >= 3, "trúng %d lần" % amounts.size())
	for i: int in mini(3, amounts.size()):
		var expected: float = [96.47, 101.70, 144.78][i]
		check(near(amounts[i], expected, 1.0), "đòn %d: %.2f" % [i + 1, amounts[i]])
	check(slow_ticks >= 6, "có khựng hình: %d nhịp chậm" % slow_ticks)
	await ticks(20)
	check(is_equal_approx(Engine.time_scale, 1.0), "khựng hình tự hết")

	print("Một nhát trúng hai bù nhìn đứng cạnh, mỗi con một lần")
	var hits := [0, 0]
	(dummy("BuNhinCapRom").get_node("%Hurtbox") as Hurtbox).hit_received.connect(func(_i: DamageInfo) -> void: hits[0] += 1)
	(dummy("BuNhinCapGiap").get_node("%Hurtbox") as Hurtbox).hit_received.connect(func(_i: DamageInfo) -> void: hits[1] += 1)
	await reset_player(Vector3(3.6, 0, -3.0), Vector3(-0.35, 0, -1))
	await tap(&"attack", 2)
	await ticks(50)
	check(hits == [1, 1], "số lần trúng: %s" % [hits])

	print("Né hủy đòn")
	for at: int in [4, 14]:
		await reset_player()
		await tap(&"attack", 1)
		while player.action.frame() < at:
			await physics_frame
		await tap(&"dodge", 1)
		var frame := at
		for i: int in 40:
			if state() == "Dodge":
				break
			frame = player.action.frame()
			await physics_frame
		check(state() == "Dodge" and frame >= mini(at, 11) and frame <= maxi(at, 12), "bấm né ở khung %d: né sau khung %d (hủy từ khung 12)" % [at, frame])
		await wait_state(["Idle"])

	print("Đánh bằng chuột về phía con trỏ")
	var camera := root.get_camera_3d()
	for direction: Vector3 in [Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 1)]:
		await reset_player(Vector3.ZERO, Vector3(0, 0, 1))
		await ticks(40)
		var aim := player.global_position + direction.normalized() * 2.0 + Vector3.UP * 0.8
		move_mouse(camera.unproject_position(aim))
		await ticks(1)
		await tap(&"attack", 1, "mouse")
		await ticks(2)
		var off_deg := rad_to_deg(player.facing.angle_to(direction))
		check(off_deg < 3.0, "con trỏ ở hướng %s: lệch %.1f°" % [direction, off_deg])
	print("Đánh bằng tay cầm: theo hướng cần, không bấm hướng thì giữ hướng nhìn")
	move_mouse(Vector2(10, 10))
	await reset_player(Vector3.ZERO, Vector3(1, 0, 0))
	await tap(&"attack", 1, "pad")
	await ticks(2)
	check(player.facing.is_equal_approx(Vector3(1, 0, 0)), "không bấm hướng: giữ hướng nhìn")
	await reset_player(Vector3.ZERO, Vector3(1, 0, 0))
	send(&"move_up", true, "key")
	await tap(&"attack", 1, "pad")
	await ticks(1)
	send(&"move_up", false, "key")
	check(player.facing.angle_to(Vector3(-1, 0, -1)) < 0.05, "bấm lên: đánh lên phía trên màn hình (%s)" % player.facing)
