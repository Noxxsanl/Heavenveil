extends "res://tests/scenarios/kit.gd"
## F8 báo lỗi (S6-01): dừng game, lưu ghi chú và thông tin ra thư mục, trả game về như cũ. Chạy không cửa sổ
## nên không có ảnh; ảnh phải xem trong bản build.


func run() -> void:
	print("Bấm F8 giữa trận")
	await reset_player(Vector3(2, 0, 1))
	await process_frame
	press_key(KEY_F8)
	await ticks(3)
	check(get_tree().paused and BugReport.visible, "dừng game, hiện khung ghi chú")
	var note := BugReport.get_node("%Note") as TextEdit
	check(root.gui_get_focus_owner() == note, "gõ được ngay")
	note.text = "Bị kẹt ở góc tường"
	BugReport.save()
	var folder: String = BugReport.last_folder
	check(DirAccess.dir_exists_absolute(folder), "có thư mục %s" % folder.get_file())
	check(FileAccess.get_file_as_string(folder + "/note.txt") == "Bị kẹt ở góc tường", "ghi chú đúng chữ, đủ dấu")
	var details := FileAccess.get_file_as_string(folder + "/info.txt")
	var health := "Khí Huyết %d/%d" % [player.health.max_health, player.health.max_health]
	for part: String in ["Phiên bản:", "GPU:", "test_arena.tscn", "Idle", health]:
		check(details.contains(part), "info.txt có \"%s\"" % part)
	for file_name: String in DirAccess.get_files_at(folder):
		var text := FileAccess.get_file_as_string(folder.path_join(file_name))
		var user := OS.get_environment("USERNAME")
		check(not text.contains("Users\\" + user) and not text.contains("Users/" + user), "%s không lộ tên người dùng Windows" % file_name)
	var shown := (BugReport.get_node("%Path") as Label).text
	check(shown.begins_with("%APPDATA%\\") and shown.ends_with(folder.get_file()), "hiện ra: %s" % shown)
	(BugReport.get_node("%Resume") as Button).pressed.emit()
	check(not get_tree().paused and not BugReport.visible, "Chơi tiếp thì game chạy lại")
	_remove(folder)
	print("Bấm F8 khi đang mở menu Tạm dừng")
	await process_frame
	press_key(KEY_ESCAPE)
	await process_frame
	press_key(KEY_F8)
	await ticks(3)
	check(BugReport.visible, "vẫn mở được")
	await process_frame
	press_key(KEY_ESCAPE)
	var pause := arena.get_node("PauseMenu") as PauseMenu
	check(not BugReport.visible and pause.visible and get_tree().paused, "Esc chỉ đóng khung báo lỗi, menu vẫn còn")
	check(root.gui_get_focus_owner() != null and root.gui_get_focus_owner().name == "Resume", "focus về menu")
	await process_frame
	press_key(KEY_ESCAPE)
	check(not get_tree().paused, "rồi mới về trận")
	print("Nút tay cầm, phím Tạm dừng không lọt xuống menu nằm dưới")
	await process_frame
	press_pad(JOY_BUTTON_START)
	await process_frame
	press_key(KEY_F8)
	press_key(KEY_F8)
	await ticks(3)
	await process_frame
	press_pad(JOY_BUTTON_START)
	check(BugReport.visible and pause.visible and get_tree().paused, "Start không đóng menu ở dưới")
	for i: int in 6:
		await process_frame
		press_pad(JOY_BUTTON_DPAD_DOWN)
		var focused := root.gui_get_focus_owner()
		if focused == null or not BugReport.is_ancestor_of(focused):
			check(false, "D-pad ra khỏi khung ghi chú: %s" % focused)
	await process_frame
	press_pad(JOY_BUTTON_B)
	check(not BugReport.visible and pause.visible and get_tree().paused, "B chỉ đóng khung báo lỗi")
	await process_frame
	press_pad(JOY_BUTTON_B)
	check(not get_tree().paused and not pause.visible, "B lần nữa thì về trận")
	print("Mở chồng với console, đóng theo thứ tự nào cũng chạy lại")
	var debug := arena.get_node("DebugKeys") as DebugKeys
	debug._open_console()
	press_key(KEY_F8)
	await ticks(3)
	var console := debug._console
	console.close()
	check(BugReport.is_open() and get_tree().paused, "console đóng trước: vẫn dừng vì còn khung ghi chú")
	BugReport._close()
	check(not get_tree().paused, "đóng nốt thì chạy lại")
	print("Không ghi được")
	var folder_was: String = BugReport.last_folder
	BugReport.last_folder = "user://khong_co_thu_muc_nay"
	check(BugReport._write("note.txt", "x") != OK, "biết là ghi hỏng để báo, không im lặng")
	BugReport.last_folder = folder_was


func _remove(folder: String) -> void:
	for file_name: String in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file_name))
	DirAccess.remove_absolute(folder)
