class_name SpellMenu
extends GameMenu
## Tâm Khiếu ở Linh Đài (docs/dac-ta/trang-bi-va-che-tao.md, mục 2 và 6): lắp, tháo phép đã học. Lắp thì
## phép tự vào một ô trống của vòng chọn.

@export var player: Player

var _rows: Dictionary[StringName, ItemRow] = {}

@onready var _count: Label = %Count
@onready var _row_box: VBoxContainer = %Rows
@onready var _empty: Label = %Empty
@onready var _details: ItemDetails = %Details
@onready var _message: Label = %Message
@onready var _back: Button = %Back


func _setup() -> void:
	_back.pressed.connect(close)


func open() -> void:
	_details.player = player
	_message.text = ""
	_details.show_empty("", "")
	_rows.clear()
	for child: Node in _row_box.get_children():
		_row_box.remove_child(child)
		child.queue_free()
	for item: ItemInstance in GameState.inventory.sorted(&"skill"):
		var spell := item.data() as SkillData
		if spell == null or spell.kind != &"spell":
			continue
		var row := ItemRow.new()
		row.focus_entered.connect(_on_row_focused.bind(spell))
		row.pressed.connect(_on_row_pressed.bind(spell))
		_row_box.add_child(row)
		_rows[spell.id] = row
	UiSound.attach(_row_box)
	_empty.visible = _rows.is_empty()
	first_focus = _back if _rows.is_empty() else _rows.values()[0] as Control
	_refresh()
	super()


func _refresh() -> void:
	_count.text = tr("Đã dùng %d trong %d khiếu") % [GameState.used_spell_slots(), GameState.spell_slots()]
	for id: StringName in _rows:
		var spell := Database.get_data(id) as SkillData
		var note := tr("%d khiếu") % spell.slots
		if GameState.spells.has(id):
			note = "%s %s" % [ItemSlot.MARK, tr("Đã lắp")]
		_rows[id].show_text(spell.icon, tr(spell.name), note)


func _on_row_focused(spell: SkillData) -> void:
	_message.text = player.loadout.spell_refusal(spell)
	_details.show_data(spell)


func _on_row_pressed(spell: SkillData) -> void:
	if GameState.spells.has(spell.id):
		GameState.unequip_spell(spell.id)
		_message.text = tr("Đã tháo %s.") % tr(spell.name)
	elif GameState.equip_spell(spell.id):
		var index := GameState.radial.find(spell.id)
		_message.text = tr("Đã lắp vào ô %d của vòng chọn.") % (index + 1) if index >= 0 else (
				tr("Đã lắp. Vòng chọn đang đầy, vào Túi Càn Khôn để gán ô."))
	else:
		_message.text = tr("Không còn đủ Tâm Khiếu, tháo bớt một phép trước.")
		AudioManager.play_ui.call_deferred(UiSound.REFUSED)
	_refresh()
