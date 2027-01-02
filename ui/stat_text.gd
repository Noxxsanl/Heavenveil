class_name StatText
## Tên và cách viết chỉ số, độ khó trên giao diện, dùng chung cho màn tạo nhân vật, Tinh Đồ, Cài đặt. Số viết
## theo kiểu Việt Nam: 2.000 và 1,25 (docs/thuat-ngu.md, mục 11). Nơi dùng tự gọi tr() cho các tên ở đây.

const ATTRIBUTES: Dictionary[StringName, String] = {
	&"can_cot": "Căn Cốt", &"than_thuc": "Thần Thức", &"nai_luc": "Nại Lực", &"luc_dao": "Lực Đạo",
	&"than_phap": "Thân Pháp", &"ngo_tinh": "Ngộ Tính", &"tin_niem": "Tín Niệm", &"co_duyen": "Cơ Duyên",
}
## Tác dụng chính của từng thuộc tính (docs/thuat-ngu.md, mục 3).
const EFFECTS: Dictionary[StringName, String] = {
	&"can_cot": "Tăng Khí Huyết; kháng độc, bỏng.",
	&"than_thuc": "Tăng Linh Lực.",
	&"nai_luc": "Tăng Thể Lực và Tải trọng.",
	&"luc_dao": "Tăng công của đại đao, côn, thương.",
	&"than_phap": "Tăng công của kiếm, song đoản; niệm phép nhanh hơn.",
	&"ngo_tinh": "Tăng Đạo Thuật, Dị Thuật; kháng phép.",
	&"tin_niem": "Tăng Phật Ấn, Long Ngôn; kháng ma khí.",
	&"co_duyen": "Rơi nhiều đồ hơn; tăng chảy máu, độc, Ma Công.",
}
const ICONS: Dictionary[StringName, Texture2D] = {
	&"can_cot": preload("res://art/ui/icon_can_cot.png"),
	&"than_thuc": preload("res://art/ui/icon_than_thuc.png"),
	&"nai_luc": preload("res://art/ui/icon_nai_luc.png"),
	&"luc_dao": preload("res://art/ui/icon_luc_dao.png"),
	&"than_phap": preload("res://art/ui/icon_than_phap.png"),
	&"ngo_tinh": preload("res://art/ui/icon_ngo_tinh.png"),
	&"tin_niem": preload("res://art/ui/icon_tin_niem.png"),
	&"co_duyen": preload("res://art/ui/icon_co_duyen.png"),
}
const DERIVED: Dictionary[StringName, String] = {
	&"max_health": "Khí Huyết", &"max_mana": "Linh Lực", &"max_stamina": "Thể Lực",
	&"max_equip_load": "Tải trọng", &"defense": "Phòng ngự",
}
const RESISTS: Dictionary[StringName, String] = {
	&"resist_kim": "Kháng Kim", &"resist_moc": "Kháng Mộc", &"resist_thuy": "Kháng Thủy",
	&"resist_hoa": "Kháng Hỏa", &"resist_tho": "Kháng Thổ", &"resist_huyet": "Kháng Huyết",
}
const STATUS_RESISTS: Dictionary[StringName, String] = {
	&"status_resist_kim": "Kháng phá giáp", &"status_resist_moc": "Kháng trúng độc",
	&"status_resist_thuy": "Kháng hàn băng", &"status_resist_hoa": "Kháng thiêu đốt",
	&"status_resist_tho": "Kháng chấn động", &"status_resist_huyet": "Kháng chảy máu",
}
const STATUS_BUILDS: Dictionary[StringName, String] = {
	&"status_build_kim": "Tích phá giáp", &"status_build_moc": "Tích trúng độc",
	&"status_build_thuy": "Tích hàn băng", &"status_build_hoa": "Tích thiêu đốt",
	&"status_build_tho": "Tích chấn động", &"status_build_huyet": "Tích chảy máu",
}
const MULTIPLIERS: Dictionary[StringName, String] = {
	&"damage_mult": "Sát thương", &"physical_damage_mult": "Sát thương vật lý",
	&"counter_damage_mult": "Phản kích", &"poise_damage_mult": "Thế gây ra",
	&"basic_damage_mult": "Sát thương đòn thường", &"skill_damage_mult": "Sát thương Bí Kỹ, phép",
	&"damage_taken_mult": "Sát thương nhận vào", &"stamina_regen_mult": "Hồi Thể Lực",
	&"dodge_stamina_mult": "Thể Lực mỗi lần né", &"dodge_distance_mult": "Quãng né",
	&"mana_on_hit_mult": "Linh Lực khi đánh trúng", &"art_mana_cost_mult": "Linh Lực của Bí Kỹ",
	&"perfect_window_mult": "Cửa sổ Né Chuẩn", &"charge_time_mult": "Thời gian tụ lực",
	&"cast_speed_mult": "Tốc độ niệm", &"flask_heal_mult": "Hồ lô hồi",
	&"linh_thach_drop_mult": "Linh Thạch rơi", &"item_drop_mult": "Đồ rơi",
}
## Các chỉ số càng thấp càng tốt, để bảng so sánh tô đúng màu.
const LOWER_IS_BETTER: Array[StringName] = [
	&"damage_taken_mult", &"dodge_stamina_mult", &"art_mana_cost_mult", &"charge_time_mult",
]
const ELEMENTS: Dictionary[StringName, String] = {
	&"vat_ly": "Vật lý", &"kim": "Kim", &"moc": "Mộc", &"thuy": "Thủy", &"hoa": "Hỏa", &"tho": "Thổ",
	&"thanh": "Thánh", &"huyet": "Huyết",
}
const DIFFICULTIES: Dictionary[StringName, String] = {
	&"pham_nhan": "Phàm Nhân", &"tu_si": "Tu Sĩ", &"nghich_thien": "Nghịch Thiên",
}
## Chỉ số tăng là xanh, giảm là đỏ, trên nền giấy; bao giờ cũng kèm mũi tên.
const UP_COLOR := Color(0.208, 0.322, 0.227)
const DOWN_COLOR := Color(0.525, 0.188, 0.169)


## Tên của một chỉ số bất kỳ, chưa dịch.
static func title_of(stat: StringName) -> String:
	for names: Dictionary[StringName, String] in [
		ATTRIBUTES, DERIVED, RESISTS, MULTIPLIERS, STATUS_RESISTS, STATUS_BUILDS,
	]:
		if names.has(stat):
			return names[stat]
	return stat


## Tên các độ khó đã dịch, cùng thứ tự với StatNames.DIFFICULTIES, để đưa vào ChoiceButton.
static func difficulty_names() -> Array[String]:
	var result: Array[String] = []
	for id: StringName in StatNames.DIFFICULTIES:
		result.append(TranslationServer.translate(DIFFICULTIES[id]))
	return result


## Độ khó này khác mức chuẩn ở chỗ nào.
static func difficulty_note(id: StringName) -> String:
	var balance := GameState.BALANCE
	var parts: PackedStringArray = []
	if balance.difficulty_enemy_health[id] != 1.0:
		parts.append(TranslationServer.translate("Khí Huyết của địch %d%%") % roundi(balance.difficulty_enemy_health[id] * 100.0))
	if balance.difficulty_enemy_damage[id] != 1.0:
		parts.append(TranslationServer.translate("sát thương địch gây ra %d%%") % roundi(balance.difficulty_enemy_damage[id] * 100.0))
	if balance.difficulty_perfect_window[id] != 1.0:
		parts.append(TranslationServer.translate("cửa sổ Né Chuẩn rộng ×%s") % decimal(balance.difficulty_perfect_window[id]))
	if balance.difficulty_flask_cap[id] < balance.flask_cap:
		parts.append(TranslationServer.translate("hồ lô nhiều nhất %d lượt") % balance.difficulty_flask_cap[id])
	if balance.difficulty_death_loss[id] <= 0.0:
		parts.append(TranslationServer.translate("chết không rơi Linh Thạch"))
	if parts.is_empty():
		return TranslationServer.translate("Mức chuẩn, như game được thiết kế.")
	var text := ", ".join(parts)
	return text[0].to_upper() + text.substr(1) + "."


## Thời gian chơi: 5423 giây → "1 giờ 30 phút".
static func duration(seconds: float) -> String:
	var minutes := floori(seconds / 60.0)
	if minutes < 1:
		return TranslationServer.translate("dưới 1 phút")
	if minutes < 60:
		return TranslationServer.translate("%d phút") % minutes
	return TranslationServer.translate("%d giờ %d phút") % [floori(minutes / 60.0), minutes % 60]


## "2027-01-01T21:15:00" → "01/01/2027 21:15"; không đọc được thì rỗng.
static func date(text: String) -> String:
	var at := Time.get_datetime_dict_from_datetime_string(text, false)
	return "" if at.is_empty() else "%02d/%02d/%d %02d:%02d" % [
			at["day"], at["month"], at["year"], at["hour"], at["minute"]]


## 12760 → "12.760".
static func number(value: int) -> String:
	var digits := str(absi(value))
	var result := ""
	for i: int in digits.length():
		if i > 0 and (digits.length() - i) % 3 == 0:
			result += "."
		result += digits[i]
	return "-" + result if value < 0 else result


## 126,9; số tròn thì không ghi phần lẻ.
static func decimal(value: float) -> String:
	var tenths := roundi(value * 10.0)
	var whole := number(floori(absi(tenths) / 10.0))
	var text := whole if tenths % 10 == 0 else "%s,%d" % [whole, absi(tenths) % 10]
	return "-" + text if tenths < 0 else text


## 0,15 → "15%".
static func percent(value: float) -> String:
	return decimal(value * 100.0) + "%"


## Mô tả của một Thiên Phú, với {value} thay bằng con số thật của nó để chữ không bao giờ lệch với số.
static func talent(data: TalentData) -> String:
	var value := data.hook_value
	var is_percent := true
	if not data.modifiers.is_empty():
		value = absf(data.modifiers[0].value)
		is_percent = data.modifiers[0].kind == StatModifier.Kind.PERCENT
	var text := decimal(value * 100.0) + "%" if is_percent else decimal(value)
	return TranslationServer.translate(data.description).format({"value": text})
