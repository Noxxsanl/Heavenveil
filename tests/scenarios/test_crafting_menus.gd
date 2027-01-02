extends "kit.gd"
## Các màn Lò Rèn, Đan Phòng, cửa hàng, hồ lô, Vạn Thú Lục trong cảnh Hà Bá, đi bằng tay cầm (S10-01 đến S10-07;
## docs/dac-ta/trang-bi-va-che-tao.md, mục 7 đến 12). Bố cục thì test_gear_layout đo. Chạy thêm --fixed-fps 60.

## Chỗ người chơi đứng khi vào cảnh.
const START := Vector3(0.0, 0.0, 34.0)

var _pause: PauseMenu
var _rest: RestMenu
var _forge: ForgeMenu
var _alchemy: AlchemyMenu
var _shop: ShopMenu


func scene_path() -> String:
	return "res://levels/test/test_boss_ha_ba.tscn"


func run() -> void:
	# Không đặt cỡ cửa sổ thì chuột chỉ sai chỗ
	root.size = Vector2i(1920, 1080)
	_pause = arena.get_node("PauseMenu")
	_rest = arena.get_node("RestMenu")
	_forge = arena.get_node("CraftingMenus/ForgeMenu")
	_alchemy = arena.get_node("CraftingMenus/AlchemyMenu")
	_shop = arena.get_node("CraftingMenus/ShopMenu")
	await _check_forge()
	await _check_forge_recipe()
	await _check_alchemy()
	await _check_buying()
	await _check_selling()
	await _check_flask()
	await _check_bestiary()
	await _check_mouse()
	await _check_scene()


func _check_forge() -> void:
	print("Lò Rèn")
	_start()
	GameState.give_item(&"wpn_khai_son_dao")
	await _use_station("LoRen")
	check(_forge.visible and get_tree().paused and _title(_forge) == "Lò Rèn", "bấm tương tác: mở màn %s, game dừng" % _title(_forge))
	var rows := _forge.get_node("%Rows")
	check(rows.get_child_count() == 2 and _focus() == rows.get_child(0), "hai vũ khí, đứng ở dòng đầu")
	await _pick(rows, "Thanh Phong Kiếm")
	var changes := _text(_forge, "%Changes")
	check(changes.contains("126,9 → 137 ↑"), "xem trước: %s" % changes.replace("\n", " "))
	check(_text(_forge, "%Costs").contains("! 0 / 1"), "nguyên liệu ghi có / cần, thiếu thì có dấu !")
	check(_focus() == _action(_forge) and _action(_forge).text == "Cường hóa lên +1", "A: sang nút %s" % _action(_forge).text)
	await _pad(JOY_BUTTON_A)
	check(_message(_forge).begins_with("Còn thiếu") and _message(_forge).contains("×1") and GameState.equipped(&"weapon_1").enhance == 0, "thiếu: %s" % _message(_forge))
	GameState.give_item(&"mat_cuong_hoa_thach_ha", 11)
	GameState.give_item(&"mat_tinh_thiet", 3)
	GameState.give_item(&"mat_yeu_dan_ha")
	GameState.add_linh_thach(4500)
	for i: int in 4:
		await _pad(JOY_BUTTON_A)
	check(GameState.equipped(&"weapon_1").enhance == 4 and _focus() == _action(_forge), "A bốn lần: +4, con trỏ ở nguyên nút")
	check(_message(_forge).contains("+4") and _notes(rows).contains("Thanh Phong Kiếm +4"), "danh sách ghi lại: %s" % _notes(rows))
	await _pad(JOY_BUTTON_A)
	check(GameState.equipped(&"weapon_1").enhance == 5 and _label_texts(_focus()).has("Thanh Phong Kiếm +5"), "lên +5, việc kế là thăng phẩm: con trỏ về danh sách, bấm liền tay không lỡ thăng")
	await _pad(JOY_BUTTON_A)
	changes = _text(_forge, "%Changes")
	check(_action(_forge).text == "Thăng Linh phẩm" and changes.contains("177,6 → 261,6") and changes.contains("D → C") and changes.contains("E → D"), "xem trước thăng phẩm: %s" % changes.replace("\n", " "))
	await _pad(JOY_BUTTON_A)
	check(GameState.equipped(&"weapon_1").grade == 1 and GameState.linh_thach == 0 and _message(_forge).contains("Linh phẩm"), "thăng xong: %s" % _message(_forge))
	await _pad(JOY_BUTTON_B)
	check(not _forge.visible and not get_tree().paused, "B: đóng, chơi tiếp")
	# Đang ở cột phải thì B chỉ lùi một bước
	await _use_station("LoRen")
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_B)
	check(_forge.visible and _focus() == rows.get_child(0), "B ở cột phải: chỉ lùi về danh sách")
	await _pad(JOY_BUTTON_B)
	check(not _forge.visible, "B nữa mới đóng")


func _check_forge_recipe() -> void:
	print("Rèn đá cường hóa khi đã có Thiết Tý")
	_start()
	GameState.set_flag(&"f_hd_thiet_ty")
	GameState.give_item(&"mat_hac_thiet", 6)
	GameState.add_linh_thach(1000)
	await _use_station("LoRen")
	await _pick(_forge.get_node("%Rows"), "Cường Hóa Thạch hạ phẩm")
	await _pad(JOY_BUTTON_DPAD_LEFT)
	check(_text(_forge, "%Costs").contains("6 / 6"), "lùi từ 1 thì vòng về số nhiều nhất làm được: %s" % _text(_forge, "%Costs").replace("\n", " "))
	await _pad(JOY_BUTTON_DPAD_DOWN)
	check(_focus() == _action(_forge), "xuống nút Rèn")
	await _pad(JOY_BUTTON_A)
	check(GameState.count_of(&"mat_cuong_hoa_thach_ha") == 3 and GameState.linh_thach == 850, _message(_forge))
	await _close(_forge)


func _check_alchemy() -> void:
	print("Đan Phòng")
	_start()
	GameState.give_item(&"mat_linh_chi", 13)
	await _use_station("DanPhong")
	check(_alchemy.visible and _title(_alchemy) == "Đan Phòng", "mở màn %s" % _title(_alchemy))
	var rows := _alchemy.get_node("%Rows")
	check(rows.get_child_count() == 8, "6 đan, 2 dược dẫn, mỗi món một dòng: %d" % rows.get_child_count())
	await _pick(rows, "Hồi Xuân Đan")
	check(_text(_alchemy, "%Details").contains("20%") and _text(_alchemy, "%Costs").contains("13 / 2"), "hạ phẩm: hồi 20%, cần 2 Linh Chi")
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_text(_alchemy, "%Details").contains("Trung phẩm") and _text(_alchemy, "%Details").contains("30%") and _text(_alchemy, "%Costs").contains("13 / 4"), "→: trung phẩm, hồi 30%, cần 4")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_text(_alchemy, "%Costs").contains("13 / 12"), "số lượng 3: cần 12")
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_text(_alchemy, "%Costs").contains("13 / 4"), "quá số làm được thì vòng lại 1")
	await _pad(JOY_BUTTON_DPAD_LEFT)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	var made := GameState.inventory.first(&"con_hoi_xuan_dan")
	check(made != null and made.count == 3 and made.grade == 1 and GameState.count_of(&"mat_linh_chi") == 1, _message(_alchemy))
	await _pad(JOY_BUTTON_A)
	check(_message(_alchemy).begins_with("Còn thiếu: Linh Chi ×3"), "bấm nữa: %s" % _message(_alchemy))
	await _close(_alchemy)


func _check_buying() -> void:
	print("Mua")
	_start()
	GameState.add_linh_thach(2000)
	await _use_station("SapHang")
	check(_shop.visible and _tab() == "Mua", "mở ở tab %s: %s" % [_tab(), _title(_shop)])
	var rows := _shop.get_node("%Rows")
	check(rows.get_child_count() == 15, "%d món hàng" % rows.get_child_count())
	await _pick(rows, "Hồi Xuân Đan")
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_text(_shop, "%Costs").contains("2.000 / 600") and _text(_shop, "%Changes").contains("5"), "2 viên: tổng giá %s; %s" % [_text(_shop, "%Costs").replace("\n", " "), _text(_shop, "%Changes").replace("\n", " ")])
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(GameState.count_of(&"con_hoi_xuan_dan") == 2 and GameState.linh_thach == 1400, _message(_shop))
	check((_shop.get_node("%Stones") as Label).text.contains("1.400"), "số Linh Thạch trên màn đổi theo")
	await _pad(JOY_BUTTON_B)
	await _pick(rows, "Kim Thiềm Bội")
	await _pad(JOY_BUTTON_A)
	check(_message(_shop) == "Còn thiếu: 1.100 Linh Thạch" and not GameState.has_item(&"tsm_kim_thiem"), "không đủ tiền: %s" % _message(_shop))
	GameState.add_linh_thach(1100)
	await _pad(JOY_BUTTON_A)
	check(GameState.has_item(&"tsm_kim_thiem") and GameState.linh_thach == 0 and rows.is_ancestor_of(_focus()), "đủ thì mua được; hết hàng nên con trỏ về danh sách")
	await _pad(JOY_BUTTON_A)
	check(_message(_shop) == "Đã bán hết.", "bấm vào món đã hết: %s" % _message(_shop))
	await _close(_shop)


func _check_selling() -> void:
	print("Bán")
	_start()
	GameState.give_item(&"con_hoi_xuan_dan", 5)
	GameState.give_item(&"wpn_khai_son_dao", 1, {"enhance": 2})
	GameState.give_item(&"wpn_kiem_ngan")
	await _use_station("SapHang")
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	check(_tab() == "Mua", "vừa mở mà RB (cũng là nút tương tác) bấm đúp thì chưa sang tab")
	await _frames(20)
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	var rows := _shop.get_node("%Rows")
	check(_tab() == "Bán" and rows.get_child_count() == 3, "RB: tab Bán, chỉ có %d món không mặc" % rows.get_child_count())
	await _pick(rows, "Hồi Xuân Đan ×5")
	await _pad(JOY_BUTTON_DPAD_LEFT)
	check(_text(_shop, "%Changes").contains("375 Linh Thạch"), "bán cả 5: được 375")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	check(GameState.linh_thach == 375 and not GameState.has_item(&"con_hoi_xuan_dan") and _message(_shop).contains("375"), _message(_shop))
	check(rows.is_ancestor_of(_focus()), "món đó hết rồi thì con trỏ về danh sách, không bán lan sang món kế")
	await _pick(rows, "Khai Sơn Đao +2")
	await _pad(JOY_BUTTON_A)
	check(GameState.has_item(&"wpn_khai_son_dao") and _action(_shop).text == "Bán thật", "đồ đã cường hóa: hỏi lại, \"%s\"" % _message(_shop))
	await _pad(JOY_BUTTON_B)
	check(_action(_shop).text == "Bán", "B: thôi, lần sau hỏi lại từ đầu")
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_A)
	check(GameState.has_item(&"wpn_khai_son_dao"), "vẫn hỏi")
	await _pad(JOY_BUTTON_A)
	check(not GameState.has_item(&"wpn_khai_son_dao") and GameState.linh_thach == 775, "bấm nữa mới bán, được 400")
	await _pick(rows, "Đoản Kiếm")
	await _pad(JOY_BUTTON_A)
	check(not GameState.has_item(&"wpn_kiem_ngan") and GameState.linh_thach == 975, "đồ thường thì bán ngay")
	check((_shop.get_node("%Empty") as Label).visible and _focus() == _shop.get_node("%Back"), "hết món: báo trống, con trỏ ở nút Trở lại")
	await _pad(JOY_BUTTON_LEFT_SHOULDER)
	check(_tab() == "Mua" and rows.get_child_count() == 15, "LB: về lại tab Mua")
	await _close(_shop)
	await _check_rows()


## Danh sách dài hơn khung, dòng dựng lại sau khi bán, món không còn gì để làm.
func _check_rows() -> void:
	print("Danh sách dài, dòng dựng lại")
	_start()
	for id: StringName in Database.ids("wpn_"):
		if id != &"wpn_tay_khong":
			GameState.give_item(id)
	GameState.give_item(&"con_hoi_xuan_dan", 1, {"grade": 1})
	GameState.give_item(&"con_hoi_xuan_dan", 1, {"grade": 2})
	for id: StringName in [&"arm_thiet_giap_dau", &"arm_thiet_giap_than", &"arm_thiet_giap_tay", &"arm_ngu_phu_than", &"arm_ngu_phu_dau", &"spl_phi_tieu_phu"]:
		GameState.give_item(id)
	await _use_station("SapHang")
	var rows := _shop.get_node("%Rows")
	check(_notes(rows).contains("Phi Tiêu Phù | Đã học"), "phép đã học: ghi \"Đã học\", không ghi \"Hết\"")
	await _frames(20)
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	check(_notes(rows).contains("Trung phẩm · ") and _notes(rows).contains("Thượng phẩm · "), "hai chồng đan cùng tên: ghi chất lượng")
	var scroll := _shop.get_node("%Rows").get_parent() as ScrollContainer
	var at := rows.get_child_count() - 3
	var sold := _title_of(rows, at)
	(rows.get_child(at) as Control).grab_focus()
	await _frames(3)
	check(scroll.scroll_vertical > 0, "%d dòng, dài hơn khung" % rows.get_child_count())
	await _pad(JOY_BUTTON_A)
	if _focus() is ChoiceButton:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	await _pad(JOY_BUTTON_A)
	if _action(_shop).text == "Bán thật":
		await _pad(JOY_BUTTON_A)
	await _frames(3)
	var row := _focus()
	check(_message(_shop).contains(sold) and rows.is_ancestor_of(row) and row.get_index() == at, "%s con trỏ ở dòng thế chỗ" % _message(_shop))
	check(scroll.get_global_rect().grow(1.0).encloses(row.get_global_rect()), "và dòng đó nằm trong khung nhìn")
	var other := rows.get_child(at - 1) as Control
	move_mouse(other.get_global_rect().get_center())
	await _frames(2)
	check(_focus() == other, "dòng dựng lại vẫn chọn theo chuột, có tiếng")
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	check(_shop._working and _action(_shop).is_visible_in_tree() and not rows.is_ancestor_of(_focus()), "sang cột phải bằng D-pad: tính là đang làm")
	await _pad(JOY_BUTTON_B)
	check(_shop.visible and rows.is_ancestor_of(_focus()), "nên B chỉ lùi về danh sách")
	await _close(_shop)
	# Đang làm dở mà bấm chuột vào món đã học
	await _use_station("SapHang")
	await _pick(rows, "Linh Chi")
	for shown: ItemRow in rows.get_children():
		if _label_texts(shown).has("Phi Tiêu Phù"):
			scroll.ensure_control_visible(shown)
			await _frames(3)
			await _click(shown)
	check(_message(_shop) == "Đã học rồi." and not _shop._working and rows.is_ancestor_of(_focus()), "bấm vào món đã học khi đang ở cột phải: %s con trỏ về danh sách" % _message(_shop))
	# Giữ → thì số lượng tự chạy, tới số nhiều nhất thì dừng
	GameState.add_linh_thach(20000)
	await _pick(rows, "Linh Chi")
	Input.action_press(&"ui_right")
	await _frames(120)
	check(_shop._count > 25, "giữ → hai giây: mua một lượt %d" % _shop._count)
	await _frames(300)
	Input.action_release(&"ui_right")
	check(_shop._count == GameState.BALANCE.craft_batch_max, "giữ nữa thì dừng ở %d, không vòng lại 1" % _shop._count)
	await _close(_shop)


func _check_flask() -> void:
	print("Hồ lô ở Linh Đài")
	_start()
	GameState.give_item(&"key_linh_qua_tu")
	GameState.give_item(&"add_cuong_luc")
	player.start_rest("Thử")
	await ticks(5)
	(_rest.get_node("%FlaskButton") as Control).grab_focus()
	await _pad(JOY_BUTTON_A)
	var flask := _rest.get_node("%FlaskMenu") as FlaskMenu
	var rows := flask.get_node("%Rows")
	check(flask.visible and rows.get_child_count() == 4, "Linh Quả Tử, Linh Lộ, hai ô dược dẫn")
	await _pick(rows, "Linh Quả Tử")
	check(_text(flask, "%Changes").contains("3 → 4 ↑"), "xem trước: %s" % _text(flask, "%Changes").replace("\n", " "))
	await _pad(JOY_BUTTON_A)
	check(GameState.flask_max == 4 and _message(flask).contains("4 lượt"), _message(flask))
	await _pick(rows, "Linh Lộ")
	check(_message(flask) == "Chưa có Linh Lộ." and rows.is_ancestor_of(_focus()), "không có Linh Lộ: %s" % _message(flask))
	await _pick(rows, "Dược dẫn 1")
	await _pad(JOY_BUTTON_A)
	check(GameState.additives[0] == &"add_cuong_luc" and _notes(rows).contains("Cường Lực Dẫn"), "chọn xong là pha: %s" % GameState.additives[0])
	check(_focus() is ChoiceButton, "con trỏ ở nguyên chỗ chọn")
	await _pad(JOY_BUTTON_A)
	check(GameState.additives[0] == &"", "bấm nữa: tháo ra")
	await _pad(JOY_BUTTON_A)
	await _pad(JOY_BUTTON_B)
	GameState.give_item(&"add_ho_the")
	await _pick(rows, "Dược dẫn 2")
	await _pad(JOY_BUTTON_A)
	check(GameState.additives == ([&"add_cuong_luc", &"add_ho_the"] as Array[StringName]), "ô 2 pha món còn lại, không lấy mất của ô 1: %s" % [GameState.additives])
	await _pad(JOY_BUTTON_B)
	await _pad(JOY_BUTTON_B)
	check(not flask.visible and _rest.visible and _focus() == _rest.get_node("%FlaskButton"), "B hai lần: về menu Linh Đài, đúng nút")
	player.end_rest()
	await wait_state(["Idle"], 100)
	check(not _rest.visible, "đứng dậy được")


func _check_bestiary() -> void:
	print("Vạn Thú Lục")
	_start()
	GameState.add_kills(&"enm_linh_chap_phap", 1)
	GameState.add_kills(&"enm_thuy_tac", 12)
	GameState.add_kills(&"boss_ha_ba", 30)
	await _pad(JOY_BUTTON_START)
	(_pause.get_node("%Bestiary") as Control).grab_focus()
	await _pad(JOY_BUTTON_A)
	var book := _pause.get_node("%BestiaryMenu") as BestiaryMenu
	var rows := book.get_node("%Rows")
	check(book.visible and rows.get_child_count() == 15, "mười lăm loài có trang: %d" % rows.get_child_count())
	var pages: Dictionary[String, String] = {}
	for row: ItemRow in rows.get_children():
		row.grab_focus()
		await _frames(2)
		pages[_label_texts(row)[0]] = _text(book, "%Details")
	check(pages.has("???") and pages["???"].contains("Chưa hạ con nào"), "loài chưa gặp: ???")
	check(pages["Lính Chấp Pháp"].contains("Hạ đủ 10 con") and not pages["Lính Chấp Pháp"].contains("Cường Hóa Thạch"), "hạ 1: có tên, lời kể, chưa có đồ rơi")
	check(pages["Thủy tặc"].contains("Hắc Thiết") and pages["Thủy tặc"].contains("khi hạ đủ 30 con"), "hạ 12: thấy đồ rơi, chưa có thưởng")
	check(pages["Hà Bá"].contains("Thổ") and pages["Hà Bá"].contains("+5%") and not pages["Hà Bá"].contains("khi hạ đủ"), "hạ 30: hệ khắc là Thổ, đã có +5%")
	await _pad(JOY_BUTTON_A)
	check(rows.is_ancestor_of(_focus()), "bấm A không đi đâu cả")
	await _pad(JOY_BUTTON_B)
	check(_pause.visible and _focus() == _pause.get_node("%Bestiary"), "B: về Tạm dừng, đúng nút")
	await _pad(JOY_BUTTON_B)
	check(not get_tree().paused, "B: chơi tiếp")
	_pause.open()
	_pause.open_child(book)
	check(_pause._is_pausing(), "đang mở Vạn Thú Lục thì vẫn tính là đang dừng")
	book.close()
	_pause.close()


## Chuột bấm thẳng vào một dòng, kể cả khi danh sách đang khóa.
func _check_mouse() -> void:
	print("Bằng chuột")
	_start()
	GameState.give_item(&"wpn_khai_son_dao")
	await _use_station("LoRen")
	var rows := _forge.get_node("%Rows")
	await _click(rows.get_child(0) as Control)
	check(_focus() == _action(_forge), "bấm dòng đầu: con trỏ sang nút")
	await _click(rows.get_child(1) as Control)
	check(_text(_forge, "%Details").contains(_title_of(rows, 1)), "bấm thẳng dòng khác: xem %s" % _title_of(rows, 1))
	check(_focus() == _action(_forge), "và con trỏ vẫn ở nút")
	await _click(_forge.get_node("%Back") as Control)
	await _click(_forge.get_node("%Back") as Control)
	check(not _forge.visible and not get_tree().paused, "bấm Trở lại hai lần: đóng")
	# Bấm đúp vào nút việc chính: cú thứ hai rơi vào món khác
	_start()
	GameState.give_item(&"wpn_khai_son_dao")
	GameState.give_item(&"wpn_kiem_ngan")
	await _use_station("SapHang")
	await _frames(20)
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	rows = _shop.get_node("%Rows")
	await _click(rows.get_child(0) as Control)
	await _click(_action(_shop))
	await _click(_action(_shop))
	check(GameState.inventory.sorted().filter(func(item: ItemInstance) -> bool: return GameState.can_sell(item.uid)).size() == 1, "bấm đúp nút Bán: chỉ bán một món. %s" % _message(_shop))
	await _click(_action(_shop))
	check(rows.get_child_count() == 0, "bấm lần nữa mới bán món kế")
	await _close(_shop)
	GameState.give_item(&"mat_cuong_hoa_thach_ha", 20)
	GameState.give_item(&"mat_tinh_thiet", 9)
	GameState.give_item(&"mat_yeu_dan_ha", 9)
	GameState.add_linh_thach(90000)
	GameState.inventory.find(GameState.equipped(&"weapon_1").uid).enhance = 4
	await _use_station("LoRen")
	await _click(_forge.get_node("%Rows").get_child(0) as Control)
	await _click(_action(_forge))
	await _click(_action(_forge))
	check(GameState.equipped(&"weapon_1").enhance == 5 and GameState.equipped(&"weapon_1").grade == 0, "bấm đúp nút Cường hóa ở +4: lên +5, không lỡ thăng phẩm")
	await _close(_forge)


## Trạm, điểm hái đặt trong cảnh: đứng tới được, uid không trùng.
func _check_scene() -> void:
	print("Trạm và điểm thu thập trong cảnh Hà Bá")
	_start()
	var seen: Dictionary[StringName, bool] = {}
	var points := arena.get_node("GatherPoints").get_children()
	var map := (arena.get_node("NavigationRegion3D") as NavigationRegion3D).get_navigation_map()
	for place: Node3D in arena.get_node("Stations").get_children() + points:
		var front := place.global_position + Vector3(0.0, 0.0, 1.1)
		var route := NavigationServer3D.map_get_path(map, START, front, true)
		var gap := route[route.size() - 1].distance_to(front) if not route.is_empty() else INF
		check(gap < 0.7, "từ chỗ vào cảnh đi bộ tới được %s, còn cách %.2f m" % [place.name, gap])
	for point: GatherPoint in points:
		check(not seen.has(point.uid), "%s: uid không trùng" % point.uid)
		seen[point.uid] = true
		await reset_player(point.global_position + Vector3(0.0, 0.0, 0.7), Vector3.FORWARD)
		await ticks(4)
		var target := player.interactor.target
		check(target != null and target.owner == point, "đứng cạnh %s thì hái được" % point.name)
		await tap(&"interact")
		await ticks(40)
		check(GameState.is_gathered(point.uid), "và đồ vào túi")
	check(points.size() == 9 and GameState.count_of(&"mat_tay_tuy_thao") == 1 and GameState.count_of(&"mat_huyet_sam") == 3, "đủ một viên Tẩy Tủy Đan: 1 Tẩy Tủy Thảo, 3 Huyết Sâm")


# --- Hàm phụ ---


func _start() -> void:
	GameState.start_new(&"org_kiem_khach", &"key_chia_da_co", GameState.DEFAULT_PALETTE, "")


## Tới trước trạm này rồi bấm tương tác.
func _use_station(station: String) -> void:
	var place := arena.get_node("Stations/" + station) as Station
	await reset_player(place.global_position + Vector3(0.0, 0.0, 1.1), Vector3.FORWARD)
	await ticks(4)
	await tap(&"interact", 3, "pad")
	await _frames(3)


func _close(menu: GameMenu) -> void:
	for i: int in 3:
		if menu.visible:
			await _pad(JOY_BUTTON_B)
	check(not menu.visible and not get_tree().paused, "đóng màn, chơi tiếp")


## Đứng vào dòng có tên này rồi bấm A.
func _pick(rows: Node, title: String) -> void:
	for row: Control in rows.get_children():
		if _label_texts(row).has(title):
			row.grab_focus()
			await _pad(JOY_BUTTON_A)
			return
	check(false, "không có dòng %s: %s" % [title, _notes(rows)])


func _action(menu: ListMenu) -> Button:
	return menu.get_node("%Action") as Button


func _message(menu: ListMenu) -> String:
	return (menu.get_node("%Message") as Label).text


func _title(menu: ListMenu) -> String:
	return (menu.get_node("%Title") as Label).text


func _tab() -> String:
	return (_shop.get_node("%TabName") as Label).text


func _title_of(rows: Node, index: int) -> String:
	return _label_texts(rows.get_child(index))[0]


func _notes(rows: Node) -> String:
	return " | ".join(_label_texts(rows))


func _text(menu: Node, path: String) -> String:
	return "\n".join(_label_texts(menu.get_node(path)))


func _label_texts(node: Node) -> PackedStringArray:
	var texts := PackedStringArray()
	for label: Node in node.find_children("*", "Label", true, false):
		texts.append((label as Label).text)
	return texts


func _focus() -> Control:
	return root.gui_get_focus_owner()


func _pad(button: JoyButton) -> void:
	await process_frame
	press_pad(button)
	await _frames(2)


func _click(control: Control) -> void:
	var at := control.get_global_rect().get_center()
	move_mouse(at)
	await _frames(2)
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = at
		event.global_position = at
		event.pressed = pressed
		Input.parse_input_event(event)
	Input.flush_buffered_events()
	await _frames(2)


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame
