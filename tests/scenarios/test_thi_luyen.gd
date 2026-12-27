extends "res://tests/scenarios/kit.gd"
## Thí Luyện (S6-02, S6-04): đợt quái tới đúng nhịp, ra xa người chơi và đánh ngay, chết thì đánh lại đợt đó,
## hết giờ thì hiện bảng kết quả; bảng gợi ý phím tắt dần.

var director: WaveDirector
var result: ResultMenu


func scene_path() -> String:
	return "res://levels/test/test_thi_luyen.tscn"


func keeps_trial() -> bool:
	return true


func run() -> void:
	director = arena.get_node("WaveDirector")
	result = arena.get_node("ResultMenu")
	# Bản riêng để rút ngắn giờ
	director.wave_set = director.wave_set.duplicate() as WaveSet
	player.set_invincible(true)
	_test_table()
	await _test_first_wave()
	await _test_death()
	await _test_rest()
	await _test_crowd()
	await _test_lost()
	await _test_time_up()
	await _test_time_up_resting()
	await _test_time_up_dying()
	await _test_hints()


func _test_table() -> void:
	print("Bảng đợt")
	var set_ := director.wave_set
	check(set_.waves.size() == 12, "12 đợt")
	check(director.wave_at(12).enemies.size() == 12, "đợt 12 có 12 con, để đo FPS")
	check(director.wave_at(13) == set_.waves[set_.loop_from - 1], "đợt 13 quay lại đợt %d" % set_.loop_from)
	check(director.wave_at(18) == set_.waves[11] and director.wave_at(19) == set_.waves[6], "vòng sau cũng vậy")


func _test_first_wave() -> void:
	print("Đợt đầu")
	check(director.number == 0 and director.rest_left > 8.0, "còn %.1f giây để đọc gợi ý" % director.rest_left)
	director.rest_left = 0.2
	check(await wait_until(func() -> bool: return _enemies().size() == 1, 60), "một Thủy tặc ra")
	var enemy := _enemies()[0]
	var distance := enemy.global_position.distance_to(player.global_position)
	check(distance >= director.wave_set.spawn_distance, "ra cách người chơi %.1f m" % distance)
	check(enemy.target == player, "biết người chơi ở đâu ngay")
	check(await wait_until(func() -> bool:
		return enemy.global_position.distance_to(player.global_position) < 3.0, 600), "chạy tới tận nơi")
	_kill_all()
	check(await wait_until(func() -> bool: return director.rest_left > 0.0, 60), "hạ hết thì nghỉ")
	check(near(director.rest_left, director.wave_set.rest_time, 0.2), "nghỉ %.1f giây" % director.rest_left)


func _test_death() -> void:
	print("Chết giữa đợt")
	director.rest_left = 0.1
	await wait_until(func() -> bool: return _enemies().size() == 2, 120)
	var number := director.number
	var clock := director.time_left
	player.set_invincible(false)
	var blow := info(9999.0)
	blow.source = _enemies()[0]
	player.hurtbox.hit_received.emit(blow)
	await wait_until(func() -> bool: return player.health.current > 0.0 and state() == "Idle", 900)
	check(near(director.time_left, clock, 0.5), "đồng hồ đứng lại trong lúc chết")
	check(director.number == number - 1 and director.remaining() == 0, "quái cũ biến mất, đợt %d đánh lại" % number)
	player.set_invincible(true)
	director.rest_left = 0.1
	await wait_until(func() -> bool: return _enemies().size() == 2, 120)
	check(director.number == number, "lại ra đúng đợt %d" % number)
	_kill_all()
	await wait_until(func() -> bool: return director.rest_left > 0.0, 60)


func _test_rest() -> void:
	print("Nghỉ ở Linh Đài giữa hai đợt")
	var number := director.number
	GameState.rest_at(&"ld_test_02")
	await ticks(2)
	check(director.number == number and director.rest_left > 0.0, "không mất đợt vừa xong")
	player.start_rest("Thử")
	await ticks(3)
	var left := director.rest_left
	await ticks(60)
	check(near(director.rest_left, left, 0.05), "đang ngồi thì đồng hồ đứng lại")
	player.end_rest()
	await wait_state(["Idle"])


func _test_crowd() -> void:
	print("Đợt đông nhất")
	director.number = 11
	director.rest_left = 0.1
	check(await wait_until(func() -> bool: return _enemies().size() == 12, 600), "đủ 12 con cùng lúc")
	var outside := 0
	for enemy: EnemyBase in _enemies():
		if absf(enemy.global_position.x) > 11.0 or absf(enemy.global_position.z) > 11.0 or enemy.global_position.y < -0.5:
			outside += 1
	check(outside == 0, "không con nào ra ngoài sân (%d)" % outside)
	await game_time(6.0)
	var stuck := 0
	for enemy: EnemyBase in _enemies():
		if enemy.global_position.distance_to(player.global_position) > 10.0:
			stuck += 1
	check(stuck == 0, "sau 6 giây không con nào còn kẹt ở xa (%d)" % stuck)
	_kill_all()
	await wait_until(func() -> bool: return director.rest_left > 0.0, 60)


func _test_lost() -> void:
	print("Quái ra ở chỗ xấu")
	# Đứng đây thì chỉ còn vài chỗ ra đủ xa, dùng lại nhiều lần nên lệch dần ra phía tường
	await reset_player(Vector3(-8.0, 0.05, 2.6))
	director._used.clear()
	var worst := 0.0
	for i: int in 24:
		var spot := director.to_global(director._pick_point())
		worst = maxf(worst, maxf(absf(spot.x), absf(spot.z)))
	check(worst < 10.6, "24 con cũng không con nào ra trong tường (xa nhất %.1f m)" % worst)
	await reset_player()
	director.number = 0
	director.rest_left = 0.1
	await wait_until(func() -> bool: return _enemies().size() == 1, 120)
	_enemies()[0].global_position.y = -20.0
	check(await wait_until(func() -> bool: return director.rest_left > 0.0, 60), "con rơi khỏi sân thì tính là xong, đợt không treo")


func _test_time_up() -> void:
	print("Hết giờ")
	director.number = 0
	director.time_left = 1.0
	director.rest_left = 0.1
	await wait_until(func() -> bool: return _enemies().size() == 1, 120)
	await game_time(1.5)
	check(director.time_left == 0.0 and not result.visible, "hết giờ thì vẫn đánh nốt đợt")
	_kill_all()
	check(await wait_until(func() -> bool: return result.visible, 60), "đánh xong mới hiện bảng kết quả")
	check(get_tree().paused, "game dừng")
	await process_frame
	press_key(KEY_ESCAPE)
	check(result.visible, "Esc không đóng được, phải chọn")
	press_key(KEY_SPACE)
	press_pad(JOY_BUTTON_A)
	check(result.visible and get_tree().paused, "vừa hiện ra thì phím né chưa chọn nhầm được nút nào")
	await get_tree().create_timer(ResultMenu.LOCK_TIME + 0.1, true, false, true).timeout
	var first := root.gui_get_focus_owner() as Button
	check(first != null and first.text == "Đánh tiếp", "focus ở nút đầu")
	first.pressed.emit()
	check(not get_tree().paused and director.running and director.is_endless(), "Đánh tiếp thì đợt sau lại tới")
	director.rest_left = 0.1
	check(await wait_until(func() -> bool: return _enemies().size() == 2, 240), "ra đợt 2")
	_kill_all()
	await wait_until(func() -> bool: return director.rest_left > 0.0, 60)
	check(not result.visible, "không hỏi lại nữa")


func _test_time_up_resting() -> void:
	print("Hết giờ lúc đang nghỉ")
	_restart_clock()
	director.time_left = 0.5
	director.rest_left = 5.0
	check(await wait_until(func() -> bool: return result.visible, 180), "hiện bảng, không thả thêm đợt")
	check(_enemies().is_empty() and director.number == 3, "sau đợt %d" % director.number)
	result._choose(&"keep")


func _test_time_up_dying() -> void:
	print("Hết giờ rồi chết ở đợt cuối")
	_restart_clock()
	director.number = 0
	director.time_left = 0.5
	director.rest_left = 0.1
	await wait_until(func() -> bool: return _enemies().size() == 1 and director.is_time_over(), 120)
	player.set_invincible(false)
	var blow := info(9999.0)
	blow.source = _enemies()[0]
	player.hurtbox.hit_received.emit(blow)
	check(await wait_until(func() -> bool: return result.visible, 900), "hồi sinh xong thì hiện bảng, không phải đánh lại")
	check(player.health.current > 0.0 and director.number == 0, "đã đứng dậy, tính là qua %d đợt" % director.number)
	player.set_invincible(true)
	result._choose(&"keep")


## Trở lại đánh có giờ, sau khi đã chọn "Đánh tiếp".
func _restart_clock() -> void:
	director._timed = true
	director.running = true
	director.number = 3


func _test_hints() -> void:
	print("Gợi ý phím")
	director.rest_left = 60.0
	var hints := arena.get_node("ControlHints") as ControlHints
	var list := hints.get_node("%List")
	var rows := list.get_child_count()
	check(rows >= 6, "đang có %d dòng" % rows)
	var before := _text_of(list)
	check(before.contains("Né"), "có dòng Né")
	for i: int in 3:
		await reset_player()
		await tap(&"dodge", 3, "key")
		await wait_state(["Idle"])
	await game_time(1.0)
	check(not _text_of(list).contains("Space: Né"), "né ba lần thì dòng đó mất")
	Settings.rebind(&"cast", _key(KEY_X))
	check(_text_of(list).contains("X: Pháp"), "đổi phím thì gợi ý đổi theo")
	check(not _text_of(list).contains("Đổi vũ khí"), "một vũ khí: chưa nhắc nút đổi")
	wear(&"weapon_2", &"wpn_khai_son_dao")
	var last := list.get_child(-1) as Label
	var added := list.get_child(-2) as Label
	check(added.text.contains("Đổi vũ khí") and last.text.contains("Khóa"), "mang thêm vũ khí thứ hai: thêm dòng \"%s\", đứng trước \"%s\"" % [added.text, last.text])
	wear(&"weapon_2", &"")
	GameState.add_linh_thach(638)
	var raised := GameState.attributes.duplicate()
	raised[&"can_cot"] += 1
	GameState.raise_attributes(raised)
	var file := FileAccess.get_file_as_string(Trial.session_path)
	check(
			file.contains("chết lần 1") and file.contains("hết giờ") and file.contains("chọn: keep"),
			"sổ ghi buổi chơi đủ: chết, hết giờ, lựa chọn")
	check(file.contains("Kiếm Khách cấp 8") and file.contains("lên cấp 9"), "sổ ghi cả cấp lúc vào và lúc lên cấp")


func _enemies() -> Array[EnemyBase]:
	var result_: Array[EnemyBase] = []
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		if not node.is_queued_for_deletion():
			result_.append(node as EnemyBase)
	return result_


func _kill_all() -> void:
	for enemy: EnemyBase in _enemies():
		enemy.hurtbox.hit_received.emit(info(99999.0))


func _text_of(list: Node) -> String:
	var texts: Array[String] = []
	for child: Node in list.get_children():
		texts.append((child as Label).text)
	return "\n".join(texts)
