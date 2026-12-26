extends "kit.gd"
## Hồ lô (S5-04; docs/dac-ta/chien-dau.md, mục 9): trừ lượt ở mốc 0,3 giây, hồi dần, hủy bằng né, bị đánh
## giữa chừng, hết lượt, nạp đầy khi nghỉ. Chạy thêm --fixed-fps 60.

const HEAL := 178.5
const STEP := 1.0 / 60.0


func run() -> void:
	GameState.reset()
	await _check_drink()
	await _check_slow_walk()
	await _check_dodge()
	await _check_hit_before()
	await _check_hit_after()
	await _check_empty()
	_check_refill()


func _check_drink() -> void:
	print("Uống: 0,3 giây trừ một lượt, hồi 35% trong 0,5 giây, 0,9 giây thì xong")
	await _start(100.0)
	check(GameState.flask_charges == 3 and GameState.flask_max == 3, "vào game có 3 lượt")
	await _drink()
	var time := 0.0
	var spent_at := -1.0
	var full_at := -1.0
	while state() == "Drink" and time < 3.0:
		await physics_frame
		time += STEP
		if spent_at < 0.0 and GameState.flask_charges < 3:
			spent_at = time
			check(player.health.current < 110.0, "vừa trừ lượt thì mới bắt đầu hồi")
		if full_at < 0.0 and near(player.health.current, 100.0 + HEAL, 0.1):
			full_at = time
	check(near(spent_at, 0.3, 0.035), "trừ lượt lúc %.2f giây" % spent_at)
	check(near(full_at - spent_at, 0.5, 0.035), "hồi xong sau đó %.2f giây" % (full_at - spent_at))
	check(near(time, 0.9, 0.035) and state() == "Idle", "xong động tác lúc %.2f giây" % time)
	check(near(player.health.current, 100.0 + HEAL, 0.1), "hồi được %.1f" % (player.health.current - 100.0))
	check(GameState.flask_charges == 2 and _slot_number() == "2", "HUD hiện %s lượt" % _slot_number())
	await _start(400.0)
	await _drink()
	await wait_state(["Idle"])
	await ticks(5)
	check(player.health.current == player.health.max_health, "gần đầy máu thì hồi tới đầy, không quá")


func _check_slow_walk() -> void:
	print("Vừa uống vừa đi: tốc độ còn 40%")
	await _start(100.0)
	send(&"move_right", true)
	await ticks(20)
	var running := _speed()
	await _drink()
	await ticks(10)
	var walking := _speed()
	send(&"move_right", false)
	await wait_state(["Idle", "Move"])
	check(near(running, 5.0, 0.05) and near(walking, 2.0, 0.05), "chạy %.2f, vừa uống vừa đi %.2f m/s" % [running, walking])


func _check_dodge() -> void:
	print("Né trước mốc thì hủy, không mất lượt; sau mốc thì không né được")
	await _start(100.0)
	await _drink()
	await ticks(12)
	await tap(&"dodge")
	check(state() == "Dodge" and GameState.flask_charges == 3, "0,2 giây: né được, còn %d lượt" % GameState.flask_charges)
	await wait_state(["Idle"])
	await game_time(0.6)
	check(player.health.current == 100.0, "và không hồi máu")
	await _start(100.0)
	await _drink()
	await ticks(24)
	await tap(&"dodge")
	await ticks(12)
	check(state() == "Drink", "0,4 giây: bấm né không có tác dụng")
	await wait_state(["Idle"])
	check(GameState.flask_charges == 2, "uống hết động tác, còn %d lượt" % GameState.flask_charges)
	await _start(100.0)
	await _drink()
	await ticks(46)
	await tap(&"dodge", 2)
	await ticks(8)
	check(state() == "Dodge", "bấm sớm trong 0,2 giây cuối thì né ngay khi xong (%s)" % state())
	await wait_state(["Idle"])


func _check_hit_before() -> void:
	print("Bị đánh trước mốc: đứt động tác, còn nguyên lượt")
	await _start(200.0)
	await _drink()
	await ticks(12)
	player.hurtbox.receive(info(20.0))
	await ticks(2)
	check(state() == "Hurt" and GameState.flask_charges == 3, "%s, còn %d lượt" % [state(), GameState.flask_charges])
	await wait_state(["Idle"])
	await game_time(0.6)
	check(player.health.current == 180.0, "không hồi máu")


func _check_hit_after() -> void:
	print("Bị đánh sau mốc: vẫn hồi đủ")
	await _start(200.0)
	await _drink()
	await ticks(21)
	player.hurtbox.receive(info(20.0))
	await ticks(2)
	check(state() == "Hurt" and GameState.flask_charges == 2, "%s, còn %d lượt" % [state(), GameState.flask_charges])
	await wait_state(["Idle"])
	await game_time(0.6)
	check(near(player.health.current, 180.0 + HEAL, 0.1), "máu %.1f" % player.health.current)
	await _start(100.0)
	await _drink()
	await ticks(21)
	player.hurtbox.receive(info(999.0))
	await game_time(0.7)
	check(player.health.is_dead(), "bị đánh chết thì phần hồi còn lại không làm sống dậy")
	await wait_state(["Idle"])
	check(player.health.current == player.health.max_health, "đứng dậy với đầy máu")


func _check_empty() -> void:
	print("Hết lượt: không có động tác, có tiếng báo và ô hồ lô nháy")
	await _start(100.0)
	while GameState.use_flask():
		pass
	var refused: Array[int] = []
	var on_refused := func() -> void: refused.append(1)
	player.flask_refused.connect(on_refused)
	await tap(&"flask")
	check(state() == "Idle" and refused.size() == 1, "bấm hồ lô: %s, báo %d lần" % [state(), refused.size()])
	check((arena.get_node("HUD/%EmptySound") as AudioStreamPlayer).playing, "có tiếng báo")
	player.flask_refused.disconnect(on_refused)
	check(player.health.current == 100.0, "không hồi máu")


func _check_refill() -> void:
	print("Nghỉ: đầy lượt, đầy Khí Huyết, Thể Lực, Linh Lực")
	player.stamina.try_spend(50.0)
	player.mana.try_spend(50.0)
	GameState.rest_at(&"")
	check(GameState.flask_charges == 3 and _slot_number() == "3", "hồ lô %d lượt" % GameState.flask_charges)
	check(player.health.current == player.health.max_health and player.stamina.current == player.stamina.max_stamina
			and player.mana.current == player.mana.max_mana, "ba thanh đều đầy")


## Đứng giữa sân với chừng này máu và đủ 3 lượt hồ lô.
func _start(health: float) -> void:
	await reset_player(Vector3.ZERO, Vector3.BACK)
	GameState.refill_flask()
	player.health.apply_damage(info(player.health.current - health))


func _drink() -> void:
	send(&"flask", true)
	await wait_state(["Drink"], 30)
	send(&"flask", false)


func _speed() -> float:
	var velocity := player.get_real_velocity()
	return Vector2(velocity.x, velocity.z).length()


func _slot_number() -> String:
	return (arena.get_node("HUD/%FlaskSlot/%Number") as Label).text
