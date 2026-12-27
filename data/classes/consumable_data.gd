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


## Dùng được giữa trận, nên gán được vào vòng chọn. Tẩy Tủy Đan chỉ dùng ở Linh Đài, dược dẫn gắn vào hồ lô.
func is_usable_in_fight() -> bool:
	return effect != &"" and effect != &"respec" and kind != &"additive"
