extends "kit.gd"
## Rèn, luyện đan, mua bán, rơi đồ, thu thập, Vạn Thú Lục, hồ lô (S10; docs/dac-ta/trang-bi-va-che-tao.md, mục 7
## đến 14): luật ở GameState và tác dụng trong trận. Các màn hình thì test_crafting_menus thử. Chạy thêm
## --fixed-fps 60.

const THUY_TAC := preload("res://actors/enemies/thuy_tac/thuy_tac.tscn")
const LINH_CHI := preload("res://objects/gather_point/linh_chi.tscn")
const HUYET_SAM := preload("res://objects/gather_point/huyet_sam.tscn")
const SEED := 20270516
const ROLLS := 10000
const SPOT := Vector3(2.0, 0.0, 2.0)

var _collected: Dictionary[StringName, int] = {}


func run() -> void:
	EventBus.item_collected.connect(func(id: StringName, count: int) -> void:
		_collected[id] = _collected.get(id, 0) + count)
	_check_enhance()
	_check_grade_up()
	_check_forge_recipe()
	_check_worn_input()
	_check_alchemy()
	await _check_pill_quality()
	_check_buying()
	_check_selling()
	_check_loot_rolls()
	_check_stones()
	await _check_loot_drop()
	await _check_story_drop()
	await _check_pickup_list()
	await _check_gathering()
	await _check_gather_cancel()
	await _check_bestiary()
	await _check_additives()
	_check_flask_upgrades()


# --- Lò Rèn ---


func _check_enhance() -> void:
	print("Cường hóa Thanh Phong Kiếm từ +0 lên +5")
	_start()
	var sword := GameState.equipped(&"weapon_1")
	check(near(_power(sword), 126.875, 0.1), "Phàm +0: công %.3f" % _power(sword))
	check(not GameState.enhance(sword.uid) and sword.enhance == 0, "chưa có gì trong tay thì không cường hóa được")
	GameState.give_item(&"mat_cuong_hoa_thach_ha", 11)
	GameState.add_linh_thach(99)
	check(not GameState.enhance(sword.uid) and GameState.count_of(&"mat_cuong_hoa_thach_ha") == 11 and GameState.linh_thach == 99, "có đá mà thiếu 1 Linh Thạch: không mất gì")
	GameState.add_linh_thach(3401)
	for i: int in 5:
		check(GameState.enhance(sword.uid) and sword.enhance == i + 1, "lên +%d, còn %d đá, %d Linh Thạch" % [i + 1, GameState.count_of(&"mat_cuong_hoa_thach_ha"), GameState.linh_thach])
	check(GameState.linh_thach == 0 and not GameState.has_item(&"mat_cuong_hoa_thach_ha"), "cả năm cấp tốn đúng 3.500 Linh Thạch và 11 đá hạ phẩm")
	check(near(_power(sword), 177.625, 0.1), "Phàm +5: công %.3f" % _power(sword))
	check(near(player.attack_power(), _power(sword), 0.001), "người đang cầm nó đánh mạnh lên ngay")
	GameState.give_item(&"mat_cuong_hoa_thach_trung", 9)
	GameState.add_linh_thach(9999)
	check(not GameState.enhance(sword.uid) and sword.enhance == 5, "Phàm phẩm không lên quá +5")
	var plate := GameState.inventory.first(&"arm_tu_tu_than")
	check(not GameState.enhance(plate.uid) and not GameState.grade_up(plate.uid), "giáp không cường hóa, không thăng phẩm")


func _check_grade_up() -> void:
	print("Thăng Linh phẩm")
	_start()
	var sword := GameState.equipped(&"weapon_1")
	GameState.give_item(&"mat_tinh_thiet", 3)
	GameState.give_item(&"mat_yeu_dan_ha", 1)
	GameState.add_linh_thach(1000)
	sword.enhance = 4
	check(not GameState.grade_up(sword.uid) and sword.grade == 0, "mới +4 thì chưa thăng được")
	sword.enhance = 5
	check(GameState.grade_up(sword.uid) and sword.grade == 1 and sword.enhance == 5, "+5 thì được, và giữ nguyên +5")
	check(not GameState.has_item(&"mat_tinh_thiet") and not GameState.has_item(&"mat_yeu_dan_ha") and GameState.linh_thach == 0, "tốn 3 Tinh Thiết, 1 Yêu Đan hạ phẩm, 1.000 Linh Thạch")
	var letters := StatScaling.weapon_scaling(sword.data() as WeaponData, sword.grade)
	check(letters == {&"than_phap": &"C", &"luc_dao": &"D"}, "bậc ăn theo lên một nấc: %s" % ItemText.scaling(letters))
	check(near(_power(sword), 261.625, 0.1), "Linh +5: công %.3f" % _power(sword))
	GameState.give_item(&"mat_cuong_hoa_thach_trung", 1)
	GameState.add_linh_thach(2100)
	check(GameState.enhance(sword.uid) and sword.enhance == 6, "lên Linh rồi thì cường hóa tiếp được, tốn đá trung phẩm")
	sword.grade = 4
	sword.enhance = 15
	check(CraftCost.grade_up(sword, GameState.BALANCE) == null and not GameState.grade_up(sword.uid), "Tiên phẩm chỉ lên theo truyện")


func _check_forge_recipe() -> void:
	print("Rèn theo công thức")
	_start()
	GameState.give_item(&"mat_hac_thiet", 4)
	GameState.add_linh_thach(100)
	check(not GameState.craft(&"rcp_cuong_hoa_thach_ha") and GameState.count_of(&"mat_hac_thiet") == 4, "chưa chiêu mộ Thiết Tý thì chưa rèn được đá")
	GameState.set_flag(&"f_hd_thiet_ty")
	check(GameState.craft(&"rcp_cuong_hoa_thach_ha", 2) and GameState.count_of(&"mat_cuong_hoa_thach_ha") == 2, "có cờ rồi: 4 Hắc Thiết thành 2 đá")
	check(not GameState.has_item(&"mat_hac_thiet") and GameState.linh_thach == 0, "tốn đủ")


# --- Đan Phòng ---


## Chưa công thức nào dùng trang bị làm nguyên liệu, nên bài này tự đặt ra một công thức như vậy.
func _check_worn_input() -> void:
	print("Nguyên liệu là món đang mặc")
	_start()
	var recipe := RecipeData.new()
	recipe.id = &"rcp_thu_do_dang_mac"
	recipe.inputs = {&"wpn_thanh_phong_kiem": 1}
	recipe.linh_thach = 10
	GameState.add_linh_thach(100)
	var cost := CraftCost.of(recipe)
	var worn := GameState.equipped(&"weapon_1")
	check(not GameState.can_afford(cost) and not GameState._pay(cost), "chỉ có thanh đang cầm thì chưa đủ")
	check(GameState.linh_thach == 100 and GameState.equipped(&"weapon_1") == worn, "không mất Linh Thạch, kiếm vẫn cầm")
	check(ListMenu.lacking(cost).contains("Thanh Phong Kiếm ×1"), "màn chế tạo ghi còn thiếu: %s" % ListMenu.lacking(cost))
	GameState.give_item(&"wpn_thanh_phong_kiem", 2)
	check(ListMenu.affordable_times(cost) == 2, "thêm hai thanh trong túi: làm được %d lần" % ListMenu.affordable_times(cost))
	check(GameState._pay(cost) and GameState.count_of(&"wpn_thanh_phong_kiem") == 2 and GameState.linh_thach == 90, "mất đúng một thanh trong túi và 10 Linh Thạch")
	check(GameState.equipped(&"weapon_1") == worn, "thanh đang cầm không bị lấy")


func _check_alchemy() -> void:
	print("Luyện đan ba chất lượng")
	_start()
	GameState.give_item(&"mat_linh_chi", 2 + 4 * 2 + 6)
	for quality: int in 3:
		check(GameState.craft(StringName("rcp_hoi_xuan_dan_%d" % quality), 2 if quality == 1 else 1), "luyện %s" % ItemText.QUALITIES[quality])
	var counts: Array[int] = []
	for quality: int in 3:
		counts.append(_stack(&"con_hoi_xuan_dan", quality).count)
	check(counts == [1, 2, 1] and not GameState.has_item(&"mat_linh_chi"), "ra 1 hạ, 2 trung, 1 thượng, tốn 2, 4, 6 Linh Chi mỗi viên")
	check(not GameState.craft(&"rcp_hoi_xuan_dan_0") and GameState.count_of(&"con_hoi_xuan_dan") == 4, "hết Linh Chi thì thôi")
	GameState.give_item(&"mat_huyet_sam", 2)
	GameState.give_item(&"mat_tay_tuy_thao", 1)
	GameState.add_linh_thach(500)
	check(GameState.craft(&"rcp_tay_tuy_dan_0") and GameState.has_item(RestMenu.RESPEC_ITEM), "Tẩy Tủy Đan luyện được một viên")
	for id: StringName in Database.ids("rcp_"):
		var recipe := Database.get_data(id) as RecipeData
		if recipe.quality > 0:
			var base := Database.get_data(StringName(String(id).left(-1) + "0")) as RecipeData
			for material: StringName in base.inputs:
				if recipe.inputs[material] != base.inputs[material] * (recipe.quality + 1):
					check(false, "%s: %s phải gấp %d lần hạ phẩm" % [id, material, recipe.quality + 1])
	# Món làm ra là phép đã học thì không được mất nguyên liệu
	var odd := Database.get_data(&"rcp_hoi_xuan_dan_0") as RecipeData
	odd.output = &"spl_phi_tieu_phu"
	GameState.give_item(&"mat_linh_chi", 4)
	check(not GameState.craft(odd.id, 2) and GameState.count_of(&"mat_linh_chi") == 4, "phép thì mỗi lần một bản, đòi 2 thì thôi")
	check(GameState.craft(odd.id) and not GameState.craft(odd.id) and GameState.count_of(&"mat_linh_chi") == 2, "đã học rồi thì không làm nữa, nguyên liệu còn nguyên")
	odd.output = &"con_hoi_xuan_dan"
	check(Database.ids("rcp_").size() == 19, "19 công thức, mức trung gấp đôi, mức thượng gấp ba nguyên liệu")


func _check_pill_quality() -> void:
	print("Uống đan: phẩm cao mạnh hơn, không lâu hơn")
	for quality: int in 3:
		_start()
		await reset_player(SPOT)
		GameState.give_item(&"con_hoi_xuan_dan", 1, {"grade": quality})
		player.health.current = 100.0
		player.skills.use(Database.get_data(&"con_hoi_xuan_dan") as ItemData)
		await game_time(5.0)
		var half := (player.health.current - 100.0) / player.health.max_health
		await game_time(5.5)
		var healed := (player.health.current - 100.0) / player.health.max_health
		var wanted: float = 0.2 * [1.0, 1.5, 2.0][quality]
		check(near(healed, wanted, 0.005) and near(half, wanted / 2.0, 0.01), "%s: hồi %.1f%% trong 10 giây, nửa chừng %.1f%%" % [ItemText.QUALITIES[quality], healed * 100.0, half * 100.0])
	_start()
	GameState.give_item(&"con_kim_cuong_dan", 1, {"grade": 2})
	GameState.give_item(&"con_kim_cuong_dan", 1, {"grade": 0})
	var pill := Database.get_data(&"con_kim_cuong_dan") as ItemData
	player.skills.use(pill)
	check(near(player.stats.value(&"damage_taken_mult"), 0.9, 0.001) and _stack(&"con_kim_cuong_dan", 2) != null, "vòng chọn uống viên phẩm thấp trước: nhận %.0f%% sát thương" % (player.stats.value(&"damage_taken_mult") * 100.0))
	player.skills.use(pill, _stack(&"con_kim_cuong_dan", 2).uid)
	check(near(player.stats.value(&"damage_taken_mult"), 0.8, 0.001), "uống tiếp viên thượng phẩm: thay chỗ, không cộng dồn, còn %.0f%%" % (player.stats.value(&"damage_taken_mult") * 100.0))
	player.effects.clear()


# --- Cửa hàng ---


func _check_buying() -> void:
	print("Mua ở vnd_cho_trai")
	_start()
	var vendor := Database.get_data(&"vnd_cho_trai") as VendorData
	GameState.add_linh_thach(20000)
	check(GameState.buy(vendor.id, &"con_hoi_xuan_dan", 2) and GameState.linh_thach == 19400, "2 Hồi Xuân Đan: 600 Linh Thạch")
	check(GameState.stock_left(vendor, &"con_hoi_xuan_dan") == 3, "còn 3 viên")
	check(not GameState.buy(vendor.id, &"con_hoi_xuan_dan", 4) and GameState.linh_thach == 19400, "đòi 4 thì không bán")
	check(GameState.buy(vendor.id, &"mat_linh_chi", 30) and GameState.stock_left(vendor, &"mat_linh_chi") == VendorEntry.UNLIMITED, "Linh Chi không giới hạn")
	check(GameState.buy(vendor.id, &"tsm_kim_thiem") and not GameState.buy(vendor.id, &"tsm_kim_thiem"), "Kim Thiềm Bội chỉ có một")
	GameState.give_item(&"spl_phi_tieu_phu")
	var before := GameState.linh_thach
	check(not GameState.buy(vendor.id, &"spl_phi_tieu_phu") and GameState.linh_thach == before, "Phi Tiêu Phù đã học thì không mua lại, không mất tiền")
	check(not GameState.buy(vendor.id, &"wpn_khai_son_dao"), "món không có trong hàng thì không mua được")
	GameState.rest_at(&"")
	check(GameState.stock_left(vendor, &"con_hoi_xuan_dan") == 5 and GameState.stock_left(vendor, &"tsm_kim_thiem") == 0, "nghỉ Linh Đài: đan đầy lại 5 viên, Kim Thiềm Bội vẫn hết")
	GameState.spend_linh_thach(GameState.linh_thach - 299)
	check(not GameState.buy(vendor.id, &"con_hoi_xuan_dan") and GameState.linh_thach == 299 and GameState.stock_left(vendor, &"con_hoi_xuan_dan") == 5, "thiếu 1 Linh Thạch: không mua được, hàng còn nguyên")


func _check_selling() -> void:
	print("Bán lại: một phần tư giá")
	_start()
	GameState.give_item(&"con_hoi_xuan_dan", 3)
	var pills := GameState.inventory.first(&"con_hoi_xuan_dan")
	check(GameState.sell(pills.uid) and GameState.linh_thach == 75, "Hồi Xuân Đan giá 300 bán được %d" % GameState.linh_thach)
	check(GameState.sell(pills.uid, 2) and GameState.linh_thach == 225 and not GameState.has_item(&"con_hoi_xuan_dan"), "bán cả chồng còn lại")
	var worn := GameState.equipped(&"weapon_1")
	check(not GameState.can_sell(worn.uid) and not GameState.sell(worn.uid), "kiếm đang mặc thì không bán")
	GameState.give_item(&"wpn_khai_son_dao")
	check(GameState.sell(GameState.inventory.first(&"wpn_khai_son_dao").uid) and GameState.linh_thach == 625, "Khai Sơn Đao giá 1.600 bán được 400")
	GameState.give_item(&"key_tinh_hach_ha_ba")
	GameState.give_item(&"con_tui_linh_thach")
	check(not GameState.can_sell(GameState.inventory.first(&"key_tinh_hach_ha_ba").uid) and not GameState.can_sell(GameState.inventory.first(&"con_tui_linh_thach").uid), "vật phẩm truyện, món không có giá thì không bán được")
	teach(&"spl_phi_tieu_phu")
	check(not GameState.can_sell(GameState.inventory.first(&"spl_phi_tieu_phu").uid), "phép đang lắp thì phải tháo ra trước")
	GameState.give_item(&"art_huyet_anh")
	var art := GameState.inventory.first(&"art_huyet_anh")
	# Bí Kỹ chưa có giá nào trong bảng, nên đặt tạm
	var price := art.data().price
	art.data().price = 400
	var free_to_sell := GameState.can_sell(art.uid)
	GameState.equipped(&"weapon_1").art_id = &"art_huyet_anh"
	check(free_to_sell and not GameState.can_sell(art.uid), "Bí Kỹ đang gắn vào vũ khí cũng vậy")
	art.data().price = price


# --- Rơi đồ ---


func _check_loot_rolls() -> void:
	print("Bảng rơi đồ, tung %d lần với seed cố định" % ROLLS)
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var table := Database.get_data(&"loot_linh_chap_phap") as LootTableData
	var pieces := 0
	var doubles := 0
	var stones := 0
	for i: int in ROLLS:
		var found := table.roll(rng)
		var armor := found.keys().filter(func(id: StringName) -> bool: return id.begins_with("arm_"))
		pieces += armor.size()
		doubles += 1 if armor.size() > 1 else 0
		stones += found.get(&"mat_cuong_hoa_thach_ha", 0)
	check(doubles == 0, "không lần nào rơi 2 món giáp Chấp Pháp")
	check(near(pieces / float(ROLLS), 0.11, 0.01), "rơi giáp %.2f%% số lần, bảng ghi 11%%" % (100.0 * pieces / ROLLS))
	check(near(stones / float(ROLLS), 0.2, 0.012), "rơi đá %.2f%% số lần, bảng ghi 20%%" % (100.0 * stones / ROLLS))
	pieces = 0
	for i: int in ROLLS:
		pieces += table.roll(rng, 1.5).keys().filter(func(id: StringName) -> bool: return id.begins_with("arm_")).size()
	check(near(pieces / float(ROLLS), 0.165, 0.012), "item_drop_mult 1,5: %.2f%%" % (100.0 * pieces / ROLLS))
	table = Database.get_data(&"loot_ha_ba") as LootTableData
	check(table.roll(rng, 3.0) == {&"key_tinh_hach_ha_ba": 1, &"mat_tinh_thiet": 3, &"mat_yeu_dan_ha": 1, &"bok_tuy_phong": 1, &"bok_ngu_kiem_thuat": 1}, "Hà Bá rơi Tinh Hạch, 3 Tinh Thiết, 1 Yêu Đan, 2 cuốn sách; tỉ lệ không vượt quá 1")
	var most := 0
	for i: int in 200:
		most = maxi(most, (Database.get_data(&"loot_gather_mo_sat") as LootTableData).roll(rng)[&"mat_hac_thiet"])
	check(most == 2, "mỏ sắt cho 1 tới 2 Hắc Thiết")


func _check_stones() -> void:
	print("Linh Thạch theo bậc × vai")
	var enemy := EnemyData.new()
	var wrong: Array[String] = []
	for act: int in 6:
		for role: StringName in [&"thuong", &"tinh_anh", &"thu_vuong", &"boss"]:
			enemy.act = act
			enemy.role = role
			var wanted: int = [40, 40, 90, 170, 210, 230][act] * {&"thuong": 1, &"tinh_anh": 5, &"thu_vuong": 15, &"boss": 40}[role]
			if enemy.linh_thach_reward(GameState.BALANCE) != wanted:
				wrong.append("Hồi %d %s" % [act, role])
	check(wrong.is_empty(), "24 mức ×1, ×5, ×15, ×40 khớp bảng thiết kế %s" % str(wrong))
	check((Database.get_data(&"boss_ha_ba") as EnemyData).linh_thach_reward(GameState.BALANCE) == 1600, "Hà Bá: 1.600")


func _check_loot_drop() -> void:
	print("Hạ quái: Linh Thạch vào túi, đồ nằm lại, tới gần thì nhặt")
	_start()
	await park_player(Vector3(-8.0, 0.0, 8.0))
	var enemy := await spawn_enemy(THUY_TAC, SPOT)
	freeze(enemy)
	LootDrop.rng.seed = SEED
	enemy.data.loot_table = &"loot_thuy_tac_tinh_anh"
	_kill(enemy)
	await ticks(40)
	check(GameState.linh_thach == 40, "Thủy tặc cho 40 Linh Thạch")
	var drop := _drop()
	check(drop != null and drop.global_position.distance_to(SPOT) < 1.0 and not GameState.has_item(&"mat_cuong_hoa_thach_ha"), "đồ nằm ở chỗ nó ngã: %s" % [str(drop.items) if drop != null else "không có"])
	await game_time(4.0)
	check(is_instance_valid(drop) and not (drop.get_node("%Story") as Node3D).visible, "đồ thường nằm yên chờ")
	_collected.clear()
	player.global_position = SPOT + Vector3(0.8, 0.0, 0.0)
	await ticks(5)
	check(not is_instance_valid(drop) and GameState.has_item(&"mat_cuong_hoa_thach_ha") and _collected.has(&"mat_cuong_hoa_thach_ha"), "tới gần là vào túi: %s" % str(_collected))
	await clear_enemies()


func _check_story_drop() -> void:
	print("Vật phẩm truyện không lỡ mất được")
	_start()
	await park_player(Vector3(-6.0, 0.0, 6.0))
	var place := Node3D.new()
	arena.add_child(place)
	place.global_position = SPOT
	LootDrop.spill(EnemyBase.LOOT_DROP, {&"key_tinh_hach_ha_ba": 1, &"mat_tinh_thiet": 3}, place)
	await ticks(5)
	var drop := _drop()
	check((drop.get_node("%Story") as Node3D).visible, "có vật phẩm truyện thì sáng hơn")
	await game_time(2.5)
	check(is_instance_valid(drop) and drop.global_position.is_equal_approx(SPOT), "2,5 giây đầu nằm yên")
	check(await wait_until(func() -> bool: return GameState.has_item(&"key_tinh_hach_ha_ba"), 240), "không nhặt thì tự bay về người chơi")
	check(GameState.count_of(&"mat_tinh_thiet") == 3, "cùng với các món rơi chung")
	place.queue_free()


func _check_pickup_list() -> void:
	print("HUD báo đồ vừa nhặt")
	_start()
	var list := arena.get_node("HUD/Status/Side/Pickups") as PickupList
	await game_time(3.5)
	check(list.get_child_count() == 0, "lúc đầu không có dòng nào")
	GameState.give_item(&"mat_linh_chi", 2)
	GameState.give_item(&"mat_linh_chi", 1)
	check(list.get_child_count() == 1 and _line(list, 0) == "Linh Chi ×3", "nhặt hai lần cùng món: một dòng \"%s\"" % _line(list, 0))
	for id: StringName in [&"mat_hac_thiet", &"mat_huyet_sam", &"con_hoi_xuan_dan"]:
		GameState.give_item(id)
	check(list.get_child_count() == 3 and _line(list, 0) == "Hắc Thiết ×1", "bốn món: còn 3 dòng, dòng cũ nhất nhường chỗ")
	await game_time(2.3)
	check(list.get_child_count() == 3 and near((list.get_child(0) as Control).modulate.a, 1.0, 0.01), "2,3 giây sau còn rõ")
	await game_time(1.0)
	check(list.get_child_count() == 0, "rồi tan hết")


# --- Thu thập ---


func _check_gathering() -> void:
	print("Hái: điểm thường mọc lại sau khi nghỉ, điểm hiếm thì không")
	_start()
	var common := await _plant(LINH_CHI, &"gather_thu_01", SPOT)
	var rare := await _plant(HUYET_SAM, &"gather_thu_02", SPOT + Vector3(4.0, 0.0, 0.0))
	for point: GatherPoint in [common, rare]:
		var item := &"mat_linh_chi" if point == common else &"mat_huyet_sam"
		await reset_player(point.global_position + Vector3(0.0, 0.0, 0.9), Vector3.FORWARD)
		await tap(&"interact")
		check(state() == "Gather", "bấm tương tác: người chơi cúi xuống")
		await ticks(17)
		check(not GameState.has_item(item), "0,33 giây: chưa có")
		await ticks(8)
		check(GameState.has_item(item) and not (point.get_node("%Ripe") as Node3D).visible, "0,45 giây: được %d %s, cây biến mất" % [GameState.count_of(item), item])
		check(await wait_state(["Idle"], 20) >= 0, "0,6 giây thì xong")
		var had := GameState.count_of(item)
		await tap(&"interact")
		await ticks(40)
		check(GameState.count_of(item) == had and player.interactor.target == null, "hái rồi thì không hái được nữa")
	GameState.rest_at(&"")
	await ticks(2)
	check((common.get_node("%Ripe") as Node3D).visible and not GameState.is_gathered(common.uid), "nghỉ Linh Đài: Linh Chi mọc lại")
	check(not (rare.get_node("%Ripe") as Node3D).visible and GameState.is_gathered(rare.uid), "Huyết Sâm thì không")
	common.queue_free()
	rare.queue_free()
	await ticks(2)


func _check_gather_cancel() -> void:
	print("Đang hái mà né hoặc trúng đòn thì chưa mất gì")
	_start()
	var point := await _plant(LINH_CHI, &"gather_thu_03", SPOT)
	await reset_player(SPOT + Vector3(0.0, 0.0, 0.9), Vector3.FORWARD)
	await tap(&"interact")
	await ticks(8)
	await tap(&"dodge")
	check(state() == "Dodge", "né được trước 0,4 giây")
	await wait_state(["Idle"])
	await reset_player(SPOT + Vector3(0.0, 0.0, 0.9), Vector3.FORWARD)
	await tap(&"interact")
	await ticks(8)
	player.hurtbox.receive(info())
	await wait_state(["Idle"])
	check(not GameState.is_gathered(point.uid) and not GameState.has_item(&"mat_linh_chi"), "cả hai lần cây còn nguyên")
	point.queue_free()
	await ticks(2)


# --- Vạn Thú Lục ---


func _check_bestiary() -> void:
	print("Vạn Thú Lục: mốc 1, 10, 30")
	_start()
	var heard: Array[int] = []
	var listen := func(_id: StringName, rank: int) -> void: heard.append(rank)
	EventBus.bestiary_advanced.connect(listen)
	check(GameState.bestiary_rank(&"enm_thuy_tac") == 0, "chưa hạ con nào")
	await park_player(Vector3(-8.0, 0.0, 8.0))
	var enemy := await spawn_enemy(THUY_TAC, SPOT)
	freeze(enemy)
	_kill(enemy)
	check(GameState.kills_of(&"enm_thuy_tac") == 1 and GameState.bestiary_rank(&"enm_thuy_tac") == 1, "hạ một Thủy tặc thật: đếm 1, mở mốc 1")
	await clear_enemies()
	var at := {}
	for i: int in range(2, 31):
		EventBus.enemy_killed.emit(&"enm_thuy_tac", &"thuong")
		if i in [9, 10, 29, 30]:
			at[i] = GameState.bestiary_rank(&"enm_thuy_tac")
	check(at == {9: 1, 10: 2, 29: 2, 30: 3} and heard == [1, 2, 3], "con thứ 10 mở mốc 2, con thứ 30 mở mốc 3, mỗi mốc báo một lần")
	EventBus.bestiary_advanced.disconnect(listen)
	var bonus := player.loadout.strike_bonus(&"vat_ly", Loadout.EXECUTION, true, false)
	var base := bonus.damage_against(&"quai", &"enm_linh_chap_phap")
	check(near(bonus.damage_against(&"quai", &"enm_thuy_tac") / base, 1.05, 0.0001), "sát thương lên Thủy tặc × 1,05")
	check(near(base, 1.0, 0.0001) and near(bonus.damage_against(&"quai", &"enm_thuy_tac_tinh_anh"), base, 0.0001), "lên lính Chấp Pháp và cả Thủy tặc tinh anh thì không đổi")
	var with_page := await _measure_hit()
	GameState.bestiary.clear()
	var without := await _measure_hit()
	check(near(with_page / without, 1.05, 0.001), "chém thật: %.2f so với %.2f, gấp %.3f" % [with_page, without, with_page / without])
	GameState.add_kills(&"enm_bu_nhin", 5)
	check(not GameState.bestiary.has(&"enm_bu_nhin"), "bù nhìn không có trang")


## Một nhát chém vào Thủy tặc mất bao nhiêu máu.
func _measure_hit() -> float:
	await reset_player(SPOT + Vector3(0.0, 0.0, 1.4), Vector3.FORWARD)
	var enemy := await spawn_enemy(THUY_TAC, SPOT)
	freeze(enemy)
	var before := enemy.health.current
	await tap(&"attack")
	await wait_until(func() -> bool: return enemy.health.current < before, 60)
	var lost := before - enemy.health.current
	await wait_state(["Idle"])
	await clear_enemies()
	return lost


# --- Hồ lô ---


func _check_additives() -> void:
	print("Dược dẫn: ngụm đầu sau mỗi lần nghỉ")
	_start()
	await reset_player(SPOT)
	check(not GameState.set_additive(0, &"add_cuong_luc"), "chưa có thì không pha được")
	GameState.give_item(&"add_cuong_luc")
	GameState.give_item(&"add_ho_the")
	check(not GameState.set_additive(0, &"con_hoi_xuan_dan") and not GameState.set_additive(2, &"add_ho_the"), "đan không phải dược dẫn, và chỉ có 2 ô")
	check(GameState.set_additive(0, &"add_cuong_luc") and GameState.set_additive(1, &"add_ho_the"), "pha cả hai")
	GameState.set_additive(0, &"add_ho_the")
	check(GameState.additives == [&"add_ho_the", &"add_cuong_luc"], "chọn món đang ở ô kia: hai ô đổi chỗ")
	check(not GameState.can_sell(GameState.inventory.first(&"add_ho_the").uid), "đang pha thì không bán được")
	GameState.rest_at(&"")
	await _drink()
	check(near(player.stats.value(&"damage_mult"), 1.1, 0.001) and near(player.stats.value(&"damage_taken_mult"), 0.9, 0.001), "ngụm đầu: gây %.0f%%, nhận %.0f%% sát thương" % [player.stats.value(&"damage_mult") * 100.0, player.stats.value(&"damage_taken_mult") * 100.0])
	check(GameState.has_item(&"add_cuong_luc") and GameState.has_item(&"add_ho_the"), "dược dẫn không mất đi")
	player.effects.clear()
	await _drink()
	check(near(player.stats.value(&"damage_mult"), 1.0, 0.001), "ngụm hai: không có gì")
	GameState.rest_at(&"")
	await _drink()
	check(near(player.stats.value(&"damage_mult"), 1.1, 0.001), "nghỉ lại thì có lại")
	await game_time(30.0)
	check(near(player.stats.value(&"damage_mult"), 1.0, 0.001), "30 giây thì hết")
	GameState.remove_item(&"add_cuong_luc")
	check(GameState.additives == [&"add_ho_the", &""], "mất dược dẫn thì ô của nó trống")


func _check_flask_upgrades() -> void:
	print("Linh Quả Tử, Linh Lộ")
	_start()
	check(not GameState.upgrade_flask(&"key_linh_qua_tu"), "chưa có Linh Quả Tử")
	GameState.give_item(&"key_linh_qua_tu", 9)
	GameState.give_item(&"key_linh_lo", 9)
	GameState.use_flask()
	check(GameState.upgrade_flask(&"key_linh_qua_tu") and GameState.flask_max == 4 and GameState.flask_charges == 4, "thêm một lượt và rót đầy: %d" % GameState.flask_max)
	for i: int in 8:
		GameState.upgrade_flask(&"key_linh_qua_tu")
	check(GameState.flask_max == 10 and GameState.count_of(&"key_linh_qua_tu") == 2, "tối đa 10 lượt, hai quả thừa còn nguyên")
	check(GameState.upgrade_flask(&"key_linh_lo") and near(GameState.flask_heal(), 0.4, 0.0001), "một Linh Lộ: mỗi lượt hồi 40%")
	for i: int in 8:
		GameState.upgrade_flask(&"key_linh_lo")
	check(near(GameState.flask_heal(), 0.6, 0.0001) and GameState.count_of(&"key_linh_lo") == 4, "tối đa 60%, bốn giọt thừa còn nguyên")


# --- Hàm phụ ---


func _start() -> void:
	GameState.start_new(&"org_kiem_khach", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")


func _power(weapon: ItemInstance) -> float:
	return player.loadout.power_of(weapon.data() as WeaponData, weapon)


func _stack(id: StringName, grade: int) -> ItemInstance:
	for item: ItemInstance in GameState.inventory.items:
		if item.data_id == id and item.grade == grade:
			return item
	return null


func _kill(enemy: EnemyBase) -> void:
	var blow := info(100000.0, Vector3.RIGHT, 0.0)
	enemy.health.apply_damage(blow)
	enemy.machine.transition_to(&"Dead", {"info": blow})


func _drop() -> LootDrop:
	for node: Node in arena.find_children("*", "Node3D", true, false):
		if node is LootDrop and not node.is_queued_for_deletion():
			return node as LootDrop
	return null


func _line(list: PickupList, index: int) -> String:
	return (list.get_child(index) as PickupList.Line).label.text


func _plant(scene: PackedScene, uid: StringName, at: Vector3) -> GatherPoint:
	var point := scene.instantiate() as GatherPoint
	point.uid = uid
	point.position = at
	arena.add_child(point)
	await ticks(3)
	return point


## Uống một ngụm hồ lô tới hết động tác.
func _drink() -> void:
	player.health.current = 100.0
	await tap(&"flask")
	await ticks(3)
	await wait_state(["Idle"])
