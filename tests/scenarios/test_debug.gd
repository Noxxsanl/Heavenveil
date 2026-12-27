extends "kit.gd"
## Phím F6, console và bảng F2 (docs/kiem-thu.md, mục 4), trong cảnh thử boss. Chạy thêm --fixed-fps 60.

var _keys: DebugKeys


func scene_path() -> String:
	return "res://levels/test/test_boss_ha_ba.tscn"


func keeps_enemies() -> bool:
	return true


func run() -> void:
	GameState.reset()
	_keys = arena.get_node("DebugKeys") as DebugKeys
	await _check_gift()
	await _check_open_close()
	_check_commands()
	_check_gear_commands()
	await _check_spawn()
	await _check_boss()
	await _check_player_view()


func _check_gift() -> void:
	print("F6: cộng 10.000 Linh Thạch")
	press_key(KEY_F6)
	await ticks(2)
	check(GameState.linh_thach == 10000, "Linh Thạch %d" % GameState.linh_thach)


func _check_open_close() -> void:
	print("Phím ` mở console và tạm dừng game; ` hoặc Esc thì đóng")
	press_key(KEY_QUOTELEFT)
	await process_frame
	check(_console() != null and _console().visible and get_tree().paused, "mở ra, game dừng")
	var line := _console().get_node("%Line") as LineEdit
	check(line.has_focus() and line.text == "", "con trỏ nằm trong ô nhập, chưa có chữ thừa")
	var held := _key(KEY_QUOTELEFT)
	held.pressed = true
	held.echo = true
	Input.parse_input_event(held)
	Input.flush_buffered_events()
	await process_frame
	check(_console().visible and line.text == "", "giữ phím thì console vẫn mở, không thêm chữ")
	var spot := player.global_position
	send(&"move_right", true)
	await ticks(20)
	send(&"move_right", false)
	check(player.global_position.is_equal_approx(spot), "phím gõ vào không làm nhân vật chạy")
	press_key(KEY_QUOTELEFT)
	await process_frame
	check(not _console().visible and not get_tree().paused, "bấm lại thì đóng, game chạy tiếp")
	press_key(KEY_QUOTELEFT)
	await process_frame
	line.text_submitted.emit("linh_thach 5")
	await process_frame
	check(GameState.linh_thach == 10005 and line.text == "", "gõ lệnh rồi Enter: chạy lệnh, xóa ô nhập")
	press_key(KEY_UP)
	await process_frame
	check(line.text == "linh_thach 5", "phím lên: gọi lại lệnh trước")
	press_key(KEY_ESCAPE)
	await process_frame
	check(not _console().visible, "Esc cũng đóng")


func _check_commands() -> void:
	print("Các lệnh")
	var console := _console()
	for command: String in DebugConsole.HELP:
		check(console.execute("help").contains(command), "help có %s" % command)
	check(console.execute("HEEL").begins_with("Không có lệnh") and console.execute("  ") == "", "gõ sai thì báo")
	console.execute("linh_thach -20000")
	check(GameState.linh_thach == 0, "trừ quá số đang có thì về 0")
	check(console.execute("linh_thach abc").begins_with("Cần một số"), "không phải số thì báo")
	console.execute("god")
	check(player.invincible, "god bật bất tử")
	console.execute("god")
	check(not player.invincible, "god lần nữa thì tắt")
	player.health.apply_damage(info(300.0))
	player.mana.try_spend(50.0)
	GameState.use_flask()
	console.execute("heal")
	check(player.health.current == player.health.max_health and player.mana.current == player.mana.max_mana
			and GameState.flask_charges == 3, "heal hồi đầy")
	console.execute("speed 0.5")
	check(is_equal_approx(Engine.time_scale, 0.5), "speed 0.5")
	console.execute("speed 9")
	check(is_equal_approx(Engine.time_scale, 2.0), "speed 9: chỉ tới 2")
	TimeScale.request(&"thu", 0.1)
	check(is_equal_approx(Engine.time_scale, 0.2), "khựng hình vẫn nhân thêm vào")
	TimeScale.release(&"thu")
	console.execute("speed 1")
	check(is_equal_approx(Engine.time_scale, 1.0), "speed 1 về như cũ")


func _check_gear_commands() -> void:
	print("attr, equip: đổi chỉ số, đổi đồ")
	var console := _console()
	var power := player.attack_power()
	check(console.execute("attr").contains("Cấp 8") and console.execute("attr").contains("than_phap: 16"), "attr: xem chỉ số")
	check(console.execute("attr than_phap 30").contains("Cấp 22") and player.attack_power() > power,
			"attr than_phap 30: công %.1f → %.1f" % [power, player.attack_power()])
	console.execute("attr than_phap 16")
	check(player.attack_power() == power, "đặt lại 16 thì về như cũ")
	check(console.execute("attr than_phap").begins_with("Cần") and console.execute("attr mau 3").begins_with("Cần"), "thiếu số, sai tên thì báo")
	check(console.execute("equip weapon_1 wpn_khai_son_dao").contains("Khai Sơn Đao") and player.loadout.weapon.id == &"wpn_khai_son_dao",
			"equip weapon_1: đổi vũ khí")
	check(console.execute("equip body wpn_kiem_ngan").contains("không phải món mặc được")
			and console.execute("equip head arm_tu_tu_than").contains("không phải món mặc được")
			and console.execute("equip talisman_1 org_vo_can").contains("không phải món mặc được")
			and console.execute("equip body arm_khong_co").contains("không phải món mặc được"), "sai ô, sai loại, sai ID thì báo")
	var defense := player.hurtbox.defense
	check(not console.execute("equip body none").contains("body:") and player.hurtbox.defense < defense, "none: cởi ra")
	console.execute("equip body arm_tu_tu_than")
	console.execute("equip weapon_1 wpn_thanh_phong_kiem")
	check(player.attack_power() == power and player.hurtbox.defense == defense, "mặc lại thì về như cũ")


func _check_spawn() -> void:
	print("spawn: tạo quái trước mặt")
	var console := _console()
	check(console.execute("spawn").begins_with("Cần ID quái") and console.execute("spawn boss_ha_ba").begins_with("Cần ID quái"), "thiếu ID, ID không tạo được thì báo")
	for id: StringName in DebugConsole.SPAWNABLE:
		var known := get_tree().get_nodes_in_group(EnemyBase.GROUP)
		console.execute("spawn " + id)
		await ticks(2)
		var enemy: EnemyBase = null
		for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
			if not known.has(node):
				enemy = node as EnemyBase
		check(enemy != null and enemy.data.id == id, "%s: đúng con" % id)
		var gap := enemy.global_position.distance_to(player.global_position)
		check(gap > 1.0 and gap < 5.0, "cách người chơi %.1f m" % gap)
		enemy.queue_free()
		await ticks(2)


func _check_boss() -> void:
	print("kill_all: hạ quái trong khu, chừa boss chưa đánh")
	var arena_node := arena.get_node("ArenaHaBa") as BossArena
	check(_console().execute("kill_all") == "Đã hạ 2 con", "hai Thủy tặc")
	await ticks(5)
	check(GameState.linh_thach == 80 and is_instance_valid(arena_node.boss) and not GameState.has_flag(&"boss_ha_ba"), "được 80 Linh Thạch, boss còn nguyên")
	await reset_player(Vector3(0, 0.05, 10.2))
	await wait_until(func() -> bool: return arena_node.in_fight, 60)
	check(_console().execute("kill_all") == "Đã hạ 1 con", "đang đánh thì hạ được boss")
	await ticks(5)
	check(GameState.has_flag(&"boss_ha_ba") and not arena_node.in_fight, "tính là thắng")
	check(_console().execute("kill_all") == "Đã hạ 0 con", "gõ nữa thì không còn ai")


func _check_player_view() -> void:
	print("F2 có Linh Lực")
	press_key(KEY_F2)
	await process_frame
	await process_frame
	var label: Label = null
	for node: Node in _keys.get_children():
		if node is PlayerView:
			label = node.get_child(0) as Label
	check(label != null and label.text.contains("Linh Lực 100"), "bảng F2 ghi Linh Lực")
	var expected := "Cấp %d · Công %.1f · Phòng ngự %d" % [
		player.stats.level(), player.attack_power(), roundi(player.stats.value(&"defense")),
	]
	check(label.text.contains(expected), "và %s" % expected)
	press_key(KEY_F2)
	await process_frame


func _console() -> DebugConsole:
	for node: Node in _keys.get_children():
		if node is DebugConsole:
			return node
	return null
