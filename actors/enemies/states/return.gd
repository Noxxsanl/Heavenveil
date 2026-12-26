extends EnemyState
## Bỏ cuộc: chạy về chỗ đứng ban đầu, tới nơi thì hồi đầy máu. Trên đường về không để ý người chơi,
## trừ khi bị đánh.


func enter(_msg: Dictionary = {}) -> void:
	enemy.forget()
	enemy.action.release()


func physics_update(delta: float) -> void:
	if enemy.target != null:
		machine.transition_to(&"Chase")
		return
	if run_to(enemy.home, delta):
		return
	if enemy.has_map():
		enemy.restore()
		machine.transition_to(&"Idle")
