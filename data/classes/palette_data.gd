@tool
class_name PaletteData
extends Resource
## Một bộ màu của nhân vật (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 2). Tạo tay trong data/palettes/
## bằng editor, không qua bảng tính, vì phải nhìn mới chọn được màu.

@export var id: StringName
## Tên hiển thị.
@export var name: String
## Thứ tự trong màn tạo nhân vật; nhỏ đứng trước.
@export_range(0, 99, 1) var order := 0
## Tên vật liệu của mô hình (ActorModel.materials) → màu. Vật liệu không có ở đây thì giữ màu gốc.
@export var colors: Dictionary[StringName, Color] = {}
