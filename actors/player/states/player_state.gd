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
	if player.radial.is_open and Settings.pressed(event, &"attack"):
		# Đang chọn ô: nút Đánh là chốt ô, không phải ra đòn
		player.radial.close()
	elif Settings.pressed(event, &"attack"):
		player.press_attack(&"attack", event)
	elif Settings.pressed(event, &"dodge"):
		player.buffer.push(&"dodge", player.balance.input_buffer)
	elif Settings.pressed(event, &"art"):
		player.press_art(event)
	elif ArtSelector.has_own_button() and Settings.pressed(event, &"art_2"):
		player.press_art(event, true)
	elif Settings.pressed(event, &"cast"):
		player.press_cast(event)
	elif Settings.pressed(event, &"interact"):
		player.buffer.push(&"interact", player.balance.input_buffer)
	elif Settings.pressed(event, &"flask"):
		player.buffer.push(&"flask", player.balance.input_buffer)
	elif Settings.pressed(event, &"swap_weapon"):
		player.buffer.push(&"swap_weapon", player.balance.input_buffer)
	elif player.separate_heavy_button and Settings.pressed(event, &"heavy_attack"):
		player.press_attack(&"heavy_attack", event)


## Đang rảnh tay: có phím nào chờ trong bộ đệm thì làm việc đó.
func try_act() -> bool:
	return (
			try_dodge() or try_attack() or try_art() or try_cast() or try_drink()
			or try_swap() or try_interact())


## Có phím Bí Kỹ đang chờ và đủ Linh Lực thì ra chiêu 1 hoặc chiêu 2 của vũ khí đang cầm. Linh Lực trừ ngay.
func try_art() -> bool:
	var second := player.buffer.consume(&"art_2")
	if not second and not player.buffer.consume(&"art"):
		return false
	var skill := player.loadout.art_2 if second else player.art
	if skill == null:
		player.refuse(_no_art_reason(second))
		return false
	if not player.mana.try_spend(player.art_cost(skill)):
		return false
	machine.transition_to(&"Art", {"art": skill})
	return true


func _no_art_reason(second: bool) -> String:
	if player.loadout.is_bare_handed():
		return tr("Tay không thì không có Bí Kỹ")
	return tr("Vũ khí này chưa lắp chiêu 2") if second else tr("Vũ khí này chưa lắp Bí Kỹ")


## Có phím Pháp đang chờ thì dùng món đang chọn trong vòng chọn: phép thì niệm, đan và pháp bảo thì lấy ra
## dùng. Linh Lực chỉ trừ lúc phép có tác dụng, nên bị cắt ngang thì không mất.
func try_cast() -> bool:
	if not player.buffer.consume(&"cast"):
		return false
	var item := GameState.selected_item()
	if item == null:
		player.refuse(tr("Ô đang chọn còn trống"))
		return false
	var reason := player.skills.refusal(item)
	if reason != "":
		player.refuse(reason)
		return false
	var spell := item as SkillData
	if spell == null:
		machine.transition_to(&"UseItem", {"item": item})
		return true
	if not player.mana.has(spell.mana_cost):
		player.mana.refuse()
		return false
	machine.transition_to(&"Burrow" if spell.effect == &"burrow" else &"Cast", {"spell": spell})
	return true


## Có phím Đổi vũ khí đang chờ thì đổi sang ô vũ khí còn lại; ô đó trống thì thành tay không.
func try_swap() -> bool:
	if not player.buffer.consume(&"swap_weapon"):
		return false
	if GameState.equipped(GameState.other_weapon_slot()) == null and GameState.weapon_in_hand() == null:
		player.refuse(tr("Không mang vũ khí nào"))
		return false
	machine.transition_to(&"SwapWeapon")
	return true


## Có phím Hồ lô đang chờ và còn lượt thì uống.
func try_drink() -> bool:
	if not player.buffer.consume(&"flask"):
		return false
	if GameState.flask_charges <= 0:
		player.flask_refused.emit()
		return false
	machine.transition_to(&"Drink")
	return true


## Có phím Né đang chờ và đủ Thể Lực thì né. Quá tải thì không né được.
func try_dodge() -> bool:
	if not player.buffer.consume(&"dodge"):
		return false
	if player.loadout.is_overloaded():
		player.refuse(tr("Quá tải, không né được"))
		return false
	if not player.stamina.try_spend(player.dodge_cost()):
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


## Đi, chạy tự do trong lúc tay đang làm việc khác, chậm còn speed_scale. Gọi đúng một lần mỗi nhịp, thay
## cho player.move().
func move_freely(speed_scale: float, delta: float) -> void:
	var direction := player.move_direction()
	if not direction.is_zero_approx():
		player.face(direction.normalized())
	player.move(direction * player.run_speed() * speed_scale, delta)


## Có phím Tương tác đang chờ và đứng cạnh vật tương tác được. Trả về true khi việc đó đổi trạng thái,
## ví dụ ngồi nghỉ ở Linh Đài.
func try_interact() -> bool:
	if not player.buffer.consume(&"interact") or player.interactor.target == null:
		return false
	player.interactor.target.interact(player)
	return machine.current != self
