class_name DamageCalculator
## Công thức sát thương: docs/du-lieu.md, mục 5.5. Hàm static, không cần scene, để test gọi thẳng.


## Sát thương sau phòng ngự. Phòng ngự bằng sát thương thô thì còn một nửa; không bao giờ về 0.
static func after_defense(raw: float, defense: float) -> float:
	if raw <= 0.0:
		return 0.0
	return raw * raw / (raw + maxf(defense, 0.0))


## Hệ tính riêng ở apply_element(), hệ số của trang bị và Thiên Phú ở apply_multipliers(). Độ khó nằm sẵn trong
## phần sát thương người chơi nhận vào (Hurtbox.damage_taken_mult).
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


## Điểm đòn này cộng vào thanh tích của status (docs/du-lieu.md, mục 5.13): theo hệ số đòn, giảm vì kháng của
## mục tiêu, tăng khi đúng hệ khắc. status null là đòn không gây hiệu ứng nào. Gọi trước apply_multipliers().
static func apply_status(
		info: DamageInfo, status: StatusData, charge: float, weakness: StringName, resist: float,
		balance: BalanceConfig
) -> void:
	info.status = status
	if status == null:
		return
	info.status_points = balance.status_build * info.attack.motion_value_at(charge) * info.attack.status_mult
	info.status_points *= 1.0 - clampf(resist, 0.0, balance.resist_cap)
	if status.element == weakness:
		info.status_points *= balance.element_bonus


## Nhân hệ số của kẻ ra đòn (bonus, null là không có) và phần sát thương mục tiêu nhận vào.
static func apply_multipliers(
		info: DamageInfo, bonus: StrikeBonus, family: StringName, species: StringName, damage_taken_mult: float
) -> void:
	info.amount *= maxf(damage_taken_mult, 0.0)
	if bonus != null:
		info.amount *= bonus.damage_against(family, species)
		info.poise_damage *= bonus.poise_mult
		if info.status != null:
			info.status_points *= bonus.status_mults.get(info.status.element, 1.0)
