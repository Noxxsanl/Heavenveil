extends EnemyState
## Bị Phá Thế (quái tinh anh, boss): đứng choáng tới khi PoiseComponent hết giờ. Người nhấp nháy màu
## hổ phách tức là còn Đoạt Mệnh được. Bị Đoạt Mệnh thì EnemyBase chạy động tác executed; hết động
## tác mà còn choáng thì lảo đảo tiếp.

const OPEN_COLOR := Color(0.97, 0.64, 0.29)
## Độ đậm của màu khi nhấp nháy, và số lần mỗi giây.
const OPEN_ALPHA_MIN := 0.1
const OPEN_ALPHA_MAX := 0.55
const PULSE_RATE := 2.0


func enter(_msg: Dictionary = {}) -> void:
	enemy.executed = false
	enemy.release_ticket()
	enemy.action.start(&"stagger", 0.12)


func exit() -> void:
	enemy.hit_flash.tint = Color.TRANSPARENT


func update(_delta: float) -> void:
	var pulse := 0.5 + 0.5 * sin(enemy.poise.stagger_left * PULSE_RATE * TAU)
	var alpha := lerpf(OPEN_ALPHA_MIN, OPEN_ALPHA_MAX, pulse) if enemy.can_be_executed() else 0.0
	enemy.hit_flash.tint = Color(OPEN_COLOR, alpha)


func physics_update(delta: float) -> void:
	if not enemy.poise.is_broken():
		machine.transition_to(&"Chase")
		return
	if enemy.executed and not enemy.action.is_playing():
		enemy.action.start(&"stagger", 0.15)
	enemy.brake(delta)
