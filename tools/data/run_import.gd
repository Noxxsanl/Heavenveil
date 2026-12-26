extends SceneTree
## Nhập bảng tính từ dòng lệnh, không cần mở editor: mã thoát 0 là không lỗi, 1 là có lỗi.
## Dùng: <godot> --headless --path . --script tools/data/run_import.gd
## Thêm "-- --check" để chỉ xem bảng tính khác gì file .tres, không ghi gì; có khác cũng trả về mã 1.


func _initialize() -> void:
	# --script được nạp trước autoload, nên chờ một khung hình
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var dry := OS.get_cmdline_user_args().has("--check")
	var importer := preload("res://tools/data/csv_importer.gd").new()
	var ok := importer.run("res://data/csv", "res://data", dry)
	print(importer.summary())
	if dry:
		ok = ok and importer.created.is_empty() and importer.updated.is_empty()
	quit(0 if ok else 1)
