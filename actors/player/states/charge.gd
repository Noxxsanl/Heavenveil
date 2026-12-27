extends PlayerState
## Tụ lực: đi chậm, xoay theo hướng ngắm; thả nút thì xả đòn, né thì hủy và không mất Thể Lực của đòn.
## Hệ số đòn tăng dần từ charge_threshold tới player.full_charge_time(); giữ lâu hơn thì vẫn giữ được.

var _time := 0.0
var _full := false


func enter(_msg: Dictionary = {}) -> void:
	_time = player.charge_held
	_full = false
	player.model.strafing = true
	player.start_charge()


func exit() -> void:
	player.model.strafing = false
	player.end_charge()


func physics_update(delta: float) -> void:
	if try_dodge():
		return
	var balance := player.balance
	var full_time := player.full_charge_time()
	_time += delta
	# Nút đòn nặng riêng thì nhấn rồi nhả ngay cũng phải đủ thời gian lấy đà
	var released := not Input.is_action_pressed(player.charge_action())
	if released and reached(_time, balance.charge_threshold):
		var charge := inverse_lerp(balance.charge_threshold, full_time, _time)
		player.stamina.try_spend(player.charged_attack.stamina_cost)
		machine.transition_to(&"Attack", {
			"attack": player.charged_attack, "charge": clampf(charge, 0.0, 1.0)})
		return
	if not _full and reached(_time, full_time):
		_full = true
		player.show_full_charge()
	player.facing = player.aim_direction()
	player.move(player.move_direction() * player.run_speed() * balance.charge_move_scale, delta)
