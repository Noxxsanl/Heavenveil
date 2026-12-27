class_name CraftCost
extends RefCounted
## Giá của một việc chế tạo: nguyên liệu và Linh Thạch (docs/du-lieu.md, mục 5.7, 5.8). Tính ra ở đây, còn
## xét đủ hay thiếu và trừ thật thì GameState làm.

## Tiên phẩm chỉ lên theo truyện, nên không có giá.
const TIEN_GRADE := 5

var inputs: Dictionary[StringName, int] = {}
var linh_thach := 0


static func create(materials: Dictionary[StringName, int], price: int) -> CraftCost:
	var cost := CraftCost.new()
	cost.inputs = materials.duplicate()
	cost.linh_thach = price
	return cost


## Giá làm một lần theo công thức. Không để trong RecipeData: lớp này dính tới Database, mà importer nạp
## RecipeData trước khi có autoload.
static func of(recipe: RecipeData) -> CraftCost:
	return create(recipe.inputs, recipe.linh_thach)


## Giá lên cấp cường hóa kế tiếp; null là không phải vũ khí, hoặc đã tối đa của phẩm này.
static func enhance(instance: ItemInstance, balance: BalanceConfig) -> CraftCost:
	if not is_enhanceable(instance) or is_maxed(instance, balance):
		return null
	var at := instance.enhance
	return create({balance.enhance_material[at]: balance.enhance_material_count[at]}, balance.enhance_linh_thach[at])


## Giá lên phẩm kế tiếp; null là chưa cường hóa tối đa, hoặc phẩm kế là Tiên.
static func grade_up(instance: ItemInstance, balance: BalanceConfig) -> CraftCost:
	if not is_enhanceable(instance) or not is_maxed(instance, balance) or instance.grade + 1 >= TIEN_GRADE:
		return null
	var at := instance.grade
	return create({
		balance.grade_ore[at]: balance.grade_ore_count[at],
		balance.grade_core[at]: balance.grade_core_count[at],
	}, balance.grade_linh_thach[at])


## Giai đoạn 2 chỉ vũ khí nâng cấp được; pháp khí, pháp bảo để Giai đoạn 3.
static func is_enhanceable(instance: ItemInstance) -> bool:
	return instance != null and instance.data() is WeaponData


static func is_maxed(instance: ItemInstance, balance: BalanceConfig) -> bool:
	return instance.enhance >= balance.max_enhance[instance.grade]


## Giá của chừng này lần như vậy.
func times(amount: int) -> CraftCost:
	var total := CraftCost.create(inputs, linh_thach * amount)
	for id: StringName in total.inputs:
		total.inputs[id] *= amount
	return total
