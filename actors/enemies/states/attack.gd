extends EnemyState
## Ra một chiêu: khởi động, chớp báo, rồi khung hiệu lực; chiêu có đạn thì bắn đạn ở đầu khung hiệu
## lực. Phần hồi là trạng thái Recover, cùng một animation chạy tiếp. Đòn trúng thì thôi lao tới.

var _attack: AttackData
var _landed := false


## msg: "attack" là chiêu cần ra.
func enter(msg: Dictionary = {}) -> void:
	_attack = msg["attack"]
	_landed = false
	enemy.hitbox.hit.connect(_on_hit)
	enemy.start_attack(_attack)


func exit() -> void:
	enemy.hitbox.hit.disconnect(_on_hit)
	enemy.end_attack()


func physics_update(delta: float) -> void:
	var frame := enemy.action.frame()
	if frame >= _attack.startup_f + _attack.active_f:
		if _attack.projectile != null:
			enemy.fire(_attack)
		machine.transition_to(&"Recover", {"attack": _attack})
		return
	if not enemy.committed and frame >= _attack.startup_f - _attack.flash_before_f:
		enemy.commit_attack(_attack)
	if frame < _attack.startup_f - _attack.tracking_stop_f:
		enemy.turn_toward(enemy.offset_to_target(), delta)
	var speed := _attack.lunge_speed(frame, enemy.balance.swing_lead_f)
	if speed > 0.0 and not _landed:
		enemy.move(enemy.facing * speed, delta)
	else:
		enemy.brake(delta)


func _on_hit(_hurtbox: Hurtbox, _info: DamageInfo) -> void:
	_landed = true
	enemy.halt()
