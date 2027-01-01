extends "kit.gd"
## Túi đồ, ô trang bị, Bí Kỹ, Phú Linh, Tâm Khiếu, vòng chọn: phần dữ liệu trong GameState (S9-01, S9-02,
## S9-05, S9-06, S9-08; docs/dac-ta/trang-bi-va-che-tao.md, mục 1, 2, 5, 6).

var _collected: Array[Array] = []
var _removed: Array[Array] = []
var _equipment_changes := 0


func run() -> void:
	EventBus.item_collected.connect(func(id: StringName, count: int) -> void: _collected.append([id, count]))
	EventBus.item_removed.connect(func(id: StringName, count: int) -> void: _removed.append([id, count]))
	EventBus.equipment_changed.connect(func() -> void: _equipment_changes += 1)
	_check_stacks()
	_check_unique()
	_check_sorting()
	_check_saving()
	_check_slots()
	_check_talisman_slots()
	_check_arts()
	_check_spells()
	_check_radial()
	_check_start_items()
	_check_sample_data()


func _check_stacks() -> void:
	print("Thêm, bớt, gộp chồng")
	GameState.reset()
	var bag := GameState.inventory
	var before := bag.items.size()
	_collected.clear()
	_removed.clear()
	check(GameState.give_item(&"con_hoi_xuan_dan", 5) and GameState.give_item(&"con_hoi_xuan_dan", 3), "thêm 5 rồi 3 viên")
	check(bag.items.size() == before + 1 and GameState.count_of(&"con_hoi_xuan_dan") == 8, "vào chung một chồng 8 viên")
	check(_collected == ([[&"con_hoi_xuan_dan", 5], [&"con_hoi_xuan_dan", 3]] as Array[Array]), "báo item_collected từng lần: %s" % str(_collected))
	GameState.give_item(&"con_hoi_xuan_dan", 2, {"grade": 2})
	check(bag.items.size() == before + 2 and GameState.count_of(&"con_hoi_xuan_dan") == 10, "phẩm khác là chồng riêng")
	GameState.give_item(&"con_hoi_xuan_dan", 95)
	var counts := bag.items.filter(func(item: ItemInstance) -> bool: return item.data_id == &"con_hoi_xuan_dan").map(
			func(item: ItemInstance) -> int: return item.count)
	check(counts == [99, 2, 4], "đầy 99 thì mở chồng mới: %s" % str(counts))
	check(GameState.remove_item(&"con_hoi_xuan_dan", 100) and GameState.count_of(&"con_hoi_xuan_dan") == 5, "bớt 100 viên qua nhiều chồng, còn 5")
	check(bag.first(&"con_hoi_xuan_dan").grade == 2 or GameState.count_of(&"con_hoi_xuan_dan") == 5, "phẩm thấp dùng trước")
	check(not GameState.remove_item(&"con_hoi_xuan_dan", 6) and GameState.count_of(&"con_hoi_xuan_dan") == 5, "thiếu thì không bớt gì")
	check(not GameState.remove_item(&"con_hoi_xuan_dan", 0) and not GameState.remove_item(&"con_hoi_xuan_dan", -3), "bớt 0, bớt số âm thì không nhận")
	GameState.remove_item(&"con_hoi_xuan_dan", 5)
	check(not GameState.has_item(&"con_hoi_xuan_dan") and bag.items.size() == before, "hết thì chồng biến mất")
	check(_removed == ([[&"con_hoi_xuan_dan", 100], [&"con_hoi_xuan_dan", 5]] as Array[Array]), "báo item_removed: %s" % str(_removed))
	GameState.give_item(&"wpn_kiem_ngan", 2)
	check(bag.items.size() == before + 2 and bag.items[-1].uid != bag.items[-2].uid, "vũ khí không gộp, mỗi món một uid")
	var last := bag.items[-1].uid
	GameState.remove_item(last)
	GameState.give_item(&"wpn_kiem_ngan")
	check(bag.items[-1].uid > last, "uid của món đã mất không dùng lại")
	GameState.give_item(&"wpn_kiem_ngan", 1, {"grade": 1, "enhance": 3, "affinity": &"aff_linh", "art": &"art_nhat_thiem"})
	var special := bag.items[-1]
	check(special.grade == 1 and special.enhance == 3 and special.affinity == &"aff_linh" and special.art_id == &"art_nhat_thiem", "props: phẩm, cường hóa, Phú Linh, Bí Kỹ")
	check(ItemText.title(special) == "Đoản Kiếm +3", "tên ghi kèm cấp: %s" % ItemText.title(special))


func _check_unique() -> void:
	print("Phép, Bí Kỹ học một lần")
	check(GameState.give_item(&"spl_hoa_phu", 3) and GameState.count_of(&"spl_hoa_phu") == 1, "cho 3 bản cũng chỉ giữ một")
	check(not GameState.give_item(&"spl_hoa_phu"), "đã có thì báo false")


func _check_sorting() -> void:
	print("Phân loại, sắp xếp: loại → phẩm cao trước → tên")
	GameState.reset()
	for id: String in ["key_chia_da_co", "con_tu_linh_dan", "tool_ho_tam_kinh", "wpn_khai_son_dao", "art_phong_bo", "cat_phat_tran", "tsm_long_lan", "arm_ngu_phu_dau", "con_hoi_xuan_dan"]:
		GameState.give_item(StringName(id))
	var kinds: Array[StringName] = []
	for item: ItemInstance in GameState.inventory.sorted():
		var kind := Inventory.category_of(item.data())
		if kinds.is_empty() or kinds[-1] != kind:
			kinds.append(kind)
	check(kinds == ([&"weapon", &"armor", &"talisman", &"catalyst", &"tool", &"skill", &"consumable", &"key"] as Array[StringName]), "thứ tự loại: %s" % str(kinds))
	GameState.give_item(&"wpn_lam_thuy_kiem")
	var names := GameState.inventory.sorted(&"weapon").map(func(item: ItemInstance) -> StringName: return item.data_id)
	check(names == [&"wpn_lam_thuy_kiem", &"wpn_khai_son_dao", &"wpn_thanh_phong_kiem"], "Linh phẩm lên đầu, rồi theo tên: %s" % str(names))


func _check_saving() -> void:
	print("Dạng dễ lưu: qua JSON rồi đọc lại y nguyên")
	GameState.give_item(&"wpn_kiem_ngan", 1, {"enhance": 4, "affinity": &"aff_cuong", "art": &"art_phong_bo"})
	GameState.give_item(&"con_hoi_xuan_dan", 7, {"grade": 2})
	var bag := GameState.inventory
	var text := JSON.stringify(bag.to_array())
	var copy := Inventory.new()
	copy.load_array(JSON.parse_string(text) as Array, bag.next_uid)
	check(copy.to_array() == bag.to_array() and copy.next_uid == bag.next_uid, "%d món, uid kế %d" % [copy.items.size(), copy.next_uid])
	var broken: Array = [{"uid": 3, "id": "wpn_khong_co"}, {"uid": 9, "id": "con_tu_linh_dan", "count": 4}]
	copy.load_array(broken, 0)
	check(copy.items.size() == 1 and copy.items[0].count == 4 and copy.next_uid == 10, "món không còn dữ liệu thì bỏ qua")


func _check_slots() -> void:
	print("Ô trang bị")
	GameState.reset()
	var sword := GameState.equipped(&"weapon_1")
	check(sword.data_id == &"wpn_thanh_phong_kiem" and GameState.weapon_in_hand() == sword and GameState.equipped(&"body") != null, "mặc sẵn đồ xuất thân")
	check(not GameState.remove_item(sword.uid) and not GameState.remove_item(sword.data_id), "đồ đang mặc không bớt được")
	GameState.give_item(&"wpn_khai_son_dao")
	var blade := GameState.inventory.items[-1]
	check(not GameState.equip(blade.uid, &"body") and not GameState.equip(blade.uid, &"o_la") and not GameState.equip(9999, &"weapon_2"), "sai ô, ô lạ, uid lạ thì không nhận")
	_equipment_changes = 0
	check(GameState.equip(blade.uid, &"weapon_2") and _equipment_changes == 1, "cầm Khai Sơn Đao ở ô 2, báo một lần")
	var preview := GameState.equipment_after(blade.uid, &"weapon_1")
	check(preview[&"weapon_1"] == blade.uid and preview[&"weapon_2"] == sword.uid and GameState.equipped(&"weapon_1") == sword, "xem trước không đổi gì")
	GameState.equip(blade.uid, &"weapon_1")
	check(GameState.equipped(&"weapon_1") == blade and GameState.equipped(&"weapon_2") == sword, "món đang ở ô khác thì hai ô đổi chỗ")
	GameState.swap_weapon()
	check(GameState.weapon_in_hand() == sword and GameState.active_weapon == &"weapon_2", "đổi vũ khí: cầm ô 2")
	GameState.unequip(&"weapon_2")
	check(GameState.weapon_in_hand() == null, "cởi ra: tay không")
	_equipment_changes = 0
	GameState.unequip(&"weapon_2")
	check(_equipment_changes == 0, "ô đã trống thì không báo thêm")
	check(GameState.remove_item(sword.uid), "cởi rồi thì bớt được")


func _check_talisman_slots() -> void:
	print("Ô ngọc bội mở theo cảnh giới")
	GameState.give_item(&"tsm_long_lan")
	GameState.give_item(&"tsm_kiem_y")
	var second := GameState.inventory.first(&"tsm_kiem_y")
	check(GameState.is_slot_open(&"talisman_1") and not GameState.is_slot_open(&"talisman_2"), "Điểm Tinh: một ô")
	check(GameState.equip(second.uid, &"talisman_1") and not GameState.equip(second.uid, &"talisman_2"), "đeo ô 1 được, ô 2 chưa mở")


func _check_arts() -> void:
	print("Bí Kỹ, Phú Linh trên từng vũ khí")
	GameState.reset()
	var sword := GameState.equipped(&"weapon_1")
	check(sword.art_id == &"art_nhat_thiem" and GameState.art_options(sword.uid) == ([&"art_nhat_thiem"] as Array[StringName]), "lắp sẵn Bí Kỹ gốc")
	check(not GameState.set_art(sword.uid, &"art_phong_bo"), "chưa học thì không lắp được")
	for id: StringName in [&"art_phong_bo", &"art_kim_cang_quyen", &"art_luu_van_kiem_y"]:
		GameState.give_item(id)
	var options := GameState.art_options(sword.uid)
	check(options.has(&"art_phong_bo") and options.has(&"art_luu_van_kiem_y") and not options.has(&"art_kim_cang_quyen"), "kiếm nhận: %s" % str(options))
	check(GameState.set_art(sword.uid, &"art_phong_bo") and sword.art_id == &"art_phong_bo" and player.art.id == &"art_phong_bo", "lắp Phong Bộ, nút Bí Kỹ đổi theo ngay")
	check(GameState.set_art(sword.uid, &"art_nhat_thiem"), "lắp lại Bí Kỹ gốc")
	GameState.give_item(&"wpn_hoang_tho_con", 2)
	var staffs := GameState.inventory.items.slice(-2)
	GameState.set_art(staffs[0].uid, &"art_phong_bo")
	check(staffs[0].art_id == &"art_phong_bo" and staffs[1].art_id == &"art_kim_cang_quyen", "học một lần, lắp cho nhiều vũ khí; món kia không đổi")
	check(GameState.set_affinity(sword.uid, &"aff_hoa") and player.loadout.element() == &"hoa", "Phú Linh Hỏa: đòn mang hệ Hỏa")
	check(not GameState.set_affinity(sword.uid, &"wpn_kiem_ngan") and not GameState.set_affinity(GameState.equipped(&"body").uid, &"aff_hoa"), "ID không phải Phú Linh, món không phải vũ khí thì không nhận")
	GameState.set_affinity(sword.uid, &"")
	check(player.loadout.element() == &"vat_ly", "gỡ ra: về hệ gốc")
	GameState.give_item(&"wpn_gay_go")
	check(GameState.art_options(GameState.inventory.items[-1].uid) == ([&"art_kim_cang_quyen", &"art_phong_bo"] as Array[StringName]), "vũ khí không có Bí Kỹ gốc vẫn lắp được cái đã học")


func _check_spells() -> void:
	print("Tâm Khiếu")
	GameState.reset()
	check(GameState.spell_slots() == 2 and GameState.spells == ([&"spl_phi_tieu_phu"] as Array[StringName]) and GameState.radial[0] == &"spl_phi_tieu_phu", "nhân vật mặc định có sẵn Phi Tiêu Phù ở ô 1")
	check(not GameState.equip_spell(&"spl_hoa_phu"), "chưa học thì không lắp được")
	for id: StringName in [&"spl_hoa_phu", &"spl_hoi_xuan_an", &"spl_kim_quang_ho_the", &"art_phong_bo"]:
		GameState.give_item(id)
	check(not GameState.equip_spell(&"spl_hoi_xuan_an"), "Hồi Xuân Ấn cần 2 khiếu, chỉ còn 1")
	check(not GameState.equip_spell(&"art_phong_bo"), "Bí Kỹ không vào Tâm Khiếu")
	check(GameState.equip_spell(&"spl_hoa_phu") and GameState.radial[1] == &"spl_hoa_phu" and GameState.used_spell_slots() == 2, "Hỏa Phù vào ô 2 của vòng chọn")
	check(not GameState.equip_spell(&"spl_kim_quang_ho_the") and not GameState.equip_spell(&"spl_hoa_phu"), "hết khiếu, đã lắp rồi thì không nhận")
	GameState.unequip_spell(&"spl_phi_tieu_phu")
	check(GameState.radial[0] == &"" and GameState.used_spell_slots() == 1 and GameState.selected_item() == null, "tháo ra: ô vòng chọn trống")


func _check_radial() -> void:
	print("Gán vòng chọn")
	for id: StringName in [&"tool_ho_tam_kinh", &"con_hoi_xuan_dan", &"con_tay_tuy_dan", &"wpn_kiem_ngan"]:
		GameState.give_item(id)
	check(GameState.assign_radial(4, &"con_hoi_xuan_dan") and GameState.assign_radial(5, &"tool_ho_tam_kinh"), "đan, pháp bảo gán được")
	check(not GameState.assign_radial(6, &"con_tay_tuy_dan") and not GameState.assign_radial(6, &"wpn_kiem_ngan") and not GameState.assign_radial(6, &"spl_kim_quang_ho_the")
			and not GameState.assign_radial(8, &"con_hoi_xuan_dan") and not GameState.assign_radial(-1, &"con_hoi_xuan_dan"), "Tẩy Tủy Đan, vũ khí, phép chưa lắp, ô ngoài 0–7 thì không")
	GameState.assign_radial(5, &"con_hoi_xuan_dan")
	check(GameState.radial[5] == &"con_hoi_xuan_dan" and GameState.radial[4] == &"tool_ho_tam_kinh", "món đang ở ô khác thì hai ô đổi chỗ")
	GameState.remove_item(&"con_hoi_xuan_dan")
	check(GameState.radial[5] == &"con_hoi_xuan_dan", "dùng hết thì ô vẫn nhớ món đó")
	GameState.select_radial(5)
	check(GameState.radial_index == 5 and GameState.selected_item().id == &"con_hoi_xuan_dan", "chọn ô 5")
	GameState.select_radial(8)
	check(GameState.radial_index == 5, "ô không có thì giữ nguyên")
	GameState.assign_radial(5, &"")
	check(GameState.selected_item() == null, "bỏ trống ô")
	for case: Array in [[Vector2(0, -1), 0], [Vector2(1, 0), 2], [Vector2(0, 1), 4], [Vector2(-1, 0), 6], [Vector2(-0.2, -1), 0], [Vector2(-1, -1), 7]]:
		check(RadialSelector.sector_from_vector(case[0]) == case[1], "hướng %s là ô %d" % [case[0], case[1]])


func _check_start_items() -> void:
	print("Đồ khởi đầu của từng xuất thân, tín vật")
	for id: StringName in Database.ids("org_"):
		GameState.start_new(id, &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")
		var origin := Database.get_data(id) as OriginData
		var fits := true
		for slot: StringName in origin.start_equipment:
			fits = fits and GameState.equipped(slot) != null and GameState.equipped(slot).data_id == origin.start_equipment[slot]
		check(fits and GameState.spells == origin.start_spells and GameState.has_item(&"key_chia_da_co"),
				"%s: đủ đồ, phép %s" % [origin.name, str(origin.start_spells)])
		check(player.loadout.missing().is_empty(), "%s dùng được vũ khí của mình" % origin.name)
		for spell_id: StringName in GameState.spells:
			check(player.loadout.spell_refusal(Database.get_data(spell_id) as SkillData) == "", "%s niệm được phép có sẵn" % origin.name)
	GameState.start_new(&"org_vo_can", &"con_tui_linh_thach", GameState.DEFAULT_PALETTE, "")
	check(GameState.count_of(&"con_tui_linh_thach") == 1 and GameState.linh_thach == 0, "tín vật Túi Linh Thạch nằm trong túi, chưa mở")
	GameState.reset()


func _check_sample_data() -> void:
	print("S9-08: dữ liệu thử")
	for case: Array in [["wpn_", 10], ["art_", 12], ["spl_", 11], ["tsm_", 7], ["arm_", 13], ["aff_", 9]]:
		check(Database.ids(case[0]).size() == case[1], "%s: %d món" % [case[0], Database.ids(case[0]).size()])
	var blank := 0
	for prefix: String in ["wpn_", "arm_", "tsm_", "cat_", "tool_", "art_", "spl_", "con_", "key_"]:
		for id: StringName in Database.ids(prefix):
			blank += int((Database.get_data(id) as ItemData).icon == null)
	check(blank == 0, "món nào cũng có hình")
