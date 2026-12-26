@tool
class_name StatModifier
extends Resource
## Một thay đổi lên một chỉ số của nhân vật (docs/kien-truc.md, mục 11). Nguồn (món đồ, Thiên Phú, buff)
## không nằm ở đây: StatsComponent ghi lúc đăng ký, vì cùng một món có thể nằm ở ô này hoặc ô khác.

## Cộng thẳng vào giá trị gốc, hoặc cộng vào tổng phần trăm.
enum Kind { FLAT, PERCENT }

## Tên trong StatNames.
@export var stat: StringName
@export var kind := Kind.FLAT
## Với PERCENT thì 0,05 là 5%.
@export var value := 0.0


static func create(stat_name: StringName, amount: float, modifier_kind := Kind.FLAT) -> StatModifier:
	var modifier := StatModifier.new()
	modifier.stat = stat_name
	modifier.kind = modifier_kind
	modifier.value = amount
	return modifier
