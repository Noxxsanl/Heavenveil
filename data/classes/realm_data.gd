@tool
class_name RealmData
extends Resource
## Một cảnh giới: docs/du-lieu.md, mục 4.13. Ba cột cộng dồn qua từng cảnh giới, nên muốn biết số ô đang
## có thì hỏi GameState, đừng đọc thẳng ở đây.

@export var id: StringName
## Tên hiển thị.
@export var name: String
## Thứ tự: 0 là Phàm Thai, mỗi lần đột phá lên một bậc.
@export_range(0, 10, 1) var order := 0
## Điểm nhiều nhất của mỗi thuộc tính ở cảnh giới này; 0 là chưa lên cấp được.
@export_range(0, 99, 1) var attribute_cap := 0
## Tâm Khiếu (ô lắp phép) được thêm khi lên cảnh giới này.
@export_range(0, 10, 1) var spell_slots_bonus := 0
## Ô ngọc bội được thêm.
@export_range(0, 4, 1) var talisman_slots_bonus := 0
## Số Thiên Phú hiện ra để chọn lấy một khi lên cảnh giới này; 0 là không có.
@export_range(0, 3, 1) var talent_choices := 0
## Vật phẩm tiêu khi đột phá lên đây; trống là không cần.
@export var required_item: StringName
