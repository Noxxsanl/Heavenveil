extends "kit.gd"
## Vòng chọn tám ô: giữ, nhấn, tay cầm, chuột, thời gian chậm, HUD (S9-06; docs/dac-ta/trang-bi-va-che-tao.md,
## mục 6).

var _menu: RadialMenu


func run() -> void:
	arena.get_node("Training").free()
	_menu = arena.get_node("HUD/%RadialMenu")
	for id: StringName in [&"con_hoi_xuan_dan", &"tool_ho_tam_kinh", &"con_tu_linh_dan"]:
		GameState.give_item(id, 3)
	GameState.assign_radial(2, &"con_hoi_xuan_dan")
	GameState.assign_radial(4, &"tool_ho_tam_kinh")
	GameState.assign_radial(6, &"con_tu_linh_dan")
	await _check_tap()
	await _check_hold_pad()
	await _check_mouse()
	await _check_toggle()
	await _check_interrupted()
	await _check_attack_confirms()
	await _check_lock_on()
	await _check_hud_slot()


func _check_tap() -> void:
	print("Chạm nhanh là dùng, không mở vòng")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	send(&"cast", true, "pad")
	await _real(0.12)
	check(not player.radial.is_open and state() == "Idle", "đang giữ 0,12 giây: chưa làm gì")
	send(&"cast", false, "pad")
	check(await wait_state(["Cast"], 6) >= 0, "thả ra thì niệm Phi Tiêu Phù")
	check(not player.radial.is_open, "vòng không mở")
	await wait_state(["Idle"])


func _check_hold_pad() -> void:
	print("Tay cầm: giữ quá 0,25 giây thì mở, cần phải trỏ, thả ra thì chọn")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var mana := player.mana.current
	send(&"cast", true, "pad")
	await _real(0.35)
	check(player.radial.is_open and _menu.visible, "vòng mở, HUD hiện")
	check(near(Engine.time_scale, 0.2, 0.001) and AudioManager.is_muffled(), "thời gian còn %.2f" % Engine.time_scale)
	check(player.radial.hovered == 0, "đang trỏ ô đang chọn")
	await _stick(1.0, 0.0)
	check(player.radial.hovered == 2 and _name() == "Hồi Xuân Đan", "gạt phải: ô %d, %s" % [player.radial.hovered, _name()])
	await _stick(0.3, 0.2)
	check(player.radial.hovered == 2, "cần về gần giữa: giữ ô đang trỏ")
	await _stick(0.0, 1.0)
	check(player.radial.hovered == 4 and _name() == "Hộ Tâm Kính", "gạt xuống: ô %d, %s" % [player.radial.hovered, _name()])
	await _stick(0.0, 0.0)
	send(&"cast", false, "pad")
	await ticks(3)
	check(not player.radial.is_open and not _menu.visible and near(Engine.time_scale, 1.0, 0.001) and not AudioManager.is_muffled(), "thả ra: đóng, thời gian như thường")
	check(GameState.radial_index == 4 and state() == "Idle" and player.mana.current == mana, "chỉ chọn, chưa dùng")
	await tap(&"cast", 2, "pad")
	check(await wait_state(["UseItem"], 6) >= 0, "chạm tiếp thì dùng Hộ Tâm Kính")
	await wait_state(["Idle"], 90)
	await _hold_open()
	await _stick(-0.75, -0.75)
	check(player.radial.hovered == 7 and _name() == "Ô trống", "chéo trên trái: ô %d, %s" % [player.radial.hovered, _name()])
	await _stick(0.0, 0.0)
	send(&"cast", false, "pad")
	await ticks(3)
	check(GameState.radial_index == 4, "thả ở ô trống thì vẫn là món cũ")


func _check_mouse() -> void:
	print("Chuột: con trỏ so với giữa màn hình")
	var middle := root.get_visible_rect().size * 0.5
	move_mouse(middle + Vector2(-300, 0))
	send(&"cast", true, "key")
	await _real(0.35)
	check(player.radial.is_open and player.radial.hovered == 4, "mở lúc con trỏ ở mép trái: vẫn giữ ô đang chọn")
	move_mouse(middle + Vector2(-280, 0))
	await ticks(3)
	check(player.radial.hovered == 6, "nhích chuột rồi mới tính: ô %d" % player.radial.hovered)
	move_mouse(middle + Vector2(0, 200))
	await ticks(3)
	send(&"cast", false, "key")
	await ticks(3)
	check(GameState.radial_index == 4, "chọn lại Hộ Tâm Kính")
	move_mouse(middle)
	send(&"cast", true, "key")
	await _real(0.35)
	check(player.radial.is_open and not Settings.with_pad, "giữ Q thì mở")
	check(player.radial.hovered == 4, "con trỏ ở giữa: giữ ô đang chọn")
	for case: Array in [[Vector2(-200, 0), 6], [Vector2(150, 5), 2], [Vector2(0, -90), 0], [Vector2(25, 25), 0]]:
		move_mouse(middle + case[0])
		await ticks(3)
		check(player.radial.hovered == case[1], "con trỏ lệch %s: ô %d" % [case[0], player.radial.hovered])
	move_mouse(middle + Vector2(-200, 0))
	await ticks(3)
	send(&"cast", false, "key")
	await ticks(3)
	check(GameState.radial_index == 6 and not player.radial.is_open, "thả Q: chọn Tụ Linh Đan")


func _check_toggle() -> void:
	print("Chế độ nhấn trong Cài đặt: không phải giữ nút nào")
	Settings.change("gameplay", "radial_toggle", true)
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await tap(&"cast", 2, "pad")
	await _real(0.3)
	check(player.radial.is_open and state() == "Idle", "chạm một cái: vòng mở và vẫn mở")
	check((_menu.get_node("%Hint") as Label).text.contains("chỉ chọn"), "dòng nhắc: %s" % (_menu.get_node("%Hint") as Label).text)
	await _stick(0.0, -1.0)
	await _stick(0.0, 0.0)
	check(player.radial.hovered == 0, "vẫn trỏ được")
	await tap(&"attack", 2)
	await ticks(3)
	check(not player.radial.is_open and GameState.radial_index == 0 and state() == "Idle", "bấm Đánh: chỉ chọn, chưa dùng")
	await tap(&"cast", 2, "pad")
	await ticks(3)
	await tap(&"cast", 2, "pad")
	check(await wait_state(["Cast"], 6) >= 0 and not player.radial.is_open, "chạm hai cái: đóng và niệm luôn phép đang chọn")
	await tap(&"cast", 2, "pad")
	await ticks(20)
	check(not player.radial.is_open, "đang niệm mà chạm: quá bộ đệm phím thì thôi")
	await wait_state(["Idle"], 200)
	await ticks(5)
	check(not player.radial.is_open, "niệm xong vòng không tự mở")
	await tap(&"cast", 2, "pad")
	await _stick(-0.75, -0.75)
	await _stick(0.0, 0.0)
	await tap(&"cast", 2, "pad")
	await ticks(3)
	check(not player.radial.is_open and GameState.radial_index == 0 and state() == "Idle", "chạm ở ô trống: đóng, không dùng gì")
	Settings.change("gameplay", "radial_toggle", false)


func _check_interrupted() -> void:
	print("Trúng đòn, né, chết: vòng đóng lại")
	await _hold_open()
	await _stick(1.0, 0.0)
	player.hurtbox.receive(info(10.0))
	await ticks(2)
	check(state() == "Hurt" and not player.radial.is_open, "trúng đòn: %s, vòng đóng" % state())
	# Trúng đòn có khựng hình riêng, tính theo giờ thật, xong mới về như thường
	await wait_until(func() -> bool: return near(Engine.time_scale, 1.0, 0.001), 600)
	check(near(Engine.time_scale, 1.0, 0.001), "rồi thời gian như thường: %.2f" % Engine.time_scale)
	check(GameState.radial_index == 0, "không tính là đã chọn")
	await _stick(0.0, 0.0)
	send(&"cast", false, "pad")
	await wait_state(["Idle"], 120)
	check(state() == "Idle", "thả nút sau đó không làm gì")
	await _hold_open()
	await _stick(1.0, 0.0)
	await tap(&"dodge", 2, "pad")
	await ticks(2)
	check(not player.radial.is_open and GameState.radial_index == 2, "né: đóng, ô đang trỏ thành món đang chọn")
	await _stick(0.0, 0.0)
	send(&"cast", false, "pad")
	await wait_state(["Idle"], 120)
	send(&"attack", true)
	await wait_state(["Attack"], 10)
	send(&"attack", false)
	send(&"cast", true, "pad")
	await _real(0.3)
	check(not player.radial.is_open, "đang chém thì chưa mở")
	await wait_state(["Idle"], 200)
	await _real(0.1)
	check(player.radial.is_open, "chém xong mà còn giữ thì mở")
	send(&"cast", false, "pad")
	await ticks(3)
	GameState.select_radial(0)


func _check_attack_confirms() -> void:
	print("Đang mở vòng mà bấm Đánh: chốt ô, không ra đòn")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await _hold_open()
	await _stick(-1.0, 0.0)
	await tap(&"attack", 2)
	await ticks(2)
	check(not player.radial.is_open and GameState.radial_index == 6 and state() == "Idle", "chọn ô 6, %s" % state())
	await _stick(0.0, 0.0)
	send(&"cast", false, "pad")
	await ticks(3)
	check(state() == "Idle", "thả Pháp sau đó không dùng món")


func _check_lock_on() -> void:
	print("Đang khóa mục tiêu: cần phải chọn ô chứ không đổi mục tiêu")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var scene := load("res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn") as PackedScene
	var enemies: Array[EnemyBase] = []
	for x: float in [-2.0, 2.0]:
		enemies.append(await spawn_enemy(scene, Vector3(x, 0, 4)))
		freeze(enemies[-1])
	await tap(&"lock_on", 2, "pad")
	await ticks(3)
	var target := player.targeting.target
	check(player.targeting.is_locked(), "đã khóa")
	await _hold_open()
	await _stick(1.0, 0.0)
	await _stick(0.0, 0.0)
	await _stick(-1.0, 0.0)
	await _stick(0.0, 0.0)
	check(player.targeting.target == target, "gạt qua lại: vẫn khóa kẻ cũ")
	send(&"cast", false, "pad")
	await ticks(3)
	# Gạt về phía có kẻ kia rồi thả nút Pháp mà chưa thả cần
	var other := enemies[1] if enemies[0].hurtbox == target else enemies[0]
	var camera := root.get_viewport().get_camera_3d()
	var toward := (camera.unproject_position(other.global_position) - camera.unproject_position(target.global_position)).normalized()
	await _hold_open()
	await _stick(toward.x, toward.y)
	send(&"cast", false, "pad")
	await ticks(10)
	check(enemies.size() == 2 and not player.radial.is_open and player.targeting.target == target, "thả Pháp khi cần còn gạt: vẫn khóa kẻ cũ")
	await _stick(0.0, 0.0)
	await _stick(toward.x, toward.y)
	check(player.targeting.target == other.hurtbox, "thả cần rồi gạt lại thì đổi mục tiêu như thường")
	await _stick(0.0, 0.0)
	player.targeting.release()
	await clear_enemies()


func _check_hud_slot() -> void:
	print("Ô Pháp ở góc trái dưới")
	var slot := arena.get_node("HUD/%ItemSlot") as ActionSlot
	var icon := slot.get_node("%Icon") as TextureRect
	var number := slot.get_node("%Number") as Label
	GameState.select_radial(2)
	check(icon.texture == (Database.get_data(&"con_hoi_xuan_dan") as ItemData).icon and number.text == "3", "Hồi Xuân Đan: ghi %s viên" % number.text)
	GameState.remove_item(&"con_hoi_xuan_dan", 2)
	check(number.text == "1", "dùng 2 viên: còn %s" % number.text)
	GameState.select_radial(0)
	check(number.text == "8", "Phi Tiêu Phù: ghi %s Linh Lực" % number.text)
	GameState.unequip_spell(&"spl_phi_tieu_phu")
	check(icon.texture == null and number.text == "", "ô trống")
	var texts: Array[String] = []
	player.refused.connect(func(text: String) -> void: texts.append(text))
	await tap(&"cast", 2, "pad")
	await ticks(3)
	check(texts == (["Ô đang chọn còn trống"] as Array[String]), "bấm Pháp: %s" % str(texts))
	GameState.reset()


func _hold_open() -> void:
	await wait_state(["Idle"], 200)
	send(&"cast", true, "pad")
	await _real(0.35)
	if not player.radial.is_open:
		check(false, "vòng chọn không mở")


func _name() -> String:
	return (_menu.get_node("%ItemName") as Label).text


## Giữ cần phải ở vị trí này.
func _stick(x: float, y: float) -> void:
	for pair: Array in [[JOY_AXIS_RIGHT_X, x], [JOY_AXIS_RIGHT_Y, y]]:
		var event := InputEventJoypadMotion.new()
		event.axis = pair[0]
		event.axis_value = pair[1]
		Input.parse_input_event(event)
	Input.flush_buffered_events()
	await ticks(3)


## Chờ chừng này giây tính theo nhịp vật lý, không theo tốc độ thời gian.
func _real(seconds: float) -> void:
	await ticks(roundi(seconds * 60.0))
