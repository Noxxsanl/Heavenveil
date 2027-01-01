@tool
class_name InnerArtData
extends ItemData
## Tâm pháp: đổi lối đánh, mỗi lúc vận dụng một cái (docs/dac-ta/cong-phap.md, mục 5; docs/du-lieu.md, mục
## 4.15). Cũng là vật phẩm: có trong túi là đã học. InnerArtComponent áp các con số.

@export var modifiers: Array[StatModifier] = []
## Trả lại mỗi lần Né Chuẩn.
@export_range(0.0, 1000.0, 0.5) var dodge_stamina := 0.0
@export_range(0.0, 1000.0, 0.5) var dodge_mana := 0.0
## Đang ra đòn thì trúng đòn không bị choáng, trừ đòn chớp đỏ.
@export var steady := false
## Càng mất Khí Huyết càng đau: cộng thêm nhiều nhất chừng này phần sát thương, đủ mức khi Khí Huyết chỉ còn
## rage_floor phần trở xuống.
@export_range(0.0, 5.0, 0.01) var rage := 0.0
@export_range(0.0, 1.0, 0.01) var rage_floor := 0.0


func is_unique() -> bool:
	return true
