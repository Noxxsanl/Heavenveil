extends PlayerState
## Khí Huyết về 0: ngã xuống, death_time giây sau thì báo player_died. Từ đó Level của khu lo màn tối
## và gọi player.respawn() ở Linh Đài (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 4). Cảnh thử không có
## Level thì chờ thêm đúng lúc màn tối rồi sống lại tại chỗ.

var _time := 0.0
var _announced := false


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	_announced = false
	player.hurtbox.invulnerable = true
	player.targeting.enabled = false
	player.interactor.enabled = false
	player.buffer.clear()
	player.action.start(&"dead", 0.06)


func exit() -> void:
	player.targeting.enabled = true
	player.interactor.enabled = true


func physics_update(delta: float) -> void:
	var balance := player.balance
	_time += delta
	if not _announced and reached(_time, balance.death_time):
		_announced = true
		EventBus.player_died.emit()
	if Level.active == null and reached(_time, balance.death_time + balance.death_fade_time):
		player.revive()
		machine.transition_to(&"Idle")
		return
	player.brake(delta)


## Đã chết thì không nhận phím.
func handle_input(_event: InputEvent) -> void:
	pass
