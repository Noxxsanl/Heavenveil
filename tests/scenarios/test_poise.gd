extends "kit.gd"
## Thế, Phá Thế và Đoạt Mệnh trên Thủy tặc tinh anh (S4-02; docs/dac-ta/chien-dau.md, mục 8).
## Chạy thêm --fixed-fps 60.

const ELITE := preload("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn")
const THUY_TAC := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")
const EXECUTION := preload("res://data/attacks/atk_doat_menh.tres")
const EXECUTION_DAMAGE := 470.4


func run() -> void:
	arena.get_node("Training").free()
	await _check_build_up()
	await _check_break()
	await _check_execution()
	await _check_out_of_reach()
	await _check_who_can()
	await _check_death_blow()
	await _check_late_execution()
	await _check_chain()
	await _check_real_fight()
	await _check_red_flash()


func _check_build_up() -> void:
	print("Thế đầy dần theo đòn, ngừng đánh thì giảm")
	var elite := await _elite(Vector3(0, 0, 1.4))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	check(elite.poise.max_poise == 80.0 and elite.health.current == 1125.0, "Khí Huyết 1.125, Thế 80")
	var levels: Array[float] = []
	elite.hurtbox.hit_received.connect(func(_info: DamageInfo) -> void: levels.append(elite.poise.current))
	await _combo(3)
	await wait_state(["Idle"])
	check(levels == ([10.0, 22.0, 47.0] as Array[float]), "ba nhát của combo: Thế %s" % str(levels))
	check(elite.machine.current.name != &"Hurt", "có thanh Thế thì không khựng")
	var bars := elite.get_node("EnemyBars") as EnemyBars
	check((bars.get_node("%PoiseBar") as Control).visible, "hiện thanh Thế")
	elite.poise.add(0.001)
	await game_time(1.9)
	check(near(elite.poise.current, 47.0, 0.1), "1,9 giây sau: chưa giảm")
	await game_time(1.1)
	check(near(elite.poise.current, 35.0, 0.5), "3 giây sau: còn %.1f" % elite.poise.current)
	await clear_enemies()


func _check_break() -> void:
	print("Thế đầy: choáng 2,5 giây, khựng hình 0,10 giây, rung 0,50, tiếng cồng")
	var elite := await _elite(Vector3(0, 0, 1.4))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.set_invincible(true)
	unfreeze(elite)
	elite.poise.add(75.0)
	var shakes: Array[float] = []
	var on_shake := func(amount: float) -> void: shakes.append(amount)
	player.shaken.connect(on_shake)
	send(&"attack", true)
	await physics_frame
	send(&"attack", false)
	await wait_until(func() -> bool: return _in_state(elite, &"Stagger"))
	check((elite.get_node("%BreakSound") as AudioStreamPlayer3D).playing, "tiếng cồng")
	check(not elite.committed and elite.hitbox.shape_node.disabled, "đòn đang ra của nó bị cắt")
	var started := Time.get_ticks_msec()
	while Engine.time_scale < 0.1:
		await process_frame
	var pause := Time.get_ticks_msec() - started
	check(pause >= 80 and pause <= 130, "khựng hình %d mili giây" % pause)
	check(shakes == ([0.5] as Array[float]), "rung %s" % str(shakes))
	player.shaken.disconnect(on_shake)
	await wait_state(["Idle"])
	var before := elite.poise.current
	elite.hurtbox.receive(_blow(10.0, 40.0))
	await ticks(2)
	check(elite.poise.current < before, "đang choáng thì đòn không cộng Thế")
	var left := elite.poise.stagger_left
	var time := 2.5 - left
	while elite.machine.current.name == &"Stagger" and time < 4.0:
		await physics_frame
		time += Engine.time_scale / 60.0
	check(near(time, 2.5, 0.06), "choáng %.2f giây" % time)
	var next := elite.machine.current.name
	check(elite.poise.current == 0.0 and next in [&"Chase", &"Attack"], "hết choáng: Thế về 0, đánh tiếp (%s)" % next)
	check(elite.hit_flash.tint.a == 0.0, "hết nhấp nháy")
	player.set_invincible(false)
	await clear_enemies()


func _check_execution() -> void:
	print("Đoạt Mệnh từ mọi phía, trong 2,0 m")
	# Người chơi đứng ở góc này so với mặt con quái, cách chừng này mét, và đang nhìn đi chỗ khác
	for case: Array in [[0.0, 1.95], [90.0, 1.5], [180.0, 1.9], [-45.0, 0.75]]:
		var angle: float = case[0]
		var distance: float = case[1]
		await reset_player(Vector3(0, 0, -6))
		var elite := await _elite(Vector3.ZERO)
		var side := elite.facing.rotated(Vector3.UP, deg_to_rad(angle))
		await reset_player(side * distance, side)
		await _stagger(elite)
		var full := elite.health.current
		var hits: Array[DamageInfo] = []
		elite.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void: hits.append(hit))
		await tap(&"attack")
		var place := "góc %.0f°, cách %.2f m" % [angle, distance]
		check(state() == "Execution", place + ": ra Đoạt Mệnh")
		check(not player.hurtbox.receive(info(50.0)), "bất tử trong lúc ra đòn")
		var frames := 0
		while state() == "Execution":
			frames = maxi(frames, player.action.frame())
			await physics_frame
		check(frames >= 53 and frames <= 54, "dài %d khung" % frames)
		check(
				hits.size() == 1 and near(full - elite.health.current, EXECUTION_DAMAGE, 0.5),
				"trúng một lần, mất %.1f máu" % (full - elite.health.current))
		var gap := _flat(elite.global_position - player.global_position).length()
		check(near(gap, 1.1, 0.06), "đứng cách %.2f m" % gap)
		check(elite.machine.current.name == &"Stagger", "người chơi xong đòn thì nó vẫn còn choáng")
		check(player.hurtbox.receive(info(1.0)), "xong đòn thì hết bất tử")
		await wait_state(["Idle"])
		await tap(&"attack")
		check(state() == "Attack", "mỗi lần choáng chỉ một Đoạt Mệnh")
		await wait_state(["Idle"])
		await clear_enemies()


func _check_out_of_reach() -> void:
	print("Ngoài tầm, có vách che, hoặc không choáng thì ra đòn thường")
	var elite := await _elite(Vector3(0, 0, 2.15))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await _stagger(elite)
	await tap(&"attack")
	check(state() == "Attack", "cách 2,15 m: chém thường (%s, %s)" % [state(), elite.global_position - player.global_position])
	await wait_state(["Idle"])
	elite.global_position = Vector3(-6.5, 0, 7.4)
	await reset_player(Vector3(-6.5, 0, 5.6), Vector3.BACK)
	await _stagger(elite)
	await tap(&"attack")
	check(state() == "Attack", "trụ đá ở giữa: chém thường")
	await wait_state(["Idle"])
	await clear_enemies()
	var common := await spawn_enemy(THUY_TAC, Vector3(0, 0, 1.4))
	freeze(common)
	await reset_player(Vector3.ZERO, Vector3.BACK)
	for i: int in 3:
		common.hurtbox.receive(_blow(1.0, 50.0))
	check(not common.poise.is_broken() and not common.can_be_executed(), "quái thường không có Thế")
	var bars := common.get_node("EnemyBars") as EnemyBars
	check(not (bars.get_node("%PoiseBar") as Control).visible, "quái thường không hiện thanh Thế")
	await clear_enemies()


func _check_who_can() -> void:
	print("Hai con cùng choáng: chọn con gần hơn; vừa Né Chuẩn vẫn ưu tiên Đoạt Mệnh")
	var far_one := await _elite(Vector3(0, 0, 1.9))
	var near_one := await _elite(Vector3(-1.2, 0, 0))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await _stagger(far_one)
	await _stagger(near_one)
	player.counter_left = 1.0
	await tap(&"attack")
	check(state() == "Execution" and near_one.executed and not far_one.executed, "đâm con cách 1,2 m")
	await wait_state(["Idle"])
	await tap(&"attack")
	check(state() == "Execution" and far_one.executed, "đánh tiếp thì tới con kia (%s, %s, choáng còn %.1f)" % [state(), far_one.global_position - player.global_position, far_one.poise.stagger_left])
	await wait_state(["Idle"])
	await clear_enemies()


func _check_death_blow() -> void:
	print("Chết vì Đoạt Mệnh: rút kiếm ra rồi mới ngã")
	var elite := await _elite(Vector3(0, 0, 1.2))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	elite.health.apply_damage(_blow(800.0, 0.0))
	await _stagger(elite)
	await tap(&"attack")
	await wait_until(func() -> bool: return _in_state(elite, &"Dead"))
	check(elite.action.assigned_animation == &"executed", "vừa chết: còn đứng trên lưỡi kiếm")
	await wait_until(func() -> bool: return elite.action.assigned_animation != &"executed")
	check(player.action.frame() >= 32 and player.action.frame() <= 35, "ngã lúc người chơi rút kiếm, khung %d" % player.action.frame())
	check(elite.action.assigned_animation == &"dead" and state() == "Execution", "người chơi vẫn làm hết động tác")
	await wait_state(["Idle"])
	await game_time(3.5)
	check(not is_instance_valid(elite), "xác biến mất")
	await clear_enemies()


## Bị đâm từ sau lưng, tỉnh lại ngay khi hết động tác chịu đòn; còn đang xoay về phía người chơi, chưa làm
## động tác nào khác, thì bị đòn thường hạ.
func _check_late_execution() -> void:
	print("Đoạt Mệnh lúc choáng sắp hết, rồi hạ bằng đòn thường: vẫn ngã và biến mất")
	var elite := await _elite(Vector3(0, 0, -1.4))
	await reset_player(Vector3.ZERO, Vector3.FORWARD)
	await _stagger(elite)
	await wait_until(func() -> bool: return elite.poise.stagger_left < 0.5)
	await tap(&"attack")
	await wait_until(func() -> bool: return elite.executed and not _in_state(elite, &"Stagger"))
	check(elite.action.assigned_animation == &"executed", "vừa tỉnh, đang %s" % elite.machine.current.name)
	elite.hurtbox.receive(_blow(9999.0, 0.0))
	await ticks(3)
	check(_in_state(elite, &"Dead") and elite.action.current_animation == &"dead", "bị hạ thì ngã ngay")
	await game_time(3.0)
	check(not is_instance_valid(elite), "xác biến mất")
	await clear_enemies()


## Bài chuẩn của đặc tả: hai combo đủ rồi Đoạt Mệnh thì vừa đủ hạ.
func _check_chain() -> void:
	print("Từ đầy máu: hai combo rồi Đoạt Mệnh")
	var elite := await _elite(Vector3(0, 0, 1.4))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var hits: Array[DamageInfo] = []
	var broke: Array[bool] = []
	elite.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void:
		hits.append(hit)
		broke.append(hit.broke_poise))
	await _combo(3)
	await wait_state(["Idle"])
	await _combo(3)
	await wait_until(func() -> bool: return _in_state(elite, &"Stagger"))
	unfreeze(elite)
	check(
			hits.size() == 6 and broke == ([false, false, false, false, false, true] as Array[bool]),
			"vỡ Thế ở nhát thứ %d" % hits.size())
	await wait_state(["Idle"])
	await tap(&"attack")
	await wait_state(["Idle"])
	var total := 0.0
	for hit: DamageInfo in hits:
		total += hit.amount
	check(hits.size() == 7 and hits[6].attack == EXECUTION, "nhát thứ bảy là Đoạt Mệnh")
	check(elite.health.is_dead(), "hạ được: tổng %.0f sát thương trên 1.125 máu" % total)
	await clear_enemies()


## Đánh thật với AI của nó: đuổi theo, đánh tới khi vỡ Thế, Đoạt Mệnh, đánh tiếp tới chết.
func _check_real_fight() -> void:
	print("Đánh thật với tinh anh, người chơi bất tử để đo thời gian")
	var elite := await _elite(Vector3(0, 0, 4))
	unfreeze(elite)
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.set_invincible(true)
	var seen: Dictionary[StringName, int] = {}
	elite.machine.state_changed.connect(func(_from: StringName, to: StringName) -> void:
		seen[to] = seen.get(to, 0) + 1)
	var executions: Array[int] = [0]
	player.machine.state_changed.connect(func(_from: StringName, to: StringName) -> void:
		if to == &"Execution":
			executions[0] += 1)
	var time := 0.0
	while is_instance_valid(elite) and not elite.health.is_dead() and time < 60.0:
		var toward := _flat(elite.global_position - player.global_position)
		_press_toward(toward if toward.length() > 1.7 else Vector3.ZERO)
		if toward.length() <= 2.2 and state() != "Execution":
			await tap(&"attack", 2)
			time += 2.0 * Engine.time_scale / 60.0
		await physics_frame
		time += Engine.time_scale / 60.0
	_press_toward(Vector3.ZERO)
	check(elite.health.is_dead(), "hạ sau %.0f giây" % time)
	check(seen.get(&"Stagger", 0) >= 1 and executions[0] >= 1, "vỡ Thế %d lần, Đoạt Mệnh %d lần" % [
			seen.get(&"Stagger", 0), executions[0]])
	check(seen.get(&"Attack", 0) >= 1 and seen.get(&"Hurt", 0) == 0, "nó ra %d đòn, không lần nào khựng" % seen.get(&"Attack", 0))
	player.set_invincible(false)
	await reset_player(Vector3(0, 0, -6))
	await clear_enemies()


func _check_red_flash() -> void:
	print("Đòn đỏ: tia đỏ dài hơn và có âm trầm")
	var red := (load("res://data/attacks/atk_thuy_tac_chem.tres") as AttackData).duplicate() as AttackData
	red.red = true
	red.flash_before_f = 24
	var attacks: Array[AttackData] = [red]
	var elite := await spawn_enemy(ELITE, Vector3(0, 0, 1.8), Vector3.FORWARD, attacks)
	await reset_player(Vector3.ZERO, Vector3.BACK)
	elite.notice(player)
	await wait_until(elite.telegraph.is_flashing)
	var glint := elite.telegraph.get_node("%Glint") as MeshInstance3D
	check(elite.telegraph.is_flashing() and elite.action.frame() == red.startup_f - 24, "chớp trước 24 khung")
	check(glint.get_instance_shader_parameter(&"color") == Telegraph.RED, "tia màu đỏ")
	check((elite.telegraph.get_node("%RedSound") as AudioStreamPlayer3D).playing, "có âm trầm")
	await clear_enemies()


## Con tinh anh đứng im, quay mặt về −Z; unfreeze() để nó đánh.
func _elite(at: Vector3) -> EnemyBase:
	var elite := await spawn_enemy(ELITE, at, Vector3.FORWARD)
	freeze(elite)
	return elite


## Làm choáng ngay.
func _stagger(elite: EnemyBase) -> void:
	unfreeze(elite)
	elite.poise.setup(80.0, 2.5)
	elite.hurtbox.receive(_blow(0.0, 100.0))
	await ticks(2)


## Bấm Đánh đúng nhịp nối đòn, đủ count nhát.
func _combo(count: int) -> void:
	for i: int in count:
		await tap(&"attack")
		await wait_until(func() -> bool:
			return player.machine.current.get("_attack") == player.combo[i] and player.action.frame() >= 8)


func _in_state(enemy: EnemyBase, state_name: StringName) -> bool:
	return enemy.machine.current.name == state_name


func _press_toward(direction: Vector3) -> void:
	var view := player._view_basis()
	var wanted: Dictionary[StringName, bool] = {
		&"move_right": direction.dot(view.x) > 0.4, &"move_left": direction.dot(view.x) < -0.4,
		&"move_down": direction.dot(view.z) > 0.4, &"move_up": direction.dot(view.z) < -0.4}
	for action: StringName in wanted:
		if Input.is_action_pressed(action) != wanted[action]:
			send(action, wanted[action])


func _blow(amount: float, poise: float) -> DamageInfo:
	var result := info(amount, Vector3.BACK)
	result.poise_damage = poise
	result.source = player
	return result


func _flat(offset: Vector3) -> Vector3:
	return Vector3(offset.x, 0.0, offset.z)
