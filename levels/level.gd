class_name Level
extends Node3D
## Gốc của một khu có thật: âm nền, và việc sau khi người chơi chết — đặt Tàn Niệm, màn tối, hồi sinh ở
## Linh Đài nghỉ gần nhất (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 4). Cảnh thử nhỏ không cần tới thì
## để gốc là Node3D thường: chết ở đó sẽ sống lại tại chỗ.

const TAN_NIEM := preload("res://objects/tan_niem/tan_niem.tscn")
const DEATH_STING := preload("res://audio/music/mus_sting_chet.ogg")

@export var area_id: StringName
@export var player: Player
@export var camera_rig: CameraRig
@export var fader: Fader
@export var ambient: AudioStream

## Khu đang chơi; null khi cảnh không dùng Level.
static var active: Level

## Chết thì Tàn Niệm đặt ở đây thay vì chỗ đứng an toàn cuối cùng. BossArena gán trong lúc đánh boss.
var tan_niem_marker: Node3D

var _start_position := Vector3.ZERO
var _tan_niem: TanNiem


func _enter_tree() -> void:
	active = self


func _ready() -> void:
	if player == null or camera_rig == null or fader == null:
		push_error("%s: chưa gán player, camera_rig, fader" % get_path())
		return
	_start_position = player.global_position
	EventBus.player_died.connect(_on_player_died)
	if ambient != null:
		AudioManager.play_ambient(ambient)
	_place_tan_niem()


func _exit_tree() -> void:
	if active == self:
		active = null


func _on_player_died() -> void:
	var at := tan_niem_marker.global_position if tan_niem_marker != null else player.safe_spot
	GameState.drop_tan_niem(scene_file_path, at)
	AudioManager.play_sting(DEATH_STING)
	var fade := player.balance.death_fade_time
	await fader.cover(fade)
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
