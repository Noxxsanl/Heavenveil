@tool
class_name ArmorData
extends ItemData
## Một món giáp: docs/du-lieu.md, mục 4.4. Giáp không cường hóa.

@export_custom(PROPERTY_HINT_ENUM, "head,body,arms,legs") var slot: StringName = &"body"
## Bộ giáp, để nhóm trong giao diện.
@export var set_id: StringName
@export_range(0.0, 1000.0, 0.5) var defense := 0.0
## Hệ → phần sát thương giảm đi; 0,05 là 5%.
@export var resists: Dictionary[StringName, float] = {}


func equip_modifiers() -> Array[StatModifier]:
	var result: Array[StatModifier] = [StatModifier.create(&"defense", defense)]
	for element: StringName in resists:
		result.append(StatModifier.create(StringName("resist_" + element), resists[element]))
	return result


func is_stackable() -> bool:
	return false


func fits(target: StringName) -> bool:
	return target == slot
