@tool
class_name ToolData
extends ItemData
## Một pháp bảo, dùng qua vòng chọn, không mất khi dùng: docs/du-lieu.md, mục 4.8.

## Dùng xong phải chờ chừng này giây.
@export_range(0.0, 600.0, 0.5, "suffix:s") var cooldown := 0.0
## Tên trong EffectsComponent, hoặc bind.
@export var effect: StringName
## Độ lớn và thời gian của effect; nghĩa tùy từng effect.
@export_range(0.0, 10000.0, 0.01) var magnitude := 0.0
@export_range(0.0, 600.0, 0.1, "suffix:s") var duration := 0.0


func is_stackable() -> bool:
	return false
