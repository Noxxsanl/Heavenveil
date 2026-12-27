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


## Mô tả của một Thiên Phú, với {value} thay bằng con số thật của nó để chữ không bao giờ lệch với số.
static func talent(data: TalentData) -> String:
	var value := data.hook_value
	var is_percent := true
	if not data.modifiers.is_empty():
		value = absf(data.modifiers[0].value)
		is_percent = data.modifiers[0].kind == StatModifier.Kind.PERCENT
	var text := decimal(value * 100.0) + "%" if is_percent else decimal(value)
	return TranslationServer.translate(data.description).format({"value": text})
