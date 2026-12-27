class_name PersistentObject
extends Node
## Phần của một vật thể chỉ đổi một lần rồi giữ mãi: rương đã mở, lối tắt đã thông
## (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 7). Trạng thái là cờ trùng tên uid trong GameState, nên nghỉ ở
## Linh Đài, sang khu khác rồi về đều còn. Vật cha gọi is_done() lúc dựng để hiện đúng, và mark_done() khi
## người chơi vừa làm.

## Cờ của vật này vừa đổi ở nơi khác, ví dụ lệnh console flag.
signal changed(done: bool)

const GROUP := &"persistent"

## Dạng <loại>_<khu>_<số>, không trùng trong cả game: chest_test_01. Vật cha gán trước khi vào cây.
var uid: StringName


func setup(id: StringName) -> void:
	uid = id
	if uid == &"":
		push_error("%s: chưa gán uid" % get_path())
		return
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		if (node as PersistentObject).uid == uid:
			push_error("%s: uid %s trùng với %s" % [get_path(), uid, node.get_path()])
	add_to_group(GROUP)
	EventBus.flag_changed.connect(_on_flag_changed)


func is_done() -> bool:
	return GameState.has_flag(uid)


func mark_done() -> void:
	GameState.set_flag(uid)


func _on_flag_changed(flag_id: StringName, _value: Variant) -> void:
	if flag_id == uid:
		changed.emit(is_done())
