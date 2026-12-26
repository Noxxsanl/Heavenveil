extends "kit.gd"
## Né Chuẩn và Phản kích (S4-01): cửa sổ 0,15 giây, đòn đỏ, bất tử và được Đánh ngay, thời gian chậm chồng
## với khựng hình, Phản kích quay về kẻ ra đòn, nối sang Chém 2, mỗi lần Né Chuẩn một Phản kích.

var _perfects := 0
var _hits := 0
var _zone: PulseZone
var _dummy: TrainingDummy


func scene_path() -> String:
	return "res://levels/test/test_dodge.tscn"


func run() -> void:
	_zone = arena.get_node("VungDon")
	_dummy = arena.get_node("BuNhin")
	player.hurtbox.perfect_dodged.connect(func(_i: DamageInfo) -> void: _perfects += 1)
	player.hurtbox.hit_received.connect(func(_i: DamageInfo) -> void: _hits += 1)
	await _alternating_zone()
	_zone.set_physics_process(false)
	_zone.get_node("%Hitbox").call("end")
	await _window()
	await _red()
	await _same_swing()
	await _counter()
	await _slow_motion()
	await _muffled_music()


func _alternating_zone() -> void:
	print("Vòng đòn: trắng xen đỏ")
	await reset_player(Vector3(5, 0, 5))
	var seen: Array[String] = []
	for i: int in 4:
		seen.append("đỏ" if _zone._current.red else "trắng")
		var before := _zone._current
		while _zone._current == before:
			await physics_frame
	check(seen == ["trắng", "đỏ", "trắng", "đỏ"] or seen == ["đỏ", "trắng", "đỏ", "trắng"], " ".join(seen))


## Bắt đầu né, chờ tới lúc cú né đã chạy đúng n nhịp thì đòn tới. Trả về: chuẩn, tránh hay trúng.
func _dodge_and_hit(n: int, info_in: DamageInfo) -> String:
	# Cắt ngang lượt trước, để khỏi chờ hết cú né; trả tốc độ về thường trước khi đếm nhịp
	player.machine.transition_to(&"Idle")
	TimeScale.release(&"perfect_dodge")
	TimeScale.release(&"hitstop")
	await reset_player(Vector3(4, 0, 0))
	_perfects = 0
	_hits = 0
	send(&"dodge", true)
	while state() != "Dodge":
		await physics_frame
	send(&"dodge", false)
	for i: int in n - 1:
		await physics_frame
	player.hurtbox.receive(info_in)
	return "chuẩn" if _perfects == 1 and _hits == 0 else "trúng" if _hits == 1 else "tránh"


func _attack(red := false) -> DamageInfo:
	var result := info(10.0)
	result.attack_id = randi_range(1_000_000, 2_000_000)
	result.red = red
	result.source = _dummy
	return result


func _window() -> void:
	print("Đòn tới sau khi bấm né n nhịp (0,15 giây là nhịp 9, 0,40 giây là nhịp 24)")
	var wrong: Array[int] = []
	var line := ""
	for n: int in range(1, 29):
		var got := await _dodge_and_hit(n, _attack())
		var expected := "chuẩn" if n <= 9 else "tránh" if n <= 24 else "trúng"
		line += {"chuẩn": "■", "tránh": "·", "trúng": "x"}[got]
		if got != expected:
			wrong.append(n)
	print("        ", line)
	check(wrong.is_empty(), "0–0,15 giây Né Chuẩn, 0,15–0,40 giây không mất máu, sau đó mất máu; nhịp sai: %s" % [wrong])
	var before := player.health.current
	await _dodge_and_hit(4, _attack())
	check(is_equal_approx(player.health.current, before) or player.health.current == player.health.max_health, "Né Chuẩn không mất máu")
	check(player.hurtbox.iframes, "Né Chuẩn xong bất tử ngay trong nhịp đó")
	player.hurtbox.receive(_attack())
	check(_perfects == 1 and _hits == 0, "đòn thứ hai trong cùng cú né: bất tử che, không tính Né Chuẩn lần nữa")
	await reset_player(Vector3(4, 0, 0))
	player.set_invincible(true)
	_perfects = 0
	await tap(&"dodge", 1)
	player.hurtbox.receive(_attack())
	check(_perfects == 1, "bật bất tử F4 vẫn né chuẩn được")
	player.set_invincible(false)


func _red() -> void:
	print("Đòn chớp đỏ")
	check(await _dodge_and_hit(3, _attack(true)) == "trúng", "0,05 giây sau khi né: chưa có khung bất tử nên trúng")
	check(await _dodge_and_hit(9, _attack(true)) == "tránh", "0,15 giây: khung bất tử che, không phải Né Chuẩn")
	check(player.counter_left == 0.0 and _perfects == 0, "đòn đỏ không cho Phản kích")


func _same_swing() -> void:
	print("Đánh ngay sau Né Chuẩn: nhát vừa né không trúng lại, đòn khác thì trúng")
	var swing := _attack()
	await _dodge_and_hit(5, swing)
	await tap(&"attack", 1)
	check(state() == "Attack" and not player.hurtbox.iframes, "được Đánh ngay, cú né dừng, hết bất tử")
	check(not player.hurtbox.receive(swing) and _hits == 0, "nhát vừa né chuẩn không trúng lại")
	check(player.hurtbox.receive(_attack()) and _hits == 1, "đòn khác thì vẫn trúng")


func _counter() -> void:
	print("Phản kích")
	var landed: Array[DamageInfo] = []
	var hitbox := player.get_node("%Hitbox") as Hitbox
	hitbox.hit.connect(func(_h: Hurtbox, i: DamageInfo) -> void: landed.append(i))
	var attack_state := player.machine.get_node("Attack")
	# Đứng cách bù nhìn 2,2 m, né ngang rồi đánh khi mặt đang quay chỗ khác
	await reset_player(_dummy.global_position + Vector3(2.2, 0, 0), Vector3(1, 0, 0))
	_perfects = 0
	await tap(&"dodge", 1)
	player.hurtbox.receive(_attack())
	check(is_equal_approx(player.counter_left, 1.0) and _perfects == 1, "mở cửa sổ Phản kích 1,0 giây")
	await tap(&"attack", 1)
	var toward := (_dummy.global_position - player.global_position).normalized()
	check(attack_state._attack.id == &"atk_kiem_phan_kich", "đòn Đánh thành Phản kích")
	check(player.facing.dot(Vector3(toward.x, 0, toward.z).normalized()) > 0.999, "tự quay về kẻ vừa ra đòn")
	check(player.counter_left == 0.0, "mỗi lần Né Chuẩn một Phản kích")
	while landed.is_empty() and state() == "Attack":
		await physics_frame
	var expected := DamageCalculator.compute(attack_state._attack, player.attack_power(), _dummy.data.defense).amount
	check(landed.size() == 1 and landed[0].is_counter and near(landed[0].amount, expected, 0.05),
			"trúng: %s sát thương, có cờ is_counter" % ("%.1f" % landed[0].amount if not landed.is_empty() else "không"))
	await tap(&"attack", 1)
	for i: int in 60:
		if attack_state._attack.id != &"atk_kiem_phan_kich":
			break
		await physics_frame
	check(attack_state._attack.id == &"atk_kiem_2", "đánh tiếp thì sang Chém 2 (%s)" % attack_state._attack.id)
	await _dodge_and_hit(5, _attack())
	await game_time(0.95)
	check(player.counter_left > 0.0, "0,95 giây sau vẫn còn cửa sổ")
	await game_time(0.1)
	await wait_state(["Idle", "Move"])
	await tap(&"attack", 1)
	check(attack_state._attack.id == &"atk_kiem_1", "quá 1,0 giây thì là Chém 1 (%s)" % attack_state._attack.id)
	# Kẻ ra đòn đứng xa hơn 4 m: không quay về nó
	await reset_player(_dummy.global_position + Vector3(4.6, 0, 0), Vector3(1, 0, 0))
	await tap(&"dodge", 1)
	player.hurtbox.receive(_attack())
	await tap(&"attack", 1)
	check(player.facing.is_equal_approx(Vector3(1, 0, 0)), "kẻ ra đòn xa hơn 4 m thì đánh theo hướng đang nhìn")


func _slow_motion() -> void:
	print("Thời gian chậm và khựng hình chồng nhau")
	await reset_player(_dummy.global_position + Vector3(1.9, 0, 0), Vector3(-1, 0, 0))
	TimeScale.release(&"perfect_dodge")
	await tap(&"dodge", 1)
	player.hurtbox.receive(_attack())
	var started := Time.get_ticks_msec()
	send(&"attack", true)
	var scales: Array[float] = [Engine.time_scale]
	var slow_ms := 0
	while Time.get_ticks_msec() - started < 900:
		await process_frame
		if not is_equal_approx(scales[-1], Engine.time_scale):
			scales.append(Engine.time_scale)
			if is_equal_approx(Engine.time_scale, 1.0) and slow_ms == 0:
				slow_ms = Time.get_ticks_msec() - started
	send(&"attack", false)
	var expected: Array[float] = [0.3, 0.05, 0.3, 1.0]
	check(scales == expected, "chậm 0,3 → khựng 0,05 → chậm 0,3 → 1,0: %s" % [scales])
	check(near(slow_ms, 500, 60), "chậm %d ms giờ thực (0,5 giây)" % slow_ms)


func _muffled_music() -> void:
	print("Né Chuẩn hai lần sát nhau: nhạc nghẹt tới hết lần sau")
	AudioManager.muffle(&"perfect_dodge", true, 0.5)
	await _real_time(0.3)
	AudioManager.muffle(&"perfect_dodge", true, 0.5)
	await _real_time(0.35)
	check(AudioManager.is_muffled(), "hết giờ của lần đầu thì vẫn nghẹt")
	await _real_time(0.3)
	check(not AudioManager.is_muffled(), "hết giờ của lần sau thì thôi")


func _real_time(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout
