extends BossState
## Gầm: mở trận, hoặc sang phase kế (docs/dac-ta/ke-dich-va-boss.md, mục 5). Suốt boss_phase_time giây
## không nhận đòn; tới khung ROAR_F thì tiếng gầm đẩy người chơi lùi lại.

const ROAR_F := 26

@export var voice: AudioStream
@export var animation := &"roar"

var _time := 0.0
var _roared := false


func enter(_msg: Dictionary = {}) -> void:
	_time = 0.0
	_roared = false
	boss.hurtbox.iframes = true
	if boss.has_pending_phase():
		boss.enter_next_phase()
	boss.action.start(animation, 0.15)


func exit() -> void:
	boss.hurtbox.iframes = false


func physics_update(delta: float) -> void:
	if reached(_time, boss.balance.boss_phase_time):
		machine.transition_to(&"Chase")
		return
	_time += delta
	if not _roared and boss.action.frame() >= ROAR_F:
		_roared = true
		boss.roar(voice)
	if boss.target != null:
		boss.turn_toward(boss.offset_to_target(), delta)
	boss.brake(delta)
