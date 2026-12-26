extends "kit.gd"
## Lính Chấp Pháp (S4-05): bắn tên và đường bay của tên, né chuẩn mũi tên, giữ khoảng cách, lùi rồi đá, vé
## đánh xa. Chạy thêm --fixed-fps 60.

const ARCHER := preload("res://actors/enemies/linh_chap_phap/linh_chap_phap.tscn")
const ARROW := preload("res://combat/arrow.tscn")
const SHOT := preload("res://data/attacks/atk_chap_phap_ban.tres")
const KICK := preload("res://data/attacks/atk_chap_phap_da.tres")


func run() -> void:
	await _check_shot()
	await _check_perfect_dodge()
	await _check_flight()
	await _check_line_of_fire()
	await _check_distance()
	await _check_retreat()
	await _check_kick()
	await _check_ticket()


func _check_shot() -> void:
	print("Bắn: chớp trắng, tên bay thẳng, sát thương")
	var archer := await _spawn(Vector3(0, 0, 9), Vector3.FORWARD, [SHOT])
	await reset_player(Vector3(0, 0, 1))
	archer.notice(player)
	var full := player.health.current
	var flash_at := -1
	while archer.machine.current.name != &"Recover":
		await physics_frame
		if flash_at < 0 and archer.telegraph.is_flashing():
			flash_at = archer.action.frame()
	check(near(flash_at, SHOT.startup_f - SHOT.flash_before_f, 1), "chớp ở khung %d (cần 33)" % flash_at)
	var arrow := _arrow_of(archer)
	check(arrow != null and arrow.is_flying(), "tên rời cung khi hết khởi động")
	check(not archer.is_ready(SHOT), "tên còn bay thì chưa bắn tiếp được")
	check(near(arrow.global_position.y, 1.2, 0.01), "bay ở độ cao %.2f m" % arrow.global_position.y)
	var from := arrow.global_position
	await ticks(6)
	var speed := arrow.global_position.distance_to(from) / 0.1
	check(near(speed, 18.0, 0.2), "bay %.1f m/giây (cần 18)" % speed)
	var waited := 0
	while is_equal_approx(player.health.current, full) and waited < 60:
		waited += 1
		await physics_frame
	check(near(full - player.health.current, 57.05, 0.1), "mất %.2f máu (cần 57,05)" % (full - player.health.current))
	await ticks(2)
	check(not arrow.visible and not arrow.is_flying(), "trúng người thì tên mất")
	await clear_enemies()


func _check_perfect_dodge() -> void:
	print("Né chuẩn mũi tên")
	var archer := await _spawn(Vector3(0, 0, 9), Vector3.FORWARD, [SHOT])
	await reset_player(Vector3(0, 0, 1), Vector3.BACK)
	archer.notice(player)
	while archer.machine.current.name != &"Recover":
		await physics_frame
	var arrow := _arrow_of(archer)
	# Mũi tên còn cách hơn 1 m thì bấm né
	while arrow.global_position.z - player.global_position.z > 1.6:
		await physics_frame
	var full := player.health.current
	await tap(&"dodge")
	await ticks(6)
	check(player.counter_left > 0.0 and is_equal_approx(player.health.current, full), "được Né Chuẩn, không mất máu")
	await game_time(0.1)
	check(arrow.is_flying() and arrow.global_position.z < player.global_position.z, "tên bay tiếp qua người")
	await game_time(1.2)
	check(is_equal_approx(player.health.current, full), "không trúng lại")
	await clear_enemies()


func _check_flight() -> void:
	print("Đường bay: qua vách 1 m, cắm vào vách 2 m, hết 18 m thì mất")
	await reset_player(Vector3(0, 0, -9))
	var shooter := Node3D.new()
	arena.add_child(shooter)
	var arrow := ARROW.instantiate() as Projectile
	shooter.add_child(arrow)
	arrow.launch(SHOT, 90.0, shooter, Vector3(6.5, 1.2, 9.0), Vector3.FORWARD)
	# Theo giờ game: cú Né Chuẩn ở phép thử trước có thể còn làm chậm
	await game_time(0.33)
	check(arrow.is_flying() and arrow.global_position.z < 4.5, "bay qua vách đá 1 m")
	var travelled := 0.0
	arrow.launch(SHOT, 90.0, shooter, Vector3(-10.5, 1.2, 0.5), Vector3.RIGHT)
	while arrow.is_flying():
		travelled = arrow.global_position.x + 10.5
		await physics_frame
	check(near(travelled, 18.0, 0.35) and not arrow.visible, "bay được %.1f m thì mất" % travelled)
	arrow.launch(SHOT, 90.0, shooter, Vector3(-6.5, 1.2, 10.0), Vector3.FORWARD)
	while arrow.is_flying():
		await physics_frame
	var tip := arrow.get_node("%Tip") as Node3D
	check(arrow.visible and near(tip.global_position.z, 7.0, 0.05), "cắm vào trụ đá ở z = %.2f (mặt trụ 7,00)" % tip.global_position.z)
	await game_time(1.4)
	check(not arrow.visible, "cắm một lúc rồi mất")
	shooter.free()


func _check_line_of_fire() -> void:
	print("Bị trụ đá che thì không bắn, đi chỗ khác tìm đường bắn")
	var archer := await _spawn(Vector3(-6.5, 0, 10.0), Vector3.FORWARD, [SHOT])
	await reset_player(Vector3(-6.5, 0, 2.0))
	player.set_invincible(true)
	archer.notice(player)
	check(not archer.has_clear_line(player), "trụ đá đang che")
	var blocked := 0
	var shots := 0
	for i: int in 420:
		await physics_frame
		if archer.machine.current.name == &"Attack" and archer.action.frame() == 0:
			shots += 1
			if not archer.has_clear_line(player):
				blocked += 1
	check(shots >= 1 and blocked == 0, "bắn %d lần, lần nào cũng thấy người chơi" % shots)
	player.set_invincible(false)
	await clear_enemies()


func _check_distance() -> void:
	print("Giữ khoảng cách 7–10 m")
	for start: float in [5.0, 11.0]:
		var archer := await _spawn(Vector3(0, 0, 9.5), Vector3.FORWARD, [SHOT])
		await reset_player(Vector3(0, 0, 9.5 - start))
		player.set_invincible(true)
		archer.notice(player)
		if start < 7.0:
			# Đứng sát tường nam: chỉ còn cách đi ngang hoặc vòng ra, nên cho nó một khoảng trống sau lưng
			archer.global_position = Vector3(0, 0, 4)
			player.global_position = Vector3(0, 0, -1)
		await game_time(6.0)
		var distance := archer.global_position.distance_to(player.global_position)
		check(distance > 6.4 and distance < 10.6, "đứng cách %.0f m: sau 6 giây cách %.1f m" % [start, distance])
		player.set_invincible(false)
		await clear_enemies()


func _check_retreat() -> void:
	print("Áp sát: lùi tối đa 2 lần rồi đá")
	for turn: int in 3:
		var archer := await _spawn(Vector3(0, 0, 2), Vector3.FORWARD)
		await reset_player(Vector3(0, 0, -0.6))
		player.set_invincible(true)
		archer.notice(player)
		var moves: Array[StringName] = []
		archer.machine.state_changed.connect(func(_from: StringName, to: StringName) -> void:
			if to == &"Attack":
				moves.append(archer.plan.id))
		var retreats := 0
		for i: int in 60 * 12:
			await physics_frame
			if not moves.is_empty() and moves.back() == KICK.id:
				break
			var offset := player.global_position - archer.global_position
			offset.y = 0.0
			var gap := offset.length()
			# Người chơi đuổi theo 4 m/giây, giữ cách 1,5 m
			if gap > 1.5:
				player.global_position -= offset.normalized() * minf(4.0 / 60.0, gap - 1.5)
			retreats = maxi(retreats, archer.machine.get_node("Chase").get("_retreats"))
		check(not moves.is_empty() and moves.back() == KICK.id and retreats == 2,
				"lượt %d: lùi %d lần, rồi %s" % [turn + 1, retreats, moves.back() if not moves.is_empty() else &"không đá"])
		player.set_invincible(false)
		await clear_enemies()


func _check_kick() -> void:
	print("Cú đá: chớp ở bàn chân, đẩy lùi 2 m")
	var archer := await _spawn(Vector3(0, 0, 4), Vector3.FORWARD, [KICK])
	archer.data.retreat_limit = 0
	await reset_player(Vector3(0, 0, 2.6))
	archer.notice(player)
	var full := player.health.current
	while not archer.telegraph.is_flashing():
		await physics_frame
	var foot := archer.get_node("Model/Hips/ThighR/KneeR/AnkleR") as Node3D
	await ticks(2)
	var glint := archer.telegraph.get_node("%Glint") as Node3D
	check(glint.global_position.distance_to(foot.global_position) < 0.35, "chớp cách bàn chân %.2f m" %
			glint.global_position.distance_to(foot.global_position))
	var from := player.global_position
	while is_equal_approx(player.health.current, full):
		from = player.global_position
		await physics_frame
	await game_time(0.6)
	check(near(full - player.health.current, 25.6, 0.1), "mất %.1f máu (cần 25,6)" % (full - player.health.current))
	check(near(player.global_position.distance_to(from), 2.0, 0.15), "bị đẩy %.2f m (cần 2,00)" %
			player.global_position.distance_to(from))
	await clear_enemies()


func _check_ticket() -> void:
	print("Hai lính bắn tên: không bắn cùng lúc")
	await reset_player(Vector3(0, 0, 0))
	player.set_invincible(true)
	var archers: Array[EnemyBase] = []
	for at: Vector3 in [Vector3(-4, 0, 8), Vector3(4, 0, 8.5)]:
		var archer := await _spawn(at, Vector3.FORWARD)
		archers.append(archer)
		archer.notice(player)
	var shots: Dictionary[EnemyBase, int] = {archers[0]: 0, archers[1]: 0}
	for archer: EnemyBase in archers:
		archer.machine.state_changed.connect(func(_from: StringName, to: StringName) -> void:
			if to == &"Attack":
				shots[archer] += 1)
	var both := 0
	for i: int in 25 * 60:
		await physics_frame
		if archers.all(func(archer: EnemyBase) -> bool: return archer.machine.current.name in [&"Attack", &"Recover"]):
			both += 1
	check(both == 0, "không nhịp nào cả hai cùng ra đòn")
	check(shots.values().min() >= 3, "con nào cũng được bắn: %s lần trong 25 giây" % str(shots.values()))
	player.set_invincible(false)
	await clear_enemies()


func _spawn(at: Vector3, facing: Vector3, attacks: Array[AttackData] = []) -> EnemyBase:
	return await spawn_enemy(ARCHER, at, facing, attacks)


func _arrow_of(archer: EnemyBase) -> Projectile:
	for child: Node in archer.get_children():
		if child is Projectile:
			return child as Projectile
	return null
