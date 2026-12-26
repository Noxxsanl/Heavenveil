extends "kit.gd"
## Các điểm rà soát tìm ra: phím bị nuốt ở tốc độ game khác 1, Né ngay trước khi trúng, giữ Đánh sẵn, né khi đang giữ.


func _swing_active() -> bool:
	return not (player.get_node("%Hitbox") as Hitbox).shape_node.disabled


func run() -> void:
	print("Chém lẻ nhiều lần, tốc độ game khác 1: lần nào cũng phải có vùng đánh")
	for speed: float in [1.0, 0.95, 0.9, 0.8, 0.7]:
		TimeScale.base_time_scale = speed
		var good := 0
		for n: int in 6:
			await reset_player()
			await tap(&"attack", 2)
			var active := false
			for i: int in 70:
				await physics_frame
				active = active or _swing_active()
				if i > 3 and state() == "Idle":
					break
			good += 1 if active else 0
		check(good == 6, "tốc độ %.2f: %d/6 lần có vùng đánh" % [speed, good])
	TimeScale.base_time_scale = 1.0

	print("Bấm Né ngay trước khi trúng đòn: phím vẫn nằm trong bộ đệm 0,2 giây, né ra ở mốc 0,15 giây")
	for early: int in [1, 2]:
		await reset_player()
		# Đang giữa Chém 3, chưa được né hủy
		player.machine.transition_to(&"Attack", {"attack": load("res://data/attacks/atk_kiem_3.tres")})
		await ticks(4)
		await tap(&"dodge", 1)
		await ticks(early - 1)
		player.hurtbox.receive(info(5.0))
		await ticks(1)
		var hurt := state() == "Hurt"
		var waited := 0
		for i: int in 40:
			if state() != "Hurt":
				break
			waited += 1
			await physics_frame
		check(hurt and state() == "Dodge", "bấm trước %d nhịp: %s sau %d nhịp" % [early, state(), waited])
		await wait_state(["Idle"])

	print("Khựng hình đặt về 0 lúc đang né và trúng đòn")
	await reset_player()
	send(&"move_right", true)
	await tap(&"dodge", 1)
	await ticks(1)
	send(&"move_right", false)
	TimeScale.request(&"thu", 0.0, 0.1)
	await ticks(6)
	check(player.global_position.is_finite() and player.velocity.is_finite(), "vị trí vẫn là số: %s" % player.global_position)
	await wait_state(["Idle"])

	print("Bước tiến đúng bằng số trong bảng, không trượt thêm theo đà")
	for attack: AttackData in player.combo + ([player.charged_attack, player.counter_attack] as Array[AttackData]):
		await reset_player(Vector3.ZERO, Vector3.BACK)
		player.machine.transition_to(&"Attack", {"attack": attack})
		await wait_state(["Idle"])
		await ticks(5)
		var gone := player.global_position.z
		check(near(gone, attack.lunge, 0.04), "%s: %.2f m, bảng ghi %.2f" % [attack.id, gone, attack.lunge])

	print("Giữ Đánh sẵn từ giữa phần hồi của Chém 3")
	for hold_from: int in [22, 30, 38]:
		await reset_player()
		player.machine.transition_to(&"Attack", {"attack": load("res://data/attacks/atk_kiem_3.tres")})
		while state() != "Attack" or player.action.frame() < hold_from:
			await physics_frame
		send(&"attack", true)
		while state() == "Attack" and String(player.machine.current._attack.id) == "atk_kiem_3":
			await physics_frame
		var charge_after := -1
		var full_after := -1
		for i: int in 90:
			if charge_after < 0 and state() == "Charge":
				charge_after = i
			if full_after < 0 and state() == "Charge" and player.machine.current._full:
				full_after = i
				break
			await physics_frame
		send(&"attack", false)
		check(charge_after >= 0 and full_after >= 46, "giữ từ khung %d/43: tụ lực sau %d nhịp, đầy sau %d nhịp" % [hold_from, charge_after, full_after])
		await wait_state(["Idle"])

	print("Đang giữ Đánh mà bấm Né: né ngay, không phải đợi tới lúc tụ")
	for at: int in [1, 4, 8, 14]:
		await reset_player()
		send(&"attack", true)
		await ticks(at)
		await tap(&"dodge", 1)
		var waited := 0
		for i: int in 40:
			if state() == "Dodge":
				break
			waited += 1
			await physics_frame
		check(state() == "Dodge" and waited <= 6, "bấm Né sau %d nhịp giữ: %s sau %d nhịp" % [at, state(), waited])
		# Vẫn giữ nút Đánh suốt cú né: không tự tụ lại
		await wait_state(["Idle", "Move", "Attack", "Charge"])
		await ticks(3)
		check(state() == "Idle", "né xong vẫn giữ nút: %s" % state())
		send(&"attack", false)

	print("Gục trong lúc giữ Đánh: sống lại không tự ra đòn")
	await reset_player()
	player.machine.transition_to(&"Attack", {"attack": load("res://data/attacks/atk_kiem_3.tres")})
	await ticks(20)
	send(&"attack", true)
	await ticks(2)
	player.hurtbox.receive(info(9999.0))
	await ticks(2)
	var dead := state() == "Dead"
	await wait_state(["Idle", "Move", "Attack", "Charge"], 300)
	await ticks(4)
	check(dead and state() == "Idle", "sau khi sống lại: %s" % state())
	send(&"attack", false)
