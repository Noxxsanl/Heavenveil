extends PlayerState
## Hái, đào ở điểm thu thập (docs/dac-ta/trang-bi-va-che-tao.md, mục 11): đứng yên cúi xuống. Tới
## gather_commit_time mới có đồ; trước đó né được, hoặc trúng đòn, thì thôi và điểm đó còn nguyên.

var _point: GatherPoint
var _time := 0.0
var _gathered := false


## msg: "point" là điểm thu thập.
func enter(msg: Dictionary = {}) -> void:
	_point = msg["point"]
	_time = 0.0
	_gathered = false
	var toward := _point.global_position - player.global_position
	toward.y = 0.0
	if not toward.is_zero_approx():
		player.facing = toward.normalized()
	player.action.start(&"gather", 0.08)


func physics_update(delta: float) -> void:
	var balance := player.balance
	if not _gathered:
		if try_dodge():
			return
		if reached(_time, balance.gather_commit_time):
			_gathered = true
			if is_instance_valid(_point):
				_point.take(player)
	if reached(_time, balance.gather_duration):
		machine.transition_to(&"Idle")
		return
	_time += delta
	player.brake(delta)
