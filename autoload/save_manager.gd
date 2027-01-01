extends Node
## Autoload SaveManager: ba ô lưu, mỗi ô một nhân vật (docs/dac-ta/luu-game-va-cai-dat.md, mục 1 đến 6). Không
## có nút lưu: nghỉ, sang khu, chết, nhặt Tàn Niệm, hạ boss, xong nhiệm vụ, rời game là tự ghi. Scene không tự
## lưu; mọi thứ cần lưu nằm trong GameState và QuestManager. Chơi Thí Luyện hay mở thẳng một cảnh thì không có ô
## nào đang dùng, nên không ghi gì.

enum State { EMPTY, READY, BROKEN, TOO_NEW }

## Tăng khi đổi cấu trúc file, kèm một nhánh trong migrate() và một file mẫu trong tests/fixtures/.
const SAVE_VERSION := 2
const SLOTS := 3
## Ô của bản lưu nhanh bằng phím F5, chỉ có trong bản debug.
const QUICK_SLOT := 0
const NO_SLOT := -1
## Hàm chuyển một file từ bản này lên bản kế: số bản → tên hàm nhận và trả về từ điển. Chỉ thêm, không bớt.
const MIGRATIONS: Dictionary[int, StringName] = {1: &"_add_second_art"}

## Ô đang chơi; NO_SLOT là không lưu.
var slot := NO_SLOT
## Câu cần báo khi vào tới khu, ví dụ vừa phải lấy bản dự phòng; HUD đọc rồi xóa.
var message := ""

var _folder := "user://"
var _queued := false


## Một ô lưu đọc từ đĩa.
class Record:
	var slot := NO_SLOT
	var state := State.EMPTY
	# Đã chuyển lên bản mới nhất; rỗng khi không đọc được
	var data: Dictionary = {}
	# File chính hỏng hoặc mất nên đang dùng bản cũ hơn
	var from_backup := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EventBus.linh_dai_rested.connect(func(_id: StringName) -> void: queue_save())
	EventBus.area_entered.connect(_on_area_entered)
	EventBus.player_died.connect(queue_save)
	EventBus.tan_niem_recovered.connect(func(_amount: int) -> void: queue_save())
	EventBus.boss_defeated.connect(func(_id: StringName) -> void: queue_save())
	EventBus.quest_completed.connect(func(_id: StringName) -> void: queue_save())


func _process(_delta: float) -> void:
	# Đứng sau TimeScale nên đọc được số của đúng khung hình này
	if slot != NO_SLOT and SceneManager.in_main() and not get_tree().paused:
		GameState.add_play_time(TimeScale.real_delta)


func _notification(what: int) -> void:
	# Bấm nút X của cửa sổ, Alt+F4
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_now()


## Để file lưu ở thư mục này. Bài thử dùng để không đụng tới file thật.
func use_folder(path: String) -> void:
	_folder = path
	slot = NO_SLOT
	message = ""
	DirAccess.make_dir_recursive_absolute(path)


# --- Ghi ---


## Nhân vật vừa tạo dùng ô này. Nhân vật cũ trong ô, nếu còn, bị xóa.
func begin(new_slot: int) -> void:
	erase(new_slot)
	slot = new_slot
	save_now()


## Thôi dùng ô đang chơi, khi về màn hình chính.
func close() -> void:
	slot = NO_SLOT


## Tự lưu: ghi ở cuối khung hình này, khi mọi hệ thống đã phản ứng xong. Gọi mấy lần cũng chỉ ghi một lần.
func queue_save() -> void:
	if slot == NO_SLOT or _queued:
		return
	_queued = true
	_save_queued.call_deferred()


## Ghi ngay vào ô đang chơi, trước khi rời game. Trả về false khi không ghi được; không có ô nào đang chơi thì
## coi như xong.
func save_now() -> bool:
	_queued = false
	if slot == NO_SLOT:
		return true
	# Tắt game lúc đang ngã: Linh Thạch rơi luôn, để không lách được luật Tàn Niệm
	if Level.active != null:
		Level.active.settle_death()
	return write(slot)


## Ghi trạng thái hiện tại vào một ô bất kỳ.
func write(to_slot: int) -> bool:
	var error := _write_file(path_of(to_slot), snapshot())
	if error != OK:
		push_warning("Không ghi được ô lưu %d: %s" % [to_slot, error_string(error)])
		EventBus.save_failed.emit(to_slot)
		return false
	EventBus.game_saved.emit(to_slot)
	return true


## Lưu nhanh của bản debug (phím F5, lệnh save). Đang ngã hay đang đổi khu thì trạng thái còn dở dang, nên thôi.
func quick_save() -> bool:
	var player := get_tree().get_first_node_in_group(Player.GROUP) as Player
	if SceneManager.is_busy or (player != null and player.health.is_dead()):
		return false
	return write(QUICK_SLOT)


## Tải nhanh của bản debug (phím F9, lệnh load), rồi mở lại cảnh.
func quick_load() -> bool:
	if SceneManager.is_busy or not load_slot(QUICK_SLOT):
		return false
	# Cảnh thử đứng riêng thì mở lại chính nó; đang chơi thật, hoặc ở màn hình chính, thì về Linh Đài
	if not SceneManager.in_main() and get_tree().get_first_node_in_group(Player.GROUP) != null:
		get_tree().reload_current_scene()
	else:
		SceneManager.resume()
	return true


## Toàn bộ nội dung sẽ ghi ra file.
func snapshot() -> Dictionary:
	var data := {
		"save_version": SAVE_VERSION,
		"game_version": ProjectSettings.get_setting("application/config/version"),
		"saved_at": Time.get_datetime_string_from_system(),
	}
	data.merge(GameState.to_dict())
	data["quests"] = QuestManager.to_dict()
	data["tracked_quest"] = String(QuestManager.tracked)
	# Vật phẩm truyện còn nằm dưới đất: boss đã hạ thì không rơi lại lần nữa, nên tải lại là có sẵn
	data["pending_items"] = LootDrop.waiting_story(get_tree())
	return data


# --- Đọc ---


func path_of(of_slot: int) -> String:
	return _folder.path_join("save_debug.json" if of_slot == QUICK_SLOT else "save_%d.json" % of_slot)


## Đọc một ô mà không đổi gì, cả trên đĩa lẫn trong game.
func read(of_slot: int) -> Record:
	var record := Record.new()
	record.slot = of_slot
	var path := path_of(of_slot)
	# Còn file tạm nguyên vẹn nghĩa là lần ghi cuối bị ngắt ngay trước khi đổi tên, nên nó mới nhất
	for file: String in [path + ".tmp", path, path + ".bak"]:
		if not FileAccess.file_exists(file):
			continue
		var data := _parse(file)
		if data.is_empty():
			if file != path + ".tmp":
				record.state = State.BROKEN
			continue
		if SaveReader.new(data).whole("save_version") > SAVE_VERSION:
			record.state = State.TOO_NEW
			return record
		record.from_backup = file == path + ".bak"
		record.state = State.READY
		record.data = migrate(data)
		if record.data.is_empty():
			record.state = State.BROKEN
		return record
	return record


func read_all() -> Array[Record]:
	var result: Array[Record] = []
	for number: int in range(1, SLOTS + 1):
		result.append(read(number))
	return result


## Ô chơi gần đây nhất; null khi chưa có ô nào đọc được.
func latest() -> Record:
	var found: Record = null
	for record: Record in read_all():
		if record.state == State.READY and (found == null or _saved_at(record) > _saved_at(found)):
			found = record
	return found


## Nạp ô này vào GameState, QuestManager và chơi tiếp trên nó. Nơi gọi mở lại khu bằng
## SceneManager.resume(). Trả về false và không đổi gì khi không đọc được; file hỏng được giữ lại với đuôi
## .corrupt.
func load_slot(from_slot: int) -> bool:
	var record := read(from_slot)
	if record.state == State.TOO_NEW or record.state == State.EMPTY:
		return false
	if record.state == State.BROKEN or not GameState.from_dict(record.data):
		_set_aside(from_slot, [".tmp", "", ".bak"])
		return false
	QuestManager.from_dict(
			SaveReader.new(record.data).dictionary("quests"), SaveReader.new(record.data).id("tracked_quest"))
	# Bản lưu nhanh không thuộc ô nào: chơi tiếp trên nó thì không ghi đè lên nhân vật thật
	slot = from_slot if from_slot != QUICK_SLOT else NO_SLOT
	if record.from_backup:
		_set_aside(from_slot, [".tmp", ""])
		message = tr("Bản lưu mới nhất bị hỏng, đã dùng bản trước đó")
	_hand_over(SaveReader.new(record.data).section("pending_items"))
	EventBus.game_loaded.emit(from_slot)
	return true


## Chuyển dữ liệu của bản cũ lên bản mới nhất; rỗng là không chuyển được.
func migrate(data: Dictionary) -> Dictionary:
	var version := SaveReader.new(data).whole("save_version")
	while version < SAVE_VERSION:
		if not MIGRATIONS.has(version):
			push_warning("Thiếu hàm chuyển file lưu từ bản %d" % version)
			return {}
		data = call(MIGRATIONS[version], data)
		version += 1
		data["save_version"] = version
	return data


## Bản 2 (S12B): vũ khí có ô Bí Kỹ thứ hai, nhân vật có tâm pháp đang vận dụng. File cũ thì cả hai còn trống.
func _add_second_art(data: Dictionary) -> Dictionary:
	if data.get("player") is Dictionary:
		data["player"]["inner_art"] = ""
	if data.get("inventory") is Array:
		for item: Variant in data["inventory"]:
			if item is Dictionary:
				item["art_2"] = ""
	return data


## Xóa nhân vật trong ô. File đã hỏng từ trước, hoặc của bản game mới hơn, thì chỉ đổi tên: game này không biết
## trong đó có gì, và biết đâu còn cứu được.
func erase(of_slot: int) -> void:
	if read(of_slot).state in [State.BROKEN, State.TOO_NEW]:
		_set_aside(of_slot, [".tmp", "", ".bak"])
	for ending: String in [".tmp", "", ".bak"]:
		if FileAccess.file_exists(path_of(of_slot) + ending):
			DirAccess.remove_absolute(path_of(of_slot) + ending)


# --- Bên trong ---


func _save_queued() -> void:
	# Trong lúc chờ có thể đã lưu rồi, hoặc đã về màn hình chính
	if _queued:
		save_now()


## Vùng có tên trong khu cũng phát area_entered; chỉ lúc đổi khu mới lưu.
func _on_area_entered(area_id: StringName) -> void:
	if Level.active != null and Level.active.area_id == area_id:
		queue_save()


## Ghi ra file tạm, đọc lại thấy nguyên vẹn rồi mới thay file chính; file chính cũ thành bản dự phòng. Mất điện
## ở bước nào thì vẫn còn một file tốt.
func _write_file(path: String, data: Dictionary) -> Error:
	var temporary := path + ".tmp"
	if FileAccess.file_exists(temporary) and not _parse(temporary).is_empty():
		# Lần ghi trước dừng ngay trước bước đổi tên: làm nốt, không thì bản mới nhất bị ghi đè
		_put_in_place(path)
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	# Giữ nguyên thứ tự khóa: nhật ký xếp nhiệm vụ theo thứ tự nhận, truyền tống theo thứ tự thắp
	file.store_string(JSON.stringify(data, "\t", false))
	var error := file.get_error()
	file.close()
	if error == OK and _parse(temporary).is_empty():
		error = ERR_FILE_CORRUPT
	if error != OK:
		DirAccess.remove_absolute(temporary)
		return error
	return _put_in_place(path)


## File tạm đã nguyên vẹn thành file chính, file chính cũ thành bản dự phòng.
func _put_in_place(path: String) -> Error:
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(path + ".bak")
		var error := DirAccess.rename_absolute(path, path + ".bak")
		if error != OK:
			return error
	return DirAccess.rename_absolute(path + ".tmp", path)


## Nội dung của file; rỗng là không đọc được, hoặc không phải file lưu.
func _parse(path: String) -> Dictionary:
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or json.data is not Dictionary:
		return {}
	var saved := SaveReader.new(json.data)
	return json.data if saved.whole("save_version") > 0 and not saved.dictionary("player").is_empty() else {}


## Đổi tên các file hỏng của ô này để không ghi đè lên; lần sau mở ra là ô trống.
func _set_aside(of_slot: int, endings: Array[String]) -> void:
	for ending: String in endings:
		var path := path_of(of_slot) + ending
		if not FileAccess.file_exists(path):
			continue
		var number := 1
		while FileAccess.file_exists("%s.corrupt%d" % [path, number]):
			number += 1
		DirAccess.rename_absolute(path, "%s.corrupt%d" % [path, number])


## Đưa vào túi những món mà lúc lưu còn nằm dưới đất.
func _hand_over(items: SaveReader) -> void:
	for id: String in items.keys():
		if Database.has_data(StringName(id)):
			GameState.give_item(StringName(id), maxi(items.whole(id), 1))


func _saved_at(record: Record) -> String:
	return SaveReader.new(record.data).text("saved_at")
