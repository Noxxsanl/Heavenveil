extends "kit.gd"
## Rung camera đo bằng đòn trúng thật (có khựng hình đi kèm), không gọi thẳng add_trauma().


func run() -> void:
	var rig := arena.get_node("CameraRig") as CameraRig
	var camera := rig.get_node("%Camera3D") as Camera3D
	var target := dummy("BuNhinRom")
	var cases: Array = [["Chém 1", "atk_kiem_1"], ["Chém 3", "atk_kiem_3"], ["Tụ lực", "atk_kiem_tu_luc"], ["Bị trúng", "atk_thu_ne"]]
	for pair: Array in cases:
		var attack := load("res://data/attacks/%s.tres" % pair[1]) as AttackData
		await reset_player(target.global_position + Vector3(1.1, 0, 1.1), Vector3(-1, 0, -1))
		(target.get_node("%Health") as HealthComponent).setup(450.0)
		await get_tree().create_timer(0.8, true, false, true).timeout
		var hits := [0]
		var count := func(_a: float) -> void: hits[0] += 1
		player.shaken.connect(count)
		if pair[1] == "atk_thu_ne":
			player.hurtbox.receive(info(10.0))
		else:
			player.machine.transition_to(&"Attack", {"attack": attack, "charge": 0.0})
		# Từ lúc trúng, đo độ lệch theo giờ thực
		for i: int in 200:
			if hits[0] > 0:
				break
			await physics_frame
		var from := Time.get_ticks_usec()
		var peak := 0.0
		var last := 0.0
		var in_stop := 0.0
		while Time.get_ticks_usec() - from < 700000:
			await process_frame
			var off := Vector2(camera.h_offset, camera.v_offset).length()
			peak = maxf(peak, off)
			var ms := (Time.get_ticks_usec() - from) / 1000.0
			if off > 0.0:
				last = ms
			if Engine.time_scale < 0.5:
				in_stop = maxf(in_stop, off)
		player.shaken.disconnect(count)
		var want := attack.shake * rig.shake_distance
		check(hits[0] == 1 and peak <= want + 0.0001 and peak > want * 0.75 and near(last, attack.shake / rig.shake_decay * 1000.0, 40.0),
				"%s: mức %.2f, lệch nhiều nhất %.3f m = %.1f/%.1f điểm ảnh, lúc khựng %.1f, hết sau %.0f ms (tính %.0f)" % [
				pair[0], attack.shake, peak, peak * 48.0, want * 48.0, in_stop * 48.0, last, attack.shake / rig.shake_decay * 1000.0])
		await wait_state(["Idle", "Move"])
