class_name DamageCalculator
## Công thức sát thương: docs/du-lieu.md, mục 5.5. Hàm static, không cần scene, để test gọi thẳng.


## Sát thương sau phòng ngự. Phòng ngự bằng sát thương thô thì còn một nửa; không bao giờ về 0.
static func after_defense(raw: float, defense: float) -> float:
	if raw <= 0.0:
		return 0.0
	return raw * raw / (raw + maxf(defense, 0.0))


## Hệ tính riêng ở apply_element(). Độ khó và modifier sát thương của công thức thêm vào khi có Thiên Phú
## (S8), ngọc bội (S9), cài đặt độ khó (S12).
## charge: phần tụ lực 0..1, chỉ có tác dụng với đòn tụ lực được.
static func compute(
		attack: AttackData, attack_power: float, defense: float, charge := 0.0
) -> DamageInfo:
	var info := DamageInfo.new()
	info.amount = after_defense(attack_power * attack.motion_value_at(charge), defense)
	info.poise_damage = attack.poise_damage_at(charge)
	info.red = attack.red
	info.knockback = attack.knockback
	info.attack = attack
	return info


## Kháng hệ giảm sát thương, đúng hệ khắc thì tăng cả sát thương và Thế. info.element phải gán trước.
static func apply_element(
		info: DamageInfo, weakness: StringName, resists: Dictionary[StringName, float],
		balance: BalanceConfig
) -> void:
	info.amount *= 1.0 - minf(resists.get(info.element, 0.0), balance.resist_cap)
	if weakness != &"" and info.element == weakness:
		info.amount *= balance.element_bonus
		info.poise_damage *= balance.element_bonus
