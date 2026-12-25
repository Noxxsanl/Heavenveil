extends "kit.gd"
## Khựng hình không ăn mất phím bấm; rung camera đúng mức và tự hết.


func _attack_id() -> String:
	return String(player.machine.current._attack.id) if state() == "Attack" else ""


func _stand_near(target: TrainingDummy) -> void:
	await reset_player(target.global_position + Vector3(1.1, 0, 1.1), Vector3(-1, 0, -1))
	(target.get_node("%Health") as HealthComponent).setup(450.0)


func run() -> void:
	var target := dummy("BuNhinRom")
	print("Bấm lần hai ở khung N của đòn 1, có khựng hình ở giữa")
	for at: int in [1, 3, 6]:
		await _stand_near(target)
		await tap(&"attack", 1)
		while state() != "Attack" or player.action.frame() < at:
			await physics_frame
		await tap(&"attack", 1)
		var slow := 0
		var real_from := Time.get_ticks_msec()
		var got := "không nối"
		var frame := -1
		for i: int in 200:
			frame = player.action.frame()
			await physics_frame
			if Engine.time_scale < 0.5:
				slow += 1
			if _attack_id() == "atk_kiem_2":
				got = "nối"
				break
			if state() == "Idle":
				break
		check(got == "nối" and slow >= 2 and frame <= 13,
				"bấm ở khung %d: %s ở khung %d, %d nhịp chậm, %d ms thực" % [at, got, frame, slow, Time.get_ticks_msec() - real_from])

	print("Bấm đúng lúc đang khựng")
	for action: StringName in [&"attack", &"dodge"]:
		await _stand_near(target)
		await tap(&"attack", 1)
		for i: int in 200:
			await physics_frame
			if Engine.time_scale < 0.5:
				break
		var stopped := Engine.time_scale < 0.5
		# Nhấn rồi thả trong cùng một nhịp chậm: phím ngắn nhất có thể
		send(action, true)
		await process_frame
		send(action, false)
		var got := false
		for i: int in 200:
			await physics_frame
			if (action == &"attack" and _attack_id() == "atk_kiem_2") or (action == &"dodge" and state() == "Dodge"):
				got = true
				break
			if state() == "Idle":
				break
		check(stopped and got, "%s bấm lúc khựng: %s" % [action, "được nhận" if got else "mất phím"])

	print("Giữ nút xuyên qua khựng hình: tụ lực vẫn đúng 0,35 giây giờ game")
	await _stand_near(target)
	await tap(&"attack", 1)
	for i: int in 200:
		await physics_frame
		if Engine.time_scale < 0.5:
			break
	send(&"attack", true)
	var held := 0.0
	var entered := false
	for i: int in 400:
		await physics_frame
		held += 1.0 / 60.0 * Engine.time_scale
		if state() == "Charge":
			entered = true
			break
		if state() == "Idle" and held > 1.0:
			break
	send(&"attack", false)
	check(entered and held >= 0.34 and held < 0.6, "vào tụ lực sau %.3f giây giờ game" % held)
	await wait_state(["Idle"])

	print("Rung camera")
	var rig := arena.get_node("CameraRig") as CameraRig
	var camera := rig.get_node("%Camera3D") as Camera3D
	var player_shake: Array = [["Đòn 1", load("res://data/attacks/atk_kiem_1.tres")], ["Đòn 3", load("res://data/attacks/atk_kiem_3.tres")],
			["Tụ lực", load("res://data/attacks/atk_kiem_tu_luc.tres")], ["Vùng thử né", load("res://data/attacks/atk_thu_ne.tres")]]
	for pair: Array in player_shake:
		var attack := pair[1] as AttackData
		await get_tree().create_timer(0.8, true, false, true).timeout
		check(Vector2(camera.h_offset, camera.v_offset) == Vector2.ZERO, "trước khi rung: đứng yên")
		rig.add_trauma(attack.shake)
		var from := Time.get_ticks_msec()
		var peak := 0.0
		var last := 0
		while Time.get_ticks_msec() - from < 1000:
			await process_frame
			var off := Vector2(camera.h_offset, camera.v_offset).length()
			peak = maxf(peak, off)
			if off > 0.0:
				last = Time.get_ticks_msec() - from
		var want := attack.shake * rig.shake_distance
		check(peak <= want and peak > want * 0.75, "%s: mức %.2f, lệch nhiều nhất %.3f m = %.1f điểm ảnh, hết sau %d ms" % [pair[0], attack.shake, peak, peak * 48.0, last])
	rig.shake_enabled = false
	rig.add_trauma(1.0)
	var worst := 0.0
	for i: int in 30:
		await process_frame
		worst = maxf(worst, Vector2(camera.h_offset, camera.v_offset).length())
	check(is_zero_approx(worst), "tắt rung: không lệch")
	rig.shake_enabled = true
	await get_tree().create_timer(0.8, true, false, true).timeout

	print("Khựng hình bằng 0 (ai đó chỉnh hitstop_scale về 0): không làm hỏng camera")
	TimeScale.request(&"thu", 0.0, 0.1)
	rig.add_trauma(0.5)
	for i: int in 20:
		await process_frame
	check(is_finite(camera.h_offset) and is_finite(camera.v_offset), "độ lệch vẫn là số: %s %s" % [camera.h_offset, camera.v_offset])
	await get_tree().create_timer(0.5, true, false, true).timeout
	check(is_equal_approx(Engine.time_scale, 1.0), "tốc độ về 1")
