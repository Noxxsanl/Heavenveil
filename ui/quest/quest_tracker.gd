class_name QuestTracker
extends VBoxContainer
## Nhiệm vụ đang theo dõi, dưới số Linh Thạch: tên và mục tiêu đầu tiên chưa xong (docs/dac-ta/
## nhiem-vu-va-hoi-thoai.md, mục 5). Không theo dõi gì thì ẩn.

## Tiến độ vừa đổi thì dòng mục tiêu sáng lên rồi về màu thường trong chừng này giây.
const FLASH_TIME := 0.8
const FLASH_COLOR := Color(1.0, 0.878, 0.627)

var _tween: Tween

@onready var _title: Label = %QuestTitle
@onready var _goal: Label = %QuestGoal


func _ready() -> void:
	EventBus.quest_tracked.connect(func(_id: StringName) -> void: _show())
	EventBus.quest_updated.connect(func(_id: StringName) -> void: _show())
	# Bước giao đồ ghi số đang có trong túi, mà túi đổi thì nhiệm vụ không báo
	EventBus.item_collected.connect(func(_id: StringName, _count: int) -> void: _show())
	EventBus.item_removed.connect(func(_id: StringName, _count: int) -> void: _show())
	_show()


func _show() -> void:
	var id := QuestManager.tracked
	visible = id != &""
	if not visible:
		return
	_title.text = tr(QuestManager.quest(id).title)
	var text := ""
	for goal: QuestManager.Goal in QuestManager.goals(id):
		if not goal.done and (text == "" or not goal.objective.optional):
			text = QuestText.goal(goal)
			break
	if text == _goal.text:
		return
	_goal.text = text
	if _tween != null:
		_tween.kill()
	_goal.modulate = FLASH_COLOR
	_tween = create_tween()
	_tween.tween_property(_goal, ^"modulate", Color.WHITE, FLASH_TIME)
