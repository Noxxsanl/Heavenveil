@tool
class_name ItemData
extends Resource
## Phần chung của mọi vật phẩm: docs/du-lieu.md, mục 4. Nguyên liệu và vật phẩm truyện dùng thẳng lớp này.
## Importer ghi file .tres từ bảng tính, nên giữ đúng tên cột. Đây là mẫu gốc, chỉ đọc khi chạy: phẩm và cấp
## cường hóa của từng món người chơi đang có nằm ở ItemInstance.

@export var id: StringName
## Tên hiển thị.
@export var name: String
@export_multiline var description: String
@export var icon: Texture2D
## Giá mua; 0 là không mua bán được.
@export_range(0, 1000000, 1) var price := 0
## Phẩm lúc nhặt được: 0 Phàm, 1 Linh, 2 Huyền, 3 Địa, 4 Thiên, 5 Tiên.
@export_range(0, 5, 1) var grade := 0
## Trọng lượng; chỉ tính vào tải trọng khi đang mặc.
@export_range(0.0, 100.0, 0.1) var weight := 0.0
## Mỗi chồng nhiều nhất chừng này món, với loại gộp chồng được.
@export_range(1, 9999, 1) var max_stack := 99
## Vật phẩm nâng hồ lô, dùng ở Linh Đài: flask_charge thêm lượt, flask_potency tăng độ hồi.
@export_custom(PROPERTY_HINT_ENUM, ",flask_charge,flask_potency") var use_effect: StringName


## Các modifier khi mặc món này. Đồ không mặc được thì không có gì; lớp kế thừa viết lại.
func equip_modifiers() -> Array[StatModifier]:
	return []


## Nhiều món giống nhau gộp thành một chồng; đồ mặc thì mỗi món riêng, vì phẩm và cường hóa khác nhau.
func is_stackable() -> bool:
	return true


## Học một lần là đủ, có thêm bản thứ hai cũng không để làm gì: phép, Bí Kỹ, tâm pháp.
func is_unique() -> bool:
	return false


## Mặc được vào ô này (StatNames.EQUIP_SLOTS).
func fits(_slot: StringName) -> bool:
	return false
