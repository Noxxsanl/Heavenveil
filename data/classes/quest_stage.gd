@tool
class_name QuestStage
extends Resource
## Một bước của nhiệm vụ: docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 1.

@export var id: StringName
@export_multiline var journal_text: String
@export var objectives: Array[QuestObjective] = []
## Trống: xong bước này là xong nhiệm vụ.
@export var next_stage: StringName
## ID lựa chọn → ID bước kế tiếp, cho bước có mục tiêu choice. Lựa chọn không có ở đây thì sang next_stage.
@export var branches: Dictionary[StringName, StringName] = {}
