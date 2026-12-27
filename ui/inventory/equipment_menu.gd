class_name EquipmentMenu
extends GameMenu
## Bảng trang bị (docs/dac-ta/trang-bi-va-che-tao.md, mục 2 và 3): bên trái là các ô, ở giữa là những món
## mặc được vào ô đang đứng, bên phải là món đang xem và chỉ số thay đổi thế nào. Chọn một ô thì các ô khóa
## lại, chọn xong món hoặc lùi ra mới mở.

const EQUIP_SOUND := preload("res://audio/sfx/ui_trang_bi.wav")

@export var player: Player

# Ô đang đứng; và đang chọn món cho nó
var _slot := StatNames.EQUIP_SLOTS[0]
var _browsing := false
var _rows: Dictionary[StringName, ItemRow] = {}

@onready var _row_box: VBoxContainer = %Rows
@onready var _candidates: GridContainer = %Candidates
@onready var _empty: Label = %Empty
@onready var _details: ItemDetails = %Details
@onready var _table: CompareTable = %Table
@onready var _message: Label = %Message
@onready var _back: Button = %Back


func _setup() -> void:
	for slot: StringName in StatNames.EQUIP_SLOTS:
		var row := ItemRow.new()
		row.focus_entered.connect(_on_row_focused.bind(slot))
		row.pressed.connect(_on_row_pressed.bind(slot))
		_row_box.add_child(row)
		_rows[slot] = row
	first_focus = _rows[_slot]
	_back.pressed.connect(_go_back)


func open() -> void:
	_details.player = player
	_table.player = player
	_browsing = false
	_message.text = ""
	_fill_rows()
	super()


func _go_back() -> void:
	if not _browsing:
		close()
		return
	_stop_browsing()
	AudioManager.play_ui(UiSound.BACK)


func _fill_rows() -> void:
	for slot: StringName in _rows:
		var row := _rows[slot]
		var item := GameState.equipped(slot)
		row.visible = GameState.is_slot_open(slot)
		row.set_locked(_browsing)
		var name_shown := "—"
		var icon: Texture2D = null
		if item != null:
			name_shown = ItemText.title(item)
			icon = item.data().icon
		elif slot in GameState.WEAPON_SLOTS:
			name_shown = tr("Tay không")
			icon = ItemText.BARE_HANDS_ICON
		var title := tr(ItemText.SLOTS[slot])
		if slot == GameState.active_weapon:
			title += tr(" (đang cầm)")
		row.show_text(icon, title, name_shown)


func _on_row_focused(slot: StringName) -> void:
	_slot = slot
	_message.text = ""
	_fill_candidates()
	_show_worn()


func _on_row_pressed(slot: StringName) -> void:
	# Bấm chuột thẳng sang ô khác trong lúc đang chọn món cho ô này
	if slot != _slot:
		_on_row_focused(slot)
	if _candidates.get_child_count() == 0:
		_message.text = tr("Chưa có món nào mặc được vào ô này.")
		AudioManager.play_ui.call_deferred(UiSound.REFUSED)
		return
	_browsing = true
	_fill_rows()
	(_candidates.get_child(0) as Control).grab_focus()


func _stop_browsing() -> void:
	_browsing = false
	_fill_rows()
	_rows[_slot].grab_focus()


## Các món vừa ô này; đang mặc món gì thì ô đầu tiên là cởi ra.
func _fill_candidates() -> void:
	for child: Node in _candidates.get_children():
		_candidates.remove_child(child)
		child.queue_free()
	var worn := GameState.equipped(_slot)
	if worn != null:
		var take_off := ItemSlot.new()
		take_off.text = "—"
		take_off.focus_entered.connect(_on_empty_focused)
		take_off.pressed.connect(_change_to.bind(0))
		_candidates.add_child(take_off)
	for item: ItemInstance in GameState.inventory.sorted():
		if not item.data().fits(_slot):
			continue
		var slot := ItemSlot.new()
		slot.show_item(item.data().icon, "", GameState.slot_of(item.uid) != &"")
		slot.focus_entered.connect(_on_candidate_focused.bind(item))
		slot.pressed.connect(_change_to.bind(item.uid))
		_candidates.add_child(slot)
	UiSound.attach(_candidates)
	_empty.visible = _candidates.get_child_count() == 0


func _on_candidate_focused(item: ItemInstance) -> void:
	_browse()
	_details.show_item(item)
	_message.text = _note_for(item)
	_table.show_change(GameState.equipment_after(item.uid, _slot))


func _on_empty_focused() -> void:
	_browse()
	_message.text = ""
	_details.show_empty(tr("Cởi ra"), tr("Để trống ô này."))
	_table.show_change(GameState.equipment_after(0, _slot))


## Rê chuột thẳng vào lưới mà chưa bấm ô bên trái thì cũng là đang chọn món cho ô đó.
func _browse() -> void:
	if not _browsing:
		_browsing = true
		_fill_rows()


## Món còn thiếu yêu cầu, hoặc đang mặc ở ô khác.
func _note_for(item: ItemInstance) -> String:
	var data := item.data()
	var needed: Dictionary[StringName, int] = {}
	if data is WeaponData:
		needed = (data as WeaponData).requirements
	elif data is CatalystData:
		needed = (data as CatalystData).requirements
	var lacking := ItemText.missing(needed, player.stats)
	if lacking != "":
		return tr("! %s: yếu đi và chậm hơn.") % lacking
	var worn := GameState.slot_of(item.uid)
	if worn != &"" and worn != _slot:
		return tr("Đang ở ô %s, chọn thì hai ô đổi chỗ.") % tr(ItemText.SLOTS[worn])
	return ""


func _change_to(uid: int) -> void:
	if uid == 0:
		GameState.unequip(_slot)
	else:
		GameState.equip(uid, _slot)
	AudioManager.play_ui.call_deferred(EQUIP_SOUND)
	_fill_candidates()
	_stop_browsing()


func _show_worn() -> void:
	var worn := GameState.equipped(_slot)
	if worn != null:
		_details.show_item(worn)
		_message.text = _note_for(worn)
	elif _slot in GameState.WEAPON_SLOTS:
		_details.show_empty(tr("Tay không"), tr("Đấm, đá, tầm ngắn; không có Bí Kỹ."), ItemText.BARE_HANDS_ICON)
	else:
		_details.show_empty(tr("Ô trống"), "")
	_table.show_change(GameState.equipment)
