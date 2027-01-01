extends "test_duel.gd"
## Người chơi máy đánh Đao Phủ Thiên Lao với đúng nhân vật lúc mới vào game (S12C-05; docs/dac-ta/mo-dau.md, mục 4).
## Trận này thua cũng đi tiếp, nên số cần đo là: gục lần đầu sau bao lâu, và người giỏi có hạ được mà không gục không.
## Khác test_duel: máu đếm riêng nên gục đúng lúc về 0, kể cả khi còn hồ lô mà chưa kịp uống. Tham số như test_duel, số thứ năm là ID xuất thân. Chạy thêm --fixed-fps 60.

const PLATFORM := "res://levels/prologue/tram_tien_dai.tscn"

## Máu thật của người chơi máy không xuống dưới mức này, để họ không chết thật giữa lúc đo.
const FLOOR := 300.0

# Máu mà người chơi đáng lẽ còn
var _life := 0.0
var _first_fall := 0.0
var _left_at_fall := 0.0


func scene_path() -> String:
	return "res://main.tscn"


func run() -> void:
	var args := OS.get_cmdline_user_args()
	_skill = float(args[1]) if args.size() > 1 else 0.9
	_greed = float(args[2]) if args.size() > 2 else 4.0
	seed(int(args[3]) if args.size() > 3 else 5)
	var origin := StringName(args[5]) if args.size() > 5 else &"org_kiem_khach"
	# Người mới chỉ bấm đòn thường
	_plain = _skill < 0.7
	GameState.start_new(origin, &"key_linh_qua_tu", GameState.DEFAULT_PALETTE, "")
	GameState.start_prologue(PLATFORM)
	GameState.take_back_gear()
	GameState.receive_flask()
	for flag: StringName in [&"f_h0_dut_cong", &"f_h0_lay_vu_khi", &"f_h0_ha_mot", &"f_h0_san_trong", &"f_h0_qua_cau", &"f_h0_ho_lo", &"f_h0_toi_dai_chem"]:
		GameState.set_flag(flag)
	SceneManager.load_level(PLATFORM)
	await ticks(2)
	await wait_until(func() -> bool: return not SceneManager.is_busy, 400)
	_boss = (Level.active as TramTienDai).arena.boss
	_life = player.health.max_health
	player.hurtbox.hit_received.connect(_on_hit)
	player.health.healed.connect(func(amount: float) -> void: _life = minf(_life + amount, player.health.max_health))
	EventBus.boss_defeated.connect(func(_id: StringName) -> void: _boss = null)
	player.place(Vector3(52.0, 0.05, -19.0), Vector3.FORWARD)
	while _boss != null and _time < LIMIT:
		_think()
		await physics_frame
		_time += STEP * Engine.time_scale
		if _boss != null and not is_equal_approx(_boss.health.current, _last_health):
			_last_health = _boss.health.current
			_quiet = 0.0
		_quiet += STEP
		if _quiet > STALL:
			break
		if _falls == 1 and _first_fall == 0.0 and _boss != null:
			_first_fall = _time
			_left_at_fall = _boss.health.current / _boss.health.max_health
	_steer(Vector3.ZERO)
	print("%s, tay nghề %.1f, mỗi lần hở %.1f nhát: gục lần đầu %s, hạ boss %.0f giây, trúng %d nhát, gục %d lần, uống %d lượt" % [
			GameState.origin().name, _skill, _greed,
			"không" if _first_fall == 0.0 else "%.0f giây (boss còn %d%%)" % [_first_fall, roundi(_left_at_fall * 100.0)],
			_time, _hits_taken, _falls, _drinks])
	print("máu mất theo chiêu: ", _taken)
	check(_boss == null, "hạ được Đao Phủ trong %.1f phút" % (_time / 60.0))


func _think() -> void:
	if (
			_life < player.health.max_health * 0.45 and GameState.flask_charges > 0 and state() in ["Idle", "Move"]
			and _boss.machine.current.name in [&"Recover", &"Chase"] and player.buffer.pending() == &""):
		_drinks += 1
		_swings_left -= 1
		_steer(Vector3.ZERO)
		player.buffer.push(&"flask", 0.2)
		return
	super()


func _on_hit(hit: DamageInfo) -> void:
	_hits_taken += 1
	_taken[hit.attack.id] = _taken.get(hit.attack.id, 0.0) + roundf(hit.amount)
	_life -= hit.amount
	if _life <= 0.0:
		_falls += 1
		GameState.refill_flask()
		_life = player.health.max_health
	player.health.current = maxf(_life, FLOOR)


func _plan_defense(attack: AttackData, offset: Vector3) -> void:
	super(attack, offset)
	var error := roundi(randfn(0.0, 5.0 * (1.4 - _skill))) + (22 if _fails else 0)
	var side := -1.0 if randf() < 0.5 else 1.0
	match attack.id:
		&"atk_dao_phu_quet", &"atk_dao_phu_quet_nguoc":
			_dodges.append({"frame": attack.startup_f - 7 + error, "way": Vector3(0, 0, 1)})
		&"atk_dao_phu_bo":
			_dodges.append({"frame": attack.startup_f - 6 + error, "way": Vector3(side, 0, 0)})
		&"atk_dao_phu_xoay":
			_walk = Vector3(0, 0, 1) if not _fails else Vector3.ZERO
			_dodges.append({"frame": attack.startup_f - 10 + error, "way": Vector3(0, 0, 1)})
		&"atk_dao_phu_nhay":
			_dodges.append({"frame": attack.startup_f - 6 + error, "way": Vector3(side, 0, 0.3)})
