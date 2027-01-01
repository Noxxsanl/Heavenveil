class_name QuestLog
extends ListMenu
## Nhật ký nhiệm vụ (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 5): hai tab Đang làm, Đã xong. Cột phải ghi
## mục tiêu kèm tiến độ, và nút chọn nhiệm vụ hiện trên HUD.

const DONE_MARK := "√ "

var _finished := false

@onready var _tab_line: Control = %TabLine
@onready var _tab_name: Label = %TabName
@onready var _tab_keys: Label = %TabKeys


func _setup() -> void:
	super()
	_title.text = tr("Nhiệm vụ")
	_stones.hide()
	_tab_line.show()


func open() -> void:
	_finished = false
	_name_tab()
	super()


func _unhandled_input(event: InputEvent) -> void:
	if visible and not BugReport.is_open() and (
			event.is_action_pressed(&"ui_tab_next") or event.is_action_pressed(&"ui_tab_prev")):
		get_viewport().set_input_as_handled()
		_finished = not _finished
		_entries = []
		_index = -1
		_message.text = ""
		_name_tab()
		_set_working(false)
		_fill()
		_list_focus().grab_focus()
		return
	super(event)


func _name_tab() -> void:
	_tab_name.text = tr("Đã xong") if _finished else tr("Đang làm")
	_tab_keys.text = "%s / %s: %s" % [
			InputPrompt.name_of(&"ui_tab_prev"), InputPrompt.name_of(&"ui_tab_next"),
			tr("sang đang làm") if _finished else tr("sang đã xong")]


func _empty_text() -> String:
	return tr("Chưa xong nhiệm vụ nào.") if _finished else tr("Chưa nhận nhiệm vụ nào.")


func _list_entries() -> Array:
	var result: Array = []
	# Việc đang theo dõi, rồi việc của truyện, rồi mới tới việc ở bản đồ thử
	var trials: Array[StringName] = []
	for id: StringName in QuestManager.list(QuestManager.COMPLETED if _finished else QuestManager.ACTIVE):
		if QuestManager.quest(id).is_trial and id != QuestManager.tracked:
			trials.append(id)
		else:
			result.append(id)
	result.append_array(trials)
	return result


func _paint_row(row: ItemRow, entry: Variant) -> void:
	var id := entry as StringName
	var quest := QuestManager.quest(id)
	row.show_text(QuestText.icon(quest), tr(quest.title),
			tr("Theo dõi") if id == QuestManager.tracked else "")


func _show_entry(entry: Variant) -> void:
	var id := entry as StringName
	var quest := QuestManager.quest(id)
	var stage := QuestManager.stage_of(id)
	var facts: Array[ItemText.Fact] = []
	if quest.giver != &"":
		facts.append(ItemText.fact(tr("Người giao"), tr((Database.get_data(quest.giver) as NpcData).name)))
	var rewards := QuestText.rewards(quest)
	if rewards != "":
		facts.append(ItemText.fact(tr("Đã nhận") if _finished else tr("Phần thưởng"), rewards))
	var text := tr(quest.summary)
	if stage != null:
		text += "\n\n" + tr(stage.journal_text)
	_details.show_facts(QuestText.icon(quest), tr(quest.title),
			"%s · %s" % [tr(QuestText.KINDS[quest.kind]), QuestText.progress(quest, stage)], text, facts)
	for goal: QuestManager.Goal in QuestManager.goals(id):
		_add_goal(goal)
	if stage != null:
		_offer_action(tr("Thôi theo dõi") if id == QuestManager.tracked else tr("Theo dõi"))


func _add_goal(goal: QuestManager.Goal) -> void:
	var text := QuestText.goal(goal)
	if goal.objective.optional:
		text = tr("%s (không bắt buộc)") % text
	_add_line(_changes, tr("Mục tiêu") if _changes.get_child_count() == 0 else "",
			(DONE_MARK if goal.done else "") + text, StatText.UP_COLOR if goal.done else Color.TRANSPARENT)


func _why_nothing(_entry: Variant) -> String:
	return tr("Việc này đã xong.")


func _act(entry: Variant) -> String:
	var id := entry as StringName
	QuestManager.track(&"" if id == QuestManager.tracked else id)
	return ""
