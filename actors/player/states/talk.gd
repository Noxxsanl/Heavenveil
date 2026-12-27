extends PlayerState
## Nói chuyện với một NPC trong lúc khung thoại mở: đứng yên, quay mặt về người đó, không nhận đòn. Khung thoại
## gọi player.end_talk() thì thôi.


## msg: "at" là chỗ người kia đứng.
func enter(msg: Dictionary = {}) -> void:
	player.hurtbox.invulnerable = true
	player.targeting.enabled = false
	player.interactor.enabled = false
	player.buffer.clear()
	var toward: Vector3 = msg["at"] - player.global_position
	toward.y = 0.0
	if not toward.is_zero_approx():
		player.facing = toward.normalized()


func exit() -> void:
	player.hurtbox.invulnerable = player.invincible
	player.targeting.enabled = true
	player.interactor.enabled = true
	# Thôi vì lý do gì thì khung thoại cũng đóng
	player.talk_ended.emit()


func physics_update(delta: float) -> void:
	player.brake(delta)


## Phím bấm lúc này là của khung thoại.
func handle_input(_event: InputEvent) -> void:
	pass
