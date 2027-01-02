extends "kit.gd"
## Tiến độ nhiệm vụ trong QuestManager, cờ, lựa chọn, danh vọng trong GameState, không cần đi lại hay đánh
## (S11-01, S11-04, S11-05; docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 1 đến 4 và mục 8). Chạy thêm --fixed-fps 60.

const MAIN := &"qst_chinh_h1_go_hoang"
const FLUTE := &"qst_phu_h1_tieng_sao"
const SMITH := &"qst_hd_thiet_ty"
## Nhiệm vụ dựng riêng cho bài thử.
const MADE_UP := &"qst_thu"

var _heard: PackedStringArray = []


func run() -> void:
	EventBus.quest_started.connect(func(id: StringName) -> void: _heard.append("nhận " + id))
	EventBus.quest_updated.connect(func(id: StringName) -> void: _heard.append("tiến " + id))
	EventBus.quest_completed.connect(func(id: StringName) -> void: _heard.append("xong " + id))
	_test_sample_data()
	_test_main_quest()
	_test_choice()
	_test_items()
	_test_conditions()
	_test_optional_and_branches()
	_test_chain()
	_test_worn_items()
	_test_shared_items()
	_test_flags()
	_test_reputation()
	_test_dao_tam()
	_test_tracking()
	_test_saved()
	_test_restart()
	await _test_console()


## Mọi ID mà các nhiệm vụ nhắc tới đều có thật, mọi bước đều tới được.
func _test_sample_data() -> void:
	print("Dữ liệu nhiệm vụ")
	check(Database.ids("qst_").size() == 4, "nhiệm vụ của Mở đầu và ba nhiệm vụ mẫu có trong Database")
	for id: StringName in Database.ids("qst_"):
		var quest := QuestManager.quest(id)
		var wrong: PackedStringArray = []
		if quest.id != id:
			wrong.append("id khác tên file")
		# Nhiệm vụ tự nhận khi vào khu thì không có người giao
		if quest.giver == &"" and quest.start_area == &"":
			wrong.append("không ai giao, không khu nào tự nhận")
		elif quest.giver != &"" and not Database.has_data(quest.giver):
			wrong.append("người giao %s" % quest.giver)
		for item: StringName in quest.reward_items:
			if not Database.has_data(item):
				wrong.append("thưởng %s" % item)
		for faction: StringName in quest.reward_reputation:
			if not Database.has_data(faction):
				wrong.append("phe %s" % faction)
		var reached: Array[StringName] = [quest.stages[0].id]
		for stage: QuestStage in quest.stages:
			var nexts: Array[StringName] = [stage.next_stage]
			nexts.append_array(stage.branches.values())
			for next: StringName in nexts:
				if next != &"" and quest.stage(next) == null:
					wrong.append("bước %s trỏ tới %s" % [stage.id, next])
				reached.append(next)
			if stage.journal_text == "":
				wrong.append("bước %s chưa có lời nhật ký" % stage.id)
			for objective: QuestObjective in stage.objectives:
				if objective.hint == "" or objective.hint.length() > 40:
					wrong.append("mục tiêu của %s: \"%s\"" % [stage.id, objective.hint])
				if objective.type in [&"kill", &"collect", &"deliver", &"talk"] and not Database.has_data(objective.target):
					wrong.append("mục tiêu %s" % objective.target)
		for stage: QuestStage in quest.stages:
			if not reached.has(stage.id):
				wrong.append("không có đường tới bước %s" % stage.id)
		check(wrong.is_empty(), "%s: ID đúng, bước nào cũng tới được %s" % [id, " | ".join(wrong)])


func _test_main_quest() -> void:
	print("Chủ tuyến: tự nhận, đi theo từng bước")
	_start()
	EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")
	EventBus.area_entered.emit(&"area_test_bai_lau")
	check(QuestManager.state_of(MAIN) == QuestManager.INACTIVE, "chưa vào khu thì chưa nhận")
	EventBus.area_entered.emit(&"test_systems")
	check(QuestManager.is_at(MAIN, &"s1") and _count_heard("nhận " + MAIN) == 1, "vào Gò Hoang: tự nhận, ở bước 1")
	check(QuestManager.tracked == MAIN, "chưa theo dõi gì thì theo dõi luôn nhiệm vụ vừa nhận")
	EventBus.area_entered.emit(&"test_systems")
	check(_count_heard("nhận " + MAIN) == 1, "vào lại khu thì không nhận lần nữa")
	EventBus.area_entered.emit(&"area_test_go_hoang")
	EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")
	check(QuestManager.is_at(MAIN, &"s1"), "tới gò, hạ lính khi chưa gặp Lão Ngư: không tính")
	EventBus.npc_talked.emit(&"npc_dan_chai")
	check(QuestManager.is_at(MAIN, &"s1"), "nói chuyện với người khác: không tính")
	EventBus.npc_talked.emit(&"npc_lao_ngu")
	check(QuestManager.is_at(MAIN, &"s2"), "gặp Lão Ngư: sang bước 2")
	EventBus.area_entered.emit(&"area_test_go_hoang")
	check(QuestManager.is_at(MAIN, &"s3") and _progress(MAIN) == "0/3", "tới gò: sang bước 3, hai lính hạ trước đó không tính (%s)" % _progress(MAIN))
	EventBus.enemy_killed.emit(&"enm_thuy_tac", &"thuong")
	EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")
	EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")
	check(_progress(MAIN) == "2/3", "hạ một thủy tặc, hai lính: %s" % _progress(MAIN))
	EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")
	check(QuestManager.is_at(MAIN, &"s4"), "đủ ba lính: sang bước 4")
	GameState.set_flag(&"f_h1_trai_da_chiem")
	check(QuestManager.is_at(MAIN, &"s5"), "dựng cờ: sang bước 5")
	var stones := GameState.linh_thach
	EventBus.npc_talked.emit(&"npc_lao_ngu")
	check(QuestManager.is_completed(MAIN) and _count_heard("xong " + MAIN) == 1, "báo tin: xong")
	check(GameState.linh_thach - stones == 1000 and GameState.reputation_rank(&"fac_tan_tu") == 1, "thưởng 1.000 Linh Thạch, danh vọng Tán Tu +1")
	EventBus.npc_talked.emit(&"npc_lao_ngu")
	EventBus.area_entered.emit(&"test_systems")
	check(GameState.linh_thach - stones == 1000 and _count_heard("nhận " + MAIN) == 1, "xong rồi thì không thưởng nữa, không nhận lại")
	check(QuestManager.goals(MAIN).is_empty() and QuestManager.tracked == &"", "HUD thôi theo dõi")


func _test_choice() -> void:
	print("Phụ tuyến: lựa chọn")
	_start()
	check(QuestManager.start(FLUTE) and QuestManager.is_at(FLUTE, &"s1"), "nhận của Dân Chài")
	check(not QuestManager.start(FLUTE), "nhận lần nữa thì không được")
	EventBus.area_entered.emit(&"area_test_bai_lau")
	EventBus.enemy_killed.emit(&"enm_thuy_quy_tinh_anh", &"tinh_anh")
	check(QuestManager.is_at(FLUTE, &"s3"), "vào bãi, hạ thủy quỷ: chờ định đoạt")
	GameState.record_choice(&"thiet_ty_moi_ve_trai")
	check(QuestManager.is_at(FLUTE, &"s3"), "lựa chọn của chuyện khác: không tính")
	GameState.record_choice(&"tieng_sao_hap_thu")
	check(QuestManager.is_at(FLUTE, &"s4"), "chọn xong: về kể lại")
	GameState.record_choice(&"tieng_sao_hap_thu")
	check(GameState.choices.count(&"tieng_sao_hap_thu") == 1, "một lựa chọn chỉ ghi một lần")
	EventBus.npc_talked.emit(&"npc_dan_chai")
	check(QuestManager.is_completed(FLUTE), "gặp Dân Chài: xong")


func _test_items() -> void:
	print("Gom đồ, giao đồ")
	_start()
	GameState.give_item(&"mat_hac_thiet", 2)
	QuestManager.start(SMITH)
	check(QuestManager.is_at(SMITH, &"s2") and _progress(SMITH) == "2/3", "nhận lúc đang nói chuyện với Thiết Tý: bước 1 xong luôn; túi có sẵn 2 thì tính 2 (%s)" % _progress(SMITH))
	GameState.remove_item(&"mat_hac_thiet", 1)
	check(_progress(SMITH) == "1/3", "tiêu bớt thì tụt: %s" % _progress(SMITH))
	check(not QuestManager.deliver(SMITH), "chưa tới bước giao thì không giao được")
	GameState.give_item(&"mat_hac_thiet", 4)
	check(QuestManager.is_at(SMITH, &"s3") and _progress(SMITH) == "3/3" and QuestManager.can_deliver(SMITH), "đủ: sang bước giao")
	GameState.remove_item(&"mat_hac_thiet", 3)
	check(QuestManager.is_at(SMITH, &"s3") and not QuestManager.can_deliver(SMITH) and _progress(SMITH) == "2/3", "tiêu mất trước khi giao: vẫn ở bước giao, ghi %s" % _progress(SMITH))
	check(not QuestManager.deliver(SMITH) and GameState.count_of(&"mat_hac_thiet") == 2, "thiếu thì không giao, không mất gì")
	GameState.give_item(&"mat_hac_thiet", 3)
	check(QuestManager.deliver(SMITH) and GameState.count_of(&"mat_hac_thiet") == 2, "giao: mất đúng 3, còn %d" % GameState.count_of(&"mat_hac_thiet"))
	check(QuestManager.is_at(SMITH, &"s4") and not QuestManager.deliver(SMITH), "giao xong sang bước mời, không giao lần hai")
	GameState.record_choice(&"thiet_ty_moi_ve_trai")
	check(QuestManager.is_completed(SMITH) and GameState.has_flag(&"f_hd_thiet_ty") and GameState.count_of(&"mat_cuong_hoa_thach_ha") == 2, "mời: xong, bật cờ, được 2 Cường Hóa Thạch")
	_start()
	GameState.give_item(&"mat_hac_thiet", 3)
	QuestManager.start(SMITH)
	check(QuestManager.is_at(SMITH, &"s3"), "túi có sẵn 3 Hắc Thiết thì nhận xong tới thẳng bước giao")


func _test_conditions() -> void:
	print("Điều kiện nhận")
	_start()
	var quest := _make_up([_stage(&"s1", [_objective(&"flag", &"f_thu_xong")])])
	quest.requires_flags = [&"f_thu_1"]
	quest.blocked_by_flags = [&"f_thu_2"]
	quest.requires_quests = [FLUTE]
	quest.dao_tam_min = 10
	quest.dao_tam_max = 50
	check(not QuestManager.start(MADE_UP), "thiếu hết điều kiện: không nhận được")
	GameState.set_flag(&"f_thu_1")
	GameState.change_dao_tam(20)
	check(not QuestManager.can_start(MADE_UP), "còn thiếu nhiệm vụ đi trước")
	QuestManager.force_complete(FLUTE)
	check(QuestManager.can_start(MADE_UP), "đủ cả: nhận được")
	GameState.set_flag(&"f_thu_2")
	check(not QuestManager.can_start(MADE_UP), "có cờ chặn: không")
	GameState.set_flag(&"f_thu_2", false)
	GameState.change_dao_tam(40)
	check(not QuestManager.can_start(MADE_UP), "Đạo Tâm 60, quá 50: không")
	GameState.change_dao_tam(-10)
	check(QuestManager.start(MADE_UP), "Đạo Tâm 50: nhận")
	_start()
	GameState.set_flag(&"f_thu_xong")
	_make_up([_stage(&"s1", [_objective(&"flag", &"f_thu_xong")])])
	check(QuestManager.start(MADE_UP) and QuestManager.is_completed(MADE_UP), "cờ đã bật từ trước: nhận là xong")


func _test_optional_and_branches() -> void:
	print("Mục tiêu không bắt buộc, rẽ nhánh")
	_start()
	var extra := _objective(&"kill", &"enm_thuy_tac", 2)
	extra.optional = true
	var pick := _stage(&"s1", [_objective(&"choice", &"thu_"), extra], &"s4")
	pick.branches = {&"thu_a": &"s2", &"thu_b": &"s3"} as Dictionary[StringName, StringName]
	var stages: Array[QuestStage] = [
		pick, _stage(&"s2", [_objective(&"kill", &"enm_thuy_tac")]), _stage(&"s3", [_objective(&"kill", &"enm_thuy_tac")]),
		_stage(&"s4", [_objective(&"kill", &"enm_thuy_tac")]),
	]
	for each: Array in [[&"thu_a", &"s2"], [&"thu_b", &"s3"], [&"thu_c", &"s4"]]:
		_start()
		_make_up(stages)
		QuestManager.start(MADE_UP)
		EventBus.enemy_killed.emit(&"enm_thuy_tac", &"thuong")
		check(QuestManager.is_at(MADE_UP, &"s1") and QuestManager.goals(MADE_UP)[1].current == 1, "mục tiêu phụ có đếm mà không bắt buộc")
		GameState.record_choice(each[0])
		check(QuestManager.is_at(MADE_UP, each[1]), "chọn %s: tới bước %s" % each)
	var both := _objective(&"kill", &"enm_thuy_tac", 1)
	_start()
	_make_up([_stage(&"s1", [both, _objective(&"kill", &"enm_linh_chap_phap")])])
	QuestManager.start(MADE_UP)
	EventBus.enemy_killed.emit(&"enm_thuy_tac", &"thuong")
	check(QuestManager.is_active(MADE_UP), "hai mục tiêu bắt buộc: xong một thì chưa xong bước")
	EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")
	check(QuestManager.is_completed(MADE_UP), "xong cả hai: qua")


## Hạ một con làm xong nhiệm vụ trước, thưởng của nó đẩy nhiệm vụ sau sang bước cũng cần hạ loài đó: con vừa hạ
## không được tính hai lần.
func _test_chain() -> void:
	print("Nhiệm vụ này đẩy nhiệm vụ kia")
	_start()
	var after := &"qst_thu_sau"
	_make_up([_stage(&"s1", [_objective(&"kill", &"enm_thuy_tac")])]).flags_on_complete = [&"f_thu"] as Array[StringName]
	_make_up([_stage(&"s1", [_objective(&"flag", &"f_thu")], &"s2"), _stage(&"s2", [_objective(&"kill", &"enm_thuy_tac")])], after)
	QuestManager.start(MADE_UP)
	QuestManager.start(after)
	EventBus.enemy_killed.emit(&"enm_thuy_tac", &"thuong")
	check(QuestManager.is_completed(MADE_UP) and QuestManager.is_at(after, &"s2") and _progress(after) == "0/1", "nhiệm vụ sau mới tới bước hạ quái, chưa tính con nào")
	EventBus.enemy_killed.emit(&"enm_thuy_tac", &"thuong")
	check(QuestManager.is_completed(after), "hạ con nữa mới xong")


## Đồ đang mặc không đem giao được, nên cũng không được tính là đủ.
func _test_worn_items() -> void:
	print("Giao món đang mặc")
	_start()
	_make_up([_stage(&"s1", [_objective(&"deliver", &"wpn_khai_son_dao")])])
	QuestManager.start(MADE_UP)
	GameState.give_item(&"wpn_khai_son_dao")
	GameState.equip(GameState.inventory.first(&"wpn_khai_son_dao").uid, &"weapon_2")
	check(GameState.has_item(&"wpn_khai_son_dao") and not QuestManager.can_deliver(MADE_UP) and not QuestManager.deliver(MADE_UP), "đang mặc: không giao được")
	GameState.unequip(&"weapon_2")
	check(QuestManager.deliver(MADE_UP) and not GameState.has_item(&"wpn_khai_son_dao"), "cởi ra thì giao được, mất đúng món đó")


## Một nhiệm vụ lấy đồ mà nhiệm vụ kia đang gom.
func _test_shared_items() -> void:
	print("Hai nhiệm vụ cùng cần một món")
	_start()
	_make_up([_stage(&"s1", [_objective(&"collect", &"mat_hac_thiet", 5)])])
	QuestManager.start(MADE_UP)
	QuestManager.start(SMITH)
	GameState.give_item(&"mat_hac_thiet", 4)
	check(_progress(MADE_UP) == "4/5" and QuestManager.is_at(SMITH, &"s3"), "cùng đếm: %s" % _progress(MADE_UP))
	QuestManager.deliver(SMITH)
	check(_progress(MADE_UP) == "1/5" and QuestManager.is_at(SMITH, &"s4"), "giao cho Thiết Tý: bên kia tụt còn %s" % _progress(MADE_UP))


func _test_flags() -> void:
	print("Cờ thế giới")
	_start()
	var told: Array = []
	var listen := func(id: StringName, value: Variant) -> void: told.append([id, value])
	EventBus.flag_changed.connect(listen)
	check(not GameState.has_flag(&"f_thu") and GameState.get_flag(&"f_thu", 7) == 7, "chưa đặt thì tắt, đọc ra số mặc định")
	GameState.set_flag(&"f_thu")
	GameState.set_flag(&"f_thu")
	check(GameState.has_flag(&"f_thu") and told.size() == 1, "bật hai lần chỉ báo một lần")
	GameState.set_flag(&"f_thu", 3)
	GameState.set_flag(&"f_thu", 0)
	check(not GameState.has_flag(&"f_thu") and GameState.get_flag(&"f_thu") == 0 and told.size() == 3, "cờ mang số: 3 là bật, 0 là tắt")
	GameState.rest_at(&"")
	GameState.set_flag(&"f_thu", true)
	GameState.rest_at(&"")
	check(GameState.has_flag(&"f_thu"), "nghỉ ở Linh Đài: còn nguyên")
	EventBus.flag_changed.disconnect(listen)


func _test_reputation() -> void:
	print("Danh vọng")
	_start()
	var told: Array[int] = []
	var listen := func(_id: StringName, rank: int) -> void: told.append(rank)
	EventBus.reputation_changed.connect(listen)
	check(GameState.reputation_rank(&"fac_tan_tu") == 0 and GameState.reputation_name(&"fac_tan_tu") == "Người lạ", "lúc đầu: bậc 0, %s" % GameState.reputation_name(&"fac_tan_tu"))
	GameState.change_reputation(&"fac_tan_tu", -1)
	check(GameState.reputation_rank(&"fac_tan_tu") == 0 and told.is_empty(), "không xuống dưới 0")
	GameState.change_reputation(&"fac_tan_tu", 3)
	GameState.change_reputation(&"fac_tan_tu", 3)
	GameState.change_reputation(&"fac_tan_tu", 1)
	check(GameState.reputation_rank(&"fac_tan_tu") == 4 and told == [3, 4], "+3, +3, +1: dừng ở 4, báo hai lần %s" % [told])
	GameState.change_reputation(&"fac_tan_tu", -1)
	check(GameState.reputation_rank(&"fac_tan_tu") == 3, "có thể giảm")
	for id: StringName in Database.ids("fac_"):
		var faction := Database.get_data(id) as FactionData
		check(faction.rank_names.size() == GameState.REPUTATION_MAX and faction.name != "", "%s: %s" % [faction.name, ", ".join(faction.rank_names)])
	EventBus.reputation_changed.disconnect(listen)


func _test_dao_tam() -> void:
	print("Đạo Tâm, Dị Hóa")
	_start()
	GameState.change_dao_tam(250)
	check(GameState.dao_tam == 100, "Đạo Tâm không quá 100")
	GameState.change_dao_tam(-250)
	check(GameState.dao_tam == -100, "không dưới −100")
	GameState.change_di_hoa(30)
	GameState.change_di_hoa(-20)
	check(GameState.di_hoa == 30, "Dị Hóa chỉ tăng: %d" % GameState.di_hoa)
	GameState.change_di_hoa(90)
	check(GameState.di_hoa == 100, "không quá 100")


func _test_tracking() -> void:
	print("Theo dõi")
	_start()
	QuestManager.start(SMITH)
	QuestManager.start(FLUTE)
	EventBus.area_entered.emit(&"test_systems")
	check(QuestManager.tracked == SMITH, "nhận thêm thì vẫn theo dõi cái đầu")
	check(QuestManager.list(QuestManager.ACTIVE) == [SMITH, MAIN, FLUTE], "nhật ký: đang theo dõi, chủ tuyến, rồi loại khác")
	QuestManager.track(FLUTE)
	check(QuestManager.tracked == FLUTE, "đổi được")
	QuestManager.force_complete(FLUTE)
	check(QuestManager.tracked == MAIN, "làm xong thì tự chuyển sang chủ tuyến")
	QuestManager.track(FLUTE)
	check(QuestManager.tracked == MAIN, "việc đã xong thì không theo dõi được")
	QuestManager.track(&"")
	check(QuestManager.tracked == &"", "thôi theo dõi được")


## Ghi ra JSON rồi đọc lại, như file lưu của S12.
func _test_saved() -> void:
	print("Ghi ra, đọc lại")
	_start()
	EventBus.area_entered.emit(&"test_systems")
	EventBus.npc_talked.emit(&"npc_lao_ngu")
	EventBus.area_entered.emit(&"area_test_go_hoang")
	EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")
	QuestManager.start(FLUTE)
	QuestManager.force_complete(SMITH)
	QuestManager.track(FLUTE)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(QuestManager.to_dict()))
	var tracked := QuestManager.tracked
	var stones := GameState.linh_thach
	QuestManager.clear()
	check(QuestManager.list(QuestManager.ACTIVE).is_empty(), "xóa hết")
	_heard.clear()
	QuestManager.from_dict(saved, tracked)
	check(QuestManager.is_at(MAIN, &"s3") and _progress(MAIN) == "1/3" and QuestManager.is_at(FLUTE, &"s1") and QuestManager.is_completed(SMITH), "đọc lại đúng bước, đúng tiến độ")
	check(QuestManager.tracked == FLUTE and GameState.linh_thach == stones and _heard.is_empty(), "đúng việc đang theo dõi; không báo, không thưởng lại")
	EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")
	EventBus.enemy_killed.emit(&"enm_linh_chap_phap", &"thuong")
	check(QuestManager.is_at(MAIN, &"s4"), "làm tiếp được")
	saved[String(MAIN)]["stage"] = "s99"
	saved["qst_khong_con"] = {"state": "active", "stage": "s1", "progress": []}
	QuestManager.from_dict(saved)
	check(QuestManager.is_at(MAIN, &"s1") and not QuestManager.is_active(&"qst_khong_con"), "bước không còn: làm lại từ đầu; nhiệm vụ không còn: bỏ qua")
	_make_up([_stage(&"s1", [_objective(&"flag", &"f_thu_san")], &"s2"), _stage(&"s2", [_objective(&"kill", &"enm_thuy_tac")])])
	GameState.set_flag(&"f_thu_san")
	QuestManager.from_dict({String(MADE_UP): {"state": "active", "stage": "s99", "progress": []}})
	check(QuestManager.is_at(MADE_UP, &"s2"), "làm lại từ đầu mà bước đầu đã thỏa sẵn: sang bước kế, không kẹt")


func _test_restart() -> void:
	print("Chơi lại từ đầu")
	_start()
	QuestManager.start(FLUTE)
	GameState.set_flag(&"f_thu")
	GameState.record_choice(&"thu_a")
	GameState.change_reputation(&"fac_tan_tu", 2)
	GameState.give_item(&"mat_hac_thiet", 2)
	GameState.restart()
	check(QuestManager.state_of(FLUTE) == QuestManager.INACTIVE and QuestManager.tracked == &"", "nhiệm vụ xóa hết")
	check(not GameState.has_flag(&"f_thu") and GameState.choices.is_empty() and GameState.reputation_rank(&"fac_tan_tu") == 0, "cờ, lựa chọn, danh vọng cũng vậy")
	check(GameState.count_of(&"mat_hac_thiet") == 2, "đồ trong túi thì còn")


func _test_console() -> void:
	print("Lệnh console")
	_start()
	var console := (load("res://tools/debug_console.tscn") as PackedScene).instantiate() as DebugConsole
	console.player = player
	root.add_child(console)
	await ticks(2)
	for each: Array in [
			["quest %s start" % FLUTE, func() -> bool: return QuestManager.is_at(FLUTE, &"s1")],
			["quest %s complete" % FLUTE, func() -> bool: return QuestManager.is_completed(FLUTE)],
			["quest %s reset" % FLUTE, func() -> bool: return QuestManager.state_of(FLUTE) == QuestManager.INACTIVE],
			["flag f_thu_console", func() -> bool: return GameState.has_flag(&"f_thu_console")],
			["flag f_thu_console", func() -> bool: return not GameState.has_flag(&"f_thu_console")],
			["flag f_thu_console true", func() -> bool: return GameState.has_flag(&"f_thu_console")],
			["rep fac_tan_tu 3", func() -> bool: return GameState.reputation_rank(&"fac_tan_tu") == 3],
			["rep fac_tan_tu 9", func() -> bool: return GameState.reputation_rank(&"fac_tan_tu") <= 4],
			["di_hoa 15", func() -> bool: return GameState.di_hoa == 15],
			["dao_tam -40", func() -> bool: return GameState.dao_tam == -40],
	]:
		check((each[1] as Callable).call() == false or each[0] == "rep fac_tan_tu 9", "trước khi gõ %s" % each[0])
		var answer: String = console.execute(each[0])
		check((each[1] as Callable).call(), "%s → %s" % [each[0], answer])
	for wrong: String in ["quest qst_khong_co start", "rep fac_khong_co 2", "quest", "rep", "tp", "tp ld_khong_co", "flag"]:
		var answer: String = console.execute(wrong)
		check(answer != "", "%s → %s" % [wrong, answer.replace("\n", " / ").left(90)])
	console.queue_free()
	await ticks(2)


# --- Hàm phụ ---


func _start() -> void:
	GameState.start_new(&"org_kiem_khach", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")
	_heard.clear()


func _count_heard(text: String) -> int:
	return _heard.count(text)


## Tiến độ của mục tiêu đầu ở bước đang làm: "2/3".
func _progress(id: StringName) -> String:
	var goal := QuestManager.goals(id)[0]
	return "%d/%d" % [goal.current, goal.objective.count]


func _objective(type: StringName, target: StringName, count := 1) -> QuestObjective:
	var result := QuestObjective.new()
	result.type = type
	result.target = target
	result.count = count
	return result


func _stage(id: StringName, objectives: Array, next: StringName = &"") -> QuestStage:
	var result := QuestStage.new()
	result.id = id
	result.objectives.assign(objectives)
	result.next_stage = next
	return result


## Cho nhiệm vụ này vào Database, chỉ trong lượt chạy này.
func _make_up(stages: Array[QuestStage], id := MADE_UP) -> QuestData:
	var quest := QuestData.new()
	quest.id = id
	quest.title = "Thử"
	quest.stages = stages
	Database._cache[id] = quest
	Database._paths[id] = ""
	return quest
