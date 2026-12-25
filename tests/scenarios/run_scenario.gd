extends SceneTree
## Chạy một bài thử trong thư mục này rồi thoát: mã 0 là đạt hết, 1 là có điểm hỏng, 2 là quá giờ, 3 là gọi sai tên.
## Dùng: <godot> --headless --path . --script tests/scenarios/run_scenario.gd -- test_combo


func _initialize() -> void:
	# --script được nạp trước autoload, nên chờ một khung hình rồi mới nạp bài thử
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var folder := (get_script() as Script).resource_path.get_base_dir()
	var path := folder.path_join("%s.gd" % (args[0] if args.size() > 0 else ""))
	var script := load(path) as GDScript if ResourceLoader.exists(path) else null
	if script == null or not script.can_instantiate():
		print("Không nạp được bài thử: %s" % path)
		quit(3)
		return
	root.add_child(script.new() as Node)
