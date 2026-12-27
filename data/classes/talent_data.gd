@tool
class_name TalentData
extends Resource
## Một Thiên Phú: docs/du-lieu.md, mục 4.13. Hiệu ứng là modifier, hoặc là một đoạn code trong
## TalentsComponent gọi theo tên hook.

@export var id: StringName
## Tên hiển thị.
@export var name: String
@export_multiline var description: String
## Cảnh giới mở Thiên Phú này: đột phá đúng lên đó thì mới hiện ra để chọn.
@export var realm_min: StringName
@export var modifiers: Array[StatModifier] = []
## Tên hiệu ứng viết trong code, khi modifier không đủ diễn tả; trống là không có.
@export var hook: StringName
## Con số của hook, ví dụ phần Khí Huyết được hồi.
@export_range(0.0, 10.0, 0.01) var hook_value := 0.0
