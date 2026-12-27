class_name WorldCondition
extends Resource
## Khi nào một người, một vật có mặt trong khu: theo cờ thế giới, theo bước của một nhiệm vụ
## (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 10). Mọi điều đã ghi đều phải đúng; để trống hết là luôn có mặt.

## Cần cờ này đang bật.
@export var flag: StringName
## Cần cờ này đang tắt.
@export var no_flag: StringName
## Cần đang làm nhiệm vụ này.
@export var quest: StringName
## Cần đang ở đúng bước này của nhiệm vụ; trống là bước nào cũng được.
@export var stage: StringName


func is_met() -> bool:
	if flag != &"" and not GameState.has_flag(flag):
		return false
	if no_flag != &"" and GameState.has_flag(no_flag):
		return false
	if quest == &"":
		return true
	return QuestManager.is_active(quest) if stage == &"" else QuestManager.is_at(quest, stage)


## Gọi lại hàm này mỗi khi câu trả lời có thể đã đổi. Hàm thuộc node nào thì node đó mất là thôi.
func watch(callback: Callable) -> void:
	_link(EventBus.flag_changed, callback.unbind(2))
	_link(EventBus.quest_started, callback.unbind(1))
	_link(EventBus.quest_updated, callback.unbind(1))
	_link(EventBus.quest_completed, callback.unbind(1))
	_link(EventBus.world_reset, callback)


# Một node có thể hỏi hai điều kiện bằng cùng một hàm (EnemySpawner): chỉ nối một lần
func _link(source: Signal, callback: Callable) -> void:
	if not source.is_connected(callback):
		source.connect(callback)
