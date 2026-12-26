extends PlayerState
## Ngồi nghỉ ở Linh Đài trong lúc menu mở. Menu gọi player.end_rest() thì đứng dậy.


func enter(_msg: Dictionary = {}) -> void:
	player.hurtbox.invulnerable = true
	player.targeting.enabled = false
	player.buffer.clear()
	player.action.start(&"rest", 0.25)


func exit() -> void:
	player.hurtbox.invulnerable = player.invincible
	player.targeting.enabled = true
	# Rời đi bằng cách nào thì menu cũng đóng
	player.rest_ended.emit()


func physics_update(delta: float) -> void:
	player.brake(delta)


## Phím bấm lúc này là của menu.
func handle_input(_event: InputEvent) -> void:
	pass
