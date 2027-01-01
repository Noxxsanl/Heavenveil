extends "kit.gd"
## Linh Lực, Bí Kỹ Nhất Thiểm, phép Hỏa Phù (S5-07; docs/dac-ta/chien-dau.md, mục 7 và 10) và
## vách chặn đòn (QĐ-031). Chạy thêm --fixed-fps 60.

const THUY_TAC := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")
const ELITE := preload("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn")
const SLASH := preload("res://data/attacks/atk_thuy_tac_chem.tres")
## Vách đá cao 1 m ở x 6,5, z 5–6; trụ đá cao 2 m ở x −6,5, z 6–7.
const LOW_WALL_X := 6.5
const PILLAR_X := -6.5


func run() -> void:
	arena.get_node("Training").free()
	teach(&"spl_hoa_phu")
	await _check_mana_gain()
	await _check_art()
	await _check_art_through()
	await _check_art_alive()
	await _check_art_wall()
	await _check_art_kill()
	await _check_art_cancel()
	await _check_art_refused()
	await _check_cast()
	await _check_cast_impact()
	await _check_cast_range()
	await _check_cast_point_blank()
	await _check_cast_interrupted()
	await _check_cast_refused()
	await _check_cast_aim()
	await _check_walls()
	await _check_enemy_walls()


func _check_mana_gain() -> void:
	print("Linh Lực: ngừng tiêu 2 giây thì tự hồi, trúng đòn thì hồi theo từng đòn")
	var elite := await _target(ELITE, Vector3(0, 0, 1.4))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.mana.try_spend(60.0)
	await game_time(1.9)
	check(player.mana.current == 90.0, "1,9 giây sau vẫn %.0f" % player.mana.current)
	await game_time(1.1)
	check(near(player.mana.current, 94.0, 0.2), "3 giây sau: %.1f, mỗi giây hồi 4" % player.mana.current)
	# Tiêu thêm một chút để việc tự hồi đứng lại trong lúc đo từng nhát
	player.mana.try_spend(player.mana.current - 90.0)
	var gains: Array[float] = []
	var before := 90.0
	for i: int in 3:
		send(&"attack", true)
		await ticks(2)
		send(&"attack", false)
		var last := before
		await wait_until(func() -> bool: return player.mana.current != last)
		gains.append(player.mana.current - before)
		before = player.mana.current
	check(gains == ([4.0, 4.0, 6.0] as Array[float]), "ba nhát trúng hồi %s" % str(gains))
	await wait_state(["Idle"])
	elite.global_position = Vector3(0, 0, 8)
	await tap(&"attack")
	await wait_state(["Idle"])
	check(player.mana.current < before + 4.0, "đánh hụt thì chỉ có phần tự hồi")
	await clear_enemies()


func _check_art() -> void:
	print("Nhất Thiểm: trừ 20 lúc bấm, lướt 4 m trong 9 khung")
	await reset_player(Vector3(0, 0, -4), Vector3.BACK)
	await tap(&"art", 1, "pad")
	await wait_state(["Art"], 10)
	check(state() == "Art" and player.mana.current == 130.0, "%s, Linh Lực %.0f" % [state(), player.mana.current])
	var from := player.global_position
	var first := -1
	var last := -1
	var at := from
	while state() == "Art":
		await physics_frame
		if player.global_position.distance_to(at) > 0.05:
			first = player.action.frame() if first < 0 else first
			last = player.action.frame()
		at = player.global_position
	var moved := player.global_position - from
	check(near(moved.z, 4.0, 0.12) and absf(moved.x) < 0.01, "đi %.2f m" % moved.z)
	check(first >= 6 and last <= 17, "lướt từ khung %d tới %d" % [first, last])


func _check_art_through() -> void:
	print("Nhất Thiểm xuyên qua địch, mỗi con một nhát; vách thì chặn lại")
	var one := await _target(ELITE, Vector3(0, 0, -2.4))
	var two := await _target(ELITE, Vector3(0.3, 0, -1.0))
	await reset_player(Vector3(0, 0, -4), Vector3.BACK)
	var hits: Array[DamageInfo] = []
	for elite: EnemyBase in [one, two]:
		elite.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void: hits.append(hit))
	await tap(&"art", 1, "pad")
	await wait_state(["Art"], 10)
	await wait_state(["Idle"])
	var amount := DamageCalculator.after_defense(player.attack_power() * 1.5, one.data.defense)
	check(hits.size() == 2 and near(hits[0].amount, amount, 0.01) and hits[0].poise_damage == 30.0,
			"trúng %d nhát, mỗi nhát %.1f máu" % [hits.size(), amount])
	check(player.global_position.z > -0.6, "ra phía sau cả hai (z %.2f)" % player.global_position.z)
	check(player.get_collision_mask_value(3), "xong thì địch lại cản đường")
	check(player.global_position.y < 0.05, "không bị hất lên")
	await clear_enemies()
	await reset_player(Vector3(PILLAR_X, 0, 4.0), Vector3.BACK)
	await tap(&"art", 1, "pad")
	await wait_state(["Art"], 10)
	await wait_state(["Idle"])
	check(player.global_position.z < 5.7, "trụ đá chặn lại ở z %.2f" % player.global_position.z)


## Địch đang hoạt động thì thân nó cũng tự lách ra khỏi vật cản, nên dễ bị đẩy đi trước mũi kiếm.
func _check_art_alive() -> void:
	print("Nhất Thiểm với địch đang hoạt động: lướt qua chứ không đẩy nó đi, dừng trong thân nó thì tách ra")
	for case: Array in [[THUY_TAC, 1.4], [THUY_TAC, 2.5], [ELITE, 1.4], [ELITE, 2.5], [ELITE, 3.9], [ELITE, 4.1]]:
		var gap: float = case[1]
		await reset_player(Vector3(0, 0, -4), Vector3.BACK)
		var enemy := await spawn_enemy(case[0], Vector3(0, 0, gap - 4.0))
		enemy.data.detect_range = 0.0
		enemy.forget()
		enemy.machine.transition_to(&"Idle")
		await ticks(5)
		var from := enemy.global_position.z
		await tap(&"art", 1, "pad")
		await wait_state(["Art"], 10)
		await wait_until(func() -> bool: return player.action.frame() >= 15, 60)
		# Quái thường bị cú chém đẩy lùi 0,8 m; tinh anh thì đứng vững
		var pushed := enemy.global_position.z - from
		var behind := player.global_position.z > enemy.global_position.z
		var highest := 0.0
		for i: int in 40:
			await physics_frame
			highest = maxf(highest, maxf(player.global_position.y, enemy.global_position.y))
		var offset := player.global_position - enemy.global_position
		check(pushed < (0.85 if case[0] == THUY_TAC else 0.05) and (behind or gap > 3.0) and highest < 0.05,
				"%s cách %.1f m: địch dời %.2f m, %s, cao nhất %.2f" % [enemy.data.id, gap, pushed, "ở lại phía sau" if behind else "còn phía trước", highest])
		check(Vector2(offset.x, offset.z).length() > 0.55 and player.get_collision_mask_value(3) and player.get_collision_exceptions().is_empty(),
				"xong thì hai bên lại cản nhau, cách %.2f m" % Vector2(offset.x, offset.z).length())
		await clear_enemies()


## Lướt xuyên địch đứng sát vách thì bị vách giữ lại ngay trong thân nó, lối ra thẳng cũng là vách.
func _check_art_wall() -> void:
	print("Nhất Thiểm vào địch đứng sát vách, trong góc vách: tự lách ra chỗ trống rồi đứng yên")
	# Góc vách: trụ đá ở phía trước, thêm hai bức hai bên
	var side := _wall(Vector3(PILLAR_X + 1.0, 0, 5.0), Vector3(0.5, 2, 2))
	var other := _wall(Vector3(PILLAR_X - 1.0, 0, 5.0), Vector3(0.5, 2, 2))
	for case: Array in [[5.2, 0], [5.45, 0], [5.2, 1], [5.45, 1], [5.2, 2], [5.45, 2]]:
		var walls: int = case[1]
		side.collision_layer = 1 if walls > 0 else 0
		other.collision_layer = 1 if walls > 1 else 0
		var enemy := await _target(ELITE, Vector3(PILLAR_X, 0, case[0]))
		await reset_player(Vector3(PILLAR_X, 0, 2.0), Vector3.BACK)
		await tap(&"art", 1, "pad")
		await wait_state(["Art"], 10)
		await wait_state(["Idle"])
		await ticks(60)
		var offset := player.global_position - enemy.global_position
		var speed := Vector2(player.velocity.x, player.velocity.z).length()
		check(Vector2(offset.x, offset.z).length() > 0.55 and player.get_collision_mask_value(3) and speed < 0.05,
				"cách trụ %.2f m, %d vách bên: hai thân cách %.2f m, còn chạy %.1f m/s" % [6.0 - enemy.global_position.z, walls, Vector2(offset.x, offset.z).length(), speed])
		await clear_enemies()
	side.queue_free()
	other.queue_free()
	await reset_player(Vector3(PILLAR_X, 0, 5.6), Vector3.BACK)
	player.shove(Vector3.BACK, 2.0)
	await ticks(6)
	check(Vector2(player.velocity.x, player.velocity.z).length() < 0.05, "bị xô vào vách thì đứng yên, không chạy tại chỗ")
	await ticks(20)


func _check_art_kill() -> void:
	print("Nhất Thiểm hạ địch: xác nó thôi cản, không còn sót ngoại lệ va chạm")
	var enemy := await _target(THUY_TAC, Vector3(0, 0, -2.4))
	enemy.health.current = 1.0
	await reset_player(Vector3(0, 0, -4), Vector3.BACK)
	await tap(&"art", 1, "pad")
	await wait_state(["Art"], 10)
	await wait_state(["Idle"])
	await ticks(5)
	check(enemy.health.is_dead() and player.get_collision_exceptions().is_empty() and player.get_collision_mask_value(3),
			"địch chết giữa lúc lướt: còn %d ngoại lệ" % player.get_collision_exceptions().size())
	await clear_enemies()


func _check_art_cancel() -> void:
	print("Nhất Thiểm: hết khung hiệu lực mới né được, hướng theo cần")
	await reset_player(Vector3(0, 0, -4), Vector3.BACK)
	await tap(&"art", 1, "pad")
	await wait_state(["Art"], 10)
	await ticks(6)
	await tap(&"dodge", 2)
	var left_at := 0
	while state() == "Art":
		left_at = player.action.frame()
		await physics_frame
	check(state() == "Dodge" and near(left_at, 15, 1), "bấm né giữa lúc lướt: khung %d mới né" % left_at)
	await wait_state(["Idle"])
	await reset_player(Vector3.ZERO, Vector3.BACK)
	send(&"move_right", true)
	await ticks(2)
	await tap(&"art", 1, "pad")
	await wait_state(["Art"], 10)
	var wanted := player.move_direction().normalized()
	check(player.facing.angle_to(wanted) < 0.02, "chém về hướng đang bấm")
	send(&"move_right", false)
	await wait_state(["Idle", "Move"])


func _check_art_refused() -> void:
	print("Thiếu Linh Lực: không ra chiêu, thanh nháy và có tiếng")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.mana.try_spend(131.0)
	for action: StringName in [&"art", &"cast"]:
		player.mana.restore(-player.mana.current + (14.0 if action == &"cast" else 19.0))
		var before := player.mana.current
		var refused: Array[int] = []
		var on_refused := func() -> void: refused.append(1)
		player.mana.refused.connect(on_refused)
		await tap(action, 3, "pad")
		await ticks(2)
		check(state() == "Idle" and refused.size() == 1 and player.mana.current == before,
				"%s với %.0f Linh Lực: %s, báo %d lần" % [action, before, state(), refused.size()])
		player.mana.refused.disconnect(on_refused)
	await process_frame
	check((arena.get_node("HUD/%RefusedSound") as AudioStreamPlayer).playing, "có tiếng báo")


func _check_cast() -> void:
	print("Hỏa Phù: đứng yên niệm, khung 21 mới bay ra và trừ 15")
	var enemy := await _target(ELITE, Vector3(0, 0, 6))
	await reset_player(Vector3(0, 0, -1), Vector3.BACK)
	var hits: Array[DamageInfo] = []
	enemy.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void: hits.append(hit))
	await tap(&"cast", 1, "pad")
	await wait_state(["Cast"], 10)
	check(player.mana.current == 150.0, "lúc bấm chưa trừ")
	await wait_until(func() -> bool: return player.mana.current < 150.0, 60)
	check(player.mana.current == 135.0 and near(player.action.frame(), 21, 1), "trừ 15 ở khung %d" % player.action.frame())
	check(_bolts().size() == 1, "phép bay ra")
	var released := 0
	while hits.is_empty() and released < 90:
		await physics_frame
		released += 1
	# Từ tay tới thân địch khoảng 6,1 m, bay 14 m/s
	check(near(released / 60.0, 6.1 / 14.0, 0.06), "bay %.2f giây thì trúng" % (released / 60.0))
	# Không đeo pháp khí thì phép yếu đi, không có phần ăn theo
	check(near(player.loadout.spell_power(GameState.selected_item() as SkillData), 90.0 * 0.7, 0.01), "không pháp khí: công 63")
	var amount := DamageCalculator.after_defense(90.0 * 0.7 * 1.3, enemy.data.defense)
	check(hits.size() == 1 and near(hits[0].amount, amount, 0.01) and hits[0].element == &"hoa" and hits[0].poise_damage == 15.0,
			"mất %.1f máu, hệ %s" % [hits[0].amount, hits[0].element])
	await wait_state(["Idle"])
	check(player.mana.current == 135.0, "phép trúng không hồi Linh Lực")
	await clear_enemies()
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await tap(&"cast", 1, "pad")
	await wait_state(["Cast"], 10)
	send(&"move_right", true)
	var wanted := Vector3.ZERO
	while state() == "Cast":
		wanted = player.move_direction().normalized()
		await physics_frame
	send(&"move_right", false)
	check(player.global_position.length() < 0.1, "gạt cần lúc niệm: vẫn đứng yên")
	check(player.facing.angle_to(wanted) < 0.02, "và phép bay về hướng gạt")
	await wait_state(["Idle", "Move"])
	await wait_until(func() -> bool: return _bolts().is_empty(), 120)


func _check_cast_impact() -> void:
	print("Hỏa Phù trúng thì khựng hình và rung; chạm hai kẻ cùng lúc cũng chỉ trúng một")
	var hits: Array[DamageInfo] = []
	for x: float in [-0.15, 0.15]:
		var enemy := await _target(ELITE, Vector3(x, 0, 4))
		enemy.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void: hits.append(hit))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var shakes: Array[float] = []
	var on_shaken := func(amount: float) -> void: shakes.append(amount)
	player.shaken.connect(on_shaken)
	await tap(&"cast", 1, "pad")
	await wait_until(func() -> bool: return not hits.is_empty(), 120)
	var scale := Engine.time_scale
	await wait_state(["Idle"])
	player.shaken.disconnect(on_shaken)
	check(hits.size() == 1, "trúng %d kẻ" % hits.size())
	check(shakes == ([0.2] as Array[float]) and scale < 0.1, "rung %s, thời gian còn %.2f" % [str(shakes), scale])
	await clear_enemies()


func _check_cast_point_blank() -> void:
	print("Hỏa Phù sát vách: nổ ngay trên mặt vách, không lọt sang bên kia")
	for gap: float in [0.35, 0.6, 0.9]:
		var enemy := await _target(ELITE, Vector3(PILLAR_X, 0, 7.6))
		await reset_player(Vector3(PILLAR_X, 0, 6.0 - gap), Vector3.BACK)
		var full := enemy.health.current
		await tap(&"cast", 1, "pad")
		await wait_state(["Cast"], 10)
		await wait_state(["Idle"])
		await game_time(0.4)
		check(enemy.health.current == full and player.mana.current == 135.0 and _bolts().is_empty(), "cách vách %.2f m: kẻ đứng sau vách không sao" % gap)
		await clear_enemies()


func _check_cast_range() -> void:
	print("Hỏa Phù bay hết 12 m thì nổ")
	await reset_player(Vector3(9, 0, -9), Vector3.LEFT)
	await tap(&"cast", 1, "pad")
	await wait_until(func() -> bool: return not _bolts().is_empty(), 60)
	var bolt := _bolts()[0]
	var from := bolt.global_position
	await wait_until(func() -> bool: return not bolt.is_flying(), 120)
	var flown := bolt.global_position.distance_to(from)
	check(near(flown, 12.0, 0.3), "bay %.2f m" % flown)
	await wait_until(func() -> bool: return bolt.is_idle(), 60)
	check(bolt.is_idle(), "nổ xong thì mất")
	await wait_state(["Idle"])
	# Niệm liên tiếp: viên trước còn bay thì tạo viên khác
	await tap(&"cast", 1, "pad")
	await wait_until(func() -> bool: return player.mana.current == 120.0, 60)
	await wait_state(["Idle"])
	await tap(&"cast", 1, "pad")
	await wait_until(func() -> bool: return player.mana.current == 105.0, 60)
	check(_bolts().size() == 2, "hai viên cùng bay")
	await wait_until(func() -> bool: return _bolts().is_empty(), 120)


func _check_cast_interrupted() -> void:
	print("Bị đánh lúc đang niệm: không có phép, không mất Linh Lực")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await tap(&"cast", 1, "pad")
	await ticks(12)
	player.hurtbox.receive(info(10.0))
	await ticks(3)
	check(state() == "Hurt" and player.mana.current == 150.0, "%s, Linh Lực %.0f" % [state(), player.mana.current])
	await game_time(0.6)
	check(_bolts().is_empty(), "không có viên nào bay ra")
	await tap(&"cast", 1, "pad")
	await wait_state(["Cast"], 10)
	await tap(&"dodge", 2)
	await wait_state(["Dodge", "Idle"], 90)
	check(player.mana.current == 135.0, "bấm né lúc niệm: phép vẫn ra rồi mới né (%s)" % state())
	await wait_state(["Idle"])


func _check_cast_refused() -> void:
	print("Bị ép hết Linh Lực giữa lúc niệm thì không phóng, không âm")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await tap(&"cast", 1, "pad")
	await ticks(5)
	# Tiêu chứ không trừ thẳng, để trong lúc chờ không tự hồi lại
	player.mana.try_spend(145.0)
	await wait_state(["Idle"])
	check(player.mana.current == 5.0 and _bolts().is_empty(), "Linh Lực %.0f" % player.mana.current)


func _check_cast_aim() -> void:
	print("Ngắm: phép tự nhắm xa 12 m quanh hướng cần, khóa mục tiêu thì về phía nó")
	var enemy := await _target(THUY_TAC, Vector3(2.0, 0, 7))
	await reset_player(Vector3(0, 0, -2), Vector3.BACK)
	var wanted := (enemy.global_position - player.global_position).normalized()
	await tap(&"cast", 1, "pad")
	await wait_state(["Cast"], 10)
	check(player.facing.angle_to(wanted) < 0.02, "địch cách 9,2 m, lệch 12°: tự nhắm")
	await wait_state(["Idle"])
	await reset_player(Vector3(0, 0, -2), Vector3.BACK)
	await tap(&"attack")
	check(player.facing.angle_to(Vector3.BACK) < 0.02, "chém thường không tự nhắm xa như vậy")
	await wait_state(["Idle"])
	await clear_enemies()


func _check_walls() -> void:
	print("QĐ-031: vách 1 m không chặn đòn, vách 2 m thì chặn")
	for case: Array in [[LOW_WALL_X, 4.55, 6.45, true], [PILLAR_X, 5.6, 7.4, false]]:
		var x: float = case[0]
		var reaches: bool = case[3]
		var place := "vách 1 m" if reaches else "trụ 2 m"
		var enemy := await _target(ELITE, Vector3(x, 0, case[2]))
		await reset_player(Vector3(x, 0, case[1]), Vector3.BACK)
		var full := enemy.health.current
		await tap(&"attack")
		await wait_state(["Idle"])
		check((enemy.health.current < full) == reaches, "chém qua %s: %s" % [place, "trúng" if enemy.health.current < full else "không trúng"])
		full = enemy.health.current
		await reset_player(Vector3(x, 0, 3.0), Vector3.BACK)
		enemy.global_position.z = 9.0
		await ticks(2)
		await tap(&"cast", 1, "pad")
		await wait_state(["Cast"], 10)
		await wait_state(["Idle"])
		await game_time(0.5)
		check((enemy.health.current < full) == reaches, "Hỏa Phù qua %s: %s" % [place, "trúng" if enemy.health.current < full else "không trúng"])
		await clear_enemies()


func _check_enemy_walls() -> void:
	print("Quái đánh qua vách cũng theo luật đó")
	for case: Array in [[LOW_WALL_X, 4.6, 6.4, true], [PILLAR_X, 5.6, 7.4, false]]:
		var x: float = case[0]
		var reaches: bool = case[3]
		await reset_player(Vector3(x, 0, case[1]), Vector3.BACK)
		var enemy := await _target(THUY_TAC, Vector3(x, 0, case[2]))
		enemy.facing = Vector3.FORWARD
		var hits: Array[DamageInfo] = []
		var on_hit := func(hit: DamageInfo) -> void: hits.append(hit)
		player.hurtbox.hit_received.connect(on_hit)
		enemy.target = player
		enemy.last_seen = player.global_position
		unfreeze(enemy)
		# Đòn quạt rộng để chắc chắn với tới
		var wide := SLASH.duplicate() as AttackData
		wide.hit_range = 2.4
		enemy.machine.transition_to(&"Attack", {"attack": wide})
		await game_time(1.2)
		check((hits.size() > 0) == reaches, "chém qua %s: %s" % ["vách 1 m" if reaches else "trụ 2 m", "trúng" if hits.size() > 0 else "không trúng"])
		player.hurtbox.hit_received.disconnect(on_hit)
		await clear_enemies()


## Con quái đứng yên làm bia.
func _target(scene: PackedScene, at: Vector3) -> EnemyBase:
	var enemy := await spawn_enemy(scene, at)
	freeze(enemy)
	return enemy


## Bức vách tạm, đặt chân tại at.
func _wall(at: Vector3, size: Vector3) -> StaticBody3D:
	var box := BoxShape3D.new()
	box.size = size
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position.y = size.y * 0.5
	var wall := StaticBody3D.new()
	wall.position = at
	wall.add_child(shape)
	arena.add_child(wall)
	return wall


## Các viên phép đang bay.
func _bolts() -> Array[Projectile]:
	var result: Array[Projectile] = []
	for node: Node in player.skills.get_children():
		if node is Projectile and (node as Projectile).is_flying():
			result.append(node)
	return result
