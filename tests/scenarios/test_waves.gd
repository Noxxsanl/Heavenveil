extends "res://tests/scenarios/test_duel.gd"
## Người chơi máy đánh Thí Luyện để đo độ khó từng đợt (S6-04; docs/can-bang.md, mục 6). Chết thật, hồi sinh ở
## Linh Đài rồi đánh lại đợt đó, như người chơi. Chạy thêm --fixed-fps 60. Ba số sau tên bài: tay nghề né đòn
## 0–1, số nhát liền nhau rồi mới lùi, số ngẫu nhiên; số thứ tư là đánh tới hết đợt mấy, mặc định 12; thứ năm là ID
## xuất thân để đổi vũ khí: org_kiem_khach (kiếm), org_vo_phu (đại đao), org_tang_nhan (côn). Bỏ trống là đồ mặc định.
## Thêm --wave=11 vào cuối thì đánh từ đợt 11; --set=<đường dẫn> thì đánh một bảng đợt khác, để so các cách xếp quái.

const REST_BELOW := 0.7
## Kẻ ở gần trong chừng này mét thì chưa uống hồ lô.
const DRINK_ROOM := 3.2
const BACK_OFF := 0.8
const GIVE_UP := 8
## Thể Lực còn ít hơn chừng này lần giá một cú né thì thôi chém, để dành mà né: người chơi nào cũng học điều này sau
## vài lần chết.
const KEEP_DODGES := 2.0

var _director: WaveDirector
var _wave_time := 0.0
var _back_off := 0.0
var _swings := 0
# Số lần cần né mà đang dở việc hoặc hết sức
var _late := 0
# Đòn đang bay tới: lúc cần né, kẻ ra đòn
var _threats: Array[Dictionary] = []
var _known: Dictionary[int, bool] = {}


func scene_path() -> String:
	return "res://levels/test/test_thi_luyen.tscn"


func time_limit() -> int:
	return 400


## test_duel đọc số thứ tư làm phần tải trọng; ở bài này số đó là đợt cuối.
func load_part() -> float:
	return 0.5


func run() -> void:
	var args := OS.get_cmdline_user_args()
	_skill = float(args[1]) if args.size() > 1 else 0.6
	_greed = float(args[2]) if args.size() > 2 else 3.0
	seed(int(args[3]) if args.size() > 3 else 5)
	var last := int(args[4]) if args.size() > 4 else 12
	GameState.reset()
	if args.size() > 5:
		GameState.start_new(StringName(args[5]), &"", GameState.DEFAULT_PALETTE, "")
		await ticks(2)
		player.revive()
	_director = arena.get_node("WaveDirector") as WaveDirector
	for arg: String in args:
		if arg.begins_with("--set="):
			_director.wave_set = load(arg.trim_prefix("--set=")) as WaveSet
	_director.keep_going()
	player.hurtbox.hit_received.connect(func(hit: DamageInfo) -> void:
		_hits_taken += 1
		_taken[hit.attack.id] = _taken.get(hit.attack.id, 0.0) + roundf(hit.amount))
	player.health.died.connect(func() -> void: _falls += 1)
	print("tay nghề %.1f, %.0f nhát mỗi lượt, cầm %s" % [_skill, _greed, GameState.weapon_in_hand().data().name])
	var whole := 0.0
	var first := _director.number + 1
	for number: int in range(first, last + 1):
		_director.rest_left = 0.1
		var row := await _fight_wave(number)
		whole += row[0]
		print("đợt %2d · %4.0f giây · trúng %2d nhát · uống %d · chết %d%s" % [
				number, row[0], row[1], row[2], row[3], "" if row[4] else " · KHÔNG QUA ĐƯỢC"])
	var pause := _director.wave_set.rest_time
	print("cả thảy %.1f phút đánh, thêm %d lần nghỉ %.0f giây là %.1f phút" % [
			whole / 60.0, last - first + 1, pause, (whole + (last - first + 1) * pause) / 60.0])
	print("cần né mà không né nổi: %d lần" % _late)
	print("máu mất theo chiêu: ", _taken)
	check(true, "đo xong")


## Đánh tới khi xong đợt này: [giây, số nhát trúng, lượt hồ lô, số lần chết, có qua được không].
func _fight_wave(number: int) -> Array:
	var hits := _hits_taken
	var falls := _falls
	var drinks := _drinks
	var seconds := 0.0
	while _director.number < number or _director.rest_left <= 0.0:
		if _falls - falls >= GIVE_UP:
			# Bỏ qua đợt này để đo tiếp đợt sau
			for enemy: EnemyBase in _enemies():
				enemy.hurtbox.hit_received.emit(info(99999.0))
			_director._queue.clear()
		if not player.health.is_dead():
			_think()
		else:
			_threats.clear()
			_steer(Vector3.ZERO)
		if _director.rest_left > 0.2:
			_director.rest_left = 0.2
		await physics_frame
		seconds += STEP * Engine.time_scale
		if _director.number == number and _director.rest_left > 0.0 and _director.remaining() == 0 and _wave_done(number):
			break
	_steer(Vector3.ZERO)
	_threats.clear()
	var passed_wave := _falls - falls < GIVE_UP
	# Người chơi nào cũng ghé Linh Đài khi yếu
	if player.health.current < player.health.max_health * REST_BELOW or GameState.flask_charges < 2:
		await wait_state(["Idle", "Move"])
		GameState.rest_at(&"ld_test_02")
	return [seconds, _hits_taken - hits, _drinks - drinks, _falls - falls, passed_wave]


func _wave_done(number: int) -> bool:
	return _director.number == number and not player.health.is_dead()


func _think() -> void:
	_back_off = maxf(_back_off - STEP, 0.0)
	_wave_time += STEP * Engine.time_scale
	_watch()
	if state() in ["Hurt", "Drink", "Execution", "Dead"]:
		_steer(Vector3.ZERO)
		return
	if _dodge_threats():
		return
	var enemy := _nearest()
	if enemy == null:
		_steer(-_flat(player.global_position).normalized() if player.global_position.length() > 2.0 else Vector3.ZERO)
		return
	var offset := _flat(enemy.global_position - player.global_position)
	if player.health.current < player.health.max_health * 0.45 and GameState.flask_charges > 0:
		if offset.length() > DRINK_ROOM and state() in ["Idle", "Move"]:
			_drinks += 1
			player.buffer.push(&"flask", 0.2)
			return
		_steer(_way_out())
		return
	if _back_off > 0.0:
		_steer(_way_out())
		return
	_strike_at(offset)


func _strike_at(offset: Vector3) -> void:
	_steer(offset.normalized())
	if offset.length() > 6.0 and player.mana.has(35.0) and state() in ["Idle", "Move"]:
		player.buffer.push(&"cast", 0.2)
		return
	if offset.length() > ATTACK_REACH or player.buffer.pending() != &"" or state() == "Art":
		return
	if player.stamina.current < player.balance.dodge_stamina * KEEP_DODGES:
		_back_off = BACK_OFF
		return
	if player.mana.has(60.0) and state() in ["Idle", "Move"]:
		player.buffer.push(&"art", 0.2)
	elif state() != "Attack" or _can_chain():
		player.buffer.push(&"attack", 0.2)
		_swings += 1
		if _swings >= maxi(roundi(randfn(_greed, 1.0)), 1):
			_swings = 0
			_back_off = BACK_OFF


## Kẻ nào vừa ra đòn thì tính sẵn lúc phải né. Đọc sai thì bấm trễ, hoặc không thấy vì ở sau lưng.
func _watch() -> void:
	for enemy: EnemyBase in _enemies():
		var id := enemy.get_instance_id()
		var attacking := enemy.machine.current.name == &"Attack"
		if attacking and not _known.get(id, false):
			var attack := enemy.plan
			# Chiêu nhiều nhát thì mỗi nhát là một lần phải né
			var lead := 0
			while attack != null:
				var travel := 0.0
				if attack.projectile != null:
					travel = enemy.global_position.distance_to(player.global_position) / attack.projectile_speed
				var late := randfn(0.0, 0.08 * (1.4 - _skill)) + (0.35 if randf() > 0.35 + _skill * 0.6 else 0.0)
				_threats.append({
					"enemy": enemy, "at": _wave_time + (lead + attack.startup_f) / 60.0 + travel - 0.11 + late,
					"reach": 99.0 if attack.projectile != null else maxf(attack.range_max, attack.hit_range) + 1.0})
				lead += attack.startup_f + attack.active_f
				attack = attack.chain_next
		_known[id] = attacking


func _dodge_threats() -> bool:
	for threat: Dictionary in _threats.duplicate():
		var enemy: Variant = threat["enemy"]
		if not is_instance_valid(enemy) or (enemy as EnemyBase).health.is_dead():
			_threats.erase(threat)
			continue
		if _wave_time < (threat["at"] as float):
			continue
		_threats.erase(threat)
		var offset := _flat((enemy as EnemyBase).global_position - player.global_position)
		if offset.length() > (threat["reach"] as float):
			continue
		var side := -1.0 if randf() < 0.5 else 1.0
		_steer(_direction(Vector3(side, 0, 0.3), offset))
		if player.stamina.current < player.balance.dodge_stamina or state() in ["Art", "Dodge"]:
			_late += 1
		player.buffer.push(&"dodge", 0.15)
		return true
	return false


## Lùi khỏi đám địch, nhưng không lùi vào tường.
func _way_out() -> Vector3:
	var away := Vector3.ZERO
	for enemy: EnemyBase in _enemies():
		var offset := _flat(player.global_position - enemy.global_position)
		away += offset.normalized() / maxf(offset.length(), 0.5)
	var from_middle := _flat(player.global_position)
	away -= from_middle.normalized() * maxf(from_middle.length() - 5.0, 0.0) * 0.6
	return away.normalized()


func _nearest() -> EnemyBase:
	var best: EnemyBase = null
	var best_distance := INF
	for enemy: EnemyBase in _enemies():
		var distance := enemy.global_position.distance_to(player.global_position)
		# Lính bắn nỏ đáng hạ trước
		if enemy.data.is_ranged():
			distance *= 0.7
		if distance < best_distance:
			best_distance = distance
			best = enemy
	return best


func _enemies() -> Array[EnemyBase]:
	var result: Array[EnemyBase] = []
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		if not node.is_queued_for_deletion():
			result.append(node as EnemyBase)
	return result
