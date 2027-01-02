extends BossState
## Ra một chiêu của boss: như quái thường, thêm chuỗi đòn (chain_next) và chiêu có phần riêng
## (AttackMove). Phần hồi là trạng thái Recover.

var _attack: AttackData
var _move: AttackMove
var _landed := false


## msg: "attack" là chiêu cần ra.
func enter(msg: Dictionary = {}) -> void:
	boss.hitbox.hit.connect(_on_hit)
	_begin(msg["attack"])


func exit() -> void:
	boss.hitbox.hit.disconnect(_on_hit)
	_finish()


func physics_update(delta: float) -> void:
	var frame := boss.action.frame()
	if frame >= _attack.startup_f + _attack.active_f:
		if _attack.chain_next == null:
			machine.transition_to(&"Recover", {"attack": _attack})
			return
		_finish()
		_begin(_attack.chain_next)
		frame = 0
	if not boss.committed and frame >= _attack.startup_f - _attack.flash_before_f:
		boss.commit_attack(_attack)
	if frame < _attack.startup_f - _attack.tracking_stop_f:
		boss.turn_toward(boss.offset_to_target(), delta)
	if _move != null:
		_move.tick(frame, delta)
		return
	boss.lunge(_attack, frame, _landed, delta)


func _begin(attack: AttackData) -> void:
	_attack = attack
	_landed = false
	boss.start_attack(attack)
	_move = boss.move_for(attack)
	if _move != null:
		_move.begin()


func _finish() -> void:
	if _move != null:
		_move.finish()
		_move = null
	boss.end_attack()


func _on_hit(_hurtbox: Hurtbox, _info: DamageInfo) -> void:
	_landed = true
	boss.halt()
