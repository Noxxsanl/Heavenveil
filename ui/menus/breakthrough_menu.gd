class_name BreakthroughMenu
extends GameMenu
## Đột phá cảnh giới (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 6 và 7): hỏi lại một lần thay cho trận
## Thiên Kiếp, rồi chọn một trong ba Thiên Phú. Chọn xong mới đổi thật, nên lùi lại lúc nào cũng không mất
## gì. Mở khi còn cảnh giới kế tiếp; điều kiện vật phẩm do nơi mở xét.

## Vừa đột phá xong; nơi mở màn này tiêu Tinh Hạch lúc đó (S10).
signal advanced

## Vừa bấm đồng ý xong thì các Thiên Phú ngủ chừng này giây, để bấm liền tay không chọn nhầm cái đầu.
const LOCK_TIME := 0.4

var _target: RealmData
# Lần bày Thiên Phú thứ mấy, để bộ đếm của lần trước không mở khóa cho lần này
var _round := 0

@onready var _title: Label = %Title
@onready var _ask: Control = %Ask
@onready var _ask_note: Label = %AskNote
@onready var _changes: GridContainer = %Changes
@onready var _accept: Button = %Accept
@onready var _later: Button = %Later
@onready var _choose: Control = %Choose
@onready var _talents: VBoxContainer = %Talents


func _setup() -> void:
	first_focus = _accept
	_accept.pressed.connect(_on_accepted)
	_later.pressed.connect(close)


func open() -> void:
	_target = GameState.next_realm()
	_title.text = tr("Đột phá %s") % tr(_target.name)
	for child: Node in _changes.get_children():
		_changes.remove_child(child)
		child.queue_free()
	_add_change(tr("Trần thuộc tính"), GameState.attribute_cap(), _target.attribute_cap)
	_add_change(tr("Tâm Khiếu"), GameState.spell_slots(), GameState.spell_slots() + _target.spell_slots_bonus)
	_add_change(tr("Ô ngọc bội"), GameState.talisman_slots(),
			GameState.talisman_slots() + _target.talisman_slots_bonus)
	var choices := GameState.talent_options(_target).size()
	_ask_note.visible = choices > 0
	_ask_note.text = "%s\n%s" % [
			tr("Đột phá xong thì được chọn một trong %d Thiên Phú.") % choices,
			tr("Những cái còn lại sẽ không trở lại nữa.")]
	_show_page(_ask)
	super()


## Đang chọn Thiên Phú thì lùi về câu hỏi trước.
func _go_back() -> void:
	if _choose.visible:
		_show_page(_ask)
		_accept.grab_focus()
		AudioManager.play_ui(UiSound.BACK)
	else:
		close()


func _show_page(page: Control) -> void:
	for each: Control in [_ask, _choose]:
		each.visible = each == page


func _on_accepted() -> void:
	var options := GameState.talent_options(_target)
	if options.is_empty():
		_advance(&"")
		return
	for child: Node in _talents.get_children():
		_talents.remove_child(child)
		child.queue_free()
	for id: StringName in options:
		var talent := Database.get_data(id) as TalentData
		var button := Button.new()
		button.text = "%s\n%s" % [tr(talent.name), StatText.talent(talent)]
		button.disabled = true
		button.pressed.connect(_advance.bind(id))
		_talents.add_child(button)
	UiSound.attach(_talents)
	_show_page(_choose)
	(_talents.get_child(0) as Button).grab_focus()
	_round += 1
	var this_round := _round
	await get_tree().create_timer(LOCK_TIME, true, false, true).timeout
	if this_round != _round:
		return
	for child: Node in _talents.get_children():
		(child as Button).disabled = false


func _advance(talent_id: StringName) -> void:
	if GameState.advance_realm(talent_id):
		close()
		advanced.emit()


func _add_change(title: String, from: int, to: int) -> void:
	var name_label := Label.new()
	name_label.text = title
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_changes.add_child(name_label)
	var value := Label.new()
	value.text = str(to) if from == to else "%d → %d" % [from, to]
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if from != to:
		value.theme_type_variation = &"StrongLabel"
	_changes.add_child(value)
