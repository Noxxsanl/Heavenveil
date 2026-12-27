@tool
class_name LootEntry
extends Resource
## Một dòng của bảng rơi đồ.

@export var item: StringName
@export_range(0.0, 1.0, 0.001) var chance := 1.0
## Rơi thì được từng này tới từng này món.
@export_range(1, 999, 1) var min_count := 1
@export_range(1, 999, 1) var max_count := 1
## Các dòng cùng nhóm rơi tối đa một món; trống là tung riêng.
@export var group: StringName
