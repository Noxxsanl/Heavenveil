extends "kit.gd"
## Thu bus SFX rồi đo độ to từng 10 ms: tiếng vung không bị cắt khi nối đòn, có tiếng trúng, tiếng tụ lực tắt.

var _record := AudioEffectRecord.new()


func capture(label: String, action: Callable, seconds: float) -> PackedFloat32Array:
	_record.set_recording_active(true)
	var began := Time.get_ticks_msec()
	await action.call()
	while Time.get_ticks_msec() - began < seconds * 1000.0:
		await process_frame
	_record.set_recording_active(false)
	var wav := _record.get_recording()
	var data := wav.data
	var step := 4 if wav.stereo else 2
	var window := int(wav.mix_rate * 0.02)
	var levels := PackedFloat32Array()
	var sum := 0.0
	var count := 0
	for i: int in floori(data.size() / float(step)):
		var value := data.decode_s16(i * step) / 32768.0
		sum += value * value
		count += 1
		if count == window:
			levels.append(sqrt(sum / window))
			sum = 0.0
			count = 0
	var bars := ""
	for level: float in levels:
		bars += " .:-=+*#%@"[clampi(int((linear_to_db(maxf(level, 0.00001)) + 50.0) / 5.0), 0, 9)]
	print("  %-34s |%s|" % [label, bars])
	return levels


func run() -> void:
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"SFX"), _record)
	print("Mỗi ký tự 20 ms, thang −50 dB (trống) tới −5 dB (@)")
	await reset_player(Vector3(0.5, 0, 6.5))
	await capture("một nhát", func() -> void: await tap(&"attack", 1), 0.7)
	await reset_player(Vector3(0.5, 0, 6.5))
	await capture("hai nhát nối ở khung 12", func() -> void:
		await tap(&"attack", 1)
		await ticks(8)
		await tap(&"attack", 1), 0.9)
	await reset_player(Vector3(0.5, 0, 6.5))
	await capture("một nhát rồi né ở khung 12", func() -> void:
		await tap(&"attack", 1)
		await ticks(8)
		await tap(&"dodge", 1), 0.9)
	await reset_player(Vector3(0.5, 0, 6.5))
	await capture("né", func() -> void: await tap(&"dodge", 1), 0.7)
	await reset_player(Vector3(0.5, 0, 6.5))
	await capture("né rồi né tiếp", func() -> void:
		await tap(&"dodge", 1)
		await ticks(18)
		await tap(&"dodge", 1), 1.1)
	await reset_player(Vector3(0.5, 0, 6.5))
	await capture("tụ lực 1,2 giây rồi xả", func() -> void:
		send(&"attack", true)
		await ticks(72)
		send(&"attack", false), 2.2)
	await reset_player(Vector3(0.5, 0, 6.5))
	await capture("chạy 1 giây", func() -> void:
		send(&"move_down", true)
		await ticks(60)
		send(&"move_down", false), 1.2)
	var target := dummy("BuNhinRom")
	await reset_player(target.global_position + Vector3(1.0, 0, 1.0), Vector3(-1, 0, -1))
	await capture("trúng bù nhìn rơm", func() -> void: await tap(&"attack", 1), 0.8)
	await reset_player(Vector3(3.9, 0, -3.3), Vector3(-0.4, 0, -1))
	await capture("trúng bù nhìn mặc giáp", func() -> void: await tap(&"attack", 1), 1.0)
	await reset_player(Vector3(0.5, 0, 6.5))
	await capture("người chơi trúng đòn", func() -> void: player.hurtbox.receive(info(20.0)), 0.7)
	await reset_player(Vector3(0.5, 0, 6.5))
	player.stamina.try_spend(100.0)
	var levels := await capture("né khi hết Thể Lực", func() -> void: await tap(&"dodge", 1), 0.6)
	check(levels.size() > 10, "thu được âm")
	await ticks(10)
