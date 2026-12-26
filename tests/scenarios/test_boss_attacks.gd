extends "kit.gd"
## Các chiêu của Hà Bá (S5-02, S5-10; docs/dac-ta/ke-dich-va-boss.md, mục 5 và 6): đúng bảng số, chớp báo đúng
## lúc, trúng đúng sát thương, né đúng nhịp thì không mất máu, bị cắt ngang thì dọn sạch. Chạy thêm
## --fixed-fps 60.

const MOVES := "res://data/attacks/atk_ha_ba_%s.tres"
## Bảng ở đặc tả: báo đòn, hiệu lực, hồi (giây), hệ số đòn, chớp đỏ, trọng số, hồi chiêu.
const TABLE: Dictionary[String, Array] = {
	"quat_duoi": [0.7, 0.25, 0.8, 1.0, false, 3.0, 3.0],
	"vo": [0.6, 0.2, 1.0, 1.2, false, 3.0, 2.0],
	"phun": [0.9, 1.2, 1.0, 0.3, false, 2.0, 6.0],
	"lan": [2.2, 0.3, 1.5, 1.4, true, 1.0, 12.0],
	"song": [1.0, 3.0, 1.2, 0.8, false, 2.0, 8.0],
	"combo": [0.6, 0.25, 0.0, 1.0, false, 2.0, 5.0],
	"combo_2": [0.5, 0.2, 1.2, 1.2, false, 0.0, 0.0],
	"xoay": [3.0, 0.3, 1.8, 1.6, true, 1.0, 15.0],
}

var _boss: BossBase
var _arena: BossArena
# Ghi lại trong lần ra chiêu gần nhất
var _perfects := 0
var _flashes: Array[int] = []
var _highest := 0.0


func scene_path() -> String:
	return "res://levels/test/test_boss_ha_ba.tscn"


func run() -> void:
	GameState.reset()
	_arena = arena.get_node("ArenaHaBa") as BossArena
	_boss = _arena.boss
	player.hurtbox.perfect_dodged.connect(func(_info: DamageInfo) -> void: _perfects += 1)
	await reset_player(Vector3(0, 0.05, 10.2))
	await wait_until(func() -> bool: return _boss.machine.current.name == &"Chase")
	_check_table()
	await _check_tail()
	await _check_bite()
	await _check_jet()
	await _check_dive()
	await _check_wave()
	await _check_combo()
	await _check_whirl()
	await _check_dash_through()
	await _check_interrupted()


func _check_table() -> void:
	print("Bảng số khớp với đặc tả; mỗi chuỗi ép không quá 4 giây; hồi đòn đủ để uống hồ lô")
	for key: String in TABLE:
		var attack := _attack(key)
		var row := TABLE[key]
		var actual := [
				attack.startup_f / 60.0, attack.active_f / 60.0, attack.recovery_f / 60.0,
				attack.motion_value, attack.red, attack.weight, attack.cooldown]
		var same: bool = attack.red == row[4]
		for i: int in [0, 1, 2, 3, 5, 6]:
			same = same and near(actual[i], row[i], 0.001)
		check(same, "%s: %s" % [key, str(actual)])
		check(attack.pressure_f() / 60.0 <= player.balance.boss_pressure_max, "%s: ép %.1f giây" % [key, attack.pressure_f() / 60.0])
		check(attack.flash_before_f == (24 if attack.red else 15), "%s: chớp trước %d khung" % [key, attack.flash_before_f])
		# Bóng nước đứng yên 0,8 giây trước khi trồi lên, chiêu khác thôi xoay theo 0,15 giây trước khi đánh
		check(attack.tracking_stop_f == (48 if key == "lan" else 9), "%s: thôi bám theo trước %d khung" % [key, attack.tracking_stop_f])
		if attack.chain_next == null:
			var open := attack.recovery_f / 60.0 + player.balance.boss_rest_min[1]
			check(open >= player.balance.flask_duration, "%s: hở ít nhất %.1f giây sau đòn" % [key, open])


func _check_tail() -> void:
	print("Quật đuôi")
	var attack := _attack("quat_duoi")
	await _expect(attack, 3.0, 1)
	await _expect(attack, 5.2, 0, "đứng ngoài tầm")
	await _expect(attack, 3.0, 0, "né lùi", [[-9, Vector3.BACK]])
	await _expect(attack, 3.0, 0, "né tại chỗ", [[-6, Vector3.ZERO]])
	check(_perfects == 1, "tính là Né Chuẩn")
	check(_flashes == ([27] as Array[int]), "chớp ở khung %s" % str(_flashes))


func _check_bite() -> void:
	print("Vồ cắn")
	var attack := _attack("vo")
	await _expect(attack, 5.0, 1)
	var from := _boss.global_position
	await _expect(attack, 7.0, 0, "né ngang", [[-9, Vector3.LEFT]])
	check(near(_boss.global_position.distance_to(Vector3.ZERO), 5.0, 0.2) or _boss.global_position == from, "lao %.2f m" % _boss.global_position.length())
	await _expect(attack, 1.3, 1, "áp sát")
	await _expect(attack, 1.3, 0, "áp sát rồi né ngang", [[-9, Vector3.LEFT]])
	check(_highest < 0.25, "vồ lúc hai thân sát nhau: không ai văng lên (%.2f m)" % _highest)
	# Người chơi chạy ngang suốt: boss xoay theo cho tới 9 khung trước khi ra đòn
	await _expect(attack, 4.0, 1, "chạy ngang lúc nó còn xoay theo", [], Vector3.RIGHT)
	# Lao đủ 5 m thì vọt qua người đứng gần, chạy vòng quanh là khỏi cần né
	for key: String in ["vo", "combo_2"]:
		for radius: float in [1.3, 2.0]:
			for side: float in [-1.0, 1.0]:
				var hits := await _circle(_attack(key), radius, side)
				check(hits == 1, "%s: chạy vòng quanh cách %.1f m %s thì trúng %d nhát" % [key, radius, "sang trái" if side < 0.0 else "sang phải", hits])
	await _expect(attack, 2.5, 0, "né tại chỗ", [[-6, Vector3.ZERO]])
	check(_gap() < 2.5 and _boss.global_position.z > 0.5, "hụt thì dừng ngay trước mặt, cách %.2f m, đánh trả được" % _gap())


func _check_jet() -> void:
	print("Phun tia nước")
	var attack := _attack("phun")
	var start := 0.0
	var sweeps: Array[float] = []
	for i: int in 2:
		var hits := await _play(attack, 6.0)
		check(hits.size() >= 1 and hits.size() <= 4, "đứng yên: %d nhát" % hits.size())
		for hit: DamageInfo in hits:
			check(near(hit.amount, _damage(attack), 0.01), "mỗi nhát %.0f" % hit.amount)
		start = rad_to_deg(Vector3.BACK.signed_angle_to(_boss.facing, Vector3.UP))
		sweeps.append(absf(start) * 2.0)
	# Đo ở khung hiệu lực cuối, còn thiếu một phần bảy mươi hai của cung
	check(near(sweeps[0], 59.0, 1.5) and near(sweeps[1], 59.0, 1.5), "quét %.0f độ" % sweeps[0])
	# Đứng sát thì ở trong tia suốt cú quét: đúng một nhát mỗi 12 khung, khựng hình cũng không thêm nhát nào
	for i: int in 2:
		var close := await _play(attack, 1.7)
		check(close.size() >= 3 and close.size() <= 6, "đứng sát: %d nhát, không quá 6" % close.size())
	var beam := _boss.get_node("%Beam") as MeshInstance3D
	check(not beam.visible, "hết tia thì tắt")


func _check_dive() -> void:
	print("Lặn rồi trồi lên")
	var attack := _attack("lan")
	await _expect(attack, 4.0, 1)
	check(_highest < 0.25, "đứng im giữa bóng nước: không ai văng lên (cao nhất %.2f m)" % _highest)
	check(_gap() > 0.9, "hai thân tách nhau %.2f m" % _gap())
	check(_boss.collision_layer == 4 and not _boss.hurtbox.iframes, "trồi lên rồi thì cản đường và nhận đòn lại")
	check(_flashes == ([108] as Array[int]), "chớp đỏ ở khung %s" % str(_flashes))
	await _expect(attack, 4.0, 0, "chạy ra khỏi bóng nước", [], Vector3.LEFT)
	await _expect(attack, 4.0, 1, "né tại chỗ không thoát", [[-6, Vector3.ZERO]])
	check(_perfects == 0, "đòn đỏ không cho Né Chuẩn")
	# Lúc chìm thì không đánh trúng được
	await _begin(attack, 4.0)
	await wait_until(func() -> bool: return _boss.action.frame() >= 60)
	check(not _boss.hurtbox.receive(_blow(100.0)) and _boss.collision_layer == 0, "đang dưới nước: không trúng đòn, không cản đường")
	await wait_until(func() -> bool: return _boss.action.frame() >= 114)
	check(AudioManager._duck_db < -3.0, "chớp đỏ thì nhạc nhỏ đi (%.0f dB)" % AudioManager._duck_db)
	await wait_until(func() -> bool: return _boss.machine.current.name != &"Attack")
	# Lội nước sâu chạy chậm, nên phải thêm một cú né mới ra kịp
	_arena._water.rise(0.05)
	await game_time(0.2)
	await _expect(attack, 0.0, 0, "trong nước sâu, chạy rồi né", [[-24, Vector3.BACK]], Vector3.BACK, Vector3(9.2, 0, 0))
	_arena._water.recede(0.05)
	await game_time(0.2)


func _check_wave() -> void:
	print("Sóng: không có chỗ đứng yên mà thoát, né xuyên qua thì thoát")
	var attack := _attack("song")
	for at: Vector3 in [Vector3(0, 0, 6), Vector3(10.2, 0, 0), Vector3(-7, 0, -6.5), Vector3(0, 0, 10.6)]:
		var hits := await _play(attack, 6.0, [], Vector3.ZERO, at)
		check(hits.size() == 1 and near(hits[0].amount, _damage(attack), 0.01) and hits[0].direction.angle_to(_boss.facing) < 0.02,
				"đứng ở (%.0f, %.0f): trúng một lần, bị cuốn theo sóng" % [at.x, at.z])
	# Sóng chạy từ mép sau lưng boss, 8 m/giây, tới chỗ đứng sau 18 m
	await _expect(attack, 6.0, 0, "né về phía sóng", [[135 - 15, Vector3.FORWARD]])
	await _expect(attack, 6.0, 1, "né cùng chiều sóng", [[135 - 15, Vector3.BACK]])
	check(not (_boss.get_node("%WaveCrest") as Node3D).visible, "sóng qua rồi thì mất")


func _check_combo() -> void:
	print("Combo hai đòn: né hai lần")
	var first := _attack("combo")
	var hits := await _play(first, 3.0)
	check(hits.size() == 2 and near(hits[0].amount, _damage(first), 0.01) and near(hits[1].amount, _damage(first.chain_next), 0.01),
			"đứng yên: trúng %d đòn" % hits.size())
	check(_flashes == ([21, 66] as Array[int]), "chớp hai lần, khung %s" % str(_flashes))
	# Đòn sau bắt đầu ở khung 51, hiệu lực từ khung 81
	await _expect(first, 3.0, 0, "né hai lần", [[-6, Vector3.ZERO], [81 - 36 - 6, Vector3.LEFT]])
	check(_perfects >= 1, "được %d lần Né Chuẩn" % _perfects)


func _check_whirl() -> void:
	print("Xoáy nước: hút về giữa rồi đập")
	var attack := _attack("xoay")
	await _expect(attack, 6.0, 1)
	check(player.pull.is_zero_approx(), "đập xong thì thôi hút")
	await _begin(attack, 6.0)
	await wait_until(func() -> bool: return _boss.action.frame() >= 62)
	var before := player.global_position.z
	await ticks(60)
	check(near(before - player.global_position.z, 2.5, 0.1), "một giây bị kéo %.2f m" % (before - player.global_position.z))
	await wait_until(func() -> bool: return _boss.machine.current.name != &"Attack")
	await _expect(attack, 6.0, 0, "né ra ngoài lúc sắp đập", [[-9, Vector3.BACK]])
	await _expect(attack, 6.0, 0, "chạy ngược chiều hút", [], Vector3.BACK)
	# Boss đang ở sát mép thì phải lướt xa nhất: vẫn dừng ngay giữa, đúng tâm vòng đỏ
	for from: Vector3 in [Vector3(10.0, 0, 0), Vector3(-4.0, 0, 3.0)]:
		await _begin(attack, 0.0, Vector3(0, 0, 8.0), from)
		await wait_until(func() -> bool: return _boss.action.frame() >= 62)
		var ring := _boss.get_node("%WhirlRing") as Node3D
		var center := _boss.global_position
		check(_flat(center).length() < 0.15 and _flat(ring.global_position - center).length() < 0.05,
				"từ chỗ cách tâm %.0f m: dừng cách tâm %.2f m" % [from.length(), _flat(center).length()])
		await wait_until(func() -> bool: return _boss.action.frame() >= attack.startup_f + 2)
		var slam := (_boss.get_node("%WhirlHitbox") as Node3D).global_position
		check(_flat(slam - ring.global_position).length() < 0.05 and _flat(_boss.global_position - center).length() < 0.05, "đập đúng chỗ vòng đỏ, thân boss không trôi")
		await wait_until(func() -> bool: return _boss.machine.current.name != &"Attack")


func _check_dash_through() -> void:
	print("Nhất Thiểm vào boss đang hoạt động: lướt xuyên qua, dừng trong thân nó thì tách ra")
	for gap: float in [1.5, 3.0, 3.8, 4.3]:
		await _begin(_attack("quat_duoi"), gap)
		_boss.machine.transition_to(&"Recover", {"attack": _attack("quat_duoi")})
		_highest = 0.0
		await tap(&"art", 1, "pad")
		await wait_state(["Art"], 10)
		while state() == "Art" or _boss.machine.current.name == &"Recover":
			await physics_frame
			_highest = maxf(_highest, maxf(player.global_position.y, _boss.global_position.y))
		var moved := _flat(_boss.global_position).length()
		check(moved < 0.05 and _highest < 0.2 and (player.global_position.z < 0.0 or gap > 4.0),
				"cách %.1f m: boss dời %.2f m, người ở z %.2f, cao nhất %.2f" % [gap, moved, player.global_position.z, _highest])
		check(_gap() > 1.0 and player.get_collision_mask_value(3) and player.get_collision_exceptions().is_empty(), "xong thì hai thân cách nhau %.2f m" % _gap())


func _check_interrupted() -> void:
	print("Bị cắt ngang giữa chiêu: không để lại gì")
	for key: String in ["quat_duoi", "phun", "lan", "song", "xoay"]:
		var attack := _attack(key)
		await _begin(attack, 6.0)
		var cut := attack.startup_f + (6 if key != "xoay" else -40)
		await wait_until(func() -> bool: return _boss.action.frame() >= cut)
		_boss.machine.transition_to(&"Idle")
		await ticks(3)
		var on: Array[String] = []
		for node: Node in get_tree().get_nodes_in_group(Hitbox.GROUP):
			if _boss.is_ancestor_of(node) and not (node as Hitbox).shape_node.disabled:
				on.append(node.name)
		for path: String in ["%Beam", "%WaveCrest", "%Swirl", "%DiveRing", "%WhirlRing"]:
			if (_boss.get_node(path) as Node3D).visible:
				on.append(path)
		check(on.is_empty() and player.pull.is_zero_approx() and _boss.collision_layer == 4 and not _boss.hurtbox.iframes,
				"%s: %s" % [key, "sạch" if on.is_empty() else str(on)])
		await game_time(0.3)
		var loud := ["%JetSound", "%WaveSound", "%WhirlSound"].filter(
				func(path: String) -> bool: return (_boss.get_node(path) as AudioStreamPlayer3D).playing)
		check(loud.is_empty(), "%s: tiếng cũng tắt %s" % [key, str(loud)])


## Ra chiêu rồi so số nhát trúng; count −1 là ít nhất một nhát.
func _expect(
		attack: AttackData, distance: float, count: int, what := "đứng yên", dodges: Array = [],
		walk := Vector3.ZERO, at := Vector3.INF) -> void:
	var hits := await _play(attack, distance, dodges, walk, at)
	var lost := player.health.max_health - player.health.current
	var right := hits.size() == count if count >= 0 else hits.size() > 0
	if count > 0 and right:
		right = near(lost, _damage(attack) * count, 0.5)
	check(right, "%s, cách %.1f m: trúng %d nhát, mất %.0f máu" % [what, distance, hits.size(), lost])


## Boss đứng giữa sân ra chiêu này, người chơi đứng trước mặt cách distance mét (hoặc ở at) và chạy về
## walk. dodges: [khung so với khung hiệu lực đầu, hướng né]. Trả về các nhát đã trúng.
func _play(
		attack: AttackData, distance: float, dodges: Array = [], walk := Vector3.ZERO,
		at := Vector3.INF) -> Array[DamageInfo]:
	await _begin(attack, distance, at)
	var hits: Array[DamageInfo] = []
	var on_hit := func(hit: DamageInfo) -> void: hits.append(hit)
	player.hurtbox.hit_received.connect(on_hit)
	_steer(walk)
	var frame := 0
	var flashing := false
	var steer_until := -1
	while _boss.machine.current.name == &"Attack":
		for dodge: Array in dodges:
			if frame == attack.startup_f + (dodge[0] as int):
				_steer(dodge[1])
				player.buffer.push(&"dodge", 0.2)
				steer_until = frame + 3
		if frame == steer_until:
			_steer(Vector3.ZERO)
		await physics_frame
		# Chậm lúc Né Chuẩn, khựng hình: đếm theo khung của chiêu
		frame = _chain_frame(attack)
		if _boss.telegraph.is_flashing() != flashing:
			flashing = not flashing
			if flashing:
				_flashes.append(frame)
		_highest = maxf(_highest, maxf(player.global_position.y, _boss.global_position.y))
	_steer(Vector3.ZERO)
	_boss.machine.transition_to(&"Idle")
	for i: int in 30:
		await physics_frame
		_highest = maxf(_highest, maxf(player.global_position.y, _boss.global_position.y))
	player.hurtbox.hit_received.disconnect(on_hit)
	return hits


## Boss ra chiêu này, người chơi chạy vòng quanh nó ở bán kính radius chứ không né. Trả về số nhát trúng.
func _circle(attack: AttackData, radius: float, side: float) -> int:
	await _begin(attack, radius)
	var hits: Array[DamageInfo] = []
	var on_hit := func(hit: DamageInfo) -> void: hits.append(hit)
	player.hurtbox.hit_received.connect(on_hit)
	while _boss.machine.current.name == &"Attack":
		var offset := _flat(player.global_position - _boss.global_position)
		var out := offset.normalized()
		_steer((out.cross(Vector3.UP) * side + out * clampf((radius - offset.length()) * 3.0, -1.0, 1.0)).normalized())
		await physics_frame
	_steer(Vector3.ZERO)
	_boss.machine.transition_to(&"Idle")
	await ticks(30)
	player.hurtbox.hit_received.disconnect(on_hit)
	return hits.size()


func _begin(attack: AttackData, distance: float, at := Vector3.INF, boss_at := Vector3.ZERO) -> void:
	_boss.machine.transition_to(&"Idle")
	_steer(Vector3.ZERO)
	await game_time(0.1)
	await park_player(Vector3(0, 0.05, 9))
	_boss.global_position = boss_at + Vector3.UP * (ArenaFloor.height_at(boss_at.length()) + 0.03)
	_boss.velocity = Vector3.ZERO
	_boss.facing = Vector3.BACK
	await reset_player(at + Vector3.UP * 0.05 if at.is_finite() else Vector3(0, 0.05, distance), Vector3.FORWARD)
	if at.is_finite():
		player.global_position.y = ArenaFloor.height_at(Vector2(at.x, at.z).length()) + 0.05
	_boss.facing = Vector3.BACK
	_perfects = 0
	_flashes.clear()
	_highest = 0.0
	_boss.machine.transition_to(&"Attack", {"attack": attack})


## Khung hiện tại, tính từ đầu chuỗi.
func _chain_frame(attack: AttackData) -> int:
	var frame := _boss.action.frame()
	if attack.chain_next != null and _boss.action.assigned_animation == attack.chain_next.animation:
		frame += attack.total_f()
	return frame


func _steer(direction: Vector3) -> void:
	var right := get_viewport().get_camera_3d().global_basis.x
	right = Vector3(right.x, 0.0, right.z).normalized()
	var x := direction.dot(right)
	var y := direction.dot(right.cross(Vector3.UP))
	for axis: Array in [[&"move_right", x], [&"move_left", -x], [&"move_down", y], [&"move_up", -y]]:
		if (axis[1] as float) > 0.001:
			Input.action_press(axis[0], axis[1])
		else:
			Input.action_release(axis[0])


func _attack(key: String) -> AttackData:
	return load(MOVES % key) as AttackData


func _damage(attack: AttackData) -> float:
	return DamageCalculator.after_defense(_boss.data.attack_power * attack.motion_value, player.stats.value(&"defense"))


func _blow(amount: float) -> DamageInfo:
	var blow := info(amount, Vector3.FORWARD, 0.0)
	blow.source = player
	return blow


func _gap() -> float:
	return _flat(player.global_position - _boss.global_position).length()


func _flat(offset: Vector3) -> Vector3:
	return Vector3(offset.x, 0.0, offset.z)
