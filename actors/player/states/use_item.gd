extends PlayerState
## Dùng đan, pháp bảo trong vòng chọn (docs/dac-ta/trang-bi-va-che-tao.md, mục 6): như uống hồ lô. Trước
## item_commit_time né được để hủy và không mất gì; tới mốc đó thì có tác dụng, rồi khóa tới hết động tác.

var _item: ItemData
var _uid := 0
var _time := 0.0
var _used := false


## msg: "item" là món cần dùng; "uid" là đúng chồng nào, không có thì chồng phẩm thấp nhất.
func enter(msg: Dictionary = {}) -> void:
	_item = msg["item"]
	_uid = msg.get("uid", 0)
	_time = 0.0
	_used = false
	player.action.start(&"use_item", 0.08)


func physics_update(delta: float) -> void:
	var balance := player.balance
	if not _used:
		if try_dodge():
			return
		if reached(_time, balance.item_commit_time):
			_used = true
			player.use_item(_item, _uid)
	if reached(_time, balance.item_duration):
		machine.transition_to(&"Idle")
		return
	_time += delta
	move_freely(balance.flask_move_scale, delta)
