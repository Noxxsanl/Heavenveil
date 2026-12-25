class_name DamageCalculator
## Công thức sát thương: docs/du-lieu.md, mục 5.5. Hàm static, không cần scene, để test gọi thẳng.


## Sát thương sau phòng ngự. Phòng ngự bằng sát thương thô thì còn một nửa; không bao giờ về 0.
static func after_defense(raw: float, defense: float) -> float:
	if raw <= 0.0:
		return 0.0
	return raw * raw / (raw + maxf(defense, 0.0))


## Kháng hệ, khắc hệ, độ khó và modifier của công thức thêm vào từ S7, khi có StatsComponent.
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
