@tool
class_name ItemData
extends Resource
## Phần chung của mọi vật phẩm: docs/du-lieu.md, mục 4. Nguyên liệu và vật phẩm truyện dùng thẳng lớp này.
## Importer ghi file .tres từ bảng tính, nên giữ đúng tên cột. Đây là mẫu gốc, chỉ đọc khi chạy: phẩm và cấp
## cường hóa của từng món người chơi đang có nằm ở ItemInstance (S9).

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


## Các modifier khi mặc món này. Đồ không mặc được thì không có gì; lớp kế thừa viết lại.
func equip_modifiers() -> Array[StatModifier]:
	return []
