class_name ArtMenu
extends GameMenu
## Bí Kỹ và Phú Linh ở Linh Đài (docs/dac-ta/trang-bi-va-che-tao.md, mục 5; docs/dac-ta/cong-phap.md, mục 2):
## chọn vũ khí bên trái, rồi đổi hai ô Bí Kỹ, Phú Linh của nó ở giữa. Giai đoạn 2 đổi Phú Linh chưa tốn gì.

const EQUIP_SOUND := preload("res://audio/sfx/ui_trang_bi.wav")

@export var player: Player

# Vũ khí đang xem; và đang chọn Bí Kỹ, Phú Linh cho nó
var _weapon: ItemInstance
var _browsing := false
var _rows: Dictionary[int, ItemRow] = {}
var _affinity := ChoiceButton.new()
# Đang lắp vào ô nào: 0 là chiêu 1, 1 là chiêu 2
var _slot := 0
var _slots := ChoiceButton.new()

@onready var _weapon_box: VBoxContainer = %Weapons
@onready var _art_title: Label = %ArtTitle
@onready var _art_box: VBoxContainer = %Arts
@onready var _affinity_box: VBoxContainer = %AffinityBox
@onready var _affinity_note: Label = %AffinityNote
@onready var _details: ItemDetails = %Details
@onready var _message: Label = %Message
@onready var _back: Button = %Back


func _setup() -> void:
	var ids: Array = [&""]
	var names: Array[String] = [tr("Không phú linh")]
	for id: StringName in Database.ids("aff_"):
		ids.append(id)
		names.append(tr((Database.get_data(id) as AffinityData).name))
	_affinity.setup(ids, names, &"")
	_affinity.chosen.connect(_on_affinity_chosen)
	_affinity.focus_entered.connect(_on_affinity_focused)
	_affinity_box.add_child(_affinity)
	_affinity_box.move_child(_affinity, 1)
	_slots.setup([0, 1], [tr("Ô 1: bấm"), tr("Ô 2: giữ")] as Array[String], 0)
	_slots.chosen.connect(_on_slot_chosen)
	_slots.focus_entered.connect(_on_slots_focused)
	_art_title.add_sibling(_slots)
	_back.pressed.connect(_go_back)


func open() -> void:
	_details.player = player
	_browsing = false
	_slot = 0
	_slots.setup([0, 1], [tr("Ô 1: bấm"), tr("Ô 2: nút riêng") if ArtSelector.has_own_button() else tr("Ô 2: giữ")] as Array[String], 0)
	_message.text = ""
	_rows.clear()
	_clear(_weapon_box)
	for item: ItemInstance in GameState.inventory.sorted(&"weapon"):
		var row := ItemRow.new()
		row.focus_entered.connect(_on_weapon_focused.bind(item))
		row.pressed.connect(_on_weapon_pressed.bind(item))
		_weapon_box.add_child(row)
		_rows[item.uid] = row
	UiSound.attach(_weapon_box)
	_refresh_rows()
	first_focus = _back if _rows.is_empty() else _rows.values()[0] as Control
	if _rows.is_empty():
		# Lần mở trước có thể còn để lại Bí Kỹ của vũ khí cũ
		_weapon = null
		_clear(_art_box)
		_affinity_note.text = ""
		_details.show_empty(tr("Tay không"), tr("Chưa có vũ khí nào để lắp."), ItemText.BARE_HANDS_ICON)
	super()


func _go_back() -> void:
	if not _browsing:
		close()
		return
	_browsing = false
	_refresh_rows()
	_rows[_weapon.uid].grab_focus()
	AudioManager.play_ui(UiSound.BACK)


func _refresh_rows() -> void:
	for uid: int in _rows:
		var item := GameState.inventory.find(uid)
		var slot := GameState.slot_of(uid)
		_rows[uid].show_text(item.data().icon, ItemText.title(item),
				"" if slot == &"" else "%s %s" % [ItemSlot.MARK, tr(ItemText.SLOTS[slot])])
		_rows[uid].set_locked(_browsing)
	# Túi không có vũ khí nào thì cũng không đứng vào nút Phú Linh được
	for button: ChoiceButton in [_slots, _affinity]:
		button.disabled = _rows.is_empty()
		button.focus_mode = Control.FOCUS_NONE if _rows.is_empty() else Control.FOCUS_ALL


func _on_weapon_focused(item: ItemInstance) -> void:
	_weapon = item
	_message.text = ""
	_details.show_item(item)
	_affinity.show_value(item.affinity)
	_describe_affinity()
	_fill_arts()


func _on_weapon_pressed(item: ItemInstance) -> void:
	if item != _weapon:
		_on_weapon_focused(item)
	_browsing = true
	_refresh_rows()
	var target: Control = _affinity
	if _art_box.get_child_count() > 0:
		target = _art_box.get_child(0) as Control
	target.grab_focus()


## Các Bí Kỹ lắp được vào vũ khí đang xem; không có thì ghi một dòng chữ.
func _fill_arts() -> void:
	_clear(_art_box)
	for id: StringName in GameState.art_options(_weapon.uid):
		var art := Database.get_data(id) as SkillData
		var row := ItemRow.new()
		var note := ""
		for slot: int in GameState.ART_SLOTS:
			if _weapon.art_at(slot) == id:
				note = "%s %s" % [ItemSlot.MARK, tr("Ô %d") % (slot + 1)]
		row.show_text(art.icon, tr(art.name), note)
		row.focus_entered.connect(_on_art_focused.bind(art))
		row.pressed.connect(_on_art_pressed.bind(art))
		_art_box.add_child(row)
	UiSound.attach(_art_box)
	if _art_box.get_child_count() == 0:
		_message.text = tr("Chưa học Bí Kỹ nào hợp với vũ khí này.")


func _on_art_focused(art: SkillData) -> void:
	_lock_weapons()
	_message.text = ""
	_details.show_data(art)


func _on_art_pressed(art: SkillData) -> void:
	if not GameState.set_art(_weapon.uid, art.id, _slot):
		_message.text = tr("Bí Kỹ của thần binh không đổi được.")
		AudioManager.play_ui.call_deferred(UiSound.REFUSED)
		return
	AudioManager.play_ui.call_deferred(EQUIP_SOUND)
	_fill_arts()
	(_art_box.get_child(GameState.art_options(_weapon.uid).find(art.id)) as Control).grab_focus()
	_message.text = tr("Đã lắp %s vào ô %d của %s.") % [tr(art.name), _slot + 1, tr(_weapon.data().name)]


func _on_slots_focused() -> void:
	_lock_weapons()
	_message.text = ""
	_details.show_item(_weapon)


func _on_slot_chosen(slot: int) -> void:
	_slot = slot


func _on_affinity_focused() -> void:
	_lock_weapons()
	_message.text = ""
	_details.show_item(_weapon)


func _on_affinity_chosen(id: StringName) -> void:
	GameState.set_affinity(_weapon.uid, id)
	AudioManager.play_ui.call_deferred(EQUIP_SOUND)
	_details.show_item(_weapon)
	_describe_affinity()


func _describe_affinity() -> void:
	var affinity := _weapon.affinity_data()
	_affinity_note.text = tr("Giữ nguyên như lúc rèn.") if affinity == null else tr(affinity.description)


func _lock_weapons() -> void:
	if not _browsing:
		_browsing = true
		_refresh_rows()


func _clear(box: Container) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()
