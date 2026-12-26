extends "res://tests/scenarios/kit.gd"
## Cài đặt và đổi phím (S6-05): ghi, đọc lại, file hỏng, phím mới có hiệu lực ngay, đổi chỗ, khôi phục, nút
## đòn nặng riêng, cò tay cầm chỉ tính một lần nhấn.


func run() -> void:
	_test_values()
	_test_broken_file()
	_test_half_broken_file()
	await _test_rebind()
	_test_swap()
	await _test_heavy_button()
	await _test_trigger()
	_test_systems()


func _test_values() -> void:
	print("Ghi và đọc lại")
	check(Settings.value("audio", "music") == 70, "chưa có file thì dùng mặc định")
	Settings.change("audio", "music", 35)
	Settings.change("gameplay", "screen_shake", false)
	check(FileAccess.file_exists(settings_path()), "đổi là ghi ra file ngay")
	Settings.use_file(settings_path())
	check(
			Settings.value("audio", "music") == 35 and not Settings.is_on("gameplay", "screen_shake"),
			"đọc lại đúng giá trị đã đổi")
	check(Settings.value("audio", "sfx") == 80, "khóa không đổi vẫn là mặc định")


func _test_broken_file() -> void:
	print("File hỏng")
	var file := FileAccess.open(settings_path(), FileAccess.WRITE)
	file.store_string("""[audio]
music="to lắm"
sfx=900
[video]
preset="sieu_cap"
[input]
dodge="C"
art=[{"type": "key", "code": -5}, 7]
flask=[{"type": "key", "code": 71}]
""")
	file.close()
	Settings.use_file(settings_path())
	check(Settings.value("audio", "music") == 70, "sai kiểu thì về mặc định")
	check(Settings.value("audio", "sfx") == 80, "ngoài khoảng thì về mặc định")
	check(["thap", "chuan"].has(Settings.value("video", "preset")), "mức đồ họa lạ thì về mặc định")
	check(_key_of(&"dodge") == KEY_SPACE and Settings.binding(&"art", false) != null, "phím hỏng thì giữ mặc định")
	check(_key_of(&"flask") == KEY_G, "phím đúng trong cùng file vẫn đọc được")
	file = FileAccess.open(settings_path(), FileAccess.WRITE)
	file.store_string("không phải file cài đặt [[[")
	file.close()
	Settings.use_file(settings_path())
	check(Settings.value("audio", "master") == 80 and _key_of(&"flask") == KEY_R, "file vỡ thì dùng mặc định hết")


func _test_rebind() -> void:
	print("Đổi phím né sang C")
	await reset_player()
	Settings.rebind(&"dodge", _key(KEY_C))
	press_key(KEY_C)
	check(await wait_state(["Dodge"], 20) >= 0, "nhấn C là né ngay")
	await wait_state(["Idle"])
	press_key(KEY_SPACE)
	check(await wait_state(["Dodge"], 20) < 0, "phím cũ hết tác dụng")
	await tap(&"dodge", 3, "pad")
	check(await wait_state(["Dodge"], 20) >= 0, "nút tay cầm vẫn như cũ")
	await wait_state(["Idle"])
	Settings.use_file(settings_path())
	check(_key_of(&"dodge") == KEY_C, "mở lại game vẫn là C")
	check(InputPrompt.name_on(&"dodge", false) == "C", "chữ nhắc đổi theo: %s" % InputPrompt.name_on(&"dodge", false))
	Settings.reset_bindings(false)
	check(_key_of(&"dodge") == KEY_SPACE, "khôi phục mặc định")
	Settings.use_file(settings_path())
	check(_key_of(&"dodge") == KEY_SPACE, "khôi phục xong thì file cũng sạch")


func _test_swap() -> void:
	print("Phím trùng")
	check(Settings.action_using(_key(KEY_E), &"cast") == &"interact", "biết E đang là Tương tác")
	Settings.rebind(&"cast", _key(KEY_E))
	check(_key_of(&"cast") == KEY_E and _key_of(&"interact") == KEY_Q, "hai hành động đổi chỗ phím")
	check(Settings.action_using(_key(KEY_E), &"cast") == &"", "không còn phím nào trùng")
	Settings.reset_bindings(false)


func _test_heavy_button() -> void:
	print("Đòn nặng ở nút riêng")
	Settings.change("gameplay", "heavy_attack_button", true)
	check(player.separate_heavy_button, "có hiệu lực ngay")
	await reset_player()
	send(&"heavy_attack", true)
	check(await wait_state(["Charge"], 30) >= 0, "nhấn F là tụ lực")
	send(&"heavy_attack", false)
	await wait_state(["Idle"])
	Settings.change("gameplay", "heavy_attack_button", false)
	send(&"heavy_attack", true)
	check(await wait_state(["Charge", "Attack"], 30) < 0, "tắt thì nút đó không làm gì")
	send(&"heavy_attack", false)


func _test_half_broken_file() -> void:
	print("File cài đặt hỏng một phần")
	var path := settings_path() + ".hong"
	var file := ConfigFile.new()
	file.set_value("input", "pause", [{"type": "key", "code": "x"}, {"type": "joy_button", "button": 4}])
	file.set_value("audio", "master", 250)
	file.save(path)
	Settings.use_file(path)
	check(_key_of(&"pause") == KEY_ESCAPE, "phím bàn phím sai thì về mặc định")
	var pad := Settings.binding(&"pause", true) as InputEventJoypadButton
	check(pad != null and pad.button_index == JOY_BUTTON_BACK, "nút tay cầm đúng thì giữ")
	check(Settings.value("audio", "master") == 80, "âm lượng ngoài khoảng thì về mặc định")
	DirAccess.remove_absolute(path)
	Settings.use_file(settings_path())


func _test_trigger() -> void:
	print("Gán Đánh vào cò phải")
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_RIGHT
	trigger.axis_value = 1.0
	check(Settings.action_using(trigger, &"attack") == &"heavy_attack", "RT đang là Đòn nặng")
	Settings.rebind(&"attack", Settings.clean_event(trigger))
	await reset_player()
	var strikes := [0]
	var count := func(_from: StringName, to: StringName) -> void:
		if to == &"Attack":
			strikes[0] += 1
	player.machine.state_changed.connect(count)
	for value: float in [0.1, 0.35, 0.6, 0.85, 1.0, 0.9, 0.95, 0.4, 0.05, 0.0]:
		_push_trigger(value)
		await ticks(1)
	await game_time(1.2)
	check(strikes[0] == 1, "bóp một lần ra đúng một nhát (%d)" % strikes[0])
	player.machine.state_changed.disconnect(count)
	Settings.reset_bindings(true)
	check(InputPrompt.name_on(&"heavy_attack", true) == "RT", "khôi phục nút tay cầm")


func _test_systems() -> void:
	print("Các hệ thống nghe theo")
	Settings.change("gameplay", "screen_shake", true)
	Settings.change("gameplay", "screen_shake", false)
	var rig := arena.get_node("CameraRig") as CameraRig
	check(not rig.shake_enabled, "tắt rung màn hình")
	Settings.change("audio", "sfx", 0)
	var bus := AudioServer.get_bus_index(&"SFX")
	check(AudioServer.is_bus_mute(bus), "âm lượng 0 thì tắt hẳn bus")
	Settings.change("audio", "sfx", 50)
	check(
			not AudioServer.is_bus_mute(bus)
			and near(AudioServer.get_bus_volume_db(bus), linear_to_db(0.5), 0.01),
			"âm lượng 50 là %.1f dB" % AudioServer.get_bus_volume_db(bus))
	var look := arena.get_node("LevelLook") as LevelLook
	Settings.change("video", "preset", "chuan")
	Settings.change("video", "preset", "thap")
	check(look.preset.id == &"thap", "đổi mức đồ họa ngay trong cảnh")
	look.cycle_preset()
	check(look.preset.id == &"chuan" and Settings.value("video", "preset") == "thap", "F11 chỉ đổi tạm")


func _push_trigger(value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_TRIGGER_RIGHT
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _key_of(action: StringName) -> Key:
	var key := Settings.binding(action, false) as InputEventKey
	return key.physical_keycode if key != null else KEY_NONE
