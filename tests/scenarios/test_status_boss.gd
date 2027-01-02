extends "kit.gd"
## Hiệu ứng trạng thái trong trận Hà Bá, và lệnh console status (S13-07; docs/dac-ta/chien-dau.md, mục 16):
## ngưỡng của boss, mất máu qua mốc đổi phase, chết vì độc, đánh lại từ đầu, thanh cạnh thanh máu boss. Chạy
## thêm --fixed-fps 60.

const ENTRY := Vector3(0, 0.05, 10.2)
const ARMOR_BREAK := &"sta_pha_giap"
const POISON := &"sta_trung_doc"
const CHILL := &"sta_han_bang"
const BURN := &"sta_thieu_dot"
const QUAKE := &"sta_chan_dong"
const BLEED := &"sta_chay_mau"

var _arena: BossArena
var _boss: BossBase


func scene_path() -> String:
	return "res://levels/test/test_boss_ha_ba.tscn"


func run() -> void:
	GameState.reset()
	# Đo chỗ đặt thanh theo cỡ màn hình thật
	root.size = Vector2i(1920, 1080)
	_arena = arena.get_node("ArenaHaBa") as BossArena
	_boss = _arena.boss
	await _check_before()
	await _check_gauge()
	_check_effects()
	await _check_phase()
	_check_restart()
	await _check_console()
	await _check_player_falls_first()
	await _check_death()


func _check_before() -> void:
	print("Chưa vào trận, đang gầm: boss bất tử nên không dồn được gì")
	await reset_player(Vector3(0, 0.05, 14.5))
	check(not _boss.hurtbox.receive(_blow(BLEED, 300.0)) and _boss.statuses.gauges().is_empty(), "chưa vào trận")
	await _enter()
	check(_boss_state() == &"Roar" and not _boss.hurtbox.receive(_blow(BLEED, 300.0))
			and _boss.statuses.gauges().is_empty(), "đang gầm")
	await wait_until(func() -> bool: return _boss_state() == &"Chase", 300)


func _check_gauge() -> void:
	print("Ngưỡng 250; thanh hiện cạnh thanh máu lớn, không hiện trên đầu")
	_pause_boss()
	var bar := _bar().get_node("%Gauges") as StatusGauges
	var above := _boss.get_node("EnemyBars").get_node("%Gauges") as StatusGauges
	_boss.hurtbox.receive(_blow(BLEED, 249.0))
	await ticks(3)
	check(near(_boss.statuses.gauge_of(BLEED).part(), 249.0 / 250.0, 0.001) and _boss.statuses.threshold_of(BLEED) == 250.0, "249 điểm: chưa phát tác")
	check(bar.is_visible_in_tree() and bar.shown().size() == 1 and not above.is_visible_in_tree(), "hiện cạnh thanh boss")
	var screen := Rect2(Vector2.ZERO, _bar().get_viewport_rect().size)
	check(screen.encloses(bar.get_global_rect()), "nằm gọn trong màn hình: %s" % str(bar.get_global_rect()))
	var before := _boss.health.current
	_boss.hurtbox.receive(_blow(BLEED, 1.0))
	var lost := before - _boss.health.current
	check(near(lost, _boss.health.max_health * 0.04 + 1.0, 1.0), "đủ 250: chảy máu mất %.0f trong %.0f" % [lost, _boss.health.max_health])
	check(near(_boss.statuses.threshold_of(BLEED), 325.0, 0.01), "lần sau cần 325")


func _check_effects() -> void:
	print("Phá giáp, hàn băng, chấn động lên boss")
	_boss.statuses.trigger(_status(ARMOR_BREAK))
	check(_boss.hurtbox.defense == _boss.data.defense * 0.5, "phòng ngự còn %.0f" % _boss.hurtbox.defense)
	seed(5)
	var normal := _boss.roll_rest()
	_boss.statuses.trigger(_status(CHILL))
	seed(5)
	check(near(_boss.roll_rest(), normal / 0.7, 0.001), "nghỉ giữa hai chiêu %.2f giây thành %.2f" % [normal, normal / 0.7])
	_boss.poise.setup(_boss.data.poise, _boss.balance.stagger_time_boss)
	_boss.statuses.trigger(_status(QUAKE))
	check(near(_boss.poise.current, _boss.data.poise * 0.3, 0.01) and _boss_state() != &"Hurt", "chấn động: Thế %.0f/300, không choáng ngay" % _boss.poise.current)
	_boss.poise.add(_boss.data.poise * 0.45)
	_boss.statuses.trigger(_status(QUAKE))
	check(_boss.poise.is_broken() and _boss_state() == &"Stagger", "Thế đã 75% thì Phá Thế luôn")


func _check_phase() -> void:
	print("Trúng độc đưa boss qua mốc đổi phase: gầm như khi trúng đòn; lúc gầm thì độc ngừng")
	_boss.machine.process_mode = Node.PROCESS_MODE_INHERIT
	_boss.reset_fight()
	_boss.start_fight(player)
	await wait_until(func() -> bool: return _boss_state() == &"Chase", 300)
	_boss.health.apply_damage(_blow(&"", 0.0, _boss.health.max_health * 0.5 - 10.0))
	# Cho boss ra chiêu tự do để nó tự thấy mình đã qua mốc; người chơi đứng xa và không chết
	player.set_invincible(true)
	_boss.statuses.trigger(_status(POISON))
	check(_boss.current_phase == 1, "sát mốc: vẫn phase 1")
	check(await wait_until(func() -> bool: return _boss_state() == &"Roar", 900) and _boss.current_phase == 2, "qua mốc thì gầm, sang phase 2")
	var at_roar := _boss.health.current
	var gauge := _boss.statuses.gauge_of(POISON)
	var left := 0.0 if gauge == null else gauge.time_left
	await game_time(1.0)
	check(left > 1.0 and _boss_state() == &"Roar" and _boss.health.current == at_roar and gauge.time_left == left,
			"đang gầm thì không mất máu, độc còn nguyên %.1f giây" % left)
	player.set_invincible(false)


func _check_restart() -> void:
	print("Đánh lại từ đầu thì hết hiệu ứng, ngưỡng về như cũ")
	_boss.statuses.trigger(_status(ARMOR_BREAK))
	_boss.statuses.trigger(_status(BLEED))
	_boss.reset_fight()
	check(_boss.statuses.gauges().is_empty() and _boss.hurtbox.defense == _boss.data.defense
			and _boss.statuses.threshold_of(BLEED) == 250.0 and _boss.health.current == _boss.health.max_health, "như lúc chưa đánh")


func _check_console() -> void:
	print("Lệnh console status")
	var keys := arena.get_node("DebugKeys") as DebugKeys
	press_key(KEY_QUOTELEFT)
	await ticks(2)
	var console: DebugConsole = null
	for node: Node in keys.get_children():
		if node is DebugConsole:
			console = node
	var list := console.execute("status")
	check(list.count("\n") == 5 and list.contains("trung_doc") and list.contains("hệ Mộc"), "không ghi tên thì liệt kê sáu hiệu ứng")
	check(console.execute("status trung_doc").contains("Người chơi") and player.statuses.is_active(POISON), "không khóa ai thì lên mình")
	check(console.execute("status linh_tinh").contains("trung_doc"), "sai tên thì liệt kê")
	press_key(KEY_QUOTELEFT)
	await ticks(2)
	player.revive()
	await reset_player(ENTRY, Vector3.FORWARD)
	_boss.start_fight(player)
	await wait_until(func() -> bool: return _boss_state() == &"Chase", 300)
	_pause_boss()
	player.set_invincible(true)
	await reset_player(_boss.global_position + Vector3(0, 0, 6), Vector3.FORWARD)
	await tap(&"lock_on", 2)
	await ticks(3)
	check(player.targeting.is_locked() and console.execute("status sta_pha_giap").contains(_boss.data.name)
			and _boss.statuses.is_active(ARMOR_BREAK), "đang khóa boss thì lên boss")
	player.set_invincible(false)


func _check_player_falls_first() -> void:
	print("Người chơi gục trước thì thua, dù boss đang cháy và chỉ còn 5 máu")
	var beaten := _beaten()
	_boss.health.current = 5.0
	_boss.statuses.trigger(_status(BURN))
	player.hurtbox.receive(info(100000.0))
	await game_time(1.5)
	check(state() == "Dead" and _boss.health.current == 5.0 and not _boss.hurtbox.receive(_blow(&"", 0.0, 1000.0)),
			"1,5 giây sau boss vẫn còn 5 máu, phép đang bay tới cũng không hạ được")
	_boss.machine.process_mode = Node.PROCESS_MODE_INHERIT
	await wait_state(["Idle"], 900)
	await ticks(3)
	check(not _arena.in_fight and beaten.is_empty() and not GameState.has_flag(_boss.data.id)
			and _boss.health.current == _boss.health.max_health and _boss.statuses.gauges().is_empty(), "sống lại thì đánh lại từ đầu")
	await _enter()
	await wait_until(func() -> bool: return _boss_state() == &"Chase", 300)
	check(_arena.in_fight and _boss.hurtbox.receive(_blow(&"", 0.0)), "vào lại thì boss ăn đòn như thường")


func _check_death() -> void:
	print("Boss chết vì độc thì vẫn là thắng trận")
	var beaten := _beaten()
	_boss.current_phase = 2
	_boss.health.current = 5.0
	player.set_invincible(true)
	_boss.statuses.trigger(_status(POISON))
	check(await wait_until(func() -> bool: return _boss_state() == &"Dead", 120) and _boss.statuses.gauges().is_empty(), "còn 5 máu thì chết trong nửa giây")
	await ticks(2)
	check(beaten == ([&"boss_ha_ba"] as Array[StringName]) and GameState.has_flag(&"boss_ha_ba") and not _arena.in_fight, "tính là thắng, trận kết thúc")


func _enter() -> void:
	player.global_position = ENTRY
	await wait_until(func() -> bool: return _boss.fighting, 120)
	await ticks(2)


## Các boss bị hạ từ lúc này.
func _beaten() -> Array[StringName]:
	var beaten: Array[StringName] = []
	EventBus.boss_defeated.connect(func(boss_id: StringName) -> void: beaten.append(boss_id))
	return beaten


func _pause_boss() -> void:
	_boss.machine.transition_to(&"Chase")
	_boss.machine.process_mode = Node.PROCESS_MODE_DISABLED


func _boss_state() -> StringName:
	return _boss.machine.current.name


func _status(id: StringName) -> StatusData:
	return Database.get_data(id) as StatusData


## Đòn dồn chừng này điểm vào thanh của hiệu ứng này.
func _blow(id: StringName, points: float, amount := 1.0) -> DamageInfo:
	var blow := info(amount, Vector3.FORWARD, 0.0)
	blow.status = null if id == &"" else _status(id)
	blow.status_points = points
	return blow


func _bar() -> BossBar:
	return arena.find_children("*", "BossBar", true, false)[0] as BossBar
