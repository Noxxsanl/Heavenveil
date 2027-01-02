extends "kit.gd"
## Trận Hà Bá từ lúc bước vào tới lúc thắng (S5-01, S5-02, S5-03; docs/dac-ta/ke-dich-va-boss.md, mục 5 và 6):
## cửa sương, gầm, bốc chiêu, khoảng thở, đổi phase, nước dâng, Phá Thế, thua, thắng. Chạy thêm --fixed-fps 60.

const ENTRY := Vector3(0, 0.05, 10.2)
## Vào men theo mép, không đi qua giữa cửa.
const SIDE_ENTRY := Vector3(5.5, 0.0, 9.0)
const BOSS_ID := &"boss_ha_ba"
const EXECUTION := preload("res://data/attacks/atk_doat_menh.tres")
const STEP := 1.0 / 60.0
## Khoảng cách đo trước nhịp boss ra chiêu, lúc đó cả hai còn nhích thêm một bước.
const RANGE_SLACK := 0.2

var _boss: BossBase
var _arena: BossArena
var _level: Level


func scene_path() -> String:
	return "res://levels/test/test_boss_ha_ba.tscn"


func keeps_trial() -> bool:
	return true


func run() -> void:
	GameState.reset()
	seed(20261226)
	_level = arena as Level
	_arena = arena.get_node("ArenaHaBa") as BossArena
	_boss = _arena.boss
	await _check_before()
	await _check_enter()
	await _check_bind()
	await _check_choices(1, 45.0)
	await _check_choices(1, 40.0, true)
	await _check_phase()
	await _check_water()
	await _check_choices(2, 45.0)
	await _check_poise()
	await _check_phase_while_staggered()
	await _check_defeat()
	await _check_victory()
	await _check_gone()


func _check_before() -> void:
	print("Chưa vào: boss đứng chờ, cửa mở")
	await reset_player(Vector3(0, 0.05, 14.5))
	await game_time(1.0)
	check(_boss_state() == &"Idle" and _boss.global_position.distance_to(_boss.home) < 0.05, "boss đứng yên ở giữa")
	check(not _boss.hurtbox.receive(_blow(100.0)), "bắn từ ngoài vào không trúng")
	check(not _gate().is_closed() and not _bar().visible, "cửa mở, chưa có thanh boss")


func _check_enter() -> void:
	print("Bước vào: cửa đóng, thanh boss hiện, gầm 2 giây rồi mới đánh")
	var started: Array[Node] = []
	var on_started := func(boss: Node) -> void: started.append(boss)
	EventBus.boss_fight_started.connect(on_started)
	await reset_player(ENTRY)
	await wait_until(func() -> bool: return _arena.in_fight, 60)
	EventBus.boss_fight_started.disconnect(on_started)
	check(started == ([_boss] as Array[Node]) and _boss_state() == &"Roar", "báo mở trận, boss gầm")
	check(_gate().is_closed(), "cửa sương đóng")
	check(_bar().visible and (_bar().get_node("%BossName") as Label).text == "Hà Bá", "thanh boss hiện tên")
	check(AudioManager.current_music() == _arena.music, "nhạc trận nổi lên")
	check(_level.camera_rig.partner == _boss, "camera ngó về phía boss")
	check(not _boss.hurtbox.receive(_blow(100.0)), "đang gầm thì không trúng đòn")
	var time := 0.0
	while _boss_state() == &"Roar" and time < 5.0:
		await physics_frame
		time += STEP
	check(near(time, 2.0, 0.08) and _boss_state() == &"Chase", "gầm %.2f giây" % time)
	check(_boss.hurtbox.receive(_blow(100.0)) and near(_health_bar().value, 4900.0, 0.1), "gầm xong thì đánh trúng được, thanh máu tụt")
	player.set_invincible(true)
	_steer(Vector3.BACK)
	await game_time(1.5)
	_steer(Vector3.ZERO)
	check(player.global_position.z < 12.9, "cửa sương chặn đường ra (z %.1f)" % player.global_position.z)


## Để boss đánh thật chừng này giây, người chơi bất tử đi lòng vòng, hoặc áp sát nó suốt (close); ghi lại
## từng chiêu và khoảng nghỉ.
func _check_bind() -> void:
	print("Định Thân Phù: giữ boss một lúc, lần sau ngắn hơn")
	await wait_until(func() -> bool: return _boss_state() != &"Roar", 300)
	var times: Array[float] = []
	for i: int in 4:
		# Đang choáng, đang bất tử thì không giữ được; chờ lúc giữ được
		await wait_until(func() -> bool: return not _boss.hurtbox.iframes and not _boss.hurtbox.invulnerable, 600)
		times.append(0.0)
		if not _boss.bind(3.0, player):
			continue
		var at := _boss.global_position
		while _boss_state() == &"Bound" and times[i] < 4.0:
			await physics_frame
			times[i] += Engine.time_scale / 60.0
		check(_boss.global_position.distance_to(at) < 0.1, "lần %d: đứng yên %.2f giây" % [i + 1, times[i]])
	check(near(times[0], 1.5, 0.05) and near(times[1], 1.0, 0.05) and near(times[2], 0.5, 0.05) and times[3] == 0.0, "1,5 → 1 → 0,5 → hết tác dụng: %s" % str(times))


func _check_choices(phase: int, seconds: float, close := false) -> void:
	print("Phase %d: đánh thật %.0f giây, người chơi %s" % [phase, seconds, "áp sát suốt" if close else "lúc gần lúc xa"])
	# Gieo lại ở mỗi lượt: phần trước lệch một lần bốc số thì chuỗi chiêu ở đây vẫn như cũ
	seed(7 + phase)
	player.set_invincible(true)
	var used: Array[AttackData] = []
	var rests: Array[float] = []
	var gaps: Array[float] = []
	var state_before := _boss_state()
	var idle_for := 0.0
	var off_range := 0
	var busy := 0.0
	var longest := 0.0
	var time := 0.0
	while time < seconds:
		# Đi vòng quanh, lúc gần lúc xa
		var angle := time * 0.6
		var spot := Vector3(sin(angle), 0, cos(angle)) * (4.0 + 3.0 * sin(time * 0.35))
		if close:
			spot = _boss.global_position + _flat(player.global_position - _boss.global_position).limit_length(0.8)
		_steer((spot - player.global_position) * Vector3(1, 0, 1) if spot.distance_to(player.global_position) > 0.5 else Vector3.ZERO)
		var distance := _boss.offset_to_target().length()
		await physics_frame
		time += STEP
		var now := _boss_state()
		var active := now == &"Attack" and _boss.committed
		busy = busy + STEP if active else 0.0
		longest = maxf(longest, busy)
		if now == &"Chase":
			idle_for += STEP
		if now == &"Attack" and state_before != &"Attack":
			used.append(_boss.plan)
			if absf(distance - clampf(distance, _boss.plan.range_min, _boss.plan.range_max)) > RANGE_SLACK:
				off_range += 1
			if not rests.is_empty() or used.size() > 1:
				gaps.append(idle_for)
			rests.append(idle_for)
			idle_for = 0.0
		state_before = now
	_steer(Vector3.ZERO)
	var counts: Dictionary[StringName, int] = {}
	var repeats := 0
	var wrong_phase := 0
	for i: int in used.size():
		counts[used[i].id] = counts.get(used[i].id, 0) + 1
		if i >= 2 and used[i] == used[i - 1] and used[i] == used[i - 2]:
			repeats += 1
		if not used[i].phase.is_empty() and not used[i].phase.has(phase):
			wrong_phase += 1
	check(used.size() >= 7, "ra %d chiêu: %s" % [used.size(), str(counts)])
	# Áp sát ở phase 1 thì ngoài vồ và quật đuôi chỉ còn lặn, hiếm khi bốc trúng
	var kinds := 4 if phase == 2 else 2 if close else 3
	check(counts.size() >= kinds, "%d chiêu khác nhau" % counts.size())
	check(repeats == 0 and wrong_phase == 0 and off_range == 0, "không lặp quá hai lần (%d), đúng phase (%d), đúng khoảng cách (%d)" % [
			repeats, wrong_phase, off_range])
	var shortest: float = gaps.min()
	check(shortest >= player.balance.boss_rest_min[phase - 1] - 0.05, "khoảng thở ngắn nhất %.2f giây, dài nhất %.2f" % [shortest, gaps.max()])
	# Áp sát thì lúc nào cũng có chiêu dùng được; chạy ra xa thì boss còn phải đuổi theo
	var allowed := player.balance.boss_rest_max[phase - 1] + 0.5 if close else 5.0
	check(gaps.max() < allowed, "không đứng ngây ra quá %.1f giây" % allowed)
	check(longest <= player.balance.boss_pressure_max + 0.3, "ép liền lâu nhất %.1f giây (kể cả lúc chớp)" % longest)


func _check_phase() -> void:
	print("Còn 50% máu: gầm, bất tử 2 giây, đẩy lùi 2 m, xóa hồi chiêu, nước dâng")
	await _pause_boss()
	_boss.health.setup(5000.0)
	_boss.health.apply_damage(_blow(2499.0))
	player.set_invincible(false)
	# Dời boss trước, để nó không đứng sẵn ở chỗ sắp đặt người chơi mà đẩy lệch đi
	_boss.global_position = Vector3(0, 0.03, 0)
	await ticks(2)
	await reset_player(Vector3(0, 0.05, 3.0))
	var from := _flat(player.global_position)
	_boss._cooldowns[&"atk_ha_ba_lan"] = 9.0
	check(_boss.current_phase == 1 and not _boss.has_pending_phase(), "2.501 máu: vẫn phase 1")
	var phases: Array[int] = []
	var on_phase := func(phase: int) -> void: phases.append(phase)
	_boss.phase_changed.connect(on_phase)
	_boss.hurtbox.receive(_blow(1.0))
	await ticks(2)
	check(phases == ([2] as Array[int]) and _boss_state() == &"Roar", "2.500 máu: sang phase 2, gầm ngay")
	check(_boss.cooldown_left(_boss.data.attacks[3]) == 0.0, "hồi chiêu xóa hết")
	var time := 2 * STEP
	var hits := 0
	while _boss_state() == &"Roar" and time < 5.0:
		if _boss.hurtbox.receive(_blow(10.0)):
			hits += 1
		await physics_frame
		time += STEP
	check(near(time, 2.0, 0.08) and hits == 0, "bất tử %.2f giây" % time)
	var pushed := _flat(player.global_position).distance_to(from)
	check(near(pushed, 2.0, 0.15) and player.health.current == player.health.max_health, "bị đẩy ra %.2f m, không mất máu" % pushed)
	_boss.phase_changed.disconnect(on_phase)
	check(near(_arena.music.get_sync_stream_volume(1), 0.0, 6.0), "lớp trống vào nhạc (%.0f dB)" % _arena.music.get_sync_stream_volume(1))
	check(((_boss as HaBa).model.get_node("%Marks") as Node3D).visible, "vằn trên thân sáng lên")
	# Không gầm lại lần nữa
	_boss.hurtbox.receive(_blow(10.0))
	await ticks(2)
	check(_boss_state() != &"Roar" and _boss.current_phase == 2, "chỉ sang phase một lần")


func _check_water() -> void:
	print("Nước sâu ở vòng ngoài: chạy chậm 30%, né ngắn 20%; đảo giữa vẫn khô")
	await _pause_boss()
	player.set_invincible(true)
	await game_time(1.5)
	_boss.global_position = Vector3(0, 0.03, -8)
	for case: Array in [[Vector3(-3.0, 0.05, 2.0), 5.0, 3.5, "trên đảo"], [Vector3(-3.0, 0, 9.2), 3.5, 2.8, "dưới nước"]]:
		var at: Vector3 = case[0]
		at.y = ArenaFloor.height_at(Vector2(at.x, at.z).length()) + 0.05
		await reset_player(at)
		await ticks(10)
		_steer(Vector3.RIGHT)
		await ticks(20)
		var from := player.global_position
		await ticks(30)
		var speed := _flat(player.global_position - from).length() * 2.0
		check(near(speed, case[1], 0.2), "%s: chạy %.2f m/giây" % [case[3], speed])
		_steer(Vector3.ZERO)
		await wait_state(["Idle"])
		await reset_player(at)
		await ticks(10)
		_steer(Vector3.RIGHT)
		await ticks(1)
		from = player.global_position
		player.buffer.push(&"dodge", 0.2)
		await wait_state(["Dodge"], 20)
		_steer(Vector3.ZERO)
		await wait_state(["Idle", "Move"], 90)
		var dodged := _flat(player.global_position - from).length()
		check(near(dodged, case[2], 0.25), "%s: né %.2f m" % [case[3], dodged])
	player.set_invincible(false)
	_boss.machine.transition_to(&"Chase")


func _check_poise() -> void:
	print("Phá Thế: choáng 3 giây, Đoạt Mệnh một lần, Thế tối đa tăng 15% mỗi lần")
	await _pause_boss()
	_boss.health.setup(5000.0)
	await park_player(Vector3(0, 0.05, 9))
	_boss.global_position = Vector3(0, 0.03, 0)
	# Vật lý còn thấy boss ở chỗ cũ thêm một nhịp: đặt người chơi vào ngay thì có lúc bị đẩy ra ngoài tầm
	await ticks(2)
	await reset_player(Vector3(0, 0.05, 2.4), Vector3.FORWARD)
	check(_boss.poise.max_poise == 300.0, "Thế 300")
	_boss.poise.add(299.0)
	_boss.hurtbox.receive(_blow(1.0, 1.0))
	await ticks(2)
	check(_boss_state() == &"Stagger" and near(_boss.poise.stagger_left, 3.0, 0.1), "choáng %.1f giây" % _boss.poise.stagger_left)
	var full := _boss.health.current
	var gap := _flat(player.global_position - _boss.global_position).length()
	await tap(&"attack")
	check(state() == "Execution", "cách %.2f m vẫn Đoạt Mệnh được vì thân to (%s)" % [gap, state()])
	await wait_state(["Idle"])
	var expected := DamageCalculator.after_defense(player.attack_power() * EXECUTION.motion_value, 60.0)
	check(near(full - _boss.health.current, expected, 0.5), "mất %.0f máu" % (full - _boss.health.current))
	check(_highest_foot() < 0.3, "không ai văng lên")
	await wait_until(func() -> bool: return _boss_state() == &"Chase")
	check(near(_boss.poise.max_poise, 345.0, 0.1) and _boss.poise.current == 0.0, "tỉnh lại: Thế tối đa %.0f" % _boss.poise.max_poise)
	await _pause_boss()
	_boss.poise.add(345.0)
	_boss.machine.transition_to(&"Stagger")
	await wait_until(func() -> bool: return _boss_state() == &"Chase")
	check(near(_boss.poise.max_poise, 396.75, 0.1), "lần nữa: %.0f" % _boss.poise.max_poise)


func _check_phase_while_staggered() -> void:
	print("Tụt qua mốc 50% lúc đang choáng: hết choáng mới gầm")
	await _pause_boss()
	_boss.reset_fight()
	await ticks(2)
	check(_boss.current_phase == 1 and _boss.health.current == 5000.0 and _boss.poise.max_poise == 300.0, "đưa boss về như đầu trận")
	_boss.start_fight(player)
	await wait_until(func() -> bool: return _boss_state() == &"Chase")
	_boss.poise.add(299.0)
	_boss.hurtbox.receive(_blow(2600.0, 1.0))
	await ticks(3)
	check(_boss_state() == &"Stagger" and _boss.current_phase == 1, "vẫn choáng")
	var time := 0.0
	while _boss_state() == &"Stagger" and time < 6.0:
		await physics_frame
		time += STEP * Engine.time_scale
	await ticks(2)
	check(near(time, 3.0, 0.1) and _boss_state() == &"Roar" and _boss.current_phase == 2, "sau %.1f giây thì gầm" % time)


func _check_defeat() -> void:
	print("Người chơi thua: Tàn Niệm trước cửa sương, boss đầy máu ở giữa, vào lại đánh được")
	GameState.rest_at(&"ld_test_01")
	GameState.add_linh_thach(700)
	player.set_invincible(false)
	await reset_player(Vector3(0, 0.05, 4))
	await wait_until(func() -> bool: return _boss_state() == &"Chase")
	player.hurtbox.receive(info(9999.0))
	await ticks(3)
	check(state() == "Dead", "gục")
	await wait_until(func() -> bool: return _boss_state() == &"Idle", 600)
	check(_boss_state() == &"Idle", "boss thôi đánh")
	await wait_state(["Idle"], 900)
	var astray := _flat(_level.camera_rig.global_position - player.global_position).length()
	check(astray < 0.1, "đứng dậy: camera ở ngay chỗ người chơi (lệch %.2f m)" % astray)
	await ticks(5)
	check(not _arena.in_fight and not _gate().is_closed(), "cửa sương mở")
	check(_boss.health.current == 5000.0 and _boss.current_phase == 1 and _boss.global_position.distance_to(_boss.home) < 0.05, "boss đầy máu, về giữa, phase 1")
	check(not _boss.hurtbox.receive(_blow(10.0)), "chưa vào thì không đánh được")
	var wisp: TanNiem = null
	for node: Node in arena.get_children():
		if node is TanNiem:
			wisp = node
	check(wisp != null and GameState.tan_niem_amount == 700, "Tàn Niệm %d Linh Thạch" % GameState.tan_niem_amount)
	check(wisp != null and wisp.global_position.z > 13.5, "nằm ngoài cửa sương (z %.1f)" % (wisp.global_position.z if wisp != null else 0.0))
	await game_time(1.2)
	check(not _bar().visible and AudioManager.current_music() != _arena.music, "thanh boss và nhạc trận tắt")
	check(_level.camera_rig.partner == null, "camera thôi ngó boss")
	check(_arena.surface_height(Vector3(0, 0, 9.4)) < -0.3, "nước rút")
	await reset_player(Vector3(0, 0.05, 14.6))
	await ticks(5)
	check(GameState.linh_thach == 700 and not _arena.in_fight, "nhặt lại mà không phải vào trận")
	await reset_player(SIDE_ENTRY + Vector3.UP * (ArenaFloor.height_at(SIDE_ENTRY.length()) + 0.05))
	await wait_until(func() -> bool: return _arena.in_fight, 60)
	check(_arena.in_fight and _boss_state() == &"Roar" and _gate().is_closed(), "vào lại men theo mép: trận mới")


func _check_victory() -> void:
	print("Hạ boss: 1.600 Linh Thạch, cửa mở, nước rút")
	await wait_until(func() -> bool: return _boss_state() == &"Chase")
	var beaten: Array[StringName] = []
	var on_beaten := func(id: StringName) -> void: beaten.append(id)
	EventBus.boss_defeated.connect(on_beaten)
	var before := GameState.linh_thach
	# Còn 300 máu, và phần máu nhạt đã tụt theo kịp
	_boss.health.apply_damage(_blow(4700.0))
	(_bar().get_node("%BossLag") as ProgressBar).value = 300.0
	_boss.hurtbox.receive(_blow(999.0))
	await ticks(5)
	EventBus.boss_defeated.disconnect(on_beaten)
	check(beaten == ([BOSS_ID] as Array[StringName]) and GameState.has_flag(BOSS_ID), "ghi nhớ đã hạ")
	check(GameState.linh_thach - before == 1600, "được %d Linh Thạch" % (GameState.linh_thach - before))
	check(not _arena.in_fight and not _gate().is_closed(), "cửa mở")
	check(AudioManager.current_music() == _arena.victory, "nhạc thắng trận")
	await game_time(1.1)
	check(_bar().visible and _bar().modulate.a > 0.95 and (_bar().get_node("%BossLag") as ProgressBar).value < 1.0, "thanh boss còn đứng lại tới khi phần máu nhạt cạn hết")
	await game_time(3.0)
	check(not is_instance_valid(_boss) and not _bar().visible, "xác chìm xuống, thanh boss ẩn")
	var table := arena.get_node("ResultMenu") as ResultMenu
	await wait_until(func() -> bool: return table.visible, 300)
	var first := table.get_node("%Buttons").get_child(0) as Button
	await wait_until(func() -> bool: return not first.disabled, 300)
	check(first.text == "Ở lại" and first.has_focus(), "bảng kết quả: nút đầu là %s" % first.text)
	first.pressed.emit()
	await ticks(5)
	check(not table.visible and not get_tree().paused and get_tree().current_scene == arena, "chọn thì chơi tiếp trong cảnh, còn đi nhặt đồ và chế tạo")
	for from: Vector3 in [Vector3(0, 0.05, 4), Vector3(-5, 0.05, 6)]:
		await reset_player(from)
		check(await walk_to(Vector3(0, 0, 15)), "từ %.0v đi bộ ra khỏi đấu trường (tới %.1v)" % [from, player.global_position])


func _check_gone() -> void:
	print("Boss đã hạ thì không sống lại")
	GameState.rest_at(&"ld_test_01")
	await reset_player(Vector3(0, 0.05, 14.6))
	await reset_player(ENTRY)
	await ticks(20)
	check(_arena.boss == null and not _arena.in_fight and not _gate().is_closed(), "nghỉ rồi vào lại: đấu trường trống")
	var fresh := (load(scene_path()) as PackedScene).instantiate() as Level
	arena.queue_free()
	await ticks(2)
	root.add_child(fresh)
	arena = fresh
	await ticks(5)
	check((fresh.get_node("ArenaHaBa") as BossArena).boss == null, "vào lại khu cũng không có")
	player = fresh.get_node("Player") as Player
	GameState.reset()


## Boss đứng yên, không ra chiêu.
func _pause_boss() -> void:
	_boss.machine.transition_to(&"Idle")
	await ticks(2)


func _boss_state() -> StringName:
	return _boss.machine.current.name if is_instance_valid(_boss) else &""


func _gate() -> FogGate:
	return _arena.get_node("%FogGate") as FogGate


func _bar() -> BossBar:
	return arena.get_node("HUD/Status/BossBar") as BossBar


func _health_bar() -> ProgressBar:
	return _bar().get_node("%BossHealth") as ProgressBar


func _steer(direction: Vector3) -> void:
	var flat := _flat(direction)
	flat = flat.normalized() if flat.length() > 0.01 else Vector3.ZERO
	var right := _flat(get_viewport().get_camera_3d().global_basis.x).normalized()
	var x := flat.dot(right)
	var y := flat.dot(right.cross(Vector3.UP))
	for axis: Array in [[&"move_right", x], [&"move_left", -x], [&"move_down", y], [&"move_up", -y]]:
		if (axis[1] as float) > 0.001:
			Input.action_press(axis[0], axis[1])
		else:
			Input.action_release(axis[0])


func _blow(amount: float, poise := 0.0) -> DamageInfo:
	var blow := info(amount, Vector3.FORWARD, 0.0)
	blow.poise_damage = poise
	blow.source = player
	return blow


func _highest_foot() -> float:
	return maxf(player.global_position.y, _boss.global_position.y)


func _flat(offset: Vector3) -> Vector3:
	return Vector3(offset.x, 0.0, offset.z)
