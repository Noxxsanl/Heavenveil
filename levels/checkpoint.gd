class_name Checkpoint
extends Marker3D
## Mốc đứng dậy khi chết ở khu chưa có Linh Đài: dùng được từ lúc cờ của nó bật. Khu lấy mốc dùng được đứng sau cùng
## trong cây (docs/dac-ta/mo-dau.md, mục 3). Hướng −z là hướng nhìn lúc đứng dậy.

## Bỏ trống là lúc nào cũng dùng được.
@export var flag: StringName


func is_reached() -> bool:
	return flag == &"" or GameState.has_flag(flag)
