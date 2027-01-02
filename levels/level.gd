class_name Level
extends Node3D
## Gốc của một khu có thật: âm nền, chỗ đứng khi vào khu, và việc sau khi người chơi chết — đặt Tàn Niệm,
## màn tối, hồi sinh ở Linh Đài nghỉ gần nhất (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 4). Cảnh thử nhỏ
## không cần tới thì để gốc là Node3D thường: chết ở đó sẽ sống lại tại chỗ.
## Khu nằm trong main.tscn thì người chơi, camera, màn đen là của main.tscn (docs/kien-truc.md, mục 3). Khu mở
## riêng mà không có người chơi thì tự nhờ SceneManager mở main.tscn.

const TAN_NIEM := preload("res://objects/tan_niem/tan_niem.tscn")
const DEATH_STING := preload("res://audio/music/mus_sting_chet.ogg")
## Nhóm của các node chỉ dùng khi khu chạy một mình: người chơi, camera, HUD, menu. Chúng là con trực tiếp của
## gốc; vào main.tscn thì bỏ.
const SOLO := &"solo"

@export var area_id: StringName
@export var player: Player
@export var camera_rig: CameraRig
@export var fader: Fader
@export var ambient: AudioStream
## Không khí của khu; F11 đổi mức đồ họa của nó.
@export var look: LevelLook
## Khu dạy từng nút bằng bài học (ControlHints): bảng gợi ý dài ở mép trái ẩn đi.
@export var teaches_controls := false
## Chỗ đứng khi vào khu mà không chỉ rõ chỗ nào; bỏ trống thì là chỗ người chơi đang đứng.
@export var start: Marker3D

## Khu đang chơi; null khi cảnh không dùng Level.
static var active: Level

## Chết thì Tàn Niệm đặt ở đây thay vì chỗ đứng an toàn cuối cùng. BossArena gán trong lúc đánh boss.
var tan_niem_marker: Node3D

var _start_position := Vector3.ZERO
var _tan_niem: TanNiem
# Linh Thạch của lần chết này đã rơi
var _death_settled := false


func _enter_tree() -> void:
	active = self


func _ready() -> void:
	if player == null and get_tree().current_scene == self:
		SceneManager.load_level.call_deferred(scene_file_path)
		return
	if player == null or camera_rig == null or fader == null:
		push_error("%s: chưa gán player, camera_rig, fader" % get_path())
		return
	_start_position = player.global_position if start == null else start.global_position
	EventBus.player_died.connect(_on_player_died)
	player.health.died.connect(func() -> void: _death_settled = false)
	# Khu không có âm nền thì im, không để âm nền của chỗ trước kêu tiếp
	AudioManager.play_ambient(ambient)
	_place_tan_niem()


func _exit_tree() -> void:
	if active == self:
		active = null


## main.tscn gọi trước khi đưa khu vào cây: bỏ các node chỉ dùng khi chạy một mình, dùng người chơi, camera và
## màn đen của nó.
func adopt(new_player: Player, rig: CameraRig, new_fader: Fader) -> void:
	for node: Node in get_children():
		if node.is_in_group(SOLO):
			node.free()
	player = new_player
	camera_rig = rig
	fader = new_fader
	if look != null:
		look.camera_rig = rig


## ID mà mục tiêu nhiệm vụ nhắm tới ở cả khu này.
func map_targets() -> Array[StringName]:
	return [area_id]


## Đặt người chơi ở spawn_id: một Linh Đài hoặc một Marker3D của khu. Rỗng thì ở đầu khu.
func place_player(spawn_id: StringName) -> void:
	var linh_dai := _find_linh_dai(spawn_id)
	var marker := find_child(spawn_id, true, false) as Marker3D if spawn_id != &"" else start
	if linh_dai != null:
		player.place(linh_dai.spawn_point(), linh_dai.spawn_direction())
	elif marker != null:
		player.place(marker.global_position, -marker.global_basis.z)
	else:
		if spawn_id != &"":
			push_error("%s: không có chỗ đứng %s" % [area_id, spawn_id])
		player.place(_start_position, player.facing)
	camera_rig.snap_to_target()


## Đưa người chơi tới Linh Đài này và nghỉ ở đó: hồi đầy, quái đứng dậy. Vừa chết thì sống lại ở đó. Trả về
## false khi khu không có Linh Đài đó.
func rest_player_at(linh_dai_id: StringName) -> bool:
	var linh_dai := _find_linh_dai(linh_dai_id)
	if linh_dai == null:
		push_error("%s: không có Linh Đài %s" % [area_id, linh_dai_id])
		return false
	if player.health.is_dead():
		player.respawn(linh_dai.spawn_point(), linh_dai.spawn_direction())
	else:
		player.place(linh_dai.spawn_point(), linh_dai.spawn_direction())
	GameState.rest_at(linh_dai_id)
	camera_rig.snap_to_target()
	return true


## Người chơi đã gục thì Linh Thạch rơi thành Tàn Niệm. Gọi lúc ngã xong, hoặc sớm hơn khi game bị tắt giữa
## chừng; mỗi lần chết chỉ rơi một lần. Còn sống thì không làm gì.
func settle_death() -> void:
	if _death_settled or player == null or not player.health.is_dead():
		return
	_death_settled = true
	var at := tan_niem_marker.global_position if tan_niem_marker != null else player.safe_spot
	GameState.drop_tan_niem(scene_file_path, at)


func _on_player_died() -> void:
	settle_death()
	AudioManager.play_sting(DEATH_STING)
	var fade := player.balance.death_fade_time
	await fader.cover(fade)
	# Khu đã bị dỡ trong lúc màn hình tối dần: về màn hình chính, hoặc tải lại ô lưu
	if not is_inside_tree():
		return
	if SceneManager.revive_elsewhere(GameState.last_linh_dai):
		return
	_respawn()
	await fader.reveal(fade)


## Đứng dậy ở Linh Đài nghỉ gần nhất, tính như một lần nghỉ. Chưa nghỉ ở đâu thì về đầu khu.
func _respawn() -> void:
	var linh_dai := _find_linh_dai(GameState.last_linh_dai)
	var id := linh_dai.linh_dai_id if linh_dai != null else &""
	if linh_dai != null:
		player.respawn(linh_dai.spawn_point(), linh_dai.spawn_direction())
	else:
		player.respawn(_start_position, player.facing)
	_place_tan_niem()
	GameState.rest_at(id)
	EventBus.player_respawned.emit(id)
	# Sau khi BossArena bỏ boss khỏi khung hình, không thì camera đặt lệch về phía nó
	camera_rig.snap_to_target()


## Bày Tàn Niệm ghi trong GameState ra khu này; cái cũ chưa nhặt thì bỏ.
func _place_tan_niem() -> void:
	if is_instance_valid(_tan_niem):
		_tan_niem.queue_free()
	_tan_niem = null
	if GameState.tan_niem_amount <= 0 or GameState.tan_niem_level != scene_file_path:
		return
	_tan_niem = TAN_NIEM.instantiate() as TanNiem
	_tan_niem.position = GameState.tan_niem_position
	add_child(_tan_niem)


func _find_linh_dai(id: StringName) -> LinhDai:
	for node: Node in get_tree().get_nodes_in_group(LinhDai.GROUP):
		var linh_dai := node as LinhDai
		if linh_dai.linh_dai_id == id:
			return linh_dai
	return null
