class_name InventoryMenu
extends GameMenu
## Túi Càn Khôn (docs/dac-ta/trang-bi-va-che-tao.md, mục 1 và 6): chín tab theo loại, lưới món đồ, phần xem
## kỹ. Bấm vào một món thì hiện các việc làm được với nó: mặc, cởi, gán vào vòng chọn, dùng, đọc.

## Món phải uống, phải ném bằng động tác của nhân vật: menu Tạm dừng đóng lại rồi cho dùng.
signal used(item: ItemInstance)

const EQUIP_SOUND := preload("res://audio/sfx/ui_trang_bi.wav")
const READ_SOUND := preload("res://audio/sfx/ui_doc_sach.wav")

@export var player: Player

var _category := Inventory.CATEGORIES[0]
var _tabs: Dictionary[StringName, ItemSlot] = {}
# uid → ô của món trong tab đang mở
var _slots: Dictionary[int, ItemSlot] = {}
# Món đứng gần nhất; null là tab trống
var _chosen: ItemInstance

@onready var _tab_box: HBoxContainer = %Tabs
@onready var _tab_name: Label = %TabName
@onready var _tab_keys: Label = %TabKeys
@onready var _grid: GridContainer = %Grid
@onready var _empty: Label = %Empty
@onready var _details: ItemDetails = %Details
@onready var _actions: VBoxContainer = %Actions
@onready var _browse_page: Control = %BrowsePage
@onready var _assign_page: Control = %AssignPage
@onready var _assign_title: Label = %AssignTitle
@onready var _ring: RadialRing = %Ring
@onready var _message: Label = %Message
@onready var _back: Button = %Back


func _setup() -> void:
	first_focus = _back
	for category: StringName in Inventory.CATEGORIES:
		var tab := ItemSlot.new()
		tab.show_item(ItemText.CATEGORY_ICONS[category])
		tab.focus_mode = Control.FOCUS_NONE
		tab.pressed.connect(_open_tab.bind(category))
		_tab_box.add_child(tab)
		_tabs[category] = tab
	_ring.pressed.connect(_on_ring_pressed)
	_back.pressed.connect(_go_back)


func open() -> void:
	_details.player = player
	super()
	_open_tab(_category)


func _unhandled_input(event: InputEvent) -> void:
	if visible and _browse_page.visible and not BugReport.is_open():
		var step := int(event.is_action_pressed(&"ui_tab_next")) - int(event.is_action_pressed(&"ui_tab_prev"))
		if step != 0:
			get_viewport().set_input_as_handled()
			var index := Inventory.CATEGORIES.find(_category) + step
			_open_tab(Inventory.CATEGORIES[posmod(index, Inventory.CATEGORIES.size())])
			return
	super(event)


## Lùi từng bước: chọn ô vòng chọn → các việc → lưới → đóng.
func _go_back() -> void:
	if _assign_page.visible:
		_show_page(_browse_page)
		_offer_actions()
	elif _actions.visible:
		_focus_chosen()
	else:
		close()
		return
	AudioManager.play_ui(UiSound.BACK)


func _open_tab(category: StringName) -> void:
	_category = category
	_chosen = null
	_message.text = ""
	_show_page(_browse_page)
	_tab_name.text = tr(ItemText.CATEGORIES[category])
	_tab_keys.text = "%s / %s" % [
			InputPrompt.name_of(&"ui_tab_prev"), InputPrompt.name_of(&"ui_tab_next")]
	for each: StringName in _tabs:
		_tabs[each].set_chosen(each == category)
	_fill_grid()
	_focus_chosen()


## Dựng lại lưới theo túi đồ lúc này.
func _fill_grid() -> void:
	_slots.clear()
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for item: ItemInstance in GameState.inventory.sorted(_category):
		var slot := ItemSlot.new()
		var worn := GameState.slot_of(item.uid) != &"" or GameState.spells.has(item.data_id)
		slot.show_item(item.data().icon, str(item.count) if item.data().is_stackable() else "", worn)
		slot.focus_entered.connect(_on_item_focused.bind(item))
		slot.pressed.connect(_on_item_pressed.bind(item))
		_grid.add_child(slot)
		_slots[item.uid] = slot
	UiSound.attach(_grid)
	_empty.visible = _slots.is_empty()


## Đứng lại ở món vừa chọn; món đó không còn thì về món đầu.
func _focus_chosen() -> void:
	_actions.hide()
	_lock_grid(false)
	if _slots.is_empty():
		_details.show_empty("", "")
		_back.grab_focus()
		return
	var uid := _chosen.uid if _chosen != null and _slots.has(_chosen.uid) else _slots.keys()[0] as int
	_slots[uid].grab_focus()


func _on_item_focused(item: ItemInstance) -> void:
	_chosen = item
	_message.text = ""
	_actions.hide()
	_details.show_item(item)


func _on_item_pressed(item: ItemInstance) -> void:
	# Lưới đang khóa thì ô không nhận focus, nhưng bấm thẳng vào vẫn là đổi sang món đó
	_on_item_focused(item)
	_offer_actions()


## Đang chọn việc cho một món thì chuột rê qua ô khác không đổi món.
func _lock_grid(locked: bool) -> void:
	for slot: ItemSlot in _slots.values():
		slot.focus_mode = Control.FOCUS_NONE if locked else Control.FOCUS_ALL


## Hiện các việc làm được với món đang chọn.
func _offer_actions() -> void:
	for child: Node in _actions.get_children():
		_actions.remove_child(child)
		child.queue_free()
	var item := _chosen.data()
	var worn := GameState.slot_of(_chosen.uid)
	if worn != &"":
		_add_action(tr("Cởi ra"), _take_off.bind(worn))
	var fitting: Array[StringName] = []
	for slot: StringName in StatNames.EQUIP_SLOTS:
		if slot != worn and item.fits(slot) and GameState.is_slot_open(slot):
			fitting.append(slot)
	for slot: StringName in fitting:
		_add_action(tr("Mặc vào: %s") % tr(ItemText.SLOTS[slot]), _put_on.bind(slot))
	if item is ConsumableData and (item as ConsumableData).is_usable_in_fight():
		_add_action(tr("Dùng"), _use)
	if GameState.can_read(item as BookData):
		_add_action(tr("Đọc"), _read)
	if GameState.can_assign(item.id):
		_add_action(tr("Gán vào vòng chọn"), _open_assign_page)
	if _actions.get_child_count() == 0:
		_focus_chosen()
		_message.text = _why_nothing(item)
		AudioManager.play_ui.call_deferred(UiSound.REFUSED)
		return
	UiSound.attach(_actions)
	_actions.show()
	_lock_grid(true)
	(_actions.get_child(0) as Button).grab_focus()


## Món không làm gì được ở đây thì nói phải dùng nó ở đâu.
func _why_nothing(item: ItemData) -> String:
	if item is SkillData:
		return tr("Lắp phép ở Linh Đài, mục Tâm Khiếu.") if (item as SkillData).kind == &"spell" else (
				tr("Lắp vào vũ khí ở Linh Đài, mục Bí Kỹ."))
	if item is BookData:
		return tr("Đã học rồi. Cuốn này đem bán được.")
	if item is InnerArtData:
		return tr("Đổi tâm pháp ở Linh Đài, mục Tâm Pháp.")
	if item is ConsumableData:
		return tr("Dùng ở Linh Đài.")
	return tr("Món này không dùng trực tiếp được.")


func _add_action(text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.pressed.connect(action)
	_actions.add_child(button)


func _put_on(slot: StringName) -> void:
	GameState.equip(_chosen.uid, slot)
	_after_change()


func _take_off(slot: StringName) -> void:
	GameState.unequip(slot)
	_after_change()


func _after_change() -> void:
	AudioManager.play_ui.call_deferred(EQUIP_SOUND)
	_fill_grid()
	_focus_chosen()


## Túi Linh Thạch thì mở ngay tại chỗ; đan thì phải uống ngoài kia.
func _use() -> void:
	var item := _chosen.data()
	var reason := player.skills.refusal(item)
	if reason != "":
		_message.text = reason
		AudioManager.play_ui.call_deferred(UiSound.REFUSED)
		return
	if (item as ConsumableData).kind != &"bag":
		used.emit(_chosen)
		return
	player.skills.use(item, _chosen.uid)
	_fill_grid()
	_focus_chosen()
	_message.text = tr("Linh Thạch: %s") % StatText.number(GameState.linh_thach)


## Đọc sách: mất sách, học được mãi; còn chỗ thì nó tự lắp vào, và nói cách dùng ngay.
func _read() -> void:
	var learned := GameState.lesson_of(_chosen.data() as BookData)
	var result := GameState.read_book(_chosen.uid)
	if result == GameState.BookResult.REFUSED:
		return
	AudioManager.play_ui.call_deferred(READ_SOUND)
	_fill_grid()
	_focus_chosen()
	_message.text = _how_to_use(learned, result == GameState.BookResult.READY)


func _how_to_use(learned: ItemData, is_ready: bool) -> String:
	var title := tr(learned.name)
	if learned is InnerArtData:
		return tr("Đã học và đang vận dụng %s.") % title if is_ready else (
				tr("Đã học %s. Đổi tâm pháp ở Linh Đài, mục Tâm Pháp.") % title)
	if (learned as SkillData).kind == &"spell":
		return tr("Đã học %s và lắp vào Tâm Khiếu.") % title if is_ready else (
				tr("Đã học %s. Lắp phép ở Linh Đài, mục Tâm Khiếu.") % title)
	if not is_ready:
		return tr("Đã học %s. Lắp vào vũ khí ở Linh Đài, mục Bí Kỹ.") % title
	if player.loadout.art_2 != learned:
		return tr("Đã học %s và lắp vào vũ khí đang cầm.") % title
	return tr("Đã học %s: nhấn nút %s để dùng.") % [title, InputPrompt.name_of(&"art_2")] if ArtSelector.has_own_button() else (
			tr("Đã học %s: giữ nút %s để dùng.") % [title, InputPrompt.name_of(&"art")])


func _open_assign_page() -> void:
	_assign_title.text = tr("Đặt %s vào ô nào?") % tr(_chosen.data().name)
	_show_page(_assign_page)
	UiSound.attach(_ring)
	var index := GameState.radial.find(_chosen.data_id)
	if index < 0:
		index = maxi(GameState.radial.find(&""), 0)
	_ring.refresh()
	_ring.slots[index].grab_focus()


func _on_ring_pressed(index: int) -> void:
	GameState.assign_radial(index, _chosen.data_id)
	AudioManager.play_ui.call_deferred(EQUIP_SOUND)
	_show_page(_browse_page)
	_focus_chosen()
	_message.text = tr("%s: ô %d của vòng chọn.") % [tr(_chosen.data().name), index + 1]


func _show_page(page: Control) -> void:
	for each: Control in [_browse_page, _assign_page]:
		each.visible = each == page
