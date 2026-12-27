class_name AlchemyMenu
extends ListMenu
## Đan Phòng (docs/dac-ta/trang-bi-va-che-tao.md, mục 8): chọn đan, chọn chất lượng, chọn số lượng, xem nguyên
## liệu "có / cần" rồi luyện. Ba chất lượng của một viên đan là ba công thức chung output.

const BREW := preload("res://audio/sfx/sfx_luyen_dan.wav")

var _quality_choice: ChoiceButton
var _amount: ChoiceButton
var _quality := 0
var _times := 1


func _setup() -> void:
	super()
	_quality_choice = _add_option(tr("Chất lượng"))
	_quality_choice.chosen.connect(_on_quality_chosen)
	_amount = _add_option(tr("Số lượng"))
	_amount.chosen.connect(_on_amount_chosen)


func open() -> void:
	_quality = 0
	_times = 1
	super()


func _empty_text() -> String:
	return tr("Chưa biết đan phương nào.")


## Mỗi món làm ra được một dòng: ID của nó.
func _list_entries() -> Array:
	var result: Array = []
	for id: StringName in Database.ids("rcp_"):
		var recipe := Database.get_data(id) as RecipeData
		if (
				recipe.station == RecipeData.ALCHEMY and GameState.is_known(recipe)
				and not result.has(recipe.output)):
			result.append(recipe.output)
	result.sort_custom(func(a: StringName, b: StringName) -> bool:
		return _order(a) < _order(b))
	return result


func _paint_row(row: ItemRow, entry: Variant) -> void:
	var item := Database.get_data(entry as StringName) as ItemData
	row.show_text(item.icon, tr(item.name), "×%d" % GameState.count_of(item.id))


func _show_entry(entry: Variant) -> void:
	var recipes := _recipes_of(entry as StringName)
	_quality = clampi(_quality, 0, recipes.size() - 1)
	var recipe := recipes[_quality]
	_details.show_data(Database.get_data(recipe.output) as ItemData, recipe.quality)
	if recipes.size() > 1:
		var values: Array = range(recipes.size())
		var names: Array[String] = []
		for each: RecipeData in recipes:
			names.append(tr(ItemText.QUALITIES[each.quality]))
		_offer_choice(_quality_choice, values, names, _quality)
	var most := affordable_times(CraftCost.of(recipe))
	_times = mini(_times, most)
	_offer_amount(_amount, most, _times)
	_show_cost(CraftCost.of(recipe).times(_times), tr("Cần"))
	_offer_action(tr("Luyện đan"))


func _act(entry: Variant) -> String:
	var recipe := _recipes_of(entry as StringName)[_quality]
	if not GameState.craft(recipe.id, _times):
		return lacking(CraftCost.of(recipe).times(_times))
	_message.text = tr("Luyện được %s ×%d.") % [
			tr((Database.get_data(recipe.output) as ItemData).name), recipe.output_count * _times]
	_times = 1
	AudioManager.play_ui.call_deferred(BREW)
	return ""


## Các công thức đã biết ra món này, từ hạ tới thượng phẩm.
func _recipes_of(output: StringName) -> Array[RecipeData]:
	var result: Array[RecipeData] = []
	for id: StringName in Database.ids("rcp_"):
		var recipe := Database.get_data(id) as RecipeData
		if (
				recipe.output == output and recipe.station == RecipeData.ALCHEMY
				and GameState.is_known(recipe)):
			result.append(recipe)
	result.sort_custom(func(a: RecipeData, b: RecipeData) -> bool: return a.quality < b.quality)
	return result


## Đan trước, dược dẫn sau, rồi theo giá.
func _order(id: StringName) -> int:
	var item := Database.get_data(id) as ConsumableData
	return item.price + (1000000 if item.kind == &"additive" else 0) + (500000 if item.price == 0 else 0)


func _on_quality_chosen(value: int) -> void:
	_quality = value
	_refresh()


func _on_amount_chosen(value: int) -> void:
	_times = value
	_refresh()


func _on_row_focused(index: int) -> void:
	if index != _index:
		_times = 1
	super(index)
