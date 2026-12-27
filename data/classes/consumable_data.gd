@tool
class_name ConsumableData
extends ItemData
## Đồ tiêu hao: đan, phù ném, túi Linh Thạch (docs/du-lieu.md, mục 4.9). Dùng là mất một món.

@export_custom(PROPERTY_HINT_ENUM, "pill,throwable,oil,additive,bag") var kind: StringName = &"pill"
## Tên trong EffectsComponent, hoặc linh_thach, respec.
@export var effect: StringName
## Độ lớn và thời gian của effect, ở mức hạ phẩm; nghĩa tùy từng effect.
@export_range(0.0, 1000000.0, 0.01) var magnitude := 0.0
@export_range(0.0, 600.0, 0.1, "suffix:s") var duration := 0.0
## Modifier của effect buff.
@export var modifiers: Array[StatModifier] = []


## Đan có ba chất lượng; Tẩy Tủy Đan và các loại khác thì không.
func has_quality() -> bool:
	return kind == &"pill" and effect != &"respec"


## Chất lượng này làm hiệu ứng mạnh lên mấy lần; món không có chất lượng thì luôn là 1.
func strength_at(quality: int, balance: BalanceConfig) -> float:
	if not has_quality():
		return 1.0
	return balance.quality_mult[clampi(quality, 0, balance.quality_mult.size() - 1)]


## Modifier với độ mạnh nhân lên chừng này lần: đan trung, thượng phẩm.
func modifiers_at(strength: float) -> Array[StatModifier]:
	var result: Array[StatModifier] = []
	for modifier: StatModifier in modifiers:
		result.append(StatModifier.create(modifier.stat, modifier.value * strength, modifier.kind))
	return result


## Dùng được giữa trận, nên gán được vào vòng chọn. Tẩy Tủy Đan chỉ dùng ở Linh Đài, dược dẫn gắn vào hồ lô.
func is_usable_in_fight() -> bool:
	return effect != &"" and effect != &"respec" and kind != &"additive"
