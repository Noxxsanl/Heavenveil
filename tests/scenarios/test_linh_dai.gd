extends "kit.gd"
## Linh Đài, chết và hồi sinh, Tàn Niệm (S5-05, S5-06; docs/dac-ta/nhan-vat-va-tien-trien.md, mục 3 và 4),
## trong cảnh thử boss. Chạy thêm --fixed-fps 60.

const LEVEL := "res://levels/test/test_boss_ha_ba.tscn"
const SHRINE := &"ld_test_01"
## Chỗ vắng quái giữa Linh Đài và con Thủy tặc gần nhất.
const QUIET := Vector3(-3.0, 0.0, 34.0)
const STEP := 1.0 / 60.0

var _level: Level
var _shrine: LinhDai
var _first: EnemySpawner
var _second: EnemySpawner


func scene_path() -> String:
	return LEVEL


func keeps_enemies() -> bool:
	return true


func run() -> void:
	GameState.reset()
	_level = arena as Level
	_shrine = arena.get_node("LinhDaiBenLau") as LinhDai
	_first = arena.get_node("Enemies/ThuyTac01") as EnemySpawner
	_second = arena.get_node("Enemies/ThuyTac02") as EnemySpawner
	await _check_death_before_rest()
	await _check_first_rest()
	await _check_respawned_enemies()
	await _check_close_with_escape()
	await _check_drop_and_recover()
	await _check_second_death()
	_check_death_sting()
	await _check_empty_death()
	await _check_dead_prompt()
	await _check_rest_cut_short()
	await _check_safe_spot()
	await _check_saved_level()


func _check_death_before_rest() -> void:
	print("Chưa nghỉ ở đâu mà chết: về đầu khu")
	check(Level.active == _level and GameState.last_linh_dai == &"", "khu đang chơi, chưa có chỗ hồi sinh")
	check(not _flame().visible, "Linh Đài chưa thắp")
	var start := player.global_position
	var places: Array[StringName] = []
	var on_respawned := func(id: StringName) -> void: places.append(id)
	EventBus.player_respawned.connect(on_respawned)
	await _stand(Vector3(0, 0, 27))
	await _die()
	EventBus.player_respawned.disconnect(on_respawned)
	check(player.global_position.distance_to(start) < 0.1 and places == ([&""] as Array[StringName]), "đứng dậy ở đầu khu")
	check(_wisps().is_empty() and GameState.tan_niem_amount == 0, "không mang gì nên không có Tàn Niệm")


func _check_first_rest() -> void:
	print("Nghỉ lần đầu: thắp Linh Đài, hồi đầy, mở menu")
	await _stand(QUIET)
	check(player.interactor.target == null and not _prompt().visible, "đứng xa: không có chữ nhắc")
	await _stand(_shrine.spawn_point())
	check(player.interactor.target != null and _prompt().visible and _prompt().text == "E · Nghỉ", "đứng cạnh: hiện \"%s\"" % _prompt().text)
	player.health.apply_damage(info(300.0))
	player.stamina.try_spend(60.0)
	player.mana.try_spend(70.0)
	GameState.use_flask()
	var found: Array[StringName] = []
	var on_found := func(id: StringName) -> void: found.append(id)
	EventBus.linh_dai_discovered.connect(on_found)
	await tap(&"interact")
	check(state() == "Rest" and _menu().visible, "ngồi xuống, menu mở (%s)" % state())
	check((_menu().get_node("%Title") as Label).text == "Linh Đài Bến Lau", "tên Linh Đài trong menu")
	check(not (arena.get_node("HUD/%Status") as Control).visible, "thanh máu ẩn đi")
	check(found == ([SHRINE] as Array[StringName]) and _flame().visible, "lửa thắp lên")
	check(GameState.discovered_linh_dai[SHRINE] == {"name": "Linh Đài Bến Lau", "level": LEVEL}, "nhớ tên và khu, để truyền tống sau này")
	check(GameState.last_linh_dai == SHRINE and GameState.flask_charges == 3, "thành chỗ hồi sinh, hồ lô đầy")
	check(player.health.current == player.health.max_health and player.stamina.current == player.stamina.max_stamina
			and player.mana.current == player.mana.max_mana, "ba thanh đều đầy")
	await tap(&"attack")
	await tap(&"dodge")
	await ticks(6)
	check(state() == "Rest" or not _menu().visible, "đang nghỉ thì không ra đòn")
	if state() == "Rest":
		check(not player.hurtbox.receive(info(50.0)), "đang nghỉ thì không nhận đòn")
		(_menu().get_node("%Leave") as Button).pressed.emit()
	await ticks(3)
	check(state() == "Idle" and not _menu().visible, "Rời đi: đứng dậy (%s)" % state())
	check(player.hurtbox.receive(info(1.0)), "đứng dậy thì nhận đòn như thường")
	await wait_state(["Idle"])
	EventBus.linh_dai_discovered.disconnect(on_found)


func _check_respawned_enemies() -> void:
	print("Nghỉ thì quái sống lại đúng chỗ, kể cả con đang đuổi mình")
	var dead := _first.enemy
	dead.hurtbox.receive(info(9999.0))
	await ticks(2)
	check(GameState.linh_thach == 40, "hạ một Thủy tặc được %d Linh Thạch" % GameState.linh_thach)
	var chased := _second.enemy
	chased.health.apply_damage(info(100.0))
	chased.global_position = Vector3(1, 0, 26)
	await _rest()
	await ticks(5)
	for spawner: EnemySpawner in [_first, _second]:
		var enemy := spawner.enemy
		check(is_instance_valid(enemy) and enemy != dead and enemy != chased, "%s là con mới" % spawner.name)
		check(enemy.health.current == 450.0 and enemy.global_position.distance_to(spawner.global_position) < 0.1, "đầy máu, đứng ở chỗ cũ")
	check(not is_instance_valid(chased), "con cũ biến mất")
	check(_living() == 2, "có đúng %d con" % _living())
	await _leave()
	check(GameState.linh_thach == 40, "nghỉ không mất Linh Thạch")


func _check_close_with_escape() -> void:
	print("Đang nghỉ bấm Esc cũng đứng dậy, bấm lúc khác thì không sao")
	await _stand(_shrine.spawn_point())
	await tap(&"interact")
	check(state() == "Rest", "nghỉ lần nữa được")
	await tap(&"ui_cancel")
	await ticks(3)
	check(state() == "Idle" and not _menu().visible, "%s" % state())
	player.velocity = Vector3.ZERO
	await _stand(QUIET)
	await tap(&"interact")
	check(state() == "Idle", "đứng xa mà bấm thì không có gì")


func _check_drop_and_recover() -> void:
	print("Chết: 1,5 giây thì tối dần, 1 giây sau đứng dậy ở Linh Đài; nhặt lại Tàn Niệm")
	GameState.add_linh_thach(460)
	GameState.use_flask()
	var at := Vector3(0, 0, 26.5)
	await _stand(at)
	await game_time(0.6)
	var fader := arena.get_node("Fader") as Fader
	var times := await _die()
	check(near(times[0], 1.5, 0.05), "báo chết lúc %.2f giây" % times[0])
	check(near(times[1], 2.5, 0.08), "đứng dậy lúc %.2f giây" % times[1])
	check((fader.get_node("%Shade") as ColorRect).color.a > 0.9, "lúc đó màn hình đang tối")
	check(player.global_position.distance_to(_shrine.spawn_point()) < 0.1, "đứng cạnh Linh Đài")
	check(player.facing.angle_to(_shrine.spawn_direction()) < 0.05, "quay mặt đúng hướng")
	check(player.health.current == player.health.max_health and GameState.flask_charges == 3, "đầy máu, đầy hồ lô")
	check(state() == "Idle" and _living() == 2, "%s, quái đã sống lại" % state())
	check(GameState.linh_thach == 0 and GameState.tan_niem_amount == 500, "500 Linh Thạch rơi lại hết")
	var wisps := _wisps()
	check(wisps.size() == 1 and _flat(wisps[0].global_position - at).length() < 0.1, "Tàn Niệm nằm ở chỗ ngã")
	await game_time(1.1)
	check(not (fader.get_node("%Shade") as ColorRect).visible, "màn hình sáng lại")
	await _rest()
	await _leave()
	check(_wisps().size() == 1 and GameState.tan_niem_amount == 500, "nghỉ thêm một lần: Tàn Niệm vẫn còn")
	var recovered: Array[int] = []
	var on_recovered := func(amount: int) -> void: recovered.append(amount)
	EventBus.tan_niem_recovered.connect(on_recovered)
	await _stand(at)
	await ticks(3)
	check(recovered == ([500] as Array[int]) and GameState.linh_thach == 500, "chạm vào: nhặt lại %s" % str(recovered))
	check(_wisps().is_empty() and GameState.tan_niem_amount == 0, "Tàn Niệm biến mất")
	EventBus.tan_niem_recovered.disconnect(on_recovered)


func _check_second_death() -> void:
	print("Chết lần nữa khi chưa nhặt: cái cũ mất hẳn")
	await _stand(Vector3(0, 0, 26.5))
	await game_time(0.6)
	await _die()
	check(GameState.tan_niem_amount == 500, "lần một rơi 500")
	GameState.add_linh_thach(30)
	await _stand(QUIET)
	await game_time(0.6)
	await _die()
	var wisps := _wisps()
	check(GameState.tan_niem_amount == 30 and wisps.size() == 1, "chỉ còn %d cái, %d Linh Thạch" % [wisps.size(), GameState.tan_niem_amount])
	check(wisps.size() == 1 and _flat(wisps[0].global_position - QUIET).length() < 0.1, "nằm ở chỗ ngã lần hai")


## Đoạn nhạc lúc chết không lặp: đã phát hết mà chết nữa thì phải kêu lại.
func _check_death_sting() -> void:
	print("Nhạc lúc chết: lần chết nào cũng có")
	check(AudioManager.current_music() == Level.DEATH_STING, "đang là đoạn nhạc chết")
	var players: Array[AudioStreamPlayer] = AudioManager._music.players
	for one: AudioStreamPlayer in players:
		one.stop()
	AudioManager.play_sting(Level.DEATH_STING)
	var playing := players.filter(func(one: AudioStreamPlayer) -> bool: return one.playing)
	check(playing.size() == 1 and (playing[0] as AudioStreamPlayer).volume_db == 0.0, "hết rồi thì phát lại được, to ngay từ nốt đầu")


func _check_empty_death() -> void:
	print("Chết khi mang 0: không có Tàn Niệm mới, cái cũ vẫn mất")
	check(GameState.linh_thach == 0, "đang mang 0")
	await _stand(Vector3(0, 0, 27))
	await _die()
	check(_wisps().is_empty() and GameState.tan_niem_amount == 0, "không còn cái nào")
	await _stand(QUIET)
	await ticks(5)
	check(GameState.linh_thach == 0, "tới chỗ cũ không nhặt được gì")


func _check_dead_prompt() -> void:
	print("Gục ngay cạnh Linh Đài: chữ nhắc ẩn đi, đứng dậy thì hiện lại")
	await _stand(_shrine.spawn_point())
	check(_prompt().visible, "đứng cạnh thì có chữ nhắc")
	player.hurtbox.receive(info(9999.0))
	await ticks(3)
	check(state() == "Dead" and not _prompt().visible, "gục thì ẩn")
	await wait_state(["Idle"], 1200)
	await ticks(4)
	check(_prompt().visible, "đứng dậy ở đó thì hiện lại")


func _check_rest_cut_short() -> void:
	print("Đang nghỉ mà bị đánh bật dậy (chỉ có khi thử bằng phím debug): menu vẫn đóng")
	await _rest()
	player.revive()
	player.hurtbox.receive(info(10.0))
	await ticks(2)
	check(state() == "Hurt" and not _menu().visible and (arena.get_node("HUD/%Status") as Control).visible, "%s, menu đóng, thanh máu hiện lại" % state())
	await wait_state(["Idle"])


func _check_safe_spot() -> void:
	print("Chết giữa không trung: Tàn Niệm nằm ở chỗ đứng gần nhất")
	GameState.add_linh_thach(10)
	var at := Vector3(0.5, 0, 28)
	await _stand(at)
	await game_time(0.6)
	player.global_position = Vector3(6, 4, 28)
	player.hurtbox.receive(info(9999.0))
	await wait_state(["Idle"], 1200)
	var wisps := _wisps()
	check(wisps.size() == 1 and _flat(wisps[0].global_position - at).length() < 0.1, "nằm ở %s" % (wisps[0].global_position if wisps.size() > 0 else Vector3.INF))
	await game_time(1.1)


func _check_saved_level() -> void:
	print("Vào lại khu: Linh Đài vẫn sáng, Tàn Niệm vẫn nằm đó")
	var fresh := (load(LEVEL) as PackedScene).instantiate() as Level
	fresh.position = Vector3(0, -200, 0)
	arena.queue_free()
	await ticks(2)
	fresh.position = Vector3.ZERO
	root.add_child(fresh)
	await ticks(5)
	arena = fresh
	check((fresh.get_node("LinhDaiBenLau/%Flame") as Node3D).visible, "lửa còn cháy")
	check(_wisps().size() == 1 and GameState.tan_niem_amount == 10, "Tàn Niệm %d Linh Thạch" % GameState.tan_niem_amount)
	GameState.reset()


## Đứng ở chỗ này, đủ máu.
func _stand(at: Vector3) -> void:
	player.set_invincible(false)
	await reset_player(at + Vector3.UP * 0.02)
	await ticks(4)


func _rest() -> void:
	await _stand(_shrine.spawn_point())
	await tap(&"interact")
	await wait_state(["Rest"], 60)


func _leave() -> void:
	player.end_rest()
	await wait_state(["Idle"], 60)


## Bị hạ, chờ tới lúc đứng dậy. Trả về [giây tới lúc báo player_died, giây tới lúc đứng dậy].
func _die() -> Array[float]:
	# Lúc báo chết, và đồng hồ đang chạy; hàm lồng chỉ sửa được phần tử của mảng
	var times: Array[float] = [-1.0, 0.0]
	var on_died := func() -> void: times[0] = times[1]
	EventBus.player_died.connect(on_died)
	player.hurtbox.receive(info(9999.0))
	while state() == "Dead" and times[1] < 6.0:
		await physics_frame
		times[1] += STEP * Engine.time_scale
	EventBus.player_died.disconnect(on_died)
	await ticks(2)
	return times


func _wisps() -> Array[TanNiem]:
	var result: Array[TanNiem] = []
	for node: Node in arena.get_children():
		if node is TanNiem and not node.is_queued_for_deletion():
			result.append(node)
	return result


func _living() -> int:
	var count := 0
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		if not node is BossBase and not node.is_queued_for_deletion():
			count += 1
	return count


func _flame() -> Node3D:
	return _shrine.get_node("%Flame") as Node3D


func _menu() -> RestMenu:
	return arena.get_node("RestMenu") as RestMenu


func _prompt() -> Label:
	return arena.get_node("HUD/%Prompt") as Label


func _flat(offset: Vector3) -> Vector3:
	return Vector3(offset.x, 0.0, offset.z)
