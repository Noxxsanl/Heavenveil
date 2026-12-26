extends "kit.gd"
## Hàm thuần: bộ đệm, TimeScale, công thức, dữ liệu so với docs.


func run() -> void:
	print("Bộ đệm phím")
	var buffer := InputBuffer.new()
	buffer.push(&"attack", 0.2)
	buffer.tick(0.1)
	check(buffer.consume(&"attack"), "bấm rồi 0,1 giây sau vẫn lấy ra được")
	check(not buffer.consume(&"attack"), "lấy ra rồi thì hết")
	buffer.push(&"attack", 0.2)
	buffer.tick(0.25)
	check(not buffer.consume(&"attack"), "quá 0,2 giây thì quên")
	buffer.push(&"attack", 0.2)
	buffer.push(&"dodge", 0.2)
	check(not buffer.consume(&"attack") and buffer.consume(&"dodge"), "phím sau thay phím trước")
	print("TimeScale")
	var time_scale := root.get_node("TimeScale")
	time_scale.request(&"a", 0.05)
	time_scale.request(&"b", 0.3)
	check(is_equal_approx(Engine.time_scale, 0.05), "hai yêu cầu 0,05 và 0,3: lấy 0,05")
	time_scale.release(&"a")
	check(is_equal_approx(Engine.time_scale, 0.3), "nhả 0,05: còn 0,3")
	time_scale.release(&"b")
	check(is_equal_approx(Engine.time_scale, 1.0), "nhả hết: về 1,0")
	time_scale.base_time_scale = 0.8
	check(is_equal_approx(Engine.time_scale, 0.8), "tốc độ game 0,8")
	time_scale.request(&"a", 0.05, 0.06)
	check(is_equal_approx(Engine.time_scale, 0.04), "khựng hình ở tốc độ game 0,8: 0,04")
	var before := Time.get_ticks_msec()
	while Engine.time_scale < 0.5 and Time.get_ticks_msec() - before < 1000:
		await process_frame
	var took := Time.get_ticks_msec() - before
	check(took >= 55 and took <= 110, "yêu cầu 0,06 giây tự hết sau %d ms thực" % took)
	time_scale.base_time_scale = 1.0
	print("Công thức sát thương (docs/kiem-thu.md, mục 2)")
	for row: Array in [[100.0, 50.0, 66.67], [100.0, 100.0, 50.0], [100.0, 200.0, 33.33]]:
		var value := DamageCalculator.after_defense(row[0], row[1])
		check(near(value, row[2], 0.01), "%d, phòng ngự %d → %.2f" % [row[0], row[1], value])
	check(DamageCalculator.after_defense(0.0, 50.0) == 0.0, "sát thương thô 0 → 0, không chia cho 0")
	check(DamageCalculator.after_defense(50.0, -20.0) == 50.0, "phòng ngự âm coi như 0")
	print("Tên bus trong các scene đều có thật (docs/am-thanh.md, mục 2)")
	var wrong := _unknown_buses("res://")
	check(wrong.is_empty(), "%s" % ("đủ cả" if wrong.is_empty() else str(wrong)))
	print("Thông số đòn (docs/dac-ta/chien-dau.md, mục 4)")
	var expected := {
		"atk_kiem_1": [8, 4, 15, 12, 12, 1.0, 10.0], "atk_kiem_2": [9, 4, 16, 13, 13, 1.05, 12.0],
		"atk_kiem_3": [13, 6, 24, 0, 19, 1.4, 25.0], "atk_kiem_tu_luc": [7, 6, 27, 0, 13, 1.6, 35.0]}
	for id: String in expected:
		var attack := load("res://data/attacks/%s.tres" % id) as AttackData
		var row := [attack.startup_f, attack.active_f, attack.recovery_f, attack.combo_from_f,
				attack.cancel_from_f, attack.motion_value, attack.poise_damage]
		check(row == expected[id], "%s: %s" % [id, row])
		check(attack.hitstop >= 0.04 and attack.hitstop <= 0.08, "%s: hitstop %d ms" % [id, roundi(attack.hitstop * 1000)])
	var charged := load("res://data/attacks/atk_kiem_tu_luc.tres") as AttackData
	check(is_equal_approx(charged.motion_value_at(0.5), 1.9), "tụ lực nửa chừng: hệ số 1,9")
	for row: Array in [["atk_kiem_1", 0.0, 0.0], ["atk_kiem_2", 0.0, 0.0], ["atk_kiem_3", 0.0, 0.0], ["atk_kiem_tu_luc", 0.0, 0.0], ["atk_kiem_tu_luc", 1.0, 0.0]]:
		var hit := DamageCalculator.compute(load("res://data/attacks/%s.tres" % row[0]), 126.875, 40.0, row[1])
		print("        %s tụ %.0f%% vào bù nhìn: %.2f" % [row[0], row[1] * 100.0, hit.amount])


## Các dòng gán bus không có trong default_bus_layout; Godot không báo gì, chỉ phát ra Master.
func _unknown_buses(folder: String) -> Array[String]:
	var wrong: Array[String] = []
	for subfolder: String in DirAccess.get_directories_at(folder):
		if not subfolder.begins_with(".") and subfolder != "build":
			wrong.append_array(_unknown_buses(folder.path_join(subfolder)))
	for file: String in DirAccess.get_files_at(folder):
		if file.get_extension() != "tscn":
			continue
		for line: String in FileAccess.get_file_as_string(folder.path_join(file)).split("\n"):
			if line.begins_with("bus = &\"") and AudioServer.get_bus_index(line.get_slice("\"", 1)) < 0:
				wrong.append("%s: %s" % [folder.path_join(file), line])
	return wrong
