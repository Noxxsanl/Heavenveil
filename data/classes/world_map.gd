@tool
class_name WorldMap
extends Resource
## Bảng đường: khu nào có lối sang khu nào, và người, quái, món hái, trạm, vùng… nào ở khu nào. QuestGuide hỏi ở đây
## khi đích của nhiệm vụ nằm ở khu khác (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 12). tools/level/build_levels.gd
## dựng data/world_map.tres từ chính các scene khu; đừng sửa tay.

## Chỉ người mới dời từ khu này sang khu khác theo truyện. Quái đã chết, cây đã hái thì nghỉ ở Linh Đài là có lại.
const MOVES := "npc_"

## Khu → Array[String] các khu có biển, có đò sang, ghi bằng đường dẫn scene.
@export var ways: Dictionary[String, Array] = {}
## Lối chỉ thông khi một cờ đã bật: "khu này>khu kia" → cờ. Là lối tắt còn cài then, hoặc cổng đợi hạ boss.
@export var locks: Dictionary[String, StringName] = {}
## ID mà mục tiêu nhiệm vụ nhắm tới → Array[String] các khu có nó.
@export var homes: Dictionary[StringName, Array] = {}


## Đang ở khu from mà không thấy id, thì sang khu nào trước để tới chỗ có nó, theo đường qua ít khu nhất. Rỗng khi
## không khu nào khác có, chưa có đường thông, hoặc nó vẫn ở ngay khu này mà đang vắng. is_open nhận một cờ, trả lời
## cờ đó đã bật chưa.
func next_area(from: String, id: StringName, is_open: Callable) -> String:
	var goals: Array = homes.get(id, [])
	if goals.has(from) and not id.begins_with(MOVES):
		return ""
	# Khu đã tới được → khu đầu tiên phải bước sang để tới đó
	var first_steps: Dictionary[String, String] = {from: ""}
	var queue: Array[String] = [from]
	while not queue.is_empty():
		var here: String = queue.pop_front()
		if here != from and goals.has(here):
			return first_steps[here]
		for next: String in ways.get(here, []):
			if first_steps.has(next) or not _is_passable(here, next, is_open):
				continue
			first_steps[next] = next if here == from else first_steps[here]
			queue.append(next)
	return ""


func _is_passable(from: String, to: String, is_open: Callable) -> bool:
	var lock: StringName = locks.get(key(from, to), &"")
	return lock == &"" or is_open.call(lock)


## Khóa của một lối trong locks.
static func key(from: String, to: String) -> String:
	return "%s>%s" % [from, to]
