extends "kit.gd"
## Ba nhiệm vụ mẫu chơi từ đầu tới cuối như người chơi: đi bộ bằng phím tới từng chỗ, bấm nút nói chuyện, chọn
## câu trả lời, hái mỏ, dựng cờ (S11-08; docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 11 và 12). Chỉ riêng quái là hạ bằng một
## đòn cho sẵn. Chạy thêm --fixed-fps 60.

const MAIN := &"qst_chinh_h1_go_hoang"
const FLUTE := &"qst_phu_h1_tieng_sao"
const SMITH := &"qst_hd_thiet_ty"

var _box: DialogueBox


func scene_path() -> String:
	return "res://main.tscn"


func run() -> void:
	root.size = Vector2i(1920, 1080)
	_box = arena.get_node("DialogueBox")
	await _play_first()
	await _play_second()


## Lượt một: theo thứ tự truyện, tha hồn cô gái.
func _play_first() -> void:
	print("Lượt một: Gò Hoang, Tiếng Sáo Trong Lau, Bàn Tay Sắt")
	await _begin()
	check(QuestManager.is_at(MAIN, &"s1") and QuestManager.tracked == MAIN, "vào khu: tự nhận Gò Hoang")

	await _meet("LaoNgu", [0])
	check(QuestManager.is_at(MAIN, &"s2") and GameState.has_flag(&"f_h1_gap_lao_ngu"), "gặp Lão Ngư: được chỉ lên gò")
	await _meet("ThietTyCho", [0])
	check(QuestManager.is_at(SMITH, &"s2"), "tiện đường nhận việc của Thiết Tý")
	check(await walk_to(Vector3(0.5, 0.0, 2.5), 0.5), "qua cầu ván")
	check(await walk_to(Vector3(0.5, 1.0, -7.0), 0.5), "leo bậc đá lên gò")
	check(QuestManager.is_at(MAIN, &"s3"), "tới gò: phải hạ ba lính")
	for post: String in ["LinhChapPhap01", "LinhChapPhap02", "LinhChapPhap03"]:
		await kill(_enemy(post))
	check(QuestManager.is_at(MAIN, &"s4"), "hạ ba lính")
	check(await walk_to(_node("Persistent/CotCo").global_position, 1.3), "tới cột cờ")
	await _interact("CotCo")
	check(GameState.has_flag(&"f_h1_trai_da_chiem") and QuestManager.is_at(MAIN, &"s5"), "dựng cờ")

	# Đang trên gò thì đào sắt luôn
	for mine: String in ["MoSat01", "MoSat02"]:
		await _gather(mine)
	var iron := GameState.count_of(&"mat_hac_thiet")
	check(iron >= 2, "hai mỏ sắt quanh gò: %d Hắc Thiết" % iron)
	if iron < 3:
		await _gather("MoSat04")
	check(QuestManager.is_at(SMITH, &"s3"), "đủ sắt: %d" % GameState.count_of(&"mat_hac_thiet"))

	var stones := GameState.linh_thach
	await _meet("LaoNgu", [])
	check(QuestManager.is_completed(MAIN) and GameState.linh_thach - stones == 1000 and GameState.reputation_rank(&"fac_tan_tu") == 1, "báo tin: xong Gò Hoang, +1.000 Linh Thạch, danh vọng Tán Tu %s" % GameState.reputation_name(&"fac_tan_tu"))

	await _meet("DanChai", [0])
	check(QuestManager.is_at(FLUTE, &"s1"), "nhận Tiếng Sáo Trong Lau")
	check(await walk_to(Vector3(-9.6, 0.0, 9.6), 0.5), "vào bãi lau")
	await ticks(5)
	var demon := _enemy("ThuyQuy")
	check(QuestManager.is_at(FLUTE, &"s2") and demon != null, "thủy quỷ hiện ra")
	check(await wait_until(func() -> bool: return demon.target == player, 300), "và lao tới")
	await kill(demon)
	check(QuestManager.is_at(FLUTE, &"s3") and (_node("Npcs/HonCoGai") as Npc).is_present(), "hạ nó: hồn cô gái hiện lên")
	var before := GameState.dao_tam
	await _meet("HonCoGai", [0])
	check(GameState.has_choice(&"tieng_sao_giai_thoat") and GameState.dao_tam - before == 10 and GameState.has_item(&"mat_hon_thach_thuy"), "tha: Đạo Tâm %+d, được Hồn Thạch hệ Thủy" % (GameState.dao_tam - before))
	stones = GameState.linh_thach
	await _meet("DanChai", [])
	check(QuestManager.is_completed(FLUTE) and GameState.linh_thach - stones == 300, "kể lại: xong, +300 Linh Thạch")

	# Lần đầu "Để sau", quay lại thì vẫn giao được
	await _meet("ThietTyCho", [1])
	check(QuestManager.is_at(SMITH, &"s3") and GameState.count_of(&"mat_hac_thiet") >= 3, "Để sau: còn nguyên sắt")
	iron = GameState.count_of(&"mat_hac_thiet")
	await _meet("ThietTyCho", [0, 0])
	check(QuestManager.is_completed(SMITH) and iron - GameState.count_of(&"mat_hac_thiet") == 3 and GameState.has_flag(&"f_hd_thiet_ty"), "giao ba khối rồi mời luôn: xong Bàn Tay Sắt")
	check(QuestManager.list(QuestManager.ACTIVE).is_empty() and QuestManager.list(QuestManager.COMPLETED).size() == 3, "cả ba nhiệm vụ đã xong")
	check(await walk_to(_node("Npcs/ThietTyTrai").global_position, 1.3), "lên lại gò")
	check((_node("Npcs/ThietTyTrai") as Npc).is_present() and not (_node("Npcs/ThietTyCho") as Npc).is_present(), "Thiết Tý đã dọn lên trại")
	await _meet("ThietTyTrai", [])
	check(GameState.dao_tam == 10 and GameState.di_hoa == 0, "cả lượt: Đạo Tâm %d" % GameState.dao_tam)


## Lượt hai: đảo thứ tự, mang sẵn sắt, hấp thu hồn cô gái, mời Thiết Tý khi chưa có trại.
func _play_second() -> void:
	print("Lượt hai: ngược thứ tự")
	await _begin()
	GameState.give_item(&"mat_hac_thiet", 3)
	await _meet("ThietTyCho", [0, 0])
	check(QuestManager.is_at(SMITH, &"s4") and GameState.count_of(&"mat_hac_thiet") == 0, "có sẵn 3 Hắc Thiết: nhận, giao ngay trong một lần nói chuyện")
	check(not GameState.has_choice(&"thiet_ty_moi_ve_trai"), "chưa có trại: chưa mời được")
	await _meet("ThietTyCho", [])
	check(QuestManager.is_at(SMITH, &"s4"), "hỏi lại cũng chưa")

	# Vào bãi lau trước khi nhận việc: không có gì
	check(await walk_to(Vector3(-9.6, 0.0, 9.6), 0.5), "vào bãi lau khi chưa nhận việc")
	check(_enemy("ThuyQuy") == null and QuestManager.state_of(FLUTE) == QuestManager.INACTIVE, "bãi vắng, không có thủy quỷ")
	await _meet("DanChai", [1])
	check(QuestManager.state_of(FLUTE) == QuestManager.INACTIVE, "từ chối: chưa nhận")
	await _meet("DanChai", [0])
	check(await walk_to(Vector3(-9.6, 0.0, 9.6), 0.5), "nhận rồi thì vào lại")
	await ticks(5)
	await kill(_enemy("ThuyQuy"))
	var stones := GameState.linh_thach
	await _meet("HonCoGai", [1])
	check(GameState.dao_tam == -10 and GameState.linh_thach - stones == 1500 and GameState.has_item(&"spl_phe_huyet_trao"), "hấp thu: Đạo Tâm %d, +1.500 Linh Thạch, được phép Phệ Huyết Trảo" % GameState.dao_tam)
	await _meet("DanChai", [])
	check(QuestManager.is_completed(FLUTE), "kể lại: xong")

	# Hạ lính khi chưa gặp Lão Ngư thì không tính, nhưng nhận việc xong chúng có mặt lại
	check(await walk_to(Vector3(0.5, 1.0, -7.0), 0.5), "lên gò trước")
	for post: String in ["LinhChapPhap01", "LinhChapPhap02", "LinhChapPhap03"]:
		await kill(_enemy(post))
	check(QuestManager.is_at(MAIN, &"s1") and (_node("Persistent/CotCo") as Banner).get_node("%Interactable").get("enabled") == false, "hạ lính trước khi nhận: không tính, chưa dựng được cờ")
	await _meet("LaoNgu", [1])
	check(await walk_to(Vector3(0.5, 1.0, -7.0), 0.5), "quay lại gò")
	for post: String in ["LinhChapPhap01", "LinhChapPhap02", "LinhChapPhap03"]:
		check(_enemy(post) != null and not _enemy(post).health.is_dead(), "%s có mặt lại" % post)
		await kill(_enemy(post))
	check(await walk_to(_node("Persistent/CotCo").global_position, 1.3), "tới cột cờ")
	await _interact("CotCo")
	await _meet("LaoNgu", [])
	await _meet("ThietTyCho", [0])
	check(QuestManager.list(QuestManager.COMPLETED).size() == 3, "xong cả ba")


# --- Hàm phụ ---


## Vào khu như khi vừa tạo nhân vật xong, bất tử để quái dọc đường không cắt ngang.
func _begin() -> void:
	GameState.start_new(&"org_kiem_khach", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")
	SceneManager.load_level(MainMenu.WORLD_SCENE)
	await ticks(2)
	await wait_until(func() -> bool: return not SceneManager.is_busy, 400)
	player.set_invincible(true)
	# Thủy tặc trên đường thì đánh ngắt lời; bài này không thử đánh
	for post: String in ["ThuyTac01", "ThuyTac02", "ThuyTacTinhAnh"]:
		_node("Spawns/" + post).free()
	await ticks(5)


func _node(path: String) -> Node3D:
	return Level.active.get_node(path) as Node3D


func _enemy(post: String) -> EnemyBase:
	var enemy := (_node("Spawns/" + post) as EnemySpawner).enemy
	return enemy if is_instance_valid(enemy) else null


## Đi bộ tới người này, bắt chuyện, chọn lần lượt các câu trả lời có số thứ tự này, bấm tới khi hết lời.
func _meet(node_name: String, picks: Array) -> void:
	var npc := _node("Npcs/" + node_name) as Npc
	check(await walk_to(npc.global_position, 1.3), "đi bộ tới %s" % node_name)
	var target := player.interactor.target
	check(target != null and target.owner == npc, "%s: nhắc nói chuyện" % node_name)
	await tap(&"interact", 3, "key")
	var left := picks.duplicate()
	for i: int in 40:
		if state() != "Talk":
			break
		if _box.line == null:
			await ticks(1)
			continue
		(_box.get_node("%Text") as DialogueLabel).skip_typing()
		await ticks(2)
		if not _box.line.responses.is_empty():
			await ticks(24)
			var choices := _box.get_node("%Choices")
			(choices.get_child(left.pop_front() if not left.is_empty() else 0) as Button).grab_focus()
		await tap(&"interact", 2, "key")
	check(state() == "Idle" and left.is_empty(), "%s: nói xong, đã chọn hết các câu cần chọn" % node_name)


func _interact(node_name: String) -> void:
	var target := player.interactor.target
	check(target != null and target.owner == _node("Persistent/" + node_name), "%s: có chữ nhắc" % node_name)
	await tap(&"interact", 3, "key")
	await ticks(5)


func _gather(node_name: String) -> void:
	var point := _node("GatherPoints/" + node_name) as GatherPoint
	check(await walk_to(point.global_position, 1.0), "tới %s" % node_name)
	await tap(&"interact", 3, "key")
	await ticks(45)
	check(GameState.is_gathered(point.uid), "hái %s" % node_name)
