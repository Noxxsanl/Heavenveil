extends EnemyState
## Ra một chiêu: khởi động, chớp báo, rồi khung hiệu lực; chiêu có đạn thì bắn đạn ở đầu khung hiệu
## lực, chiêu có chain_next thì ra tiếp đòn kế. Phần hồi là trạng thái Recover, cùng một animation chạy
## tiếp. Đòn trúng thì thôi lao tới.

var _attack: AttackData
var _landed := false


## msg: "attack" là chiêu cần ra.
func enter(msg: Dictionary = {}) -> void:
	enemy.hitbox.hit.connect(_on_hit)
	_begin(msg["attack"])


func exit() -> void:
	enemy.hitbox.hit.disconnect(_on_hit)
	enemy.end_attack()


func physics_update(delta: float) -> void:
	var frame := enemy.action.frame()
	if frame >= _attack.startup_f + _attack.active_f:
		if _attack.projectile != null:
			enemy.fire(_attack)
		if _attack.chain_next == null:
			machine.transition_to(&"Recover", {"attack": _attack})
			return
		enemy.end_attack()
		_begin(_attack.chain_next)
		frame = 0
	if not enemy.committed and frame >= _attack.startup_f - _attack.flash_before_f:
		enemy.commit_attack(_attack)
	if frame < _attack.startup_f - _attack.tracking_stop_f:
		enemy.turn_toward(enemy.offset_to_target(), delta)
	enemy.warn_around(_attack, frame)
	enemy.lunge(_attack, frame, _landed, delta)


func _begin(attack: AttackData) -> void:
	_attack = attack
	_landed = false
	enemy.start_attack(attack)


func _on_hit(_hurtbox: Hurtbox, _info: DamageInfo) -> void:
	_landed = true
	enemy.halt()
