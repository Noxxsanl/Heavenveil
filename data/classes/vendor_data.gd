@tool
class_name VendorData
extends Resource
## Hàng của một người bán (docs/dac-ta/trang-bi-va-che-tao.md, mục 9). Số còn lại nằm ở GameState.

@export var id: StringName
@export var entries: Array[VendorEntry] = []


## Dòng hàng của món này; null là không bán.
func entry_of(item_id: StringName) -> VendorEntry:
	for entry: VendorEntry in entries:
		if entry.item == item_id:
			return entry
	return null
