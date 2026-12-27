class_name StatText
## Tên và cách viết chỉ số trên giao diện, dùng chung cho màn tạo nhân vật và Tinh Đồ. Số viết theo kiểu
## Việt Nam: 2.000 và 1,25 (docs/thuat-ngu.md, mục 11). Nơi dùng tự gọi tr() cho các tên ở đây.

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
const MULTIPLIERS: Dictionary[StringName, String] = {
	&"damage_mult": "Sát thương", &"physical_damage_mult": "Sát thương vật lý",
	&"counter_damage_mult": "Phản kích", &"poise_damage_mult": "Thế gây ra",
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
## Chỉ số tăng là xanh, giảm là đỏ, trên nền giấy; bao giờ cũng kèm mũi tên.
const UP_COLOR := Color(0.208, 0.322, 0.227)
const DOWN_COLOR := Color(0.525, 0.188, 0.169)


## Tên của một chỉ số bất kỳ, chưa dịch.
static func title_of(stat: StringName) -> String:
	for names: Dictionary[StringName, String] in [ATTRIBUTES, DERIVED, RESISTS, MULTIPLIERS]:
		if names.has(stat):
			return names[stat]
	return stat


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
