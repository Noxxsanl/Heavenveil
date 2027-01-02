class_name ItemText
## Tên loại, số liệu của vật phẩm viết ra chữ, dùng chung cho HUD, túi đồ, bảng trang bị, Tâm Khiếu và Bí
## Kỹ. Nơi dùng tự gọi tr() cho các tên trong bảng; các hàm ở đây trả về chữ đã dịch.

## Loại trong túi (Inventory.CATEGORIES) → tên tab.
const CATEGORIES: Dictionary[StringName, String] = {
	&"weapon": "Vũ khí", &"armor": "Giáp", &"talisman": "Ngọc bội", &"catalyst": "Pháp khí",
	&"tool": "Pháp bảo", &"skill": "Công pháp", &"consumable": "Tiêu hao",
	&"material": "Nguyên liệu", &"key": "Vật phẩm truyện",
}
const CATEGORY_ICONS: Dictionary[StringName, Texture2D] = {
	&"weapon": preload("res://art/ui/icon_kiem.png"),
	&"armor": preload("res://art/ui/icon_ao.png"),
	&"talisman": preload("res://art/ui/icon_ngoc_boi.png"),
	&"catalyst": preload("res://art/ui/icon_phap_khi.png"),
	&"tool": preload("res://art/ui/icon_ho_tam_kinh.png"),
	&"skill": preload("res://art/ui/icon_ngo_tinh.png"),
	&"consumable": preload("res://art/ui/icon_dan_mau.png"),
	&"material": preload("res://art/ui/icon_nguyen_lieu.png"),
	&"key": preload("res://art/ui/icon_vat_truyen.png"),
}
const SLOTS: Dictionary[StringName, String] = {
	&"weapon_1": "Vũ khí 1", &"weapon_2": "Vũ khí 2", &"catalyst": "Pháp khí", &"head": "Đầu",
	&"body": "Thân", &"arms": "Tay", &"legs": "Chân", &"talisman_1": "Ngọc bội 1",
	&"talisman_2": "Ngọc bội 2", &"talisman_3": "Ngọc bội 3", &"talisman_4": "Ngọc bội 4",
}
const WEAPON_TYPES: Dictionary[StringName, String] = {
	&"kiem": "Kiếm", &"dai_dao": "Đại đao", &"con": "Côn", &"thuong": "Thương", &"song_doan": "Song đoản",
}
const SCHOOLS: Dictionary[StringName, String] = {
	&"dao_thuat": "Đạo Thuật", &"phat_an": "Phật Ấn", &"long_ngon": "Long Ngôn", &"ma_cong": "Ma Công",
	&"di_thuat": "Dị Thuật", &"bach_gia": "Bách Gia",
}
const GRADES: Array[String] = ["Phàm", "Linh", "Huyền", "Địa", "Thiên", "Tiên"]
## Chất lượng của đan, là phẩm của chồng đan đó.
const QUALITIES: Array[String] = ["Hạ phẩm", "Trung phẩm", "Thượng phẩm"]
## Loại sách theo tiền tố của thứ nó dạy.
const BOOK_KINDS: Dictionary[String, String] = {
	"art_": "Võ Phổ", "spl_": "Pháp Quyển", "inn_": "Tâm Quyết",
}
## Kiểu né theo tải trọng (StatScaling.LOAD_KINDS).
const LOADS: Dictionary[StringName, String] = {
	&"nhanh": "Né nhanh", &"thuong": "Né thường", &"nang": "Né nặng", &"qua_tai": "Quá tải",
}
const LOAD_ICONS: Dictionary[StringName, Texture2D] = {
	&"nhanh": preload("res://art/ui/icon_ne_nhanh.png"),
	&"thuong": preload("res://art/ui/icon_ne_thuong.png"),
	&"nang": preload("res://art/ui/icon_ne_nang.png"),
	&"qua_tai": preload("res://art/ui/icon_qua_tai.png"),
}
const BARE_HANDS_ICON: Texture2D = preload("res://art/ui/icon_tay_khong.png")
const SEPARATOR := " · "


## Một dòng số liệu; bad là người chơi chưa đáp ứng, dòng tô đỏ.
class Fact:
	extends RefCounted
	var title := ""
	var text := ""
	var bad := false


static func fact(fact_title: String, text: String, bad := false) -> Fact:
	var line := Fact.new()
	line.title = fact_title
	line.text = text
	line.bad = bad
	return line


## "Thanh Phong Kiếm +3".
static func title(item: ItemInstance) -> String:
	var text := _tr(item.data().name)
	return text if item.enhance == 0 else "%s +%d" % [text, item.enhance]


## Dòng nhỏ dưới tên: loại, phẩm.
static func kind(item: ItemData, grade: int) -> String:
	var parts: PackedStringArray = []
	if item is WeaponData:
		parts.append(_tr(WEAPON_TYPES[(item as WeaponData).weapon_type]))
	elif item is ArmorData:
		parts.append("%s: %s" % [_tr("Giáp"), _tr(SLOTS[(item as ArmorData).slot]).to_lower()])
	elif item is SkillData:
		var skill := item as SkillData
		parts.append(_tr("Bí Kỹ") if skill.kind == &"art" else _tr("Phép"))
		if skill.school != &"":
			parts.append(_tr(SCHOOLS[skill.school]))
	elif item is BookData:
		parts.append(_tr(BOOK_KINDS[(item as BookData).teaches.left(4)]))
	elif item is InnerArtData:
		parts.append(_tr("Tâm pháp"))
	else:
		parts.append(_tr(CATEGORIES[Inventory.category_of(item)]))
	if item is WeaponData or item is ArmorData or item is CatalystData or grade > 0 or (
			item is ConsumableData and (item as ConsumableData).has_quality()):
		parts.append(_rank_name(item, grade))
	return SEPARATOR.join(parts)


## Phẩm hoặc chất lượng của món này, để phân biệt hai dòng cùng tên trong danh sách; bậc thấp nhất thì không
## ghi. Trang bị chỉ ghi "Thiên", không ghi "Thiên phẩm", cho vừa dòng.
static func rank(item: ItemInstance) -> String:
	if item.grade == 0:
		return ""
	return _tr(QUALITIES[item.grade] if item.data() is ConsumableData else GRADES[item.grade])


## Mô tả của món này; sách để trống mô tả thì là mô tả của thứ nó dạy.
static func description(item: ItemData) -> String:
	var book := item as BookData
	if book != null and book.description == "" and GameState.lesson_of(book) != null:
		return _tr(GameState.lesson_of(book).description)
	return _tr(item.description)


## Ghép các phần có chữ thành một dòng.
static func join(parts: Array[String]) -> String:
	return SEPARATOR.join(parts.filter(func(part: String) -> bool: return part != ""))


## Các dòng số liệu của món này, tính cho người đang chơi. item null là bản gốc trong dữ liệu; quality: chất
## lượng của đan khi chưa có viên nào.
static func facts(data: ItemData, item: ItemInstance, player: Player, quality := 0) -> Array[Fact]:
	var result: Array[Fact] = []
	if data is WeaponData:
		_weapon_facts(result, data as WeaponData, item, player)
	elif data is ArmorData:
		var armor := data as ArmorData
		_add(result, "Phòng ngự", StatText.decimal(armor.defense))
		for element: StringName in armor.resists:
			_add(result, StatText.RESISTS[StringName("resist_" + element)],
					StatText.percent(armor.resists[element]))
	elif data is CatalystData:
		var catalyst := data as CatalystData
		_add(result, "Hệ phép", _tr(SCHOOLS[catalyst.school]))
		_add(result, "Sức phép", StatText.percent(catalyst.power))
		_add_scaling(result, catalyst.scaling)
		_add_requirements(result, catalyst.requirements, player)
	elif data is SkillData:
		_skill_facts(result, data as SkillData, player)
	elif data is BookData:
		_book_facts(result, data as BookData, player)
	elif data is InnerArtData:
		_inner_facts(result, data as InnerArtData)
	elif data is TalismanData:
		_add_modifiers(result, (data as TalismanData).modifiers)
	elif data is ToolData:
		_add(result, "Hồi chiêu", _tr("%s giây") % StatText.decimal((data as ToolData).cooldown))
	elif data is ConsumableData:
		_consumable_facts(result, data as ConsumableData, quality if item == null else item.grade)
	if data.weight > 0.0:
		_add(result, "Trọng lượng", StatText.decimal(data.weight))
	return result


## "Lực Đạo 16 · Tín Niệm 10"; trống là không đòi gì.
static func requirements(needed: Dictionary[StringName, int]) -> String:
	var parts: PackedStringArray = []
	for attribute: StringName in needed:
		parts.append("%s %d" % [_tr(StatText.ATTRIBUTES[attribute]), needed[attribute]])
	return SEPARATOR.join(parts)


## "Thiếu Lực Đạo 16"; trống là đủ cả.
static func missing(needed: Dictionary[StringName, int], stats: StatsComponent) -> String:
	var lacking: Dictionary[StringName, int] = {}
	for attribute: StringName in stats.unmet(needed):
		lacking[attribute] = needed[attribute]
	return "" if lacking.is_empty() else _tr("Thiếu %s") % requirements(lacking)


## "Thân Pháp D · Lực Đạo E".
static func scaling(letters: Dictionary[StringName, StringName]) -> String:
	var parts: PackedStringArray = []
	for attribute: StringName in letters:
		var name := _tr("Cao nhất") if attribute == StatNames.HIGHEST else (
				_tr(StatText.ATTRIBUTES[attribute]))
		parts.append("%s %s" % [name, letters[attribute]])
	return SEPARATOR.join(parts)


## Các loại vũ khí lắp được Bí Kỹ này.
static func fitting(art: SkillData) -> String:
	if art.weapon_types.is_empty():
		return _tr("Mọi vũ khí")
	var parts: PackedStringArray = []
	for type: StringName in art.weapon_types:
		parts.append(_tr(WEAPON_TYPES[type]))
	return SEPARATOR.join(parts)


static func _rank_name(item: ItemData, grade: int) -> String:
	return _tr(QUALITIES[grade]) if item is ConsumableData else _tr("%s phẩm") % _tr(GRADES[grade])


static func _weapon_facts(
		result: Array[Fact], weapon: WeaponData, item: ItemInstance, player: Player) -> void:
	var affinity := null if item == null else item.affinity_data()
	var grade := weapon.grade if item == null else item.grade
	_add(result, "Công", StatText.decimal(player.loadout.power_of(weapon, item)))
	var element := affinity.element if affinity != null and affinity.element != &"" else weapon.element
	_add(result, "Hệ", _tr(StatText.ELEMENTS[element]))
	_add_status(result, Database.status_of(element))
	_add_scaling(result, StatScaling.weapon_scaling(weapon, grade, affinity))
	_add_requirements(result, weapon.requirements, player)
	if affinity != null:
		_add(result, "Phú Linh", _tr(affinity.name))
	var art: SkillData = null
	var second: SkillData = null
	if item != null:
		art = item.art()
		second = item.art_2()
	elif weapon.default_art != &"":
		art = Database.get_data(weapon.default_art) as SkillData
	_add(result, "Bí Kỹ", _tr("Không có") if art == null else _tr(art.name))
	if second != null:
		_add(result, "Bí Kỹ, ô 2", _tr(second.name))


static func _consumable_facts(result: Array[Fact], item: ConsumableData, quality: int) -> void:
	var strength := item.strength_at(quality, GameState.BALANCE)
	match item.effect:
		&"heal":
			_add(result, "Hồi Khí Huyết", StatText.percent(item.magnitude * strength))
		&"mana":
			_add(result, "Hồi Linh Lực", StatText.decimal(item.magnitude * strength))
		&"linh_thach":
			_add(result, "Linh Thạch", StatText.number(roundi(item.magnitude * strength)))
	_add_modifiers(result, item.modifiers_at(strength))
	if item.duration > 0.0:
		_add(result, "Trong", _tr("%s giây") % StatText.decimal(item.duration))


## Sách: đã học chưa, rồi tới số liệu của thứ nó dạy.
static func _book_facts(result: Array[Fact], book: BookData, player: Player) -> void:
	var lesson := GameState.lesson_of(book)
	if lesson == null:
		return
	if GameState.has_item(lesson.id):
		_add(result, "Trạng thái", _tr("Đã học"))
	if lesson is SkillData:
		_skill_facts(result, lesson as SkillData, player)
	elif lesson is InnerArtData:
		_inner_facts(result, lesson as InnerArtData)


static func _inner_facts(result: Array[Fact], inner: InnerArtData) -> void:
	if inner.dodge_stamina > 0.0:
		_add(result, "Thể Lực mỗi lần Né Chuẩn", "+" + StatText.decimal(inner.dodge_stamina))
	if inner.dodge_mana > 0.0:
		_add(result, "Linh Lực mỗi lần Né Chuẩn", "+" + StatText.decimal(inner.dodge_mana))
	if inner.steady:
		_add(result, "Đang ra đòn", _tr("Không bị choáng"))
	if inner.rage > 0.0:
		_add(result, "Sát thương khi cạn Khí Huyết", _tr("tới +%s") % StatText.percent(inner.rage))
	_add_modifiers(result, inner.modifiers)


static func _add_modifiers(result: Array[Fact], modifiers: Array[StatModifier]) -> void:
	for modifier: StatModifier in modifiers:
		var is_part := modifier.kind == StatModifier.Kind.PERCENT or (
				StatText.RESISTS.has(modifier.stat) or StatText.STATUS_RESISTS.has(modifier.stat))
		_add(result, StatText.title_of(modifier.stat), "%s%s" % [
				"+" if modifier.value > 0.0 else "",
				StatText.percent(modifier.value) if is_part else StatText.decimal(modifier.value)])


static func _skill_facts(result: Array[Fact], skill: SkillData, player: Player) -> void:
	_add(result, "Linh Lực", StatText.decimal(skill.mana_cost))
	if skill.health_cost > 0.0:
		_add(result, "Khí Huyết", StatText.percent(skill.health_cost))
	if skill.kind == &"art":
		_add(result, "Lắp cho", fitting(skill))
		_add_status(result, skill.attack.status)
		return
	if skill.base_power > 0.0:
		_add(result, "Công", StatText.decimal(player.loadout.spell_power(skill)))
		_add(result, "Hệ", _tr(StatText.ELEMENTS[skill.element]))
		_add_status(result, Database.status_of(skill.element))
	_add(result, "Tâm Khiếu", str(skill.slots))
	_add_requirements(result, skill.requirements, player)
	if skill.dao_tam_min > -GameState.DAO_TAM_MAX or skill.dao_tam_max < GameState.DAO_TAM_MAX:
		var fits := GameState.dao_tam >= skill.dao_tam_min and GameState.dao_tam <= skill.dao_tam_max
		var limit := _tr("từ %d trở lên") % skill.dao_tam_min if skill.dao_tam_min > -GameState.DAO_TAM_MAX else (
				_tr("từ %d trở xuống") % skill.dao_tam_max)
		_add(result, "Đạo Tâm", limit, not fits)


## Hiệu ứng trạng thái mà đòn dồn thanh tích; null là đòn không gây hiệu ứng nào.
static func _add_status(result: Array[Fact], status: StatusData) -> void:
	if status != null:
		_add(result, "Tích hiệu ứng", _tr(status.name))


static func _add_scaling(result: Array[Fact], letters: Dictionary[StringName, StringName]) -> void:
	if not letters.is_empty():
		_add(result, "Ăn theo", scaling(letters))


static func _add_requirements(
		result: Array[Fact], needed: Dictionary[StringName, int], player: Player) -> void:
	if not needed.is_empty():
		_add(result, "Yêu cầu", requirements(needed), not player.stats.unmet(needed).is_empty())


static func _add(result: Array[Fact], fact_title: String, text: String, bad := false) -> void:
	result.append(fact(_tr(fact_title), text, bad))


static func _tr(text: String) -> String:
	return TranslationServer.translate(text)
