@tool
class_name QuestObjective
extends Resource
## Một mục tiêu của một bước nhiệm vụ: docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 1 và 2.

@export_custom(PROPERTY_HINT_ENUM, "kill,collect,talk,reach,deliver,choice,flag") var type: StringName = &"talk"
## ID kẻ địch, vật phẩm, NPC, khu hoặc cờ; với choice là phần đầu của ID lựa chọn.
@export var target: StringName
@export_range(1, 999, 1) var count := 1
@export var optional := false
## Dòng hiện trên HUD, ví dụ "Hạ lính Chấp Pháp".
@export var hint: String
