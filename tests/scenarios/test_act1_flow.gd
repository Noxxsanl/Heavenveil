extends "kit.gd"
## Đường demo của Hồi 1 (S13-04; docs/dac-ta/khu-hoi-1.md): mở hai lối tắt từ phía có then, đánh Hà Bá ở Hắc Thủy Vực,
## gục thì sống lại ở trại rồi theo lối tắt quay lại nhặt Tàn Niệm, hạ nó thì qua được Cổng Cờ. Người chơi chạy bằng
## phím di chuyển thật, không quái dọc đường. Chạy thêm --fixed-fps 60.

const FOLDER := "res://levels/act1/"
const CAMP := FOLDER + "tu_nghia_trai.tscn"
const DEN := FOLDER + "hac_thuy.tscn"
const STONES := 500


func scene_path() -> String:
	return "res://main.tscn"


func run() -> void:
	GameState.start_new(&"org_kiem_khach", &"", GameState.DEFAULT_PALETTE, "")
	player.set_invincible(true)
	await _check_shortcut(FOLDER + "noi_trach.tscn", &"shortcut_h1_noi_trach_01", "BienNgoaiTrach")
	await _check_shortcut(DEN, &"shortcut_h1_hac_thuy_01", "BienTuNghiaTrai")
	await _check_fight()
	await _check_fall()
	await _check_victory()


func _check_shortcut(area: String, flag: StringName, sign_name: String) -> void:
	print("Lối tắt của %s: cài then ở phía nối với đầu khu" % area.get_file())
	await _enter(area)
	var door := Level.active.get_node("Persistent/LoiTat01") as ShortcutGate
	var signpost := Level.active.get_node("Persistent/" + sign_name) as Signpost
	var inner := door.to_global(Vector3(0, 0, 1.3))
	check(not await walk_to(signpost.global_position, 1.6, 2500), "còn cài then thì không đi lọt tới %s" % sign_name)
	await _stand(door.to_global(Vector3(0, 0, -1.3)), door.global_position)
	await tap(&"interact")
	await ticks(20)
	check(not GameState.has_flag(flag), "đứng phía ngoài thì không mở được")
	# Về đầu khu rồi tự chạy tới: phía có then phải tới được mà không qua cửa
	await _stand(Level.active.start.global_position, inner)
	check(await walk_to(inner, 0.4, 3000), "từ đầu khu chạy tới được phía có then")
	await _stand(inner, door.global_position)
	await tap(&"interact")
	await ticks(60)
	check(GameState.has_flag(flag), "phía có then thì mở được")
	check(await walk_to(signpost.global_position, 1.6, 2500), "chạy qua cửa tới biển")
	await _take(signpost)
	check(_nearest_sign(area) < 4.0, "sang %s, đứng cạnh biển quay lại" % Level.active.scene_file_path.get_file())


func _check_fight() -> void:
	print("Hắc Thủy Vực: từ biển Nội Trạch chạy vào đấu trường thì trận mở")
	await _enter(DEN, &"TuNoiTrach")
	var den := _den()
	check(den.boss != null and not _flag_gate().is_open(), "Hà Bá ở đó, Cổng Cờ còn đóng")
	check(await walk_to(den.to_global(Vector3(0, 0, 7.0)), 0.6, 3000), "đi bộ vào được")
	await wait_until(func() -> bool: return den.in_fight, 120)
	check(den.in_fight and den.boss.fighting and den._gate.is_closed(), "vào là đánh, cửa sương đóng lại")
	await wait_until(func() -> bool: return den.boss.machine.current.name == &"Chase", 300)
	den.boss.hurtbox.receive(info(den.boss.health.current - den.boss.health.max_health * 0.49, Vector3.RIGHT, 0.0))
	await wait_until(func() -> bool: return den.boss.current_phase == 2, 900)
	var attacks := 0
	var far := 0.0
	var low := 0.0
	for i: int in 480:
		var angle := i * 0.01
		var goal := den.to_global(Vector3(cos(angle), 0, sin(angle)) * (5.0 + 4.0 * sin(i * 0.005)))
		var toward := player._view_basis().inverse() * (goal - player.global_position)
		hold_move(Vector2(toward.x, toward.z).limit_length(1.0))
		await physics_frame
		attacks += int(den.boss.machine.current.name == &"Attack")
		far = maxf(far, maxf(_distance_in(den, den.boss), _distance_in(den, player)))
		low = minf(low, minf(den.boss.global_position.y, player.global_position.y))
	hold_move(Vector2.ZERO)
	check(den.boss.current_phase == 2 and attacks > 0, "phase 2: boss ra đòn %d nhịp trong 8 giây" % attacks)
	check(far <= den.radius + 0.5 and low > -1.0, "không ai ra khỏi sân, không ai lọt sàn: xa nhất %.1f m, thấp nhất %.2f" % [far, low])


func _check_fall() -> void:
	print("Gục giữa trận: sống lại ở Linh Đài của trại, theo lối tắt quay lại nhặt Tàn Niệm")
	GameState.discover_linh_dai(&"ld_h1_02", "Linh Đài Tụ Nghĩa", CAMP)
	GameState.rest_at(&"ld_h1_02")
	GameState.linh_thach = STONES
	player.set_invincible(false)
	player.hurtbox.iframes = false
	player.hurtbox.receive(info(1000000.0))
	await wait_scene(func() -> bool:
		return not SceneManager.is_busy and Level.active != null and Level.active.scene_file_path == CAMP and not player.health.is_dead())
	await ticks(10)
	player.set_invincible(true)
	check(player.health.current == player.health.max_health and GameState.linh_thach == 0 and GameState.tan_niem_amount == STONES
			and GameState.tan_niem_level == DEN, "đầy máu, %d Linh Thạch nằm lại Hắc Thủy Vực" % GameState.tan_niem_amount)
	_clear_enemies()
	var signpost := Level.active.get_node("Persistent/BienHacThuyVuc") as Signpost
	check(await walk_to(signpost.global_position, 1.6, 4000), "từ Linh Đài chạy tới biển Hắc Thủy Vực")
	await _take(signpost)
	var den := _den()
	check(den.boss.health.current == den.boss.health.max_health and not den.in_fight and not den._gate.is_closed(), "Hà Bá đầy máu, cửa sương mở")
	check(await walk_to(GameState.tan_niem_position, 1.0, 4000), "chạy qua lối tắt đã mở tới chỗ Tàn Niệm")
	await tap(&"interact")
	await ticks(60)
	check(GameState.linh_thach == STONES and GameState.tan_niem_amount == 0 and not den.in_fight, "nhặt đủ mà chưa phải vào trận")


func _check_victory() -> void:
	print("Hạ Hà Bá: cửa sương và Cổng Cờ cùng mở, sang được Tàn Kỳ Nguyên")
	var den := _den()
	await walk_to(den.to_global(Vector3(0, 0, 7.0)), 0.6, 1500)
	await wait_until(func() -> bool: return den.in_fight and den.boss.machine.current.name == &"Chase", 400)
	await kill(den.boss)
	await game_time(4.0)
	check(GameState.has_flag(&"boss_ha_ba") and not den._gate.is_closed() and _flag_gate().is_open(), "hai cửa đều mở")
	var signpost := Level.active.get_node("Persistent/BienTanKyNguyen") as Signpost
	check(await walk_to(signpost.global_position, 1.6, 4000), "chạy từ đấu trường qua Cổng Cờ tới biển")
	await _take(signpost)
	check(Level.active.scene_file_path == FOLDER + "tan_ky_nguyen.tscn" and _nearest_sign(DEN) < 4.0, "tới %s" % Level.active.scene_file_path.get_file())


func _enter(area: String, spawn: StringName = &"") -> void:
	SceneManager.load_level(area, spawn)
	await _wait_area(area)


## Tương tác với biển rồi đợi sang khu kia.
func _take(signpost: Signpost) -> void:
	var area := signpost.level_path
	await tap(&"interact")
	await _wait_area(area)


func _wait_area(area: String) -> void:
	await wait_scene(func() -> bool: return not SceneManager.is_busy and Level.active != null and Level.active.scene_file_path == area)
	_clear_enemies()
	await ticks(10)


func _clear_enemies() -> void:
	var spawns := Level.active.get_node_or_null("Spawns")
	if spawns != null:
		spawns.free()


func _stand(at: Vector3, look: Vector3) -> void:
	player.place(at + Vector3.UP * 0.05, (look - at).slide(Vector3.UP).normalized())
	await ticks(8)


func _den() -> BossArena:
	return Level.active.get_node("ArenaHaBa") as BossArena


func _flag_gate() -> FlagGate:
	return Level.active.get_node("Persistent/CongBossHaBa") as FlagGate


func _distance_in(den: BossArena, who: Node3D) -> float:
	return Vector2(who.global_position.x - den.global_position.x, who.global_position.z - den.global_position.z).length()


## Người chơi cách biển quay về khu đó bao xa.
func _nearest_sign(area: String) -> float:
	var nearest := INF
	for node: Node in Level.active.get_node("Persistent").get_children():
		if node is Signpost and (node as Signpost).level_path == area:
			nearest = minf(nearest, (node as Node3D).global_position.distance_to(player.global_position))
	return nearest
