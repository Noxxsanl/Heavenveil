@tool
class_name LootTableData
extends Resource
## Bảng rơi đồ (docs/dac-ta/trang-bi-va-che-tao.md, mục 10): quái và điểm thu thập trỏ tới bằng ID.

@export var id: StringName
@export var entries: Array[LootEntry] = []


## Tung một lượt: ID món → số lượng. drop_mult là chỉ số item_drop_mult của người chơi, nhân vào tỉ lệ của
## từng dòng, nhiều nhất thành 1. rng đưa từ ngoài vào để bài thử đặt được seed.
func roll(rng: RandomNumberGenerator, drop_mult := 1.0) -> Dictionary[StringName, int]:
	var result: Dictionary[StringName, int] = {}
	# Mỗi nhóm một số ngẫu nhiên, trừ dần tỉ lệ từng dòng; dòng nào làm nó âm thì rơi, và nhóm đó xong
	var left: Dictionary[StringName, float] = {}
	for entry: LootEntry in entries:
		var chance := minf(entry.chance * drop_mult, 1.0)
		var falls := false
		if entry.group == &"":
			falls = rng.randf() < chance
		else:
			if not left.has(entry.group):
				left[entry.group] = rng.randf()
			if left[entry.group] >= 0.0:
				left[entry.group] -= chance
				falls = left[entry.group] < 0.0
		if falls:
			result[entry.item] = result.get(entry.item, 0) + rng.randi_range(entry.min_count, entry.max_count)
	return result


## Mọi món có thể rơi, theo thứ tự trong bảng; Vạn Thú Lục liệt kê.
func item_ids() -> Array[StringName]:
	var result: Array[StringName] = []
	for entry: LootEntry in entries:
		if not result.has(entry.item):
			result.append(entry.item)
	return result
