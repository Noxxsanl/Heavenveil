extends Node
## Autoload SceneManager: đổi khu và truyền tống (docs/kien-truc.md, mục 3). Khu đang chơi nằm trong
## main.tscn; đổi khu chỉ thay khu, còn người chơi, camera, HUD giữ nguyên. Đang ở ngoài main.tscn (màn hình
## chính, cảnh thử) thì load_level() mở main.tscn trước.

const MAIN_SCENE := "res://main.tscn"
## Màn tối dần, sáng dần khi đổi khu.
const FADE_TIME := 0.4
const TRAVEL_SOUND := preload("res://audio/sfx/sfx_truyen_tong.wav")

## Đang đổi khu: các menu đợi xong mới mở được.
var is_busy := false

# Scene gốc đang mở; nó tự báo vào, báo ra
var _main: Main
# Khu và chỗ đứng chờ main.tscn mở xong
var _next_level := ""
var _next_spawn: StringName = &""
# Nạp ô lưu: nghỉ ở Linh Đài này ngay khi khu mở xong
var _next_rest: StringName = &""


## Vào khu này, đứng ở spawn_id: một Linh Đài, hoặc một Marker3D trong khu. Rỗng thì đứng ở đầu khu. Có story thì
## chiếu cảnh truyện đó giữa lúc màn tối, rồi mới mở khu; chỉ chiếu được khi đang ở trong main.tscn.
func load_level(level_path: String, spawn_id: StringName = &"", story: StoryReel = null) -> void:
	if is_busy:
		return
	if _main == null:
		_next_level = level_path
		_next_spawn = spawn_id
		get_tree().change_scene_to_file(MAIN_SCENE)
		return
	if not await _leave():
		return
	if story != null:
		await _main.story.play(story)
		if _main == null:
			return
	_open(level_path)
	_place(spawn_id)
	await _arrive()


## Chơi tiếp với nhân vật mà SaveManager vừa nạp: mở main.tscn mới tinh, đứng dậy ở Linh Đài nghỉ gần nhất,
## tính như một lần nghỉ. Chưa nghỉ ở đâu thì về khu ghi trong GameState.wake_level, rỗng thì là khu đầu tiên.
func resume() -> void:
	var place := GameState.last_linh_dai
	_next_rest = place
	_next_spawn = &""
	_next_level = GameState.discovered_linh_dai[place]["level"] if place != &"" else GameState.wake_level
	get_tree().change_scene_to_file(MAIN_SCENE)


## Truyền tống tới một Linh Đài đã thắp, cùng khu hay khác khu. Tới nơi tính như nghỉ ở đó. Trả về false và
## không đi đâu khi không đi được.
func travel_to(linh_dai_id: StringName) -> bool:
	if is_busy or _main == null or not GameState.discovered_linh_dai.has(linh_dai_id):
		return false
	_travel(linh_dai_id)
	return true


## Đang chơi trong main.tscn, chứ không phải trong một cảnh thử đứng riêng.
func in_main() -> bool:
	return _main != null


## Menu Linh Đài mời truyền tống được chưa: đang chơi trong main.tscn, và đã thắp ít nhất hai Linh Đài.
func can_travel() -> bool:
	return _main != null and GameState.discovered_linh_dai.size() >= 2


## Người chơi vừa chết và màn đã tối, mà Linh Đài nghỉ gần nhất nằm ở khu khác: đưa về đó. Trả về false khi
## không phải vậy, để khu đang chơi tự lo.
func revive_elsewhere(linh_dai_id: StringName) -> bool:
	if _main == null or not GameState.discovered_linh_dai.has(linh_dai_id) or _is_here(linh_dai_id):
		return false
	is_busy = true
	_settle_at(linh_dai_id)
	EventBus.player_respawned.emit(linh_dai_id)
	_arrive()
	return true


## Main gọi lúc vừa mở: gắn khu đang chờ, hoặc khu đầu tiên của nó.
func enter_main(main: Main) -> void:
	_main = main
	is_busy = false
	var level_path := _next_level if _next_level != "" else main.first_level
	_next_level = ""
	_open(level_path)
	if _next_rest == &"" or not main.level.rest_player_at(_next_rest):
		_place(_next_spawn)
	_freeze(false)
	# Người chơi vừa tính lượt mà Thiên Phú, ngọc bội cộng thêm
	GameState.refill_flask()
	_next_spawn = &""
	_next_rest = &""


func leave_main(main: Main) -> void:
	if _main == main:
		_main = null
		is_busy = false


func _travel(linh_dai_id: StringName) -> void:
	AudioManager.play_ui(TRAVEL_SOUND)
	if not await _leave():
		return
	_settle_at(linh_dai_id)
	await _arrive()


## Cho màn tối. Người chơi đứng yên, không nhận đòn trong lúc đó. Trả về false nếu main.tscn đã đóng giữa
## chừng.
func _leave() -> bool:
	is_busy = true
	# Biển chỉ đường gọi tới đây giữa nhịp vật lý của người chơi: để họ xong nhịp đó đã
	_freeze.call_deferred(true)
	await _main.fader.cover(FADE_TIME)
	return _main != null


## Sang khu của Linh Đài này nếu nó ở khu khác, rồi nghỉ ở đó.
func _settle_at(linh_dai_id: StringName) -> void:
	if not _is_here(linh_dai_id):
		_open(GameState.discovered_linh_dai[linh_dai_id]["level"])
	_main.level.rest_player_at(linh_dai_id)
	_freeze(false)


func _arrive() -> void:
	await _main.fader.reveal(FADE_TIME)
	is_busy = false


## Thay khu đang chơi bằng khu này.
func _open(level_path: String) -> void:
	_freeze(true)
	_main.clear_level()
	_main.show_level((load(level_path) as PackedScene).instantiate() as Level)
	EventBus.area_entered.emit(_main.level.area_id)


## Đặt người chơi vào chỗ của khu vừa mở, giữ nguyên Khí Huyết.
func _place(spawn_id: StringName) -> void:
	_main.level.place_player(spawn_id)
	_freeze(false)


## Đông cứng người chơi. Thân của họ cũng rời khỏi bộ vật lý, nên dời chỗ xong mới thả ra: không thì vùng kích
## hoạt của khu mới, nằm đúng tọa độ cũ, tưởng họ vừa bước vào.
func _freeze(on: bool) -> void:
	_main.player.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT


## Linh Đài này nằm trong khu đang chơi.
func _is_here(linh_dai_id: StringName) -> bool:
	return (
			Level.active != null and GameState.discovered_linh_dai.has(linh_dai_id)
			and GameState.discovered_linh_dai[linh_dai_id]["level"] == Level.active.scene_file_path)
