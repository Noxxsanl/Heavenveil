extends "kit.gd"
## Người chơi máy đánh trọn trận Hà Bá để đo thời lượng và độ khó (S5-10; docs/can-bang.md). Sắp gục mà hết hồ
## lô thì tính một lần gục, hồi đầy rồi đánh tiếp, nên một lần chạy cho biết cả thời gian hạ boss lẫn số lần
## gục. Chạy thêm --fixed-fps 60. Thêm bốn số sau tên bài: tay nghề né đòn 0–1, số nhát trung bình mỗi lần
## boss hở, số ngẫu nhiên, phần tải trọng đang mang (0,1 né nhanh, 0,5 né thường, 0,9 né nặng). Mặc định 0,6
## 2,5 5 0,5. Thêm số thứ năm là ID một Bí Kỹ hay phép thì máy chỉ dùng chiêu đó, cứ đủ Linh Lực là ra; Bí Kỹ
## không hợp kiếm thì cầm đại đao hoặc côn của xuất thân hợp nó. "khong" là chỉ đánh thường, và số thứ sáu là ID
## xuất thân. Dùng để so các chiêu với nhau (S12B-10).
##
## Lượt hở tính bằng thời gian: đòn nào lâu hơn một nhát kiếm thì tốn nhiều phần hơn. Đếm theo nhát thì đại đao
## và các chiêu chậm trông mạnh hơn thật.

const STEP := 1.0 / 60.0
## Đánh quá chừng này giây mà chưa xong thì coi như hỏng.
const LIMIT := 600.0
## Boss không mất máu suốt chừng này giây là trận bị kẹt: dừng và in ra ai đang làm gì.
const STALL := 60.0
const ATTACK_REACH := 2.5
## Một nhát kiếm trung bình chừng này khung thì nối được đòn kế.
const KIEM_SWING_F := 14.7
## Chiêu dùng lúc nào cũng được, không cần boss hở hay đứng gần.
const PREPARED: Array[StringName] = [&"sword_qi", &"orbit", &"mine"]
## Còn ít hơn chừng này máu thì một đòn nữa là gục. Phải hơn chiêu đau nhất của boss: máy chết thật thì hồi sinh
## ở ngoài đấu trường và trận đứng lại.
const NEARLY_DEAD := 290.0

var _boss: BossBase
var _skill := 0.6
var _greed := 2.5
var _time := 0.0
var _last_health := 0.0
var _quiet := 0.0
# Chiêu đang đối phó: đã bốc cách né chưa, và bấm né lúc nào
var _facing_attack: AttackData
var _dodges: Array[Dictionary] = []
var _walk := Vector3.ZERO
var _fails := false
# Lượt hở này còn đánh được chừng này nhát kiếm
var _swings_left := 0.0
var _was_attacking := false
var _hits_taken := 0
var _falls := 0
var _drinks := 0
var _taken: Dictionary[StringName, float] = {}
# Máu boss mất vì từng đòn của người chơi
var _dealt: Dictionary[StringName, float] = {}
# Chiêu duy nhất được dùng; null là dùng Nhất Thiểm và Hỏa Phù như người chơi thật
var _chosen: SkillData
var _plain := false
var _uses := 0


func scene_path() -> String:
	return "res://levels/test/test_boss_ha_ba.tscn"


func load_part() -> float:
	var args := OS.get_cmdline_user_args()
	return float(args[4]) if args.size() > 4 else super()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	_skill = float(args[1]) if args.size() > 1 else _skill
	_greed = float(args[2]) if args.size() > 2 else _greed
	seed(int(args[3]) if args.size() > 3 else 5)
	GameState.reset()
	if args.size() > 5:
		_choose(StringName(args[5]), StringName(args[6]) if args.size() > 6 else &"")
	var arena_node := arena.get_node("ArenaHaBa") as BossArena
	_boss = arena_node.boss
	player.hurtbox.hit_received.connect(_on_hit)
	_boss.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void:
		_dealt[hit.attack.id] = _dealt.get(hit.attack.id, 0.0) + roundf(hit.amount))
	EventBus.boss_defeated.connect(func(_id: StringName) -> void: _boss = null)
	await reset_player(Vector3(0, 0.05, 10.2))
	var phase_two_at := 0.0
	while _boss != null and _time < LIMIT:
		_think()
		await physics_frame
		_time += STEP * Engine.time_scale
		if _boss != null and not is_equal_approx(_boss.health.current, _last_health):
			_last_health = _boss.health.current
			_quiet = 0.0
		_quiet += STEP
		if _quiet > STALL:
			print("KẸT: %.0f giây boss không mất máu. Người chơi %s ở %s, boss %s %s ở %s, Linh Lực %.0f, còn %.1f nhát, phím chờ \"%s\"" % [
					STALL, state(), player.global_position, _boss.machine.current.name, _boss.action.assigned_animation,
					_boss.global_position, player.mana.current, _swings_left, player.buffer.pending()])
			break
		if _boss != null and phase_two_at == 0.0 and _boss.current_phase == 2:
			phase_two_at = _time
	_steer(Vector3.ZERO)
	print("né %s, tay nghề %.1f, mỗi lần hở %.1f nhát: %.0f giây (phase 1 %.0f giây), trúng %d nhát, gục %d lần, uống %d lượt" % [
			player.loadout.load_kind(), _skill, _greed, _time, phase_two_at, _hits_taken, _falls, _drinks])
	print("máu mất theo chiêu: ", _taken)
	print("máu boss mất theo đòn: ", _dealt)
	if _chosen != null:
		print("chỉ dùng %s: %d lần" % [_chosen.name, _uses])
	check(_boss == null, "hạ được boss trong %.1f phút" % (_time / 60.0))
	check(GameState.linh_thach == 1600, "được %d Linh Thạch" % GameState.linh_thach)


func _choose(id: StringName, origin: StringName) -> void:
	_plain = true
	if origin != &"":
		GameState.start_new(origin, &"", GameState.DEFAULT_PALETTE, "")
	if not Database.has_data(id):
		return
	_chosen = Database.get_data(id) as SkillData
	if _chosen.kind == &"spell":
		teach(id)
		return
	for candidate: StringName in [&"org_kiem_khach", &"org_vo_phu", &"org_tang_nhan"]:
		if origin == &"":
			GameState.start_new(candidate, &"", GameState.DEFAULT_PALETTE, "")
		var weapon := GameState.weapon_in_hand()
		if _chosen.fits_weapon(weapon.data() as WeaponData):
			GameState.give_item(id)
			GameState.set_art(weapon.uid, id)
			return


## Ra chiêu đã chọn nếu đủ Linh Lực, đứng đúng tầm và hiệu ứng lần trước đã hết.
func _use_chosen(distance: float) -> bool:
	if _chosen == null or _chosen.effect == &"parry" or not _can_use_chosen():
		return false
	var reach := ATTACK_REACH
	if _chosen.attack.projectile != null or _chosen.kind == &"spell" or _chosen.effect == &"leap":
		reach = 5.0
	if distance > reach or player.effects.has(EffectsComponent.SWORD_QI) or player.effects.has(EffectsComponent.ORBIT):
		return false
	_uses += 1
	if _chosen.effect not in PREPARED:
		_swings_left -= _length(_chosen.attack)
	player.buffer.push(&"cast" if _chosen.kind == &"spell" else &"art", 0.2)
	return true


## Đòn này dài bằng mấy nhát kiếm: tới lúc né ra được, hoặc tới lúc trúng đủ các nhát.
func _length(attack: AttackData) -> float:
	return maxf(maxi(attack.combo_from_f, attack.cancel_from_f), attack.startup_f + attack.active_f) / KIEM_SWING_F


## Sắp tới lúc nối được đòn kế. Đòn cuối của chuỗi không nối được thì chờ nó xong.
func _can_chain() -> bool:
	var attack := player._hitbox._attack
	return attack.combo_from_f > 0 and player.action.frame() >= attack.combo_from_f - 6


func _swing_length() -> float:
	var total := 0.0
	for attack: AttackData in player.loadout.moveset.combo:
		total += _length(attack)
	return total / player.loadout.moveset.combo.size()


func _can_use_chosen() -> bool:
	return player.mana.has(_chosen.mana_cost) and state() in ["Idle", "Move"] and player.buffer.pending() == &""


func _think() -> void:
	var offset := _flat(_boss.global_position - player.global_position)
	var boss_state := _boss.machine.current.name
	if boss_state == &"Attack":
		_was_attacking = true
	elif _was_attacking:
		_was_attacking = false
		# Đánh vài nhát trong lượt hở này rồi giữ khoảng cách
		_swings_left = maxf(randfn(_greed, _greed * 0.35), 0.0)
	if state() in ["Hurt", "Drink", "Execution"]:
		_steer(Vector3.ZERO)
		return
	if boss_state == &"Attack":
		_defend(offset)
		return
	_facing_attack = null
	if boss_state == &"Stagger":
		_press_on(offset, 99.0)
	elif boss_state in [&"Recover", &"Chase"]:
		if player.health.current < player.health.max_health * 0.45 and GameState.flask_charges > 0 and state() in ["Idle", "Move"]:
			_drinks += 1
			_swings_left -= 1
			player.buffer.push(&"flask", 0.2)
			return
		_press_on(offset, _swings_left)
	else:
		_steer(-offset.normalized() if offset.length() < 6.0 else Vector3.ZERO)


## Áp sát rồi đánh; hết số nhát định đánh thì lùi ra.
func _press_on(offset: Vector3, swings: float) -> void:
	if _chosen != null and _chosen.effect in PREPARED and _use_chosen(0.0):
		return
	# Còn chưa tới nửa nhát thì thôi
	if swings < _swing_length() * 0.5:
		_steer(-offset.normalized() if offset.length() < 4.0 else Vector3.ZERO)
		return
	if _use_chosen(offset.length()):
		_steer(offset.normalized())
		return
	if offset.length() > ATTACK_REACH:
		if not _plain and offset.length() > 5.0 and player.mana.has(35.0) and state() in ["Idle", "Move"]:
			_steer(offset.normalized())
			player.buffer.push(&"cast", 0.2)
			_swings_left -= 1
			return
		_steer(offset.normalized())
		return
	_steer(offset.normalized())
	if player.buffer.pending() != &"" or state() == "Art":
		return
	if not _plain and player.mana.has(60.0) and state() in ["Idle", "Move"]:
		player.buffer.push(&"art", 0.2)
		_swings_left -= 1
	elif state() != "Attack" or _can_chain():
		player.buffer.push(&"attack", 0.2)
		_swings_left -= _swing_length()


## Đối phó một chiêu: tới lúc thì né, hoặc chạy ra khỏi vùng.
func _defend(offset: Vector3) -> void:
	var attack := _current_attack()
	if attack != _facing_attack:
		_facing_attack = attack
		_plan_defense(attack, offset)
	var frame := _boss.action.frame()
	if not _dodges.is_empty() and frame >= (_dodges[0]["frame"] as int):
		if _chosen != null and _chosen.effect == &"parry" and attack.hit_range > 0.0 and not attack.red and _can_use_chosen():
			_uses += 1
			player.buffer.push(&"art", 0.2)
			_dodges.pop_front()
			return
		_steer(_direction(_dodges[0]["way"], offset))
		player.buffer.push(&"dodge", 0.2)
		_dodges.pop_front()
		return
	_steer(_direction(_walk, offset) if state() != "Dodge" else Vector3.ZERO)


## Hướng ghi theo boss: z là lùi ra xa, x là sang ngang.
func _plan_defense(attack: AttackData, offset: Vector3) -> void:
	_dodges.clear()
	_walk = Vector3.ZERO
	_fails = randf() > 0.35 + _skill * 0.6
	# Phản xạ lệch vài khung; đọc sai chiêu thì bấm trễ hẳn
	var error := roundi(randfn(0.0, 5.0 * (1.4 - _skill))) + (22 if _fails else 0)
	var side := -1.0 if randf() < 0.5 else 1.0
	match attack.id:
		&"atk_ha_ba_quat_duoi", &"atk_ha_ba_combo":
			_dodges.append({"frame": attack.startup_f - 7 + error, "way": Vector3(0, 0, 1)})
		&"atk_ha_ba_vo", &"atk_ha_ba_combo_2":
			_dodges.append({"frame": attack.startup_f - 6 + error, "way": Vector3(side, 0, 0)})
		&"atk_ha_ba_phun":
			_walk = Vector3(side, 0, 0.0) if not _fails else Vector3.ZERO
		&"atk_ha_ba_lan":
			_walk = Vector3(side, 0, 0.4) if not _fails else Vector3.ZERO
		&"atk_ha_ba_song":
			var arrive := attack.startup_f + roundi((12.0 - offset.length()) / 8.0 * 60.0)
			_dodges.append({"frame": arrive - 14 + error, "way": Vector3(0, 0, -1)})
		&"atk_ha_ba_xoay":
			_walk = Vector3(0, 0, 1) if not _fails else Vector3.ZERO
			_dodges.append({"frame": attack.startup_f - 10 + error, "way": Vector3(0, 0, 1)})


func _direction(way: Vector3, offset: Vector3) -> Vector3:
	var away := -offset.normalized()
	return (away * way.z + away.cross(Vector3.UP) * way.x).normalized()


func _current_attack() -> AttackData:
	for attack: AttackData in _boss.data.attacks:
		if attack.animation == _boss.action.assigned_animation:
			return attack
		if attack.chain_next != null and attack.chain_next.animation == _boss.action.assigned_animation:
			return attack.chain_next
	return _facing_attack


func _on_hit(hit: DamageInfo) -> void:
	_hits_taken += 1
	_taken[hit.attack.id] = _taken.get(hit.attack.id, 0.0) + roundf(hit.amount)
	if player.health.current < NEARLY_DEAD and GameState.flask_charges <= 0:
		_falls += 1
		GameState.refill_flask()
		player.health.heal(player.health.max_health)
	elif player.health.current < NEARLY_DEAD:
		# Còn hồ lô thì không để gục trước khi kịp uống; phần cứu này tính vào số lượt uống
		_drinks += 1
		GameState.use_flask()
		player.health.heal(player.health.max_health * player.balance.flask_heal)


func _steer(direction: Vector3) -> void:
	var right := _flat(get_viewport().get_camera_3d().global_basis.x).normalized()
	var x := direction.dot(right)
	var y := direction.dot(right.cross(Vector3.UP))
	for axis: Array in [[&"move_right", x], [&"move_left", -x], [&"move_down", y], [&"move_up", -y]]:
		if (axis[1] as float) > 0.001:
			Input.action_press(axis[0], axis[1])
		else:
			Input.action_release(axis[0])


func _flat(offset: Vector3) -> Vector3:
	return Vector3(offset.x, 0.0, offset.z)
