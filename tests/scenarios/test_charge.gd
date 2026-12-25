extends "kit.gd"
## Nhấn và giữ không lẫn nhau, tụ lực, Thể Lực, nút đòn nặng riêng.

var log_states: Array[String] = []
var swings := 0


func run() -> void:
	player.machine.state_changed.connect(func(_from: StringName, to: StringName) -> void: log_states.append(String(to)))
	var hitbox := player.get_node("%Hitbox") as Hitbox
	print("Giữ Đánh trong n nhịp")
	var wrong: Array[String] = []
	var shown: Array[String] = []
	for held: int in [1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 20, 21, 22, 23, 25, 30, 45, 60, 75]:
		await reset_player()
		log_states.clear()
		var normal_hot := false
		send(&"attack", true)
		for i: int in held:
			await physics_frame
			if state() == "Attack" and player.machine.current._attack.id != &"atk_kiem_tu_luc" and not hitbox.shape_node.disabled:
				normal_hot = true
		send(&"attack", false)
		for i: int in 80:
			await physics_frame
			if state() == "Attack" and player.machine.current._attack.id != &"atk_kiem_tu_luc" and not hitbox.shape_node.disabled:
				normal_hot = true
			if state() == "Idle":
				break
		var charged := log_states.has("Charge")
		if (held != 21 and charged == (held <= 20)) or (charged and normal_hot) or (not charged and not normal_hot):
			wrong.append("%d nhịp: %s" % [held, log_states])
		shown.append("%d%s" % [held, "T" if charged else "n"])
	check(wrong.is_empty(), "nhấn (n) / tụ lực (T): %s %s" % [" ".join(shown), wrong])

	print("Thả tụ lực: hệ số theo thời gian giữ, Thể Lực trừ lúc thả")
	var target := dummy("BuNhinRom")
	var health := target.get_node("%Health") as HealthComponent
	var amounts: Array[float] = []
	health.damaged.connect(func(hit: DamageInfo) -> void: amounts.append(hit.amount))
	for row: Array in [[0.36, 1.6], [0.675, 1.9], [1.0, 2.2], [1.6, 2.2]]:
		health.setup(5000.0)
		amounts.clear()
		await reset_player(target.global_position + Vector3(1.2, 0, 1.2), Vector3(-1, 0, -1))
		send(&"attack", true)
		await ticks(roundi(row[0] * 60.0))
		var before := player.stamina.current
		send(&"attack", false)
		await ticks(4)
		var spent := before - player.stamina.current
		await ticks(50)
		var raw: float = 126.875 * row[1]
		var expected := raw * raw / (raw + 40.0)
		check(amounts.size() == 1 and near(amounts[0], expected, 4.0) and near(spent, 25.0, 0.01),
				"giữ %.2f giây: %s (tính %.1f), Thể Lực −%.0f" % [row[0], amounts, expected, spent])

	print("Thiếu Thể Lực thì không tụ, báo hiệu, chém thường")
	var refused := [0]
	player.stamina.refused.connect(func() -> void: refused[0] += 1)
	await reset_player()
	player.stamina.try_spend(90.0)
	log_states.clear()
	send(&"attack", true)
	await ticks(35)
	send(&"attack", false)
	await ticks(30)
	check(not log_states.has("Charge") and refused[0] == 1, "chuỗi %s, báo %d lần" % [log_states, refused[0]])

	print("Đang tụ thì né được, không mất Thể Lực của đòn")
	await reset_player()
	send(&"attack", true)
	await ticks(40)
	check(state() == "Charge", "đang tụ lực")
	var charge_from := player.global_position
	send(&"move_right", true)
	await ticks(30)
	check(near(player.global_position.distance_to(charge_from), 1.0, 0.12), "tụ lực đi được 40%% tốc độ: %.2f m trong 0,5 giây" % player.global_position.distance_to(charge_from))
	await tap(&"dodge", 1)
	await ticks(2)
	send(&"move_right", false)
	check(state() == "Dodge" and near(player.stamina.current, 86.0, 0.01), "né, Thể Lực còn %.1f (chỉ mất 20)" % player.stamina.current)
	check(not (player.get_node("%ChargeSound") as AudioStreamPlayer3D).playing, "tiếng tụ lực đã tắt")
	check(not player.model.strafing, "mô hình thôi đi ngang")
	# Vẫn đang giữ nút: né xong không tự tụ lại
	await wait_state(["Idle"])
	await ticks(10)
	check(state() == "Idle", "giữ nút suốt cú né: không tự tụ lại (%s)" % state())
	send(&"attack", false)

	print("Đòn nặng ở nút riêng (trợ năng)")
	player.separate_heavy_button = true
	await reset_player()
	log_states.clear()
	send(&"attack", true)
	await ticks(60)
	send(&"attack", false)
	await wait_state(["Idle"])
	check(not log_states.has("Charge"), "giữ Đánh không tụ lực nữa: %s" % [log_states])
	await reset_player()
	log_states.clear()
	await tap(&"heavy_attack", 2)
	await ticks(70)
	check(log_states.slice(0, 2) == (["Charge", "Attack"] as Array[String]), "nhấn rồi nhả ngay nút nặng: %s" % [log_states])
	await reset_player()
	log_states.clear()
	send(&"heavy_attack", true)
	await ticks(70)
	check(state() == "Charge" and player.machine.current._full, "giữ nút nặng 70 nhịp: tụ đầy")
	send(&"heavy_attack", false)
	await ticks(2)
	check(state() == "Attack", "thả thì xả đòn")
	player.separate_heavy_button = false
