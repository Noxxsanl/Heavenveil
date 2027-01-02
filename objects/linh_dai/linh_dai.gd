class_name LinhDai
extends Node3D
## Linh Đài: tương tác là nghỉ ngay rồi mở menu; lần đầu thì thắp lên. Đặc tả:
## docs/dac-ta/nhan-vat-va-tien-trien.md, mục 3.

const GROUP := &"linh_dai"

@export var linh_dai_id: StringName
@export var display_name := "Linh Đài"

var _mark: MapMark

@onready var _interactable: Interactable = %Interactable
@onready var _spawn_point: Marker3D = %SpawnPoint
## Lửa và ánh sáng, chỉ có khi đã thắp.
@onready var _flame: Node3D = %Flame
@onready var _rest_sound: AudioStreamPlayer3D = %RestSound


func _ready() -> void:
	if linh_dai_id == &"":
		push_error("%s: chưa gán linh_dai_id" % get_path())
	add_to_group(GROUP)
	_interactable.interacted.connect(_on_interacted)
	_mark = MapMark.attach(self, MapMark.LINH_DAI, map_targets(), 2.2)
	_show_lit(GameState.discovered_linh_dai.has(linh_dai_id))


## ID mà mục tiêu nhiệm vụ nhắm tới ở đây.
func map_targets() -> Array[StringName]:
	return [linh_dai_id]


## Tắt thì đứng gần cũng chưa nghỉ được; khu bật lại khi truyện tới lúc.
func set_open(open: bool) -> void:
	_interactable.enabled = open


## Chỗ người chơi đứng dậy khi hồi sinh ở đây, và hướng nhìn lúc đó.
func spawn_point() -> Vector3:
	return _spawn_point.global_position


func spawn_direction() -> Vector3:
	var direction := -_spawn_point.global_basis.z
	return Vector3(direction.x, 0.0, direction.z).normalized()


func _on_interacted(by: Player) -> void:
	var level: Node = Level.active if Level.active != null else get_tree().current_scene
	GameState.discover_linh_dai(linh_dai_id, display_name, level.scene_file_path)
	_show_lit(true)
	_rest_sound.play()
	GameState.rest_at(linh_dai_id)
	by.start_rest(display_name)


func _show_lit(lit: bool) -> void:
	_flame.visible = lit
	_mark.is_lit = lit
