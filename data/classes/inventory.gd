class_name Inventory
extends RefCounted
## Túi Càn Khôn: danh sách món đồ, gộp chồng, phân loại (docs/dac-ta/trang-bi-va-che-tao.md, mục 1). Không
## giới hạn trọng lượng, không biết món nào đang mặc: việc đó của GameState. Nơi khác chỉ đọc.

## Loại trong túi, theo thứ tự các tab.
const CATEGORIES: Array[StringName] = [
	&"weapon", &"armor", &"talisman", &"catalyst", &"tool", &"skill", &"consumable", &"material", &"key",
]

var items: Array[ItemInstance] = []
## Số của món kế tiếp; phải lưu, để không món nào trùng số với món đã mất.
var next_uid := 1


func clear() -> void:
	items.clear()
	next_uid = 1


## Bỏ vào túi, trả về số món thật sự thêm được. Món gộp được thì dồn vào chồng cùng phẩm, đầy max_stack
## thì mở chồng mới; món không gộp thì mỗi món một ô. Phép, Bí Kỹ, tâm pháp đã có rồi thì thôi. grade −1 là phẩm
## lúc nhặt được của dữ liệu gốc.
func add(item: ItemData, amount := 1, grade := -1) -> int:
	if amount <= 0 or (item.is_unique() and count_of(item.id) > 0):
		return 0
	var left := 1 if item.is_unique() else amount
	var added := left
	var final_grade := item.grade if grade < 0 else grade
	if item.is_stackable():
		for stack: ItemInstance in items:
			if stack.data_id == item.id and stack.grade == final_grade:
				var moved := clampi(item.max_stack - stack.count, 0, left)
				stack.count += moved
				left -= moved
	while left > 0:
		var size := mini(left, item.max_stack) if item.is_stackable() else 1
		items.append(ItemInstance.create(next_uid, item, size, final_grade))
		next_uid += 1
		left -= size
	return added


## Bớt từ đúng món này. Thiếu thì trả về false và không bớt gì.
func take(uid: int, amount := 1) -> bool:
	var instance := find(uid)
	if instance == null or amount <= 0 or instance.count < amount:
		return false
	instance.count -= amount
	if instance.count == 0:
		items.erase(instance)
	return true


## Bớt theo ID, chồng phẩm thấp dùng trước, chừa những món trong kept (đang mặc). Thiếu thì trả về false
## và không bớt gì.
func take_id(id: StringName, amount := 1, kept: Array[int] = []) -> bool:
	var stacks: Array[ItemInstance] = []
	var total := 0
	for instance: ItemInstance in items:
		if instance.data_id == id and not kept.has(instance.uid):
			stacks.append(instance)
			total += instance.count
	if amount <= 0 or total < amount:
		return false
	stacks.sort_custom(func(a: ItemInstance, b: ItemInstance) -> bool: return a.grade < b.grade)
	var left := amount
	for stack: ItemInstance in stacks:
		var part := mini(left, stack.count)
		if part > 0:
			take(stack.uid, part)
			left -= part
	return true


func find(uid: int) -> ItemInstance:
	for instance: ItemInstance in items:
		if instance.uid == uid:
			return instance
	return null


## Món đầu tiên có ID này; null là không có.
func first(id: StringName) -> ItemInstance:
	for instance: ItemInstance in items:
		if instance.data_id == id:
			return instance
	return null


## Chồng phẩm thấp nhất có ID này, là chồng take_id() lấy trước; null là không có.
func lowest(id: StringName) -> ItemInstance:
	var found: ItemInstance = null
	for instance: ItemInstance in items:
		if instance.data_id == id and (found == null or instance.grade < found.grade):
			found = instance
	return found


func count_of(id: StringName) -> int:
	var total := 0
	for instance: ItemInstance in items:
		if instance.data_id == id:
			total += instance.count
	return total


## Các món thuộc loại này, hoặc mọi món khi để rỗng, xếp theo loại → phẩm cao trước → tên.
func sorted(category: StringName = &"") -> Array[ItemInstance]:
	var result: Array[ItemInstance] = []
	for instance: ItemInstance in items:
		if category == &"" or category_of(instance.data()) == category:
			result.append(instance)
	result.sort_custom(_comes_before)
	return result


static func category_of(item: ItemData) -> StringName:
	if item is WeaponData:
		return &"weapon"
	if item is ArmorData:
		return &"armor"
	if item is TalismanData:
		return &"talisman"
	if item is CatalystData:
		return &"catalyst"
	if item is ToolData:
		return &"tool"
	if item is SkillData or item is BookData or item is InnerArtData:
		return &"skill"
	if item is ConsumableData:
		return &"consumable"
	return &"key" if item.id.begins_with("key_") else &"material"


## Dạng ghi vào file lưu.
func to_array() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for instance: ItemInstance in items:
		result.append(instance.to_dict())
	return result


## Đọc lại từ file lưu; món không còn dữ liệu thì bỏ qua.
func load_array(saved: Array, saved_next_uid: int) -> void:
	clear()
	for entry: Variant in saved:
		var instance := ItemInstance.from_dict(SaveReader.new(entry))
		if instance != null and find(instance.uid) == null:
			items.append(instance)
			next_uid = maxi(next_uid, instance.uid + 1)
	next_uid = maxi(next_uid, saved_next_uid)


static func _comes_before(a: ItemInstance, b: ItemInstance) -> bool:
	var first_item := a.data()
	var second_item := b.data()
	var order := CATEGORIES.find(category_of(first_item)) - CATEGORIES.find(category_of(second_item))
	if order != 0:
		return order < 0
	if a.grade != b.grade:
		return a.grade > b.grade
	if first_item.name != second_item.name:
		return first_item.name.naturalnocasecmp_to(second_item.name) < 0
	return a.uid < b.uid
