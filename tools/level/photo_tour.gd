class_name PhotoTour
extends Node
## Chụp ảnh mọi khu để soát hình (S13-05; docs/kiem-thu.md, mục 4): mở từng khu trong main.tscn, đi qua các góc đáng
## xem, lưu PNG vào build/photos/. Đầu khu, các Marker3D trong nhóm photo, Linh Đài, sân boss, lối ra, trạm, NPC được
## chụp trước; vật mốc, rương, chỗ quái đứng thì gom vào ít ảnh nhất có thể. Mỗi khu còn một ảnh toàn cảnh nhìn từ trên,
## và một tờ gom mọi ảnh của khu. Chạy:
##   <godot> --path . res://tools/level/photo_tour.tscn                            mọi khu
##   <godot> --path . res://tools/level/photo_tour.tscn -- ngoai_trach thao_thi    vài khu
## Lệnh này mở cửa sổ game. Thêm --headless thì chỉ in danh sách góc, vì lúc đó không có hình nào được vẽ.

const MAIN := preload("res://main.tscn")
## Nhóm của các Marker3D đặt tay: góc đẹp, góc cần so giữa hai lần sửa.
const GROUP := &"photo"
## Hai khu Mở đầu tự diễn truyện lúc mới vào; bật sẵn các cờ này thì chúng đứng yên cho chụp.
const FLAGS: Array[StringName] = [TramTienDai.FREED_FLAG, PhuQuanTrach.LID_FLAG, PhuQuanTrach.MET_FLAG]
## Loại node đáng chụp → biến ghi tên của nó (trống là lấy tên node). Loại chính thì lần lượt mỗi vật một ảnh, trừ vật
## đã thấy rõ trong ảnh trước.
const MAIN_KINDS: Dictionary[String, StringName] = {
	"LinhDai": &"display_name", "BossArena": &"", "Signpost": &"place_name", "Ferry": &"", "Station": &"display_name",
	"Npc": &"", "Checkpoint": &"",
}
const OTHER_KINDS: Dictionary[String, StringName] = {"GreyboxProp": &"label", "Chest": &"", "EnemySpawner": &""}
## Quái kịp hiện ra, đứng vào tư thế nghỉ rồi mới đông cứng.
const SETTLE_FRAMES := 40
## Dời camera xong thì đợi chừng này giây cho sương và hạt bay lấp đầy khung hình.
const SHOT_TIME := 0.4
## Vật cách giữa ảnh trong chừng này mét, theo chiều ngang và chiều dọc màn hình, là đã thấy rõ trong ảnh đó.
const CLEAR_VIEW := Vector2(8.5, 6.0)
## Đứng lệch về phía camera chừng này, để không bị chính vật đó che.
const STEP_ASIDE := 1.6
const TO_CAMERA := Vector3(0.70711, 0.0, 0.70711)
const TO_RIGHT := Vector3(0.70711, 0.0, -0.70711)

const WINDOW_SIZE := Vector2i(960, 540)
const OVERVIEW_SIZE := Vector2i(1920, 1080)
const OVERVIEW_DISTANCE := 150.0
const THUMB_SIZE := Vector2i(480, 270)
const COLUMNS := 4

var folder := "res://build/photos"
## Khu → các góc của lần chụp gần nhất.
var taken: Dictionary[String, Array] = {}

var _draws := DisplayServer.get_name() != "headless"


## Một góc chụp: vật được chụp, và chỗ người chơi đứng, cũng là giữa ảnh.
class Spot:
	extends RefCounted
	var title := ""
	var subject := Vector3.ZERO
	var stand := Vector3.ZERO


	## Vật của góc kia nằm rõ trong ảnh này.
	func sees(other: Spot) -> bool:
		var offset := other.subject - stand
		return other == self or (
				absf(offset.dot(TO_RIGHT)) <= CLEAR_VIEW.x and absf(offset.dot(TO_CAMERA)) <= CLEAR_VIEW.y)


	func file_name() -> String:
		var plain := TextServerManager.get_primary_interface().strip_diacritics(title.replace("đ", "d").replace("Đ", "D"))
		var result := ""
		for letter: String in plain.to_snake_case():
			result += letter if letter.is_valid_ascii_identifier() or letter.is_valid_int() else "_"
		while result.contains("__"):
			result = result.replace("__", "_")
		return result.trim_prefix("_").trim_suffix("_")


func _ready() -> void:
	if get_tree().current_scene == self:
		_start.call_deferred()


## Mọi khu có trong bảng đường, trừ các cảnh thử.
static func areas() -> Array[String]:
	return QuestGuide.WORLD.ways.keys().filter(
			func(path: String) -> bool: return not path.begins_with("res://levels/test/"))


## Các góc cần chụp của khu này; khu phải đang mở và navmesh của nó đã sẵn sàng.
static func spots(level: Level) -> Array[Spot]:
	var result: Array[Spot] = []
	if level.start != null:
		result.append(_spot(level, "Đầu khu", level.start.global_position, 0.0))
	for node: Node in level.find_children("*", "Marker3D", true, false):
		if node.is_in_group(GROUP):
			result.append(_spot(level, node.name, (node as Marker3D).global_position, 0.0))
	for spot: Spot in subjects(level, MAIN_KINDS):
		if not _is_seen(spot, result):
			result.append(spot)
	# Phần còn lại: lần nào cũng chọn góc thấy được nhiều vật chưa chụp nhất
	var left := subjects(level, OTHER_KINDS).filter(func(spot: Spot) -> bool: return not _is_seen(spot, result))
	while not left.is_empty():
		var best: Spot = null
		var most := 0
		for spot: Spot in left:
			var count := left.filter(spot.sees).size()
			if count > most:
				best = spot
				most = count
		result.append(best)
		left = left.filter(func(spot: Spot) -> bool: return not best.sees(spot))
	return result


## Mọi vật thuộc các loại này trong khu, mỗi vật một góc đứng cạnh nó.
static func subjects(level: Level, kinds: Dictionary[String, StringName]) -> Array[Spot]:
	var result: Array[Spot] = []
	for kind: String in kinds:
		for node: Node in level.find_children("*", kind, true, false):
			var title: String = node.name if kinds[kind] == &"" else node.get(kinds[kind])
			# Vật khối xám không có tên là vật trang trí
			if title != "":
				result.append(_spot(level, title, (node as Node3D).global_position, STEP_ASIDE))
	return result


## Chụp lần lượt các khu này. main là main.tscn đang mở; xong thì khu cuối cùng vẫn còn mở.
func run(main: Main, paths: Array[String]) -> void:
	main.player.set_invincible(true)
	for path: String in paths:
		if main.level.scene_file_path != path:
			await SceneManager.load_level(path)
		for i: int in SETTLE_FRAMES:
			await get_tree().process_frame
		await _shoot_area(main, path.get_file().get_basename())


func _start() -> void:
	var paths := areas()
	var asked := OS.get_cmdline_user_args()
	if not asked.is_empty():
		paths = paths.filter(func(path: String) -> bool: return asked.has(path.get_file().get_basename()))
	if paths.is_empty():
		var names := areas().map(func(path: String) -> String: return path.get_file().get_basename())
		print("Không có khu nào tên như vậy. Các khu: %s" % ", ".join(names))
		get_tree().quit(1)
		return
	var window := get_window()
	window.title = "Đang chụp ảnh các khu"
	window.mode = Window.MODE_WINDOWED
	window.size = WINDOW_SIZE
	# Đang gõ ở cửa sổ khác thì phím không rơi vào đây
	window.unfocusable = true
	AudioServer.set_bus_mute(0, true)
	for flag: StringName in FLAGS:
		GameState.set_flag(flag)
	var main := MAIN.instantiate() as Main
	main.first_level = paths[0]
	add_child(main)
	await run(main, paths)
	if _draws:
		print("Xong. Ảnh nằm ở %s" % ProjectSettings.globalize_path(folder))
	else:
		print("Chạy --headless nên không có ảnh, chỉ có danh sách góc ở trên.")
	get_tree().quit()


func _shoot_area(main: Main, area: String) -> void:
	# Người chơi rời bộ vật lý thì dời đi đâu cũng không chạm vùng truyện, không mở trận boss
	main.player.process_mode = Node.PROCESS_MODE_DISABLED
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		(node as EnemyBase).machine.process_mode = Node.PROCESS_MODE_DISABLED
	var list := spots(main.level)
	taken[area] = list
	print("%s: %d góc" % [area, list.size()])
	if _draws:
		_clear_folder(area)
		_save(await _overview(main), "%s_00_toan_canh" % area)
	var pictures: Array[Image] = []
	for i: int in list.size():
		var file := "%s_%02d_%s" % [area, i + 1, list[i].file_name()]
		main.player.place(list[i].stand, TO_CAMERA)
		main.camera_rig.snap_to_target()
		await _wait_for_picture()
		print("  %s  (%.0f; %.0f)" % [file, list[i].stand.x, list[i].stand.z])
		if _draws:
			pictures.append(_picture(main.camera_rig))
			_save(pictures[i], file)
	if _draws:
		_save(_sheet(pictures), "%s_tat_ca" % area)


## Hình 3D đúng như game dựng ở 540 dòng, không có HUD và không có phần dư quanh mép.
func _picture(rig: CameraRig) -> Image:
	var image := rig.get_world_viewport().get_texture().get_image()
	var edge := Vector2i.ONE * PixelView.PAD
	return image.get_region(Rect2i(edge, image.get_size() - edge * 2))


func _overview(main: Main) -> Image:
	var view := SubViewport.new()
	view.size = OVERVIEW_SIZE
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.add_child(_overview_camera(main))
	add_child(view)
	await _wait_for_picture()
	var image := view.get_texture().get_image()
	view.queue_free()
	return image


## Camera thấy cả khu, nhìn theo đúng hướng camera của game, bỏ sương.
func _overview_camera(main: Main) -> Camera3D:
	var turn := Basis.from_euler(
			Vector3(-deg_to_rad(main.camera_rig.pitch_deg), deg_to_rad(main.camera_rig.yaw_deg), 0.0))
	var bounds := _bounds_on_screen(main.level, turn)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(bounds.size.y, bounds.size.x * OVERVIEW_SIZE.y / OVERVIEW_SIZE.x)
	camera.far = OVERVIEW_DISTANCE * 2.0
	var middle := bounds.get_center()
	camera.transform = Transform3D(turn, turn * Vector3(middle.x, middle.y, OVERVIEW_DISTANCE))
	camera.environment = main.level.look.world_environment.environment.duplicate() as Environment
	camera.environment.fog_enabled = false
	camera.environment.volumetric_fog_enabled = false
	return camera


## Khung bao mọi khối GridMap của khu, đo trong mặt phẳng ảnh của camera xoay như turn.
func _bounds_on_screen(level: Level, turn: Basis) -> Rect2:
	var back := turn.inverse()
	var bounds := Rect2()
	for node: Node in level.find_children("*", "GridMap", true, false):
		var grid := node as GridMap
		for cell: Vector3i in grid.get_used_cells():
			var at := back * grid.to_global(grid.map_to_local(cell))
			var block := Rect2(at.x - 1.0, at.y - 1.0, 2.0, 2.0)
			bounds = bounds.merge(block) if bounds.has_area() else block
	return bounds


## Mọi ảnh của khu thu nhỏ, xếp từ trái sang phải, từ trên xuống theo số thứ tự.
func _sheet(pictures: Array[Image]) -> Image:
	var rows := ceili(float(pictures.size()) / COLUMNS)
	var sheet := Image.create_empty(THUMB_SIZE.x * COLUMNS, THUMB_SIZE.y * rows, false, Image.FORMAT_RGB8)
	for i: int in pictures.size():
		@warning_ignore("integer_division")
		var place := Vector2i(i % COLUMNS, i / COLUMNS)
		var small := pictures[i].duplicate() as Image
		small.convert(Image.FORMAT_RGB8)
		small.resize(THUMB_SIZE.x, THUMB_SIZE.y, Image.INTERPOLATE_BILINEAR)
		sheet.blit_rect(small, Rect2i(Vector2i.ZERO, THUMB_SIZE), place * THUMB_SIZE)
	return sheet


func _save(image: Image, file: String) -> void:
	image.convert(Image.FORMAT_RGB8)
	var error := image.save_png("%s/%s.png" % [folder, file])
	if error != OK:
		push_error("Không lưu được %s.png: %s" % [file, error_string(error)])


## Bỏ ảnh lần trước của khu này. File .gdignore để editor không nhập các ảnh này vào dự án.
func _clear_folder(area: String) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	FileAccess.open(folder.path_join(".gdignore"), FileAccess.WRITE).close()
	for file: String in DirAccess.get_files_at(folder):
		if file.begins_with(area + "_") and file.get_extension() == "png":
			DirAccess.remove_absolute(folder.path_join(file))


func _wait_for_picture() -> void:
	if _draws:
		await get_tree().create_timer(SHOT_TIME).timeout
		await RenderingServer.frame_post_draw
	else:
		await get_tree().process_frame


static func _is_seen(wanted: Spot, from: Array[Spot]) -> bool:
	return from.any(func(spot: Spot) -> bool: return spot.sees(wanted))


static func _spot(level: Level, title: String, subject: Vector3, aside: float) -> Spot:
	var spot := Spot.new()
	spot.title = title
	spot.subject = subject
	spot.stand = NavigationServer3D.map_get_closest_point(
			level.get_world_3d().navigation_map, subject + TO_CAMERA * aside)
	return spot
