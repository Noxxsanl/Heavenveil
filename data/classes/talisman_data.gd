@tool
class_name TalismanData
extends ItemData
## Một ngọc bội: docs/du-lieu.md, mục 4.5.

@export var modifiers: Array[StatModifier] = []
## ID hiệu ứng viết trong code, khi modifier không đủ diễn tả; trống là không có.
@export var hook: StringName


func equip_modifiers() -> Array[StatModifier]:
	return modifiers


func is_stackable() -> bool:
	return false


func fits(slot: StringName) -> bool:
	return slot.begins_with("talisman_")
