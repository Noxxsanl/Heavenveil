extends PlayerState
## Đổi sang vũ khí ở ô còn lại (docs/dac-ta/trang-bi-va-che-tao.md, mục 2): vẫn chạy được, né thì hủy. Tới
## swap_commit_time vũ khí mới mới nằm trong tay; hủy trước đó thì vẫn cầm vũ khí cũ.

var _time := 0.0
var _swapped := false


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	_swapped = false
	player.action.start(&"swap_weapon", 0.06)


func physics_update(delta: float) -> void:
	var balance := player.balance
	if try_dodge():
		return
	if not _swapped and reached(_time, balance.swap_commit_time):
		_swapped = true
		player.swap_weapon()
	if reached(_time, balance.swap_duration):
		machine.transition_to(&"Idle")
		return
	_time += delta
	move_freely(1.0, delta)
