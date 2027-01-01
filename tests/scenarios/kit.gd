extends Node
## Khung chung của các bài thử trong sân thử: nạp test_arena (hoặc cảnh khác, xem scene_path()), gửi phím,
## chuột, nút tay cầm thật qua Input, đọc trạng thái mỗi nhịp vật lý. Bài thử kế thừa file này và viết lại
## run(). Cách chạy: docs/kiem-thu.md, mục 2.

## Nhóm của quái do bài thử tự dựng.
const SPAWNED := &"thu"

var arena: Node
var player: Player
var passed := 0
var failed := 0
var root: Window:
	get:
		return get_tree().root
var physics_frame: Signal:
	get:
		return get_tree().physics_frame
var process_frame: Signal:
	get:
		return get_tree().process_frame
var _started := Time.get_ticks_msec()
var _script_errors := ScriptErrors.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	OS.add_logger(_script_errors)
	# File riêng của lượt chạy này: không đọc, không ghi vào cài đặt thật trên máy
	DirAccess.remove_absolute(settings_path())
	Settings.use_file(settings_path())
	# TimeScale đã đọc cài đặt thật lúc khởi động
	TimeScale.base_time_scale = 1.0
	SaveManager.use_folder(save_folder())
	Trial.folder = "user://playtest_thu_%d" % OS.get_process_id()
	_go.call_deferred()


## Cảnh đang thử rời cây trước node này, nên tới đây sổ ghi của nó đã viết xong.
func _exit_tree() -> void:
	for folder: String in [Trial.folder, save_folder()]:
		if not DirAccess.dir_exists_absolute(folder):
			continue
		for file: String in DirAccess.get_files_at(folder):
			DirAccess.remove_absolute(folder.path_join(file))
		DirAccess.remove_absolute(folder)


func _process(_delta: float) -> void:
	if Time.get_ticks_msec() - _started > time_limit() * 1000:
		print("QUÁ GIỜ: %d đạt, %d hỏng" % [passed, failed])
		quit(2)


## Chạy quá chừng này giây thực thì coi như treo.
func time_limit() -> int:
	return 100


func quit(code: int) -> void:
	DirAccess.remove_absolute(settings_path())
	get_tree().quit(code)


func settings_path() -> String:
	return "user://settings_thu_%d.cfg" % OS.get_process_id()


## Nơi để ô lưu của lượt chạy này.
func save_folder() -> String:
	return "user://save_thu_%d" % OS.get_process_id()


func _go() -> void:
	arena = (load(scene_path()) as PackedScene).instantiate()
	# Vùng thử né chỉ dùng ở phép thử riêng
	var zone := arena.get_node_or_null("Training/VungThuNe")
	if zone != null and not keeps_zone():
		zone.free()
	# Quái cũng vậy: để lại thì nó đánh vào người chơi giữa bài thử khác
	var posts := arena.get_node_or_null("Enemies")
	if posts != null and not keeps_enemies():
		posts.free()
	# Sổ ghi buổi chơi thử hiện bảng kết quả và dừng game, lại ghi ra đĩa
	var trial := arena.get_node_or_null("Trial")
	if trial != null and not keeps_trial():
		trial.free()
	root.add_child(arena)
	get_tree().current_scene = arena
	player = arena.get_node("Player")
	if load_part() >= 0.0:
		player.loadout.changed.connect(_keep_load)
		_keep_load()
	await ticks(30)
	await run()
	for text: String in _script_errors.texts:
		check(false, "lỗi script, bài thử có thể đã dừng giữa chừng: " + text)
	print("%s: %d đạt, %d hỏng" % [get_script().resource_path.get_file(), passed, failed])
	quit(1 if failed > 0 else 0)


func scene_path() -> String:
	return "res://levels/test/test_arena.tscn"


func keeps_zone() -> bool:
	return false


func keeps_enemies() -> bool:
	return false


func keeps_trial() -> bool:
	return false


## Người chơi coi như đang mang chừng này phần tải trọng tối đa. Đồ khởi đầu rất nhẹ nên thật ra là né nhanh,
## còn các bài thử đo theo né thường, là mức đã chỉnh ở cổng M1. −1 là để đúng trọng lượng thật.
func load_part() -> float:
	return 0.5


func _keep_load() -> void:
	player.loadout.weight = load_part() * player.stats.value(&"max_equip_load")


## Bài thử viết lại hàm này; ở đây chỉ chờ một nhịp để lời gọi await bên trên hợp lệ.
func run() -> void:
	await physics_frame


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("  đạt   ", what)
	else:
		failed += 1
		print("  HỎNG  ", what)


func near(a: float, b: float, tolerance: float) -> bool:
	return absf(a - b) <= tolerance


func ticks(count: int) -> void:
	for i: int in count:
		await physics_frame


## Chờ theo giờ game, để khựng hình không làm lệch.
func game_time(seconds: float) -> void:
	var left := seconds
	while left > 0.0001:
		await physics_frame
		left -= 1.0 / 60.0 * Engine.time_scale


func state() -> String:
	return player.machine.current.name


func wait_state(names: Array[String], limit := 400) -> int:
	for i: int in limit:
		if names.has(state()):
			return i
		await physics_frame
	return -1


## Chờ tới khi điều kiện đúng, nhiều nhất limit nhịp. Trả về false nếu chờ mãi không được.
func wait_until(condition: Callable, limit := 1200) -> bool:
	for i: int in limit:
		if condition.call():
			return true
		await physics_frame
	print("  (chờ quá %d nhịp, trạng thái %s)" % [limit, state()])
	return false


## Như wait_until() nhưng đếm theo khung hình, và dùng được cả lúc cảnh đang đổi, chưa có người chơi.
func wait_scene(condition: Callable) -> void:
	for i: int in 900:
		if condition.call():
			return
		await process_frame
	check(false, "chờ cảnh mới mãi không được")


## Chờ main.tscn mới mở xong, rồi lấy lại arena và player.
func wait_main() -> void:
	var old := arena.get_instance_id() if is_instance_valid(arena) else 0
	await wait_scene(func() -> bool:
		return SceneManager.in_main() and not is_instance_id_valid(old) and get_tree().current_scene is Main)
	arena = get_tree().current_scene
	player = (arena as Main).player
	await ticks(5)


func reset_player(at := Vector3.ZERO, facing := Vector3.ZERO) -> void:
	for action: StringName in [&"attack", &"dodge", &"heavy_attack", &"move_up", &"move_down", &"move_left", &"move_right"]:
		if Input.is_action_pressed(action):
			send(action, false)
	await wait_state(["Idle", "Move"])
	player.revive()
	player.buffer.clear()
	player.velocity = Vector3.ZERO
	player.global_position = at
	player.stun_immunity_left = 0.0
	player.counter_left = 0.0
	if not facing.is_zero_approx():
		player.facing = facing.normalized()
	await ticks(3)


## Mặc món này vào ô, chưa có thì cho luôn; id rỗng là cởi ra. Trả về món vừa mặc.
func wear(slot: StringName, id: StringName, props := {}) -> ItemInstance:
	if id == &"":
		GameState.unequip(slot)
		return null
	if not GameState.has_item(id) or not props.is_empty():
		GameState.give_item(id, 1, props)
	var found: ItemInstance = null
	for item: ItemInstance in GameState.inventory.items:
		if item.data_id == id:
			found = item
	check(GameState.equip(found.uid, slot), "mặc %s vào %s" % [id, slot])
	return found


## Cho phép này, bỏ các phép khác, lắp vào Tâm Khiếu và chọn sẵn cho nút Pháp; cộng đủ thuộc tính nó đòi.
func teach(id: StringName) -> SkillData:
	var spell := Database.get_data(id) as SkillData
	for known: StringName in GameState.spells.duplicate():
		GameState.unequip_spell(known)
	for attribute: StringName in spell.requirements:
		if GameState.attributes[attribute] < spell.requirements[attribute]:
			GameState.set_attribute(attribute, spell.requirements[attribute])
	GameState.give_item(id)
	GameState.equip_spell(id)
	GameState.select_radial(GameState.radial.find(id))
	return spell


## Dời người chơi ra chỗ trống này trước khi dời kẻ địch. Dời địch vào đúng chỗ người chơi còn đứng thì hai
## thân chồng nhau, bộ vật lý đẩy lệch đi tới một mét.
func park_player(at: Vector3) -> void:
	player.velocity = Vector3.ZERO
	player.global_position = at
	await ticks(2)


## Cho người chơi chạy bằng phím di chuyển, theo navmesh của cảnh, tới cách chỗ này stop mét. Trả về false nếu
## kẹt, không có đường, hoặc quá limit nhịp.
func walk_to(at: Vector3, stop := 0.4, limit := 1500) -> bool:
	var map := player.get_world_3d().navigation_map
	var from := player.global_position
	var path := NavigationServer3D.map_get_path(map, from, at, true)
	var next := 0
	var arrived := false
	# NPC không có trong navmesh: đứng yên một chỗ nghĩa là đang húc vào ai đó, thì bước ngang ra
	var last := from
	var stuck := 0
	var sidestep := 0
	for i: int in limit:
		var here := player.global_position
		stuck = stuck + 1 if here.distance_to(last) < 0.02 else 0
		last = here
		if stuck > 10:
			stuck = 0
			sidestep = 25
		if Vector2(here.x - at.x, here.z - at.z).length() <= stop:
			arrived = true
			break
		while next < path.size() - 1 and Vector2(here.x - path[next].x, here.z - path[next].z).length() < 0.3:
			next += 1
		if path.is_empty():
			break
		var toward := player._view_basis().inverse() * (path[next] - here)
		if sidestep > 0:
			sidestep -= 1
			toward = toward.rotated(Vector3.UP, PI * 0.5)
		hold_move(Vector2(toward.x, toward.z).normalized())
		await physics_frame
	hold_move(Vector2.ZERO)
	await ticks(8)
	if not arrived:
		print("  (đi từ %.1v tới %.1v thì dừng ở %.1v, trạng thái %s)" % [from, at, player.global_position, state()])
	return arrived


## Giữ phím di chuyển về hướng này trên màn hình; bằng 0 là thả hết.
func hold_move(direction: Vector2) -> void:
	var strengths: Dictionary[StringName, float] = {
		&"move_left": -direction.x, &"move_right": direction.x, &"move_up": -direction.y, &"move_down": direction.y,
	}
	for action: StringName in strengths:
		if strengths[action] > 0.0:
			Input.action_press(action, strengths[action])
		else:
			Input.action_release(action)


## Hạ con quái này bằng một đòn đủ mạnh, không cần đánh thật.
func kill(enemy: EnemyBase) -> void:
	var blow := DamageInfo.new()
	blow.amount = 1000000.0
	enemy.health.apply_damage(blow)
	enemy.machine.transition_to(&"Dead", {"info": blow})
	await ticks(2)


func send(action: StringName, pressed: bool, device := "") -> void:
	var event := _event(action, device)
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func tap(action: StringName, held := 3, device := "") -> void:
	send(action, true, device)
	await ticks(held)
	send(action, false, device)


## Nhấn rồi thả một phím không nằm trong Input Map, như F1–F12.
func press_key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := _key(code)
		# Các hành động ui_* của Godot so theo chữ trên phím, không theo vị trí
		event.keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
	Input.flush_buffered_events()


## Nhấn rồi thả một nút tay cầm, không qua Input Map: cho menu.
func press_pad(button: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
	Input.flush_buffered_events()


func _event(action: StringName, device: String) -> InputEvent:
	if device == "" and action == &"attack":
		# Mặc định đánh bằng tay cầm, để hướng đòn không theo con trỏ
		device = "pad"
	for event: InputEvent in InputMap.action_get_events(action):
		var fits := (
				device == "" or (device == "pad" and event is InputEventJoypadButton)
				or (device == "mouse" and event is InputEventMouseButton)
				or (device == "key" and event is InputEventKey))
		if fits and not event is InputEventJoypadMotion:
			var copy := event.duplicate() as InputEvent
			if copy.device < 0:
				copy.device = 0
			if copy is InputEventMouseButton:
				(copy as InputEventMouseButton).position = root.get_mouse_position()
				(copy as InputEventMouseButton).global_position = root.get_mouse_position()
			return copy
	push_error("không có sự kiện %s cho %s" % [device, action])
	return null


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	return event


func move_mouse(at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func dummy(node_name: String) -> TrainingDummy:
	return arena.get_node("Training/" + node_name)


## Dựng một con quái, quay mặt về facing. attacks: chỉ cho nó dùng các chiêu này.
func spawn_enemy(
		scene: PackedScene, at: Vector3, facing := Vector3.BACK, attacks: Array[AttackData] = []
) -> EnemyBase:
	var enemy := scene.instantiate() as EnemyBase
	enemy.data = enemy.data.duplicate() as EnemyData
	if not attacks.is_empty():
		enemy.data.attacks = attacks
	enemy.position = at
	enemy.basis = Basis.looking_at(facing)
	enemy.add_to_group(SPAWNED)
	arena.add_child(enemy)
	await ticks(2)
	return enemy


## Chỉ giữ giác quan, không cho đi hay đánh.
func freeze(enemy: EnemyBase) -> void:
	# Có thể vừa kịp ra đòn trong nhịp đầu
	enemy.machine.transition_to(&"Idle")
	enemy.machine.process_mode = Node.PROCESS_MODE_DISABLED


func unfreeze(enemy: EnemyBase) -> void:
	enemy.machine.process_mode = Node.PROCESS_MODE_INHERIT


## Xóa mọi con quái dựng bằng spawn_enemy().
func clear_enemies() -> void:
	for node: Node in get_tree().get_nodes_in_group(SPAWNED):
		node.queue_free()
	await ticks(2)


func info(amount := 10.0, direction := Vector3.RIGHT, knockback := 0.6) -> DamageInfo:
	var result := DamageInfo.new()
	result.amount = amount
	result.direction = direction
	result.knockback = knockback
	result.attack = load("res://data/attacks/atk_thu_ne.tres")
	return result


## Gom lỗi script lúc chạy. Hàm gặp lỗi thì dừng ngay tại đó, nên không gom thì bài thử bỏ qua phần còn lại
## mà vẫn báo đạt.
class ScriptErrors extends Logger:
	var texts: Array[String] = []

	var _mutex := Mutex.new()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_SCRIPT:
			return
		_mutex.lock()
		texts.append("%s:%d: %s" % [file, line, code if rationale.is_empty() else rationale])
		_mutex.unlock()
