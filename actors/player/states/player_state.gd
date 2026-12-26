class_name PlayerState
extends State
## Phần chung của các trạng thái người chơi: ghi phím vào bộ đệm, chuyển sang né hoặc ra đòn. Bảng
## chuyển trạng thái: docs/dac-ta/chien-dau.md, mục 2.
## Trong physics_update(), trạng thái xét chuyển trước, chuyển thì return ngay; không chuyển mới gọi
## player.move() hoặc player.brake(), đúng một lần mỗi nhịp.

var player: Player:
	get:
		return actor as Player


func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"attack"):
		player.press_attack(&"attack", event)
	elif event.is_action_pressed(&"dodge"):
		player.buffer.push(&"dodge", player.balance.input_buffer)
	elif player.separate_heavy_button and event.is_action_pressed(&"heavy_attack"):
		player.press_attack(&"heavy_attack", event)


## Có phím Né đang chờ và đủ Thể Lực thì né.
func try_dodge() -> bool:
	if not player.buffer.consume(&"dodge"):
		return false
	if not player.stamina.try_spend(player.balance.dodge_stamina):
		return false
	machine.transition_to(&"Dodge")
	return true


## Có phím Đánh (hoặc nút đòn nặng riêng) đang chờ thì ra đòn.
func try_attack() -> bool:
	return try_strike(player.combo[0]) or (player.take_press(&"heavy_attack") and try_charge())


## Có phím Đánh đang chờ thì ra đòn này. Đứng gần kẻ đang choáng thì ra Đoạt Mệnh thay cho nó; không
## thì vừa Né Chuẩn ra Phản kích.
func try_strike(attack: AttackData) -> bool:
	if not player.take_press(&"attack"):
		return false
	var victim := player.execution_target()
	if victim != null:
		machine.transition_to(&"Execution", {"target": victim})
		return true
	var counters := player.counter_left > 0.0
	machine.transition_to(
			&"Attack", {"attack": player.counter_attack if counters else attack})
	return true


## Đủ Thể Lực cho đòn tụ lực thì vào tụ lực. Thể Lực chỉ trừ lúc thả.
func try_charge() -> bool:
	if not player.stamina.has(player.charged_attack.stamina_cost):
		player.stamina.refuse()
		return false
	machine.transition_to(&"Charge")
	return true
