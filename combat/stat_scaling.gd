class_name StatScaling
## Công thức về thuộc tính: cấp, giá lên cấp, chỉ số dẫn xuất, công vũ khí (docs/du-lieu.md, mục 5.1 đến
## 5.4). Hàm static, không cần scene, để test và màn xem trước chỉ số gọi thẳng. Số lấy từ BalanceConfig.

const BARE_HANDS := &"tay_khong"
## Kiểu né theo tải trọng, từ nhẹ tới nặng.
const LOAD_KINDS: Array[StringName] = [&"nhanh", &"thuong", &"nang", &"qua_tai"]


## Cấp của một bộ tám thuộc tính. Cấp không được lưu, luôn tính lại từ đây.
static func level(attributes: Dictionary[StringName, int], balance: BalanceConfig) -> int:
	var total := 0
	for attribute: StringName in StatNames.ATTRIBUTES:
		total += attributes.get(attribute, 0)
	return total - balance.level_base


## Linh Thạch để lên từ cấp này sang cấp kế.
static func level_cost(from_level: int, balance: BalanceConfig) -> int:
	var factors := balance.level_cost
	return factors[0] * from_level * from_level + factors[1] * from_level + factors[2]


## Linh Thạch để lên từ cấp này tới cấp kia.
static func levels_cost(from_level: int, to_level: int, balance: BalanceConfig) -> int:
	var total := 0
	for step: int in range(from_level, to_level):
		total += level_cost(step, balance)
	return total


## Giá trị gốc của mọi chỉ số nhận được modifier, trừ tám thuộc tính. attributes: điểm thuộc tính đã tính
## modifier; character_level: cấp tính từ điểm chưa có modifier, vì đồ mặc trên người không làm lên cấp.
static func base_stats(
		attributes: Dictionary[StringName, int], character_level: int, balance: BalanceConfig
) -> Dictionary[StringName, float]:
	var result: Dictionary[StringName, float] = {}
	for stat: StringName in StatNames.RESISTS + StatNames.STATUS_RESISTS:
		result[stat] = 0.0
	for stat: StringName in StatNames.MULTIPLIERS + StatNames.STATUS_BUILDS:
		result[stat] = 1.0
	result[StatNames.FLASK_MAX] = 0.0
	var caps := balance.attr_soft_caps
	result[&"max_health"] = grow(attributes[&"can_cot"], balance.health_growth, balance.can_cot_soft_caps)
	result[&"max_mana"] = grow(attributes[&"than_thuc"], balance.mana_growth, caps)
	result[&"max_stamina"] = grow(attributes[&"nai_luc"], balance.stamina_growth, caps)
	result[&"max_equip_load"] = grow(attributes[&"nai_luc"], balance.equip_load_growth, caps)
	result[&"defense"] = balance.base_defense + character_level
	var agile := maxi(attributes[&"than_phap"] - balance.attribute_neutral, 0)
	result[&"cast_speed_mult"] += minf(agile * balance.cast_speed_growth, balance.cast_speed_growth_cap)
	var lucky := maxi(attributes[&"co_duyen"] - balance.attribute_neutral, 0)
	result[&"item_drop_mult"] += lucky * balance.item_drop_growth
	# Căn Cốt chịu được độc và bỏng; Cơ Duyên làm vết chảy máu và độc mình gây ra dồn nhanh hơn
	var sturdy := maxi(attributes[&"can_cot"] - balance.attribute_neutral, 0)
	var resist := minf(sturdy * balance.status_resist_growth, balance.status_resist_growth_cap)
	result[&"status_resist_moc"] = resist
	result[&"status_resist_hoa"] = resist
	var build := minf(lucky * balance.status_build_growth, balance.status_build_growth_cap)
	result[&"status_build_moc"] += build
	result[&"status_build_huyet"] += build
	return result


## Chỉ số tăng theo điểm thuộc tính. growth: giá trị ở 0 điểm, rồi mỗi điểm cộng bao nhiêu tới mốc 1, giữa
## hai mốc, sau mốc 2.
static func grow(points: int, growth: Array[float], caps: Array[int]) -> float:
	var first := mini(points, caps[0])
	var second := clampi(points - caps[0], 0, caps[1] - caps[0])
	var third := maxi(points - caps[1], 0)
	return growth[0] + first * growth[1] + second * growth[2] + third * growth[3]


## Đường cong ăn theo: phần của hệ số bậc mà chừng này điểm thuộc tính cho, 0..1.
static func curve(points: int, balance: BalanceConfig) -> float:
	var caps := balance.attr_soft_caps
	var heights := balance.scaling_curve
	if points <= caps[0]:
		return heights[0] * maxi(points, 0) / caps[0]
	if points <= caps[1]:
		return remap(points, caps[0], caps[1], heights[0], heights[1])
	return remap(mini(points, balance.attribute_max), caps[1], balance.attribute_max, heights[1], heights[2])


## Sức công của vũ khí. grade: phẩm hiện tại, −1 là phẩm lúc nhặt được. Thiếu yêu cầu của thuộc tính nào
## thì mất phần ăn theo của nó, và cả đòn yếu đi.
static func weapon_power(
		weapon: WeaponData, attributes: Dictionary[StringName, int], balance: BalanceConfig,
		grade := -1, enhance := 0, affinity: AffinityData = null
) -> float:
	var current_grade := weapon.grade if grade < 0 else grade
	var level_ups := mini(enhance, balance.max_enhance[current_grade])
	var missing := unmet(weapon.requirements, attributes)
	var power := weapon.base_attack * balance.grade_mult[current_grade]
	power *= 1.0 + balance.enhance_bonus * level_ups
	power *= 1.0 + scaling_bonus(weapon_scaling(weapon, grade, affinity), missing, attributes, balance)
	return power if missing.is_empty() else power * balance.unmet_power_mult


## Bậc ăn theo thật sự của vũ khí: bậc trong dữ liệu, thêm một nấc cho mỗi lần thăng phẩm, rồi đổi theo
## Phú Linh (docs/dac-ta/trang-bi-va-che-tao.md, mục 5). Phú Linh nâng đúng thuộc tính của nó, hạ các thuộc
## tính khác; hạ quá E thì mất.
static func weapon_scaling(
		weapon: WeaponData, grade := -1, affinity: AffinityData = null
) -> Dictionary[StringName, StringName]:
	var result: Dictionary[StringName, StringName] = {}
	var steps := 0 if grade < 0 else grade - weapon.grade
	for key: StringName in weapon.scaling:
		result[key] = raised(weapon.scaling[key], steps)
	if affinity == null:
		return result
	var main: StringName = result.get(affinity.attribute, &"")
	for key: StringName in result.keys():
		var at := StatNames.LETTERS.find(result[key]) - affinity.lower
		if key == affinity.attribute or at < 0:
			result.erase(key)
		else:
			result[key] = StatNames.LETTERS[at]
	if main != &"":
		main = raised(main, affinity.raise)
	if StatNames.LETTERS.find(main) < StatNames.LETTERS.find(affinity.letter):
		main = affinity.letter
	result[affinity.attribute] = main
	return result


## Phần công cộng thêm nhờ ăn theo, 0,3 là 30%. missing: các thuộc tính chưa đủ yêu cầu, không được tính.
static func scaling_bonus(
		scaling: Dictionary[StringName, StringName], missing: Array[StringName],
		attributes: Dictionary[StringName, int], balance: BalanceConfig
) -> float:
	var bonus := 0.0
	for key: StringName in scaling:
		if missing.has(key):
			continue
		var points: int = highest(attributes) if key == StatNames.HIGHEST else attributes[key]
		bonus += balance.scaling_letters[scaling[key]] * curve(points, balance)
	return bonus


## Sức công của phép khi đeo pháp khí này; null là không đeo gì. Khác hệ thì yếu đi; không có pháp khí thì
## vừa yếu như khác hệ, vừa không có phần ăn theo.
static func spell_power(
		spell: SkillData, catalyst: CatalystData, attributes: Dictionary[StringName, int],
		balance: BalanceConfig
) -> float:
	if catalyst == null:
		return spell.base_power * balance.catalyst_mismatch
	var missing := unmet(catalyst.requirements, attributes)
	var power := spell.base_power * catalyst.power
	power *= 1.0 + scaling_bonus(catalyst.scaling, missing, attributes, balance)
	if spell.school != catalyst.school:
		power *= balance.catalyst_mismatch
	return power if missing.is_empty() else power * balance.unmet_power_mult


## Tay không, viết dưới dạng vũ khí để mọi công thức dùng chung (QĐ-042).
static func bare_hands(balance: BalanceConfig) -> WeaponData:
	var hands := WeaponData.new()
	hands.id = BARE_HANDS
	hands.name = "Tay không"
	hands.weapon_type = &""
	hands.moveset = &"tay"
	hands.base_attack = balance.bare_attack
	hands.scaling = balance.bare_scaling
	return hands


## Kiểu né khi mang chừng này so với mức tối đa: đúng 30% là né thường, đúng 70% vẫn là né thường, đúng
## 100% vẫn là né nặng (docs/dac-ta/trang-bi-va-che-tao.md, mục 3).
static func load_kind(weight: float, maximum: float, balance: BalanceConfig) -> StringName:
	var part := weight / maxf(maximum, 0.01)
	var limits := balance.dodge_load_limits
	if part < limits[0] - 0.0001:
		return LOAD_KINDS[0]
	for i: int in range(1, limits.size()):
		if part <= limits[i] + 0.0001:
			return LOAD_KINDS[i]
	return LOAD_KINDS[-1]


## Các thuộc tính chưa đủ điểm để dùng món này.
static func unmet(
		requirements: Dictionary[StringName, int], attributes: Dictionary[StringName, int]
) -> Array[StringName]:
	var result: Array[StringName] = []
	for attribute: StringName in requirements:
		if attributes.get(attribute, 0) < requirements[attribute]:
			result.append(attribute)
	return result


## Bậc ăn theo sau khi nâng chừng này nấc, cao nhất là S.
static func raised(letter: StringName, steps: int) -> StringName:
	var at := StatNames.LETTERS.find(letter) + maxi(steps, 0)
	return StatNames.LETTERS[mini(at, StatNames.LETTERS.size() - 1)]


## Điểm của thuộc tính cao nhất.
static func highest(attributes: Dictionary[StringName, int]) -> int:
	return attributes.values().max()
