@tool
class_name QuestObjective
extends Resource
## Một mục tiêu của một bước nhiệm vụ: docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 1 và 2.

@export_custom(PROPERTY_HINT_ENUM, "kill,collect,talk,reach,deliver,choice,flag") var type: StringName = &"talk"
## ID kẻ địch, vật phẩm, NPC, khu hoặc cờ; với choice là phần đầu của ID lựa chọn.
@export var target: StringName
## Chỗ cần tới, để bản đồ nhỏ và dấu chỉ đường biết chỉ vào đâu: ID NPC, khu, kẻ địch. Trống thì là target; với
## deliver và choice, target là món đồ hay lựa chọn, nên trống thì là người giao nhiệm vụ.
@export var place: StringName
@export_range(1, 999, 1) var count := 1
@export var optional := false
## Dòng hiện trên HUD, ví dụ "Hạ lính Chấp Pháp".
@export var hint: String
