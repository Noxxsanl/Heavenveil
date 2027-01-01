extends Node
## Autoload QuestManager: tiến độ nhiệm vụ (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 1 đến 4). Nghe EventBus
## rồi tự cộng tiến độ cho nhiệm vụ đang làm, xong hết mục tiêu của một bước thì sang bước kế, hết bước thì
## trao thưởng. Nơi khác chỉ đọc; file thoại gọi start(), deliver().

const INACTIVE := &"inactive"
const ACTIVE := &"active"
const COMPLETED := &"completed"
## Để dành cho Giai đoạn 3.
const FAILED := &"failed"
const PREFIX := "qst_"
## Nhật ký xếp chủ tuyến trước các loại khác.
const MAIN_KIND := &"chinh"

## Nhiệm vụ hiện trên HUD; rỗng là không theo dõi gì.
var tracked: StringName = &""

# Nhiệm vụ đã nhận: ID → tiến độ, theo thứ tự nhận
var _entries: Dictionary[StringName, Entry] = {}


## Tiến độ của một nhiệm vụ đã nhận.
class Entry:
	var state := ACTIVE
	var stage: StringName
	# Mỗi số ứng với một mục tiêu của bước hiện tại
	var progress: Array[int] = []


## Một mục tiêu của bước hiện tại, để nhật ký và HUD vẽ ra.
class Goal:
	var objective: QuestObjective
	var current := 0
	var done := false


func _ready() -> void:
	EventBus.world_reset.connect(clear)
	EventBus.enemy_killed.connect(func(id: StringName, _role: StringName) -> void: _count(&"kill", id))
	EventBus.npc_talked.connect(func(id: StringName) -> void: _count(&"talk", id))
	EventBus.area_entered.connect(_on_area_entered)
	EventBus.item_collected.connect(func(id: StringName, _amount: int) -> void: _recheck(&"collect", id))
	EventBus.item_removed.connect(func(id: StringName, _amount: int) -> void: _recheck(&"collect", id))
	EventBus.flag_changed.connect(func(id: StringName, _value: Variant) -> void: _recheck(&"flag", id))
	EventBus.dialogue_choice.connect(func(_id: StringName) -> void: _recheck(&"choice"))


func quest(id: StringName) -> QuestData:
	return Database.get_data(id) as QuestData


func state_of(id: StringName) -> StringName:
	return _entries[id].state if _entries.has(id) else INACTIVE


func is_active(id: StringName) -> bool:
	return state_of(id) == ACTIVE


func is_completed(id: StringName) -> bool:
	return state_of(id) == COMPLETED


## Đang làm và đang ở đúng bước này.
func is_at(id: StringName, stage_id: StringName) -> bool:
	return is_active(id) and _entries[id].stage == stage_id


## Bước đang làm; null khi chưa nhận hoặc đã xong.
func stage_of(id: StringName) -> QuestStage:
	return quest(id).stage(_entries[id].stage) if is_active(id) else null


## Các nhiệm vụ đang ở trạng thái này, theo thứ tự của nhật ký: đang theo dõi, chủ tuyến, rồi loại khác.
func list(state: StringName) -> Array[StringName]:
	var first: Array[StringName] = []
	var main: Array[StringName] = []
	var others: Array[StringName] = []
	for id: StringName in _entries:
		if _entries[id].state != state:
			continue
		if id == tracked:
			first.append(id)
		elif quest(id).kind == MAIN_KIND:
			main.append(id)
		else:
			others.append(id)
	return first + main + others


## Mục tiêu của bước đang làm, kèm tiến độ. Chưa nhận hoặc đã xong thì rỗng.
func goals(id: StringName) -> Array[Goal]:
	var result: Array[Goal] = []
	var stage := stage_of(id)
	if stage == null:
		return result
	for i: int in stage.objectives.size():
		var goal := Goal.new()
		goal.objective = stage.objectives[i]
		goal.current = _entries[id].progress[i]
		goal.done = goal.current >= goal.objective.count
		if goal.objective.type == &"deliver" and not goal.done:
			# Chưa giao thì cho thấy trong túi đã có mấy món
			goal.current = mini(GameState.spare_count_of(goal.objective.target), goal.objective.count)
		result.append(goal)
	return result


## Việc đang dở để HUD hiện: mục tiêu bắt buộc đầu tiên chưa xong, hết thì tới mục tiêu phụ; null khi không có.
func next_goal(id: StringName) -> Goal:
	var extra: Goal = null
	if id == &"":
		return null
	for goal: Goal in goals(id):
		if goal.done:
			continue
		if not goal.objective.optional:
			return goal
		if extra == null:
			extra = goal
	return extra


## Nhận được chưa: chưa nhận lần nào, và đủ cờ, nhiệm vụ đi trước, Đạo Tâm.
func can_start(id: StringName) -> bool:
	var data := quest(id)
	if data == null or state_of(id) != INACTIVE or data.stages.is_empty():
		return false
	if GameState.dao_tam < data.dao_tam_min or GameState.dao_tam > data.dao_tam_max:
		return false
	return (
			data.requires_flags.all(GameState.has_flag)
			and not data.blocked_by_flags.any(GameState.has_flag)
			and data.requires_quests.all(is_completed))


## Nhận nhiệm vụ từ người giao; file thoại gọi. Bước đầu mà là nói chuyện với chính người đó thì coi như
## xong rồi. Trả về false và không làm gì khi chưa đủ điều kiện.
func start(id: StringName) -> bool:
	return _begin(id, quest(id).giver) if can_start(id) else false


## Đủ đồ cho mục tiêu giao đồ của bước này; món đang mặc thì không giao được.
func can_deliver(id: StringName) -> bool:
	var wanted := _to_deliver(id)
	return not wanted.is_empty() and wanted.all(func(objective: QuestObjective) -> bool:
		return GameState.spare_count_of(objective.target) >= objective.count)


## Giao đồ: lấy khỏi túi rồi đánh dấu xong. Trả về false và không lấy gì khi thiếu, hoặc bước này không có
## gì để giao.
func deliver(id: StringName) -> bool:
	if not can_deliver(id):
		return false
	var entry := _entries[id]
	var stage := stage_of(id)
	for objective: QuestObjective in _to_deliver(id):
		# Đánh dấu trước: bớt đồ thì mục tiêu gom đồ của nhiệm vụ khác được tính lại ngay
		entry.progress[stage.objectives.find(objective)] = objective.count
		GameState.remove_item(objective.target, objective.count)
	_settle(id)
	return true


## Chọn nhiệm vụ hiện trên HUD; rỗng là thôi theo dõi.
func track(id: StringName) -> void:
	if id == tracked or (id != &"" and not is_active(id)):
		return
	tracked = id
	EventBus.quest_tracked.emit(id)


## Xóa hết tiến độ, như lúc chơi mới.
func clear() -> void:
	_entries.clear()
	tracked = &""
	EventBus.quest_tracked.emit(tracked)


## Tiến độ để ghi vào file lưu: ID → {"state", "stage", "progress"}.
func to_dict() -> Dictionary:
	var result := {}
	for id: StringName in _entries:
		var entry := _entries[id]
		result[String(id)] = {
			"state": String(entry.state), "stage": String(entry.stage), "progress": entry.progress.duplicate(),
		}
	return result


## Đọc lại tiến độ đã lưu. Nhiệm vụ không còn trong game thì bỏ qua; bước không còn thì làm lại từ bước đầu.
## Gọi sau khi túi đồ, cờ và lựa chọn trong GameState đã đọc xong.
func from_dict(data: Dictionary, tracked_id: StringName = &"") -> void:
	clear()
	var all := SaveReader.new(data)
	var restarted: Array[StringName] = []
	for key: String in all.keys():
		var id := StringName(key)
		if not Database.has_data(id) or Database.get_data(id) is not QuestData:
			push_warning("File lưu có nhiệm vụ %s mà game không còn" % id)
			continue
		var saved := all.section(key)
		var entry := Entry.new()
		entry.state = saved.id("state")
		if entry.state not in [ACTIVE, COMPLETED, FAILED]:
			entry.state = ACTIVE
		entry.stage = saved.id("stage")
		_entries[id] = entry
		if entry.state != ACTIVE:
			continue
		if quest(id).stage(entry.stage) == null:
			_enter_stage(id, quest(id).stages[0])
			restarted.append(id)
			continue
		var progress := saved.list("progress")
		for i: int in stage_of(id).objectives.size():
			entry.progress.append(SaveReader.to_whole(progress[i]) if i < progress.size() else 0)
	track(tracked_id)
	# Làm lại từ bước đầu mà bước ấy đã thỏa sẵn thì sang bước luôn, vì sẽ không có gì đổi để báo nữa
	for id: StringName in restarted:
		_settle(id, false)


# --- Console ---


## Xong ngay và nhận thưởng, kể cả khi chưa nhận; lệnh console quest dùng.
func force_complete(id: StringName) -> void:
	if is_completed(id):
		return
	if not is_active(id):
		_entries[id] = Entry.new()
		EventBus.quest_started.emit(id)
	_finish(id)


## Quên nhiệm vụ này để làm lại từ đầu, cùng với các cờ và lựa chọn mà nó xét; lệnh console quest dùng. Cờ
## riêng của file thoại thì còn.
func forget(id: StringName) -> void:
	_entries.erase(id)
	if tracked == id:
		track(&"")
	var data := quest(id)
	for stage: QuestStage in data.stages:
		for objective: QuestObjective in stage.objectives:
			if objective.type == &"flag":
				GameState.set_flag(objective.target, false)
			elif objective.type == &"choice":
				GameState.forget_choices(objective.target)
	for flag: StringName in data.flags_on_complete:
		GameState.set_flag(flag, false)
	EventBus.quest_updated.emit(id)


# --- Bên trong ---


## Đang nói chuyện với ai lúc nhận; rỗng là không ai.
func _begin(id: StringName, met: StringName) -> bool:
	var entry := Entry.new()
	_entries[id] = entry
	var first := quest(id).stages[0]
	_enter_stage(id, first)
	for i: int in first.objectives.size():
		if first.objectives[i].type == &"talk" and first.objectives[i].target == met and met != &"":
			entry.progress[i] = first.objectives[i].count
	EventBus.quest_started.emit(id)
	if tracked == &"":
		track(id)
	_settle(id, false)
	return true


func _enter_stage(id: StringName, stage: QuestStage) -> void:
	var entry := _entries[id]
	entry.stage = stage.id
	entry.progress.clear()
	for objective: QuestObjective in stage.objectives:
		entry.progress.append(_known_progress(objective))


## Phần đã thỏa từ trước khi vào bước: đồ có sẵn trong túi, cờ đã bật, điều đã chọn. Loại khác bắt đầu từ 0.
func _known_progress(objective: QuestObjective) -> int:
	match objective.type:
		&"collect":
			return mini(GameState.count_of(objective.target), objective.count)
		&"flag":
			return objective.count if GameState.has_flag(objective.target) else 0
		&"choice":
			return objective.count if _chosen(objective) != &"" else 0
	return 0


## Điều đã chọn cho mục tiêu này; rỗng là chưa chọn.
func _chosen(objective: QuestObjective) -> StringName:
	for choice: StringName in GameState.choices:
		if choice.begins_with(objective.target):
			return choice
	return &""


## Một việc vừa xảy ra: cộng một vào mọi mục tiêu loại này nhắm đúng target.
func _count(type: StringName, target: StringName) -> void:
	var stages: Dictionary[StringName, StringName] = {}
	for id: StringName in list(ACTIVE):
		stages[id] = _entries[id].stage
	for id: StringName in stages:
		# Nhiệm vụ trước trong danh sách vừa xong có thể đẩy nhiệm vụ này sang bước mới: bước mới không tính
		# việc đã xảy ra
		if not is_at(id, stages[id]):
			continue
		var entry := _entries[id]
		var objectives := stage_of(id).objectives
		var changed := false
		for i: int in objectives.size():
			if (
					objectives[i].type == type and objectives[i].target == target
					and entry.progress[i] < objectives[i].count
			):
				entry.progress[i] += 1
				changed = true
		if changed:
			_settle(id)


## Túi đồ, cờ hoặc lựa chọn vừa đổi: tính lại các mục tiêu loại này. target rỗng là xét hết.
func _recheck(type: StringName, target: StringName = &"") -> void:
	for id: StringName in list(ACTIVE):
		if not is_active(id):
			continue
		var entry := _entries[id]
		var objectives := stage_of(id).objectives
		var changed := false
		for i: int in objectives.size():
			if objectives[i].type != type or (target != &"" and objectives[i].target != target):
				continue
			var known := _known_progress(objectives[i])
			changed = changed or known != entry.progress[i]
			entry.progress[i] = known
		if changed:
			_settle(id)


## Bước hiện tại đủ mục tiêu thì sang bước kế, cứ thế tới bước còn việc phải làm; hết bước thì xong nhiệm vụ.
func _settle(id: StringName, tell := true) -> void:
	var entry := _entries[id]
	var data := quest(id)
	var moved := false
	while _is_stage_done(id):
		var next := data.stage(_next_stage(data.stage(entry.stage)))
		if next == null:
			_finish(id)
			return
		_enter_stage(id, next)
		moved = true
	if tell or moved:
		EventBus.quest_updated.emit(id)


func _is_stage_done(id: StringName) -> bool:
	var objectives := stage_of(id).objectives
	for i: int in objectives.size():
		if not objectives[i].optional and _entries[id].progress[i] < objectives[i].count:
			return false
	return true


## Bước kế tiếp: theo điều đã chọn nếu có nhánh cho nó, không thì next_stage.
func _next_stage(stage: QuestStage) -> StringName:
	for objective: QuestObjective in stage.objectives:
		if objective.type == &"choice" and stage.branches.has(_chosen(objective)):
			return stage.branches[_chosen(objective)]
	return stage.next_stage


func _finish(id: StringName) -> void:
	var entry := _entries[id]
	# Đổi trạng thái trước khi trao thưởng: thưởng cũng phát signal, nhiệm vụ này không được nghe nữa
	entry.state = COMPLETED
	entry.stage = &""
	entry.progress.clear()
	var data := quest(id)
	GameState.add_linh_thach(data.reward_linh_thach)
	for item: StringName in data.reward_items:
		GameState.give_item(item, data.reward_items[item])
	for faction: StringName in data.reward_reputation:
		GameState.change_reputation(faction, data.reward_reputation[faction])
	for flag: StringName in data.flags_on_complete:
		GameState.set_flag(flag)
	EventBus.quest_completed.emit(id)
	if tracked == id:
		var left := list(ACTIVE)
		track(&"" if left.is_empty() else left[0])


func _to_deliver(id: StringName) -> Array[QuestObjective]:
	var result: Array[QuestObjective] = []
	var stage := stage_of(id)
	if stage == null:
		return result
	for i: int in stage.objectives.size():
		if stage.objectives[i].type == &"deliver" and _entries[id].progress[i] < stage.objectives[i].count:
			result.append(stage.objectives[i])
	return result


func _on_area_entered(area_id: StringName) -> void:
	for id: StringName in Database.ids(PREFIX):
		if quest(id).start_area == area_id and can_start(id):
			_begin(id, &"")
	_count(&"reach", area_id)
