@tool
class_name OriginData
extends Resource
## Một xuất thân: docs/du-lieu.md, mục 4.2. Cấp không có cột riêng, vì cấp tính từ tổng tám thuộc tính.

@export var id: StringName
## Tên hiển thị.
@export var name: String
@export_multiline var description: String

@export_group("Thuộc tính khởi đầu")
@export_range(1, 99, 1) var can_cot := 10
@export_range(1, 99, 1) var than_thuc := 10
@export_range(1, 99, 1) var nai_luc := 10
@export_range(1, 99, 1) var luc_dao := 10
@export_range(1, 99, 1) var than_phap := 10
@export_range(1, 99, 1) var ngo_tinh := 10
@export_range(1, 99, 1) var tin_niem := 10
@export_range(1, 99, 1) var co_duyen := 10

@export_group("Đồ khởi đầu")
## Ô → ID món đồ.
@export var start_equipment: Dictionary[StringName, StringName] = {}
## ID vật phẩm → số lượng.
@export var start_items: Dictionary[StringName, int] = {}
@export var start_spells: Array[StringName] = []


## Tên thuộc tính → điểm, theo thứ tự chuẩn.
func attributes() -> Dictionary[StringName, int]:
	var result: Dictionary[StringName, int] = {}
	for attribute: StringName in StatNames.ATTRIBUTES:
		result[attribute] = get(attribute)
	return result
