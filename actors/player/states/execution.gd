extends PlayerState
## Đoạt Mệnh: bước tới sát kẻ đang choáng rồi đâm xuyên (docs/dac-ta/chien-dau.md, mục 8). Bất tử
## suốt đòn, không hủy được. Kẻ bị đâm chạy động tác của nó cùng lúc nên hai bên khớp nhau.

# Quãng cần bước tới, mét; âm là lùi ra vì đang đứng quá sát
var _approach := 0.0


## msg: "target" là EnemyBase đang choáng.
func enter(msg: Dictionary = {}) -> void:
	var target: EnemyBase = msg["target"]
	var offset := target.global_position - player.global_position
	offset.y = 0.0
	if not offset.is_zero_approx():
		player.facing = offset.normalized()
	_approach = offset.length() - player.balance.execution_gap - target.extra_reach
	player.hurtbox.invulnerable = true
	target.begin_execution(player.global_position)
	player.start_attack(player.execution_attack, 0.0)


func exit() -> void:
	player.end_attack()
	player.hurtbox.invulnerable = player.invincible


func physics_update(delta: float) -> void:
	var attack := player.execution_attack
	var frame := player.action.frame()
	if frame >= attack.total_f():
		machine.transition_to(&"Idle")
	elif frame < attack.startup_f:
		var speed := AttackData.speed_over(_approach, frame, attack.startup_f)
		player.move(player.facing * speed, delta)
	else:
		player.brake(delta)
