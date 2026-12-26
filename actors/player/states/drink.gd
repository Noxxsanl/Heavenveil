extends PlayerState
## Uống hồ lô (docs/dac-ta/chien-dau.md, mục 9): đi chậm; tới flask_commit_time mới trừ lượt và hồi
## máu. Trước mốc đó né được để hủy; sau mốc đó khóa động tác, bị đánh trúng thì vẫn hồi đủ.

var _time := 0.0
var _drunk := false


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	_drunk = false
	player.action.start(&"drink", 0.08)


func physics_update(delta: float) -> void:
	var balance := player.balance
	if not _drunk:
		if try_dodge():
			return
		if reached(_time, balance.flask_commit_time):
			_drunk = true
			player.drink_flask()
	if reached(_time, balance.flask_duration):
		machine.transition_to(&"Idle")
		return
	_time += delta
	var direction := player.move_direction()
	if not direction.is_zero_approx():
		player.face(direction.normalized())
	player.move(direction * player.run_speed() * balance.flask_move_scale, delta)
