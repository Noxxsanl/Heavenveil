extends "kit.gd"
## Đường đi của quái (S4-07): đường trên navmesh không quẹt vật cản ở cả hai cảnh thử và mọi khu của Hồi 1; quái chạy
## về chỗ, đi tuần, đuổi người chơi mà không kẹt, kể cả khi có người đứng chắn hoặc người chơi ở bên kia nước. Chạy
## thêm --fixed-fps 60.

const THUY_TAC := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")
const ARCHER := preload("res://actors/enemies/linh_chap_phap/linh_chap_phap.tscn")
const MARSH := "res://levels/test/test_marsh.tscn"
const ACT1 := "res://levels/act1/"
## Thân quái cộng một chút hở.
const BODY_RADIUS := 0.35
## Đúng bằng thân quái. Ở góc rào, navmesh chỉ chừa vừa chừng này cộng vài xăng-ti-mét.
const TIGHT_RADIUS := 0.3
const PAIRS := 250


func run() -> void:
	_check_paths(arena, "sân thử")
	await _check_run_home()
	await _check_someone_in_the_way()
	await _check_patrol_blocked()
	await _check_chase()
	arena.queue_free()
	await ticks(2)
	arena = (load(MARSH) as PackedScene).instantiate() as Node3D
	player = arena.get_node("Player")
	root.add_child(arena)
	await ticks(10)
	_check_paths(arena, "góc đầm")
	await _check_across_water()
	arena.queue_free()
	await ticks(2)
	for file: String in DirAccess.get_files_at(ACT1):
		if file.get_extension() == "tscn":
			await _check_area(ACT1 + file)
	# Khung bài thử còn đọc cảnh này lúc kết thúc
	arena = Node3D.new()
	root.add_child(arena)


## Khu rộng, có gò cao 1 m: nối các mảnh navmesh bất kỳ trong cả khu. Cửa, cổng coi như đã mở.
func _check_area(path: String) -> void:
	print("Đường đi trong %s" % path.get_file())
	var level := (load(path) as PackedScene).instantiate() as Node3D
	# Chỉ cần khối và vật chắn: phần chạy của khu, của đấu trường đòi có người chơi
	level.set_script(null)
	for node: Node in level.find_children("*", "", true, false):
		if node is BossArena:
			node.set_script(null)
	for group: String in ["Spawns", "Persistent", "EnemyDirector", "LevelLook"]:
		if level.has_node(group):
			level.get_node(group).free()
	root.add_child(level)
	var region := level.get_node("NavigationRegion3D") as NavigationRegion3D
	var map := region.get_navigation_map()
	var mesh := region.navigation_mesh
	var random := RandomNumberGenerator.new()
	random.seed = 13
	var start := (level.get_node("Markers/Start") as Node3D).global_position
	var corner := _center_of(mesh, 0)
	# Bản đồ đường đi dựng ở luồng khác, khu rộng thì mất nhiều nhịp hơn
	for i: int in 600:
		if NavigationServer3D.map_get_closest_point(map, corner).distance_to(corner) < 0.01:
			break
		await physics_frame
	await ticks(5)
	var total := 0
	var blocked: Array[Vector3] = []
	var cut_off: Array[Vector3] = []
	for i: int in PAIRS:
		var a := _center_of(mesh, random.randi_range(0, mesh.get_polygon_count() - 1))
		var b := _center_of(mesh, random.randi_range(0, mesh.get_polygon_count() - 1))
		if not _arrives(map, start, a) or not _arrives(map, start, b):
			cut_off.append(a if not _arrives(map, start, a) else b)
			continue
		total += 1
		var hit := _first_hit(level, NavigationServer3D.map_get_path(map, a, b, true))
		if hit != Vector3.INF:
			blocked.append(hit)
	check(total == PAIRS, "đo được %d đường, không tới được: %s" % [total, _list(cut_off)])
	check(blocked.is_empty(), "quẹt vật cản: %s" % _list(blocked))
	level.queue_free()
	await ticks(2)


func _list(spots: Array[Vector3]) -> String:
	return "%d %s" % [spots.size(), " ".join(spots.slice(0, 5).map(func(at: Vector3) -> String: return "%.1v" % at))]


func _center_of(mesh: NavigationMesh, polygon: int) -> Vector3:
	var corners := mesh.get_polygon(polygon)
	var vertices := mesh.get_vertices()
	var sum := Vector3.ZERO
	for corner: int in corners:
		sum += vertices[corner]
	return sum / corners.size()


func _arrives(map: RID, from: Vector3, to: Vector3) -> bool:
	var route := NavigationServer3D.map_get_path(map, from, to, true)
	return not route.is_empty() and route[-1].distance_to(to) < 0.4


## Chỗ đầu tiên mà khối trụ to bằng thân quái, đi dọc đường này, chạm vật cản; INF là không chạm. Đáy trụ cao hơn mặt
## đất 0,6 m để không quẹt dốc.
func _first_hit(level: Node3D, route: PackedVector3Array) -> Vector3:
	var shape := CylinderShape3D.new()
	shape.radius = TIGHT_RADIUS
	shape.height = 1.0
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = 1
	for k: int in route.size() - 1:
		query.transform.origin = route[k] + Vector3.UP * 1.1
		query.motion = route[k + 1] - route[k]
		var part := level.get_world_3d().direct_space_state.cast_motion(query)[0]
		if part < 0.999:
			return route[k].lerp(route[k + 1], part)
	return Vector3.INF


## Đường nối các cặp điểm bất kỳ: một khối trụ to bằng thân quái đi dọc theo không chạm vật cản nào.
func _check_paths(scene: Node3D, title: String) -> void:
	print("Đường đi trên navmesh của %s" % title)
	var region := scene.get_node("NavigationRegion3D") as NavigationRegion3D
	var map := region.get_navigation_map()
	var space := scene.get_world_3d().direct_space_state
	var random := RandomNumberGenerator.new()
	random.seed = 11
	var center := (scene.get_node("Player") as Node3D).global_position
	var shape := CylinderShape3D.new()
	shape.radius = BODY_RADIUS
	shape.height = 1.0
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = 1
	var total := 0
	var blocked := 0
	for i: int in PAIRS:
		var a := _ground_point(map, center, random)
		var b := _ground_point(map, center, random)
		if a == Vector3.INF or b == Vector3.INF:
			continue
		var route := NavigationServer3D.map_get_path(map, a, b, true)
		if route.size() < 2 or route[route.size() - 1].distance_to(b) > 0.4:
			continue
		total += 1
		for k: int in route.size() - 1:
			query.transform.origin = Vector3(route[k].x, center.y + 0.65, route[k].z)
			query.motion = Vector3(route[k + 1].x - route[k].x, 0.0, route[k + 1].z - route[k].z)
			if space.cast_motion(query)[0] < 0.999:
				blocked += 1
				break
	check(total > 80, "đo được %d đường" % total)
	check(blocked == 0, "quẹt vật cản: %d" % blocked)


## Điểm trên mặt đất, đi được, cách center không quá 14 m theo mỗi trục.
func _ground_point(map: RID, center: Vector3, random: RandomNumberGenerator) -> Vector3:
	var wanted := center + Vector3(random.randf_range(-14, 14), 0, random.randf_range(-14, 14))
	var point := NavigationServer3D.map_get_closest_point(map, wanted)
	var off := Vector2(point.x - wanted.x, point.z - wanted.z).length()
	return Vector3.INF if point.y > center.y + 0.9 or off > 1.0 else point


## Quái ở trạng thái Return chạy từ chỗ này về chỗ kia, vòng qua vách, trụ, bù nhìn.
func _check_run_home() -> void:
	print("Quái chạy về chỗ qua các vật cản")
	var routes: Array[Array] = [
		[Vector3(7, 0, 7), Vector3(2, 0, 2), "từ trong lòng vách chữ L ra"],
		[Vector3(2, 0, 2), Vector3(6.8, 0, 6.8), "vào lòng vách chữ L"],
		[Vector3(-6.5, 0, 9.5), Vector3(-6.5, 0, 3), "vòng qua trụ đá"],
		[Vector3(-9.8, 0, 7.8), Vector3(-9.8, 0, 3), "qua khe cạnh tường"],
		[Vector3(-4, 0, -4), Vector3(-0.8, 0, -0.8), "thẳng qua bù nhìn"],
		[Vector3(4.8, 0, -6.5), Vector3(1.4, 0, -2), "giữa hai bù nhìn"],
		[Vector3(10, 0, 10), Vector3(-10, 0, -10), "chéo sân"],
		[Vector3(-10, 0, 10), Vector3(10, 0, -10), "chéo sân, chiều kia"]]
	for route: Array in routes:
		var enemy := await _spawn(route[0])
		enemy.home = route[1]
		var length := _path_length(enemy, route[0], route[1])
		enemy.machine.transition_to(&"Return")
		var limit := length / enemy.data.run_speed + 1.0
		var spent := 0.0
		while enemy.machine.current.name == &"Return" and spent < limit + 3.0:
			await physics_frame
			spent += 1.0 / 60.0
		var off := enemy.global_position.distance_to(route[1])
		check(spent <= limit and off < 0.5, "%s: %.1f m trong %.1f giây, lệch %.2f m" % [
				route[2], length, spent, off])
		await clear_enemies()


## Đứng chắn đúng giữa đường là ca khó nhất: lệch một chút thì tự trượt qua được.
func _check_someone_in_the_way() -> void:
	print("Quái về chỗ mà có người đứng chắn")
	var start := Vector3(0, 0, 1)
	var home := Vector3(0, 0, 8)
	for title: String in ["quái khác đứng gác giữa đường", "người chơi đứng giữa đường", "người chơi đứng đúng chỗ về"]:
		await reset_player(Vector3(0, 0, -9))
		var enemy := await _spawn(start)
		enemy.home = home
		enemy.health.apply_damage(info(200.0))
		var allowed := 0.5
		if title.begins_with("quái"):
			freeze(await _spawn(Vector3(0, 0, 4.5)))
		elif title.ends_with("giữa đường"):
			await reset_player(Vector3(0, 0, 4.5))
		else:
			await reset_player(home)
			allowed = 1.0
		enemy.machine.transition_to(&"Return")
		var spent := 0.0
		while enemy.machine.current.name == &"Return" and spent < 8.0:
			await physics_frame
			spent += 1.0 / 60.0
		var off := enemy.global_position.distance_to(home)
		check(spent < 3.5 and off < allowed and enemy.health.current == enemy.health.max_health,
				"%s: về sau %.1f giây, lệch %.2f m, máu %.0f" % [title, spent, off, enemy.health.current])
		await clear_enemies()


func _check_patrol_blocked() -> void:
	print("Đi tuần mà có quái khác đứng chắn")
	await reset_player(Vector3(0, 0, -9))
	for title: String in ["giữa đường", "đúng điểm tuần"]:
		freeze(await _spawn(Vector3(0, 0, 4.5 if title == "giữa đường" else 8.0)))
		var enemy := THUY_TAC.instantiate() as EnemyBase
		enemy.patrol = [Vector3(0, 0, 7), Vector3.ZERO] as Array[Vector3]
		enemy.position = Vector3(0, 0, 1)
		enemy.basis = Basis.looking_at(Vector3.BACK)
		enemy.add_to_group(SPAWNED)
		arena.add_child(enemy)
		await wait_until(func() -> bool: return enemy.machine.current.name == &"Patrol")
		var spent := 0.0
		while enemy.machine.current.name == &"Patrol" and spent < 9.0:
			await physics_frame
			spent += 1.0 / 60.0
		var off := enemy.global_position.distance_to(Vector3(0, 0, 8))
		check(spent < 5.0 and off < 1.0, "%s: tới điểm tuần sau %.1f giây, lệch %.2f m" % [title, spent, off])
		await clear_enemies()


## Người chơi đứng ở chỗ hiểm, quái từ xa đuổi tới phải vào được tầm chém.
func _check_chase() -> void:
	print("Quái đuổi tới người chơi đứng ở chỗ hiểm")
	var spots: Dictionary[String, Vector3] = {
		"trong góc vách chữ L": Vector3(6.4, 0, 6.4), "sau vách chữ L": Vector3(4.6, 0, 6.5),
		"nép sau trụ đá": Vector3(-6.5, 0, 5.6), "giữa trụ và tường": Vector3(-9.5, 0, 6.5),
		"sát bù nhìn": Vector3(-2.3, 0, -3.0), "giữa hai bù nhìn": Vector3(2.9, 0, -4.1),
		"góc bắc": Vector3(-10.6, 0, -10.6), "góc nam": Vector3(10.6, 0, 10.6),
		"sát cột đèn": Vector3(7.6, 0, 2.9)}
	for title: String in spots:
		var spot := spots[title]
		await reset_player(spot)
		player.set_invincible(true)
		# Bắt đầu ở phía đối diện qua tâm sân, đã biết người chơi ở đâu
		var start := Vector3(-signf(spot.x) * 4.5, 0, -signf(spot.z) * 4.5)
		var enemy := await _spawn(start)
		enemy.data = enemy.data.duplicate() as EnemyData
		enemy.data.detect_range = 40.0
		enemy.data.leash_range = 60.0
		enemy.notice(player)
		var limit := _path_length(enemy, start, spot) / enemy.data.run_speed + 3.0
		var spent := 0.0
		while enemy.machine.current.name != &"Attack" and spent < limit + 3.0:
			await physics_frame
			spent += 1.0 / 60.0
		check(spent <= limit, "%s: ra đòn sau %.1f giây (hạn %.1f), cách %.1f m" % [
				title, spent, limit, enemy.global_position.distance_to(spot)])
		player.set_invincible(false)
		await clear_enemies()


## Doi đất ở góc đầm có nước bao quanh: thấy người chơi mà không có đường tới.
func _check_across_water() -> void:
	print("Người chơi ở bên kia nước: đứng nhìn, không giữ vé")
	var director := EnemyDirector.new()
	director.balance = player.balance
	arena.add_child(director)
	var island := Vector3(-10.5, 0, 0.5)
	for case: Array in [[THUY_TAC, Vector3(-6.5, 0, -5.5)], [ARCHER, Vector3(-13.5, 0, -9.5)]]:
		var spot: Vector3 = case[1]
		await reset_player(spot)
		player.set_invincible(true)
		var enemy := await spawn_enemy(case[0], island, Vector3.BACK)
		enemy.notice(player)
		director.request_ticket(enemy)
		await game_time(2.0)
		var toward := spot - enemy.global_position
		check(enemy.lost_time == 0.0 and toward.length() > 5.0, "%s cách %.1f m, vẫn thấy người chơi" % [enemy.data.name, toward.length()])
		check(not director.has_ticket(enemy), "không giữ vé")
		check(enemy.facing.angle_to(Vector3(toward.x, 0, toward.z)) < 0.2, "quay mặt về người chơi")
		await clear_enemies()


func _spawn(at: Vector3) -> EnemyBase:
	return await spawn_enemy(THUY_TAC, at)


func _path_length(enemy: EnemyBase, from: Vector3, to: Vector3) -> float:
	var map := enemy.get_world_3d().navigation_map
	var route := NavigationServer3D.map_get_path(map, from, to, true)
	var length := 0.0
	for i: int in route.size() - 1:
		length += route[i].distance_to(route[i + 1])
	return length
