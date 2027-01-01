@tool
class_name BookData
extends ItemData
## Sách công pháp: đọc một lần là học mãi (docs/dac-ta/cong-phap.md, mục 1; docs/du-lieu.md, mục 4.16). Bỏ
## trống mô tả thì lấy mô tả của thứ nó dạy: GameState.lesson_of().

## ID của Bí Kỹ, phép hoặc tâm pháp học được.
@export var teaches: StringName
