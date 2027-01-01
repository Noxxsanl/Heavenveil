extends PlayerState
## Bị giữ tại chỗ trong một đoạn truyện: quỳ đeo còng, nằm trong quan tài. Không nhận phím, không nhận đòn; khu gọi
## player.release() thì thôi (docs/dac-ta/mo-dau.md).


## msg: "pose" là animation giữ nguyên ở khung cuối.
func enter(msg: Dictionary = {}) -> void:
	player.hurtbox.invulnerable = true
	player.targeting.enabled = false
	player.interactor.enabled = false
	player.buffer.clear()
	var pose: StringName = msg["pose"]
	player.action.start(pose, 0.0)
	player.action.advance(player.action.get_animation(pose).length)


func exit() -> void:
	player.hurtbox.invulnerable = player.invincible
	player.targeting.enabled = true
	player.interactor.enabled = true


func physics_update(delta: float) -> void:
	player.brake(delta)


## Phím bấm lúc này là của khu.
func handle_input(_event: InputEvent) -> void:
	pass
