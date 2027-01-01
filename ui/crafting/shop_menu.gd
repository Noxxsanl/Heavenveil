class_name ShopMenu
extends ListMenu
## Cửa hàng (docs/dac-ta/trang-bi-va-che-tao.md, mục 9): hai tab Mua, Bán. Bán đồ đã cường hóa hoặc trên phẩm
## thấp nhất thì hỏi lại một lần.

const COINS := preload("res://audio/sfx/ui_mua_ban.wav")
## Nút tương tác và nút sang tab là một phím: mới mở chừng này giây thì chưa nhận, kẻo bấm đúp là sang tab Bán.
const TAB_LOCK := 0.3

var vendor: VendorData

var _selling := false
var _amount: ChoiceButton
var _count := 1
# uid của món vừa hỏi lại; bấm lần nữa là bán thật
var _asked := 0
var _open_time := 0.0

@onready var _tab_line: Control = %TabLine
@onready var _tab_name: Label = %TabName
@onready var _tab_keys: Label = %TabKeys


func _setup() -> void:
	super()
	_tab_line.show()
	_amount = _add_option(tr("Số lượng"))
	_amount.chosen.connect(_on_amount_chosen)


func _process(delta: float) -> void:
	if visible:
		_open_time += delta


func open() -> void:
	_open_time = 0.0
	_selling = false
	_count = 1
	_asked = 0
	_name_tab()
	super()


func _unhandled_input(event: InputEvent) -> void:
	if visible and not BugReport.is_open() and (
			event.is_action_pressed(&"ui_tab_next") or event.is_action_pressed(&"ui_tab_prev")):
		get_viewport().set_input_as_handled()
		if _open_time < TAB_LOCK:
			return
		_selling = not _selling
		_entries = []
		_index = -1
		_count = 1
		_asked = 0
		_message.text = ""
		_name_tab()
		_set_working(false)
		_fill()
		_list_focus().grab_focus()
		return
	super(event)


func _name_tab() -> void:
	_tab_name.text = tr("Bán") if _selling else tr("Mua")
	_tab_keys.text = "%s / %s: %s" % [
			InputPrompt.name_of(&"ui_tab_prev"), InputPrompt.name_of(&"ui_tab_next"),
			tr("sang mua") if _selling else tr("sang bán")]


func _empty_text() -> String:
	return tr("Không có món nào bán được.") if _selling else tr("Hết hàng.")


func _list_entries() -> Array:
	var result: Array = []
	if not _selling:
		result.append_array(vendor.entries)
		return result
	for item: ItemInstance in GameState.inventory.sorted():
		if GameState.can_sell(item.uid):
			result.append(item)
	return result


func _paint_row(row: ItemRow, entry: Variant) -> void:
	if entry is ItemInstance:
		var item := entry as ItemInstance
		row.show_text(item.data().icon, ItemText.title(item) + (
				" ×%d" % item.count if item.count > 1 else ""),
				ItemText.join([ItemText.rank(item), StatText.number(GameState.sell_price(item.data()))]))
		return
	var goods := entry as VendorEntry
	var data := Database.get_data(goods.item) as ItemData
	var note := StatText.number(GameState.price_of(goods))
	if _is_learned(data):
		note = tr("Đã học")
	elif _most_to_buy(goods, false) == 0:
		note = tr("Hết")
	row.show_text(data.icon, tr(data.name), note)


func _show_entry(entry: Variant) -> void:
	if entry is ItemInstance:
		_show_sale(entry as ItemInstance)
		return
	var goods := entry as VendorEntry
	var data := Database.get_data(goods.item) as ItemData
	_details.show_data(data)
	var left := GameState.stock_left(vendor, goods.item)
	_add_line(_changes, tr("Còn hàng"), tr("Không giới hạn") if left == VendorEntry.UNLIMITED else str(left))
	_add_line(_changes, tr("Đang có"), str(GameState.count_of(goods.item)))
	if _most_to_buy(goods, false) == 0:
		return
	var most := maxi(_most_to_buy(goods, true), 1)
	_count = mini(_count, most)
	if most > 1:
		_offer_amount(_amount, most, _count)
	_show_cost(_price(goods), tr("Giá"))
	_offer_action(tr("Mua"))


func _why_nothing(entry: Variant) -> String:
	var data := Database.get_data((entry as VendorEntry).item) as ItemData
	return tr("Đã học rồi.") if _is_learned(data) else tr("Đã bán hết.")


func _act(entry: Variant) -> String:
	if entry is ItemInstance:
		return _sell(entry as ItemInstance)
	var goods := entry as VendorEntry
	if not GameState.buy(vendor.id, goods.item, _count):
		return lacking(_price(goods))
	_message.text = tr("Đã mua %s ×%d.") % [tr((Database.get_data(goods.item) as ItemData).name), _count]
	_count = 1
	AudioManager.play_ui.call_deferred(COINS)
	return ""


func _sell(item: ItemInstance) -> String:
	if (item.enhance > 0 or item.grade > 0) and _asked != item.uid:
		_asked = item.uid
		_action.text = tr("Bán thật")
		return tr("Bán rồi không mua lại được. Bấm lần nữa để bán.")
	var earned := GameState.sell_price(item.data()) * _count
	var title := ItemText.title(item)
	if not GameState.sell(item.uid, _count):
		return tr("Không bán được món này.")
	_message.text = tr("Đã bán %s, được %s Linh Thạch.") % [title, StatText.number(earned)]
	_count = 1
	_asked = 0
	AudioManager.play_ui.call_deferred(COINS)
	return ""


func _show_sale(item: ItemInstance) -> void:
	_details.show_item(item)
	_count = mini(_count, mini(item.count, GameState.BALANCE.craft_batch_max))
	if item.count > 1:
		_offer_amount(_amount, mini(item.count, GameState.BALANCE.craft_batch_max), _count)
	_add_line(_changes, tr("Được"), tr("%s Linh Thạch") % StatText.number(
			GameState.sell_price(item.data()) * _count))
	_offer_action(tr("Bán"))


func _price(goods: VendorEntry) -> CraftCost:
	return CraftCost.create({}, GameState.price_of(goods) * _count)


func _is_learned(data: ItemData) -> bool:
	if data is BookData:
		return not GameState.can_read(data as BookData)
	return data.is_unique() and GameState.has_item(data.id)


## Mua thêm được mấy món; with_money thì xét cả tiền. 0 là hết hàng, hoặc đã học.
func _most_to_buy(goods: VendorEntry, with_money: bool) -> int:
	var data := Database.get_data(goods.item) as ItemData
	var most := GameState.BALANCE.craft_batch_max
	if data.is_unique():
		most = 0 if _is_learned(data) else 1
	var left := GameState.stock_left(vendor, goods.item)
	if left != VendorEntry.UNLIMITED:
		most = mini(most, left)
	if with_money:
		most = mini(most, floori(float(GameState.linh_thach) / GameState.price_of(goods)))
	return most


func _on_amount_chosen(value: int) -> void:
	_count = value
	_asked = 0
	_refresh()


func _on_row_focused(index: int) -> void:
	var was_asked := _asked != 0
	_asked = 0
	if index != _index:
		_count = 1
	elif was_asked:
		_refresh()
	super(index)


func _leave_work() -> void:
	_asked = 0
	super()
	_refresh()
