extends "kit.gd"
## Tự nhắm mềm và khóa mục tiêu (S4-03; docs/dac-ta/chien-dau.md, mục 11). Chạy thêm --fixed-fps 60.

const THUY_TAC := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")

var _changes: Array[Hurtbox] = []


func run() -> void:
	player.targeting.target_changed.connect(func(target: Hurtbox) -> void: _changes.append(target))
	await _check_dummy_lock()
	# Từ đây chỉ còn quái do bài thử dựng
	arena.get_node("Training").free()
	await _check_cone()
	await _check_priority()
	await _check_no_stick()
	await _check_mouse_aim()
	await _check_wall()
	await _check_loose_aim()
	await _check_lock()
	await _check_lock_moves()
	await _check_mouse_lock()
	await _check_switch()
	await _check_release()
	await _check_dead_player()


## Bù nhìn cũng khóa được, để thử mà không bị đánh.
func _check_dummy_lock() -> void:
	print("Khóa bù nhìn")
	var straw := arena.get_node("Training").get_child(0) as Node3D
	for child: Node in arena.get_node("Training").get_children():
		if child is TrainingDummy:
			straw = child as Node3D
			break
	await reset_player(straw.global_position + Vector3(0, 0, 3), Vector3.FORWARD)
	await tap(&"lock_on", 2, "pad")
	await ticks(2)
	check(player.targeting.is_locked() and player.targeting.target.owner == straw, "khóa được bù nhìn trước mặt")
	check(_mark_of(straw).visible, "có dấu khóa trên đầu")
	await tap(&"lock_on", 2, "pad")
	await ticks(2)
	check(not player.targeting.is_locked() and not _mark_of(straw).visible, "bấm lần nữa thì nhả")


func _check_cone() -> void:
	print("Hình nón 70°, tầm 4 m")
	var cases: Array[Array] = [
		[30.0, 2.6, true], [-34.0, 2.0, true], [40.0, 2.0, false], [-60.0, 1.5, false],
		[0.0, 3.9, true], [15.0, 3.9, true], [15.0, 4.3, false]]
	for case: Array in cases:
		var angle: float = case[0]
		var distance: float = case[1]
		var enemy := await _place(Vector3.BACK.rotated(Vector3.UP, deg_to_rad(angle)) * distance)
		await reset_player(Vector3.ZERO, Vector3.FORWARD)
		var facing := await _strike(Vector3.BACK)
		var toward := _flat(enemy.global_position - player.global_position)
		var turned := facing.angle_to(toward) < deg_to_rad(3.0)
		var kept := facing.angle_to(Vector3.BACK) < deg_to_rad(1.0)
		var turns: bool = case[2]
		check(
				turned if turns else kept, "lệch %.0f°, cách %.1f m: %s" % [
						angle, distance, "xoay về địch" if turns else "đánh theo hướng cần"])
		await clear_enemies()


func _check_priority() -> void:
	print("Ưu tiên kẻ gần, kẻ nằm giữa")
	var near_by := await _place(_at(12.0, 1.8))
	await _place(_at(-12.0, 3.6))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	var facing := await _strike(Vector3.BACK)
	check(_points_at(facing, near_by), "cùng độ lệch: chọn kẻ cách 1,8 m, bỏ kẻ cách 3,6 m")
	await clear_enemies()
	await _place(_at(30.0, 2.0))
	var central := await _place(_at(-3.0, 2.3))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	facing = await _strike(Vector3.BACK)
	check(_points_at(facing, central), "gần bằng nhau: chọn kẻ nằm giữa hình nón")
	await clear_enemies()


func _check_no_stick() -> void:
	print("Không nghiêng cần: hình nón quanh hướng đang nhìn")
	var enemy := await _place(_at(28.0, 2.4))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	check(_points_at(await _strike(Vector3.ZERO), enemy), "địch lệch 28° trước mặt: xoay về nó")
	await reset_player(Vector3.ZERO, Vector3.FORWARD)
	var facing := await _strike(Vector3.ZERO)
	check(facing.angle_to(Vector3.FORWARD) < 0.02, "địch ở sau lưng: vẫn đánh về phía trước")
	await clear_enemies()


func _check_mouse_aim() -> void:
	print("Đánh bằng chuột: hình nón quanh hướng tới con trỏ")
	var enemy := await _place(_at(25.0, 2.4))
	await reset_player(Vector3.ZERO, Vector3.FORWARD)
	_point_mouse_at(Vector3.BACK * 2.0 + Vector3.UP * Player.AIM_HEIGHT)
	send(&"attack", true, "mouse")
	await ticks(2)
	var facing := player.facing
	send(&"attack", false, "mouse")
	await wait_state(["Idle"])
	check(_points_at(facing, enemy), "con trỏ lệch 25°: xoay về địch")
	await clear_enemies()


func _check_wall() -> void:
	print("Vách che thì không nhắm")
	var enemy := await _place(Vector3(-6.5, 0, 8.0))
	await reset_player(Vector3(-6.5, 0, 5.2), Vector3.BACK)
	var aim := Vector3.BACK.rotated(Vector3.UP, deg_to_rad(20))
	var facing := await _strike(aim)
	check(facing.angle_to(aim) < 0.03, "địch sau trụ đá: đánh theo hướng cần")
	enemy.hurtbox.invulnerable = true
	await clear_enemies()


## "Xong khi" của S4-03: đánh trúng hướng địch mà không cần khóa.
func _check_loose_aim() -> void:
	print("40 nhát, cần lệch tới 30°, địch đứng bất kỳ hướng nào trong 1,2–2,6 m")
	var random := RandomNumberGenerator.new()
	random.seed = 4
	var hits := 0
	var turned := 0
	for i: int in 40:
		var direction := Vector3.BACK.rotated(Vector3.UP, random.randf() * TAU)
		var enemy := await _place(direction * random.randf_range(1.2, 2.6))
		await reset_player(Vector3.ZERO, -direction)
		var full := enemy.health.current
		var error := deg_to_rad(random.randf_range(-30.0, 30.0))
		if _points_at(await _strike(direction.rotated(Vector3.UP, error)), enemy):
			turned += 1
		hits += 1 if enemy.health.current < full else 0
		await clear_enemies()
	check(turned == 40, "xoay về địch %d/40" % turned)
	check(hits == 40, "trúng %d/40" % hits)


func _check_lock() -> void:
	print("Khóa bằng tay cầm: gần nhất, ưu tiên trước mặt")
	var front := await _place(Vector3(0, 0, 5))
	var behind := await _place(Vector3(0, 0, -4))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	_changes.clear()
	await tap(&"lock_on", 2, "pad")
	await ticks(2)
	check(_locked(front), "trước mặt 5 m thắng sau lưng 4 m")
	check(_changes == ([front.hurtbox] as Array[Hurtbox]), "báo target_changed một lần")
	var bars := front.get_node("EnemyBars") as EnemyBars
	await process_frame
	await process_frame
	check((bars.get_node("%Box") as Control).visible and _mark_of(front).visible, "hiện máu và dấu khóa")
	check(not _mark_of(behind).visible, "con kia không có dấu")
	await tap(&"lock_on", 2, "pad")
	behind.global_position = Vector3(0, 0, -2)
	await ticks(3)
	await tap(&"lock_on", 2, "pad")
	await ticks(2)
	check(_locked(behind), "sau lưng mà rất gần thì vẫn khóa nó")
	await tap(&"lock_on", 2, "pad")
	await clear_enemies()


func _check_lock_moves() -> void:
	print("Đang khóa: chạy hướng nào mặt cũng nhìn mục tiêu")
	var enemy := await _place(Vector3(0, 0, 4))
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await tap(&"lock_on", 2, "pad")
	await ticks(2)
	var worst := 0.0
	var worst_model := 0.0
	var strafed := 0
	for i: int in 150:
		_stick(JOY_AXIS_LEFT_X, Vector3.BACK.rotated(Vector3.UP, i / 150.0 * TAU))
		await physics_frame
		if i < 20:
			continue
		var toward := _flat(enemy.global_position - player.global_position)
		worst = maxf(worst, player.facing.angle_to(toward))
		worst_model = maxf(worst_model, (-player.model.global_basis.z).angle_to(toward))
		strafed += 1 if player.model.strafing else 0
	check(worst < deg_to_rad(4.0), "hướng nhìn lệch nhiều nhất %.1f°" % rad_to_deg(worst))
	check(worst_model < deg_to_rad(20.0), "mô hình lệch nhiều nhất %.1f°" % rad_to_deg(worst_model))
	check(strafed == 130, "chân bước theo hướng chạy, thân nhìn mục tiêu")
	_stick(JOY_AXIS_LEFT_X, Vector3.ZERO)
	await ticks(3)
	check(not player.model.strafing, "đứng lại thì thôi")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	check(_points_at(await _strike(Vector3.FORWARD), enemy), "nghiêng cần ra xa rồi Đánh: vẫn đánh về mục tiêu")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	_stick(JOY_AXIS_LEFT_X, Vector3.RIGHT)
	await tap(&"dodge", 2, "pad")
	await ticks(3)
	check(player.facing.angle_to(Vector3.RIGHT) < 0.05, "né thì lộn theo hướng cần")
	_stick(JOY_AXIS_LEFT_X, Vector3.ZERO)
	await wait_state(["Idle"])
	await ticks(2)
	check(near(player.global_position.x, 3.5, 0.15) and _points_at(player.facing, enemy), "né xong lại nhìn mục tiêu")
	await reset_player(Vector3.ZERO, Vector3.BACK)
	await tap(&"dodge", 2, "pad")
	await wait_state(["Idle"])
	check(near(player.global_position.z, -2.45, 0.1), "né không bấm hướng: lùi xa mục tiêu")
	# Tụ lực cũng ngắm mục tiêu
	send(&"attack", true)
	await wait_state(["Charge"])
	_stick(JOY_AXIS_LEFT_X, Vector3.RIGHT)
	await ticks(20)
	check(_points_at(player.facing, enemy), "tụ lực vừa đi vừa ngắm mục tiêu")
	_stick(JOY_AXIS_LEFT_X, Vector3.ZERO)
	send(&"attack", false)
	await wait_state(["Idle"])
	await tap(&"lock_on", 2, "pad")
	await clear_enemies()


func _check_mouse_lock() -> void:
	print("Khóa bằng chuột giữa: kẻ gần con trỏ nhất")
	var left := await _place(Vector3(-4, 0, 3))
	var right := await _place(Vector3(4, 0, 1))
	await reset_player(Vector3.ZERO, Vector3.LEFT)
	_point_mouse_at(right.global_position + Vector3(0.5, 1, 0))
	await tap(&"lock_on", 2, "mouse")
	await ticks(2)
	check(_locked(right), "con trỏ ở gần con bên phải")
	await tap(&"lock_on", 2, "mouse")
	_point_mouse_at(left.global_position + Vector3(0, 1, 0))
	await tap(&"lock_on", 2, "mouse")
	await ticks(2)
	check(_locked(left), "con trỏ ở gần con bên trái")
	await tap(&"lock_on", 2, "mouse")
	await clear_enemies()


func _check_switch() -> void:
	print("Đổi mục tiêu bằng lăn chuột và cần phải")
	# Nhìn từ trên xuống, theo chiều kim đồng hồ: bắc (−Z), đông (+X), nam (+Z)
	var north := await _place(Vector3(0, 0, -4))
	var east := await _place(Vector3(4, 0, 0))
	var south := await _place(Vector3(0, 0, 4))
	await reset_player(Vector3.ZERO, Vector3.FORWARD)
	await tap(&"lock_on", 2, "pad")
	await ticks(2)
	check(_locked(north), "bắt đầu ở con phía bắc")
	var order: Array[EnemyBase] = []
	for i: int in 3:
		await _wheel(MOUSE_BUTTON_WHEEL_DOWN)
		order.append(player.targeting.target.owner as EnemyBase)
	check(order == ([east, south, north] as Array[EnemyBase]), "lăn xuống: theo chiều kim đồng hồ, đủ vòng")
	await _wheel(MOUSE_BUTTON_WHEEL_UP)
	check(_locked(south), "lăn lên: ngược chiều")
	# Trên màn hình: đông ở bên phải phía trên, nam ở bên trái phía dưới so với giữa hình
	var toward := _screen(east) - _screen(south)
	_push_stick(JOY_AXIS_RIGHT_X, toward.normalized())
	await ticks(20)
	check(_locked(east), "gạt cần phải về phía con phía đông")
	_push_stick(JOY_AXIS_RIGHT_X, Vector2.ZERO)
	await ticks(3)
	_push_stick(JOY_AXIS_RIGHT_X, -toward.normalized())
	await ticks(3)
	check(_locked(south), "gạt ngược lại thì về con phía nam")
	_push_stick(JOY_AXIS_RIGHT_X, Vector2.ZERO)
	await ticks(3)
	_push_stick(JOY_AXIS_RIGHT_X, (_screen(south) - _screen(north)).normalized())
	await ticks(3)
	check(_locked(south), "gạt về phía không có ai: giữ nguyên")
	_push_stick(JOY_AXIS_RIGHT_X, Vector2.ZERO)
	await tap(&"lock_on", 2, "pad")
	_changes.clear()
	await _wheel(MOUSE_BUTTON_WHEEL_DOWN)
	check(not player.targeting.is_locked() and _changes.is_empty(), "chưa khóa thì lăn chuột không làm gì")
	await clear_enemies()


func _check_release() -> void:
	print("Nhả khóa: quá 15 m, khuất 1,5 giây, mục tiêu chết hoặc biến mất")
	var enemy := await _place(Vector3(0, 0, 4))
	await _lock_on(Vector3.ZERO, enemy)
	enemy.global_position = Vector3(0, 0, -9.5)
	player.global_position = Vector3(0, 0, 5.2)
	await ticks(3)
	check(player.targeting.is_locked(), "cách 14,7 m: còn giữ")
	player.global_position = Vector3(0, 0, 5.8)
	await ticks(3)
	check(not player.targeting.is_locked(), "cách 15,3 m: nhả")
	# Trụ đá 2 m ở (−6,5; 6,5)
	enemy.global_position = Vector3(-6.5, 0, 8.6)
	await _lock_on(Vector3(-3, 0, 8.6), enemy)
	player.global_position = Vector3(-6.5, 0, 4.4)
	await game_time(1.3)
	check(player.targeting.is_locked(), "khuất 1,3 giây: còn giữ")
	player.global_position = Vector3(-3, 0, 8.6)
	await ticks(5)
	player.global_position = Vector3(-6.5, 0, 4.4)
	await game_time(1.3)
	check(player.targeting.is_locked(), "ló ra một chút thì đếm lại từ đầu")
	await game_time(0.3)
	check(not player.targeting.is_locked(), "khuất quá 1,5 giây: nhả")
	# Nhìn qua được vách đá 1 m
	enemy.global_position = Vector3(6.5, 0, 7.5)
	await _lock_on(Vector3(6.5, 0, 3.5), enemy)
	await game_time(2.0)
	check(_locked(enemy), "đứng sau vách 1 m thì vẫn giữ")
	enemy.hurtbox.receive(_blow(9999.0))
	await ticks(3)
	check(not player.targeting.is_locked() and not _mark_of(enemy).visible, "mục tiêu chết: nhả")
	await clear_enemies()
	enemy = await _place(Vector3(0, 0, 4))
	await _lock_on(Vector3.ZERO, enemy)
	_changes.clear()
	enemy.free()
	check(_changes == ([null] as Array[Hurtbox]) and not player.targeting.is_locked(), "mục tiêu bị xóa: nhả ngay")
	await ticks(3)


func _check_dead_player() -> void:
	print("Người chơi chết: nhả khóa, bấm không ăn; sống lại thì khóa được")
	var enemy := await _place(Vector3(0, 0, 4))
	await _lock_on(Vector3.ZERO, enemy)
	player.hurtbox.receive(info(99999.0))
	await ticks(3)
	check(state() == "Dead" and not player.targeting.is_locked(), "chết thì nhả")
	await tap(&"lock_on", 2, "pad")
	await ticks(3)
	check(not player.targeting.is_locked(), "đang nằm thì không khóa được")
	await wait_state(["Idle"])
	await _lock_on(Vector3.ZERO, enemy)
	check(_locked(enemy), "sống lại thì khóa được")
	await clear_enemies()


func _lock_on(at: Vector3, enemy: EnemyBase) -> void:
	await reset_player(at, _flat(enemy.global_position - at))
	# Chờ camera bám kịp: chỉ khóa được kẻ trong khung hình
	await ticks(40)
	await tap(&"lock_on", 2, "pad")
	await ticks(2)


## Con quái đứng im như tượng.
func _place(at: Vector3) -> EnemyBase:
	var enemy := await spawn_enemy(THUY_TAC, at)
	freeze(enemy)
	return enemy


## Điểm lệch angle độ so với +Z, cách gốc distance mét.
func _at(angle: float, distance: float) -> Vector3:
	return Vector3.BACK.rotated(Vector3.UP, deg_to_rad(angle)) * distance


## Nghiêng cần về hướng này rồi Đánh; trả về hướng của đòn.
func _strike(toward: Vector3) -> Vector3:
	_stick(JOY_AXIS_LEFT_X, toward)
	send(&"attack", true)
	await ticks(2)
	var facing := player.facing
	send(&"attack", false)
	_stick(JOY_AXIS_LEFT_X, Vector3.ZERO)
	await wait_state(["Idle"])
	return facing


func _points_at(facing: Vector3, enemy: EnemyBase) -> bool:
	return facing.angle_to(_flat(enemy.global_position - player.global_position)) < deg_to_rad(4.0)


func _locked(enemy: EnemyBase) -> bool:
	return player.targeting.target == enemy.hurtbox and enemy.hurtbox.locked


func _mark_of(character: Node3D) -> Control:
	return character.get_node("EnemyBars").get_node("%LockMark") as Control


func _screen(enemy: EnemyBase) -> Vector2:
	return root.get_camera_3d().unproject_position(enemy.hurtbox.global_position)


## Nghiêng cần về một hướng trên mặt đất.
func _stick(axis: JoyAxis, toward: Vector3) -> void:
	var view := player._view_basis()
	_push_stick(axis, Vector2(toward.dot(view.x), toward.dot(view.z)))


func _push_stick(axis: JoyAxis, value: Vector2) -> void:
	for i: int in 2:
		var event := InputEventJoypadMotion.new()
		event.axis = (axis + i) as JoyAxis
		event.axis_value = value[i]
		Input.parse_input_event(event)
	Input.flush_buffered_events()


func _wheel(button: MouseButton) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
	Input.flush_buffered_events()
	await ticks(3)


func _point_mouse_at(at: Vector3) -> void:
	move_mouse(root.get_camera_3d().unproject_position(at))


func _blow(amount: float) -> DamageInfo:
	var result := info(amount, Vector3.BACK)
	result.source = player
	return result


func _flat(offset: Vector3) -> Vector3:
	return Vector3(offset.x, 0.0, offset.z)
