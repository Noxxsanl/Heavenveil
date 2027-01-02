class_name Npc
extends Node3D
## Người nói chuyện được (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 10): đứng gần bấm tương tác thì quay mặt về
## người chơi và mở khung thoại, nói xong thì quay về hướng cũ. Mỗi người là một scene kế thừa npc.tscn. Muốn
## một người đổi chỗ theo truyện thì đặt hai bản ở hai nơi, mỗi bản một điều kiện appears.

## Người chơi còn trong khoảng này thì chưa biến mất hay hiện ra, vì sẽ thấy ngay trên màn hình. Nửa đường
## chéo khung hình là khoảng 13 m.
const SIGHT := 15.0
const FADE_TIME := 0.5
## Dấu chỉ đường treo ở độ cao này.
const HEAD_HEIGHT := 2.1

## ID trong bảng npcs.
@export var npc_id: StringName
@export var dialogue: DialogueResource
## Đoạn mở đầu trong file thoại.
@export var start_cue := "start"
## Khi nào người này có mặt; bỏ trống là luôn có.
@export var appears: WorldCondition
## Hiện ra và tan đi ngay trước mắt người chơi, như hồn ma.
@export var appears_suddenly := false
## Màu quần áo, tóc, da: tên vật liệu của HumanModel → màu.
@export var colors: Dictionary[StringName, Color] = {}

# Đang có mặt; đổi muộn hơn điều kiện khi người chơi đứng gần
var _present := true
var _is_talking := false
var _home := Vector3.FORWARD
var _facing := Vector3.ZERO
var _fade_tween: Tween
var _mark: MapMark

@onready var _model: HumanModel = %Model
@onready var _interactable: Interactable = %Interactable
@onready var _body_shape: CollisionShape3D = %BodyShape


func _ready() -> void:
	if not Database.has_data(npc_id) or dialogue == null:
		push_error("%s: npc_id không có trong bảng npcs, hoặc chưa gán dialogue" % get_path())
	_home = _model.global_basis * Vector3.FORWARD
	_facing = _home
	_model.snap_facing(_home)
	if not colors.is_empty():
		_model.recolor(colors)
	_interactable.interacted.connect(_on_interacted)
	_mark = MapMark.attach(self, MapMark.NPC, map_targets(), HEAD_HEIGHT)
	if appears == null:
		return
	EventBus.linh_dai_rested.connect(func(_id: StringName) -> void: _set_present(appears.is_met()))
	_set_present(appears.is_met())


## ID mà mục tiêu nhiệm vụ nhắm tới ở đây.
func map_targets() -> Array[StringName]:
	return [npc_id]


func _physics_process(delta: float) -> void:
	# Nói dở câu thì ở lại cho hết lời
	if appears != null and _present != appears.is_met() and not _is_talking and (appears_suddenly or _is_unseen()):
		_set_present(not _present)
		if appears_suddenly:
			_fade(_present)
	if _present:
		_model.update_motion(Vector3.ZERO, _facing, delta)


func data() -> NpcData:
	return Database.get_data(npc_id) as NpcData


func is_present() -> bool:
	return _present


func _on_interacted(by: Player) -> void:
	var toward := by.global_position - global_position
	toward.y = 0.0
	if not toward.is_zero_approx():
		_facing = toward.normalized()
	_is_talking = true
	by.talk_ended.connect(_on_talk_ended, CONNECT_ONE_SHOT)
	# Báo trước khi khung thoại mở, để lời đầu tiên đã theo bước mới của nhiệm vụ
	EventBus.npc_talked.emit(npc_id)
	by.start_talk(self)


func _on_talk_ended() -> void:
	_is_talking = false
	_facing = _home


## Vươn lên từ mặt đất, hoặc chìm xuống rồi mới ẩn.
func _fade(on: bool) -> void:
	var low := Vector3(1.0, 0.05, 1.0)
	_model.scale = low if on else Vector3.ONE
	visible = true
	_fade_tween = create_tween()
	_fade_tween.tween_property(_model, ^"scale", Vector3.ONE if on else low, FADE_TIME).set_trans(Tween.TRANS_QUAD)
	if not on:
		_fade_tween.tween_callback(hide)


## Người chơi ở xa, có thay đổi cũng không thấy.
func _is_unseen() -> bool:
	var player := get_tree().get_first_node_in_group(Player.GROUP) as Player
	return player == null or player.global_position.distance_to(global_position) > SIGHT


## Có mặt hay vắng mặt ngay lập tức; muốn thấy hiện dần thì gọi thêm _fade().
func _set_present(on: bool) -> void:
	_present = on
	_mark.active = on
	visible = on
	if _fade_tween != null:
		_fade_tween.kill()
	_model.scale = Vector3.ONE
	_interactable.enabled = on
	_body_shape.set_deferred(&"disabled", not on)
