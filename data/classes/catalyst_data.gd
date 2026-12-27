@tool
class_name CatalystData
extends ItemData
## Một pháp khí, đeo sau lưng: docs/du-lieu.md, mục 4.6. Công của phép tính bằng StatScaling.spell_power().

## Hệ phép được tăng; phép khác hệ vẫn niệm được nhưng yếu hơn (BalanceConfig.catalyst_mismatch).
@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, "dao_thuat,phat_an,long_ngon,ma_cong,di_thuat,bach_gia") var school: StringName
## Hệ số sức phép, 1,0 là chuẩn.
@export_range(0.0, 10.0, 0.05) var power := 1.0
## Thuộc tính → bậc ăn theo E…S.
@export var scaling: Dictionary[StringName, StringName] = {}
## Thuộc tính → điểm tối thiểu để dùng tốt.
@export var requirements: Dictionary[StringName, int] = {}


func is_stackable() -> bool:
	return false


func fits(slot: StringName) -> bool:
	return slot == &"catalyst"
