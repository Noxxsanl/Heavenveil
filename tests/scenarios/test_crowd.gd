extends "kit.gd"
## Không phải bài đạt hay hỏng: đo bộ xử lý tốn bao lâu mỗi khung hình khi 12 quái cùng đuổi đánh một người, so 12
## Thủy tặc với sáu loài của Hồi 1 (S14), mỗi loài một cặp; in thêm số lưới, số tam giác mỗi loài để so phần card đồ họa.
## FPS thật thì xem bằng F10 trong game. Chạy một mình, thêm --fixed-fps 60: game chạy hết sức máy nên giờ thực chia cho
## số khung là giá của một khung.

const FOLDER := "res://actors/enemies/%s/%s.tscn"
const SPECIES: Array[String] = ["thuy_tac", "linh_chap_phap", "lau_lang", "doc_thiem", "thuy_mang", "thuy_quy"]
const CROWD := 12
const WARM_UP := 180
const FRAMES := 600
const ROUNDS := 2


func run() -> void:
	var groups: Dictionary[String, Array] = {"không có quái": [], "12 Thủy tặc": [], "sáu loài, mỗi loài một cặp": [], "sáu tinh anh, mỗi loài một cặp": []}
	for i: int in CROWD:
		var id := SPECIES[i % SPECIES.size()]
		groups["12 Thủy tặc"].append(FOLDER % ["thuy_tac", "thuy_tac"])
		groups["sáu loài, mỗi loài một cặp"].append(FOLDER % [id, id])
		groups["sáu tinh anh, mỗi loài một cặp"].append(FOLDER % [id, id + "_tinh_anh"])
	var costs: Dictionary[String, Array] = {}
	# Đo xen kẽ nhiều vòng rồi lấy số nhỏ nhất, để việc khác của máy không lẫn vào
	for _round: int in ROUNDS:
		for title: String in groups:
			costs.get_or_add(title, []).append(await _measure(groups[title]))
	for title: String in costs:
		print("  %s: %.2f ms mỗi khung (các vòng %s)" % [title, costs[title].min(), ", ".join(costs[title].map(func(cost: float) -> String: return "%.2f" % cost))])
	for id: String in SPECIES:
		print("  %s: %s; tinh anh %s" % [id, _weight(FOLDER % [id, id]), _weight(FOLDER % [id, id + "_tinh_anh"])])
	check(costs.size() == groups.size(), "đo xong %d nhóm" % costs.size())


func _measure(paths: Array) -> float:
	await clear_enemies()
	await reset_player(Vector3.ZERO, Vector3.BACK)
	player.hurtbox.invulnerable = true
	for i: int in paths.size():
		var at := Vector3.BACK.rotated(Vector3.UP, TAU * i / CROWD) * 6.0
		var enemy := await spawn_enemy(load(paths[i]) as PackedScene, at, -at.normalized())
		enemy.target = player
	await ticks(WARM_UP)
	var start := Time.get_ticks_usec()
	for _i: int in FRAMES:
		await physics_frame
	var cost := (Time.get_ticks_usec() - start) / 1000.0 / FRAMES
	var awake := get_tree().get_nodes_in_group(&"active_enemies").size()
	if awake != paths.size():
		print("  (chỉ %d trên %d con đang chạy AI)" % [awake, paths.size()])
	return cost


func _weight(path: String) -> String:
	var actor := (load(path) as PackedScene).instantiate() as Node3D
	actor.process_mode = Node.PROCESS_MODE_DISABLED
	actor.position = Vector3(0.0, 0.0, 30.0)
	arena.add_child(actor)
	var meshes := 0
	var triangles := 0
	for node: Node in actor.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		if part.mesh == null or not part.is_visible_in_tree():
			continue
		meshes += 1
		triangles += roundi(part.mesh.get_faces().size() / 3.0)
	actor.free()
	return "%d lưới, %d tam giác" % [meshes, triangles]
