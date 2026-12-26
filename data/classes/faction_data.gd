@tool
class_name FactionData
extends Resource
## Một phe hoặc hội có danh vọng: docs/du-lieu.md, mục 4.13. Khung dữ liệu, dùng từ S11.

@export var id: StringName
## Tên hiển thị.
@export var name: String
@export_multiline var description: String
## Phe, hoặc hội nghề.
@export_custom(PROPERTY_HINT_ENUM, "phe,hoi") var kind: StringName = &"phe"
## Tên các bậc danh vọng 1 đến 4.
@export var rank_names: Array[String] = []
