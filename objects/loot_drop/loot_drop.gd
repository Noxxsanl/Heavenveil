class_name LootDrop
extends Node3D
## Đồ rơi của một con quái (docs/dac-ta/trang-bi-va-che-tao.md, mục 10): một đốm sáng giữ mọi món của lần
## rơi đó, tới gần là nhặt hết. Có vật phẩm truyện thì sáng hơn, và không nhặt thì tự bay về người chơi, để
## không ai lỡ mất món cần cho cảnh giới sau.

const PICK_UP := preload("res://audio/sfx/sfx_nhat_do.wav")
const BALANCE := preload("res://data/balance.tres")
## Nhóm của những đốm sáng có vật phẩm truyện.
const STORY_GROUP := &"story_loot"
## Nhặt được khi lệch cao thấp nhiều nhất chừng này mét.
const PICK_HEIGHT := 1.6
## Vật phẩm truyện bay tới ngực người chơi, mỗi giây nhanh thêm chừng này mét.
const FLY_ACCELERATION := 14.0
const FLY_HEIGHT := 0.9
## Bồng bềnh cao thấp chừng này mét, mỗi giây chừng này lần.
const BOB_HEIGHT := 0.06
const BOB_RATE := 0.5

## Dùng chung cho mọi lần tung đồ; bài thử đặt seed ở đây.
static var rng := RandomNumberGenerator.new()

## ID món → số lượng. Gán trước khi vào cảnh.
var items: Dictionary[StringName, int] = {}

var _time := 0.0
var _speed := 0.0
var _is_story := false

@onready var _wisp: Node3D = %Wisp
@onready var _story: Node3D = %Story
@onready var _wisp_height := _wisp.position.y


## Bày ra chỗ from đang đứng. Không có món nào thì thôi.
static func spill(scene: PackedScene, dropped: Dictionary[StringName, int], from: Node3D) -> void:
	if dropped.is_empty():
		return
	var place: Node = Level.active if Level.active != null else from.get_tree().current_scene
	var drop := scene.instantiate() as LootDrop
	drop.items = dropped
	drop.position = from.global_position
	# Quái chết giữa lúc bộ vật lý đang báo va chạm thì chưa thêm node được ngay
	place.add_child.call_deferred(drop)


## Sắp bỏ khu mà còn vật phẩm truyện chưa nhặt: vào thẳng túi. Quay lại thì đốm sáng không còn, boss đã hạ
## cũng không hiện lại để rơi lần nữa.
static func claim_story(tree: SceneTree) -> void:
	for node: Node in tree.get_nodes_in_group(STORY_GROUP):
		(node as LootDrop)._pick_up()


## Vật phẩm truyện, và đồ đi kèm, đang nằm dưới đất: ID → số lượng. File lưu ghi kèm để không mất.
static func waiting_story(tree: SceneTree) -> Dictionary[String, int]:
	var result: Dictionary[String, int] = {}
	for node: Node in tree.get_nodes_in_group(STORY_GROUP):
		if node.is_queued_for_deletion():
			continue
		var drop := node as LootDrop
		for id: StringName in drop.items:
			result[String(id)] = result.get(String(id), 0) + drop.items[id]
	return result


func _ready() -> void:
	for id: StringName in items:
		_is_story = _is_story or id.begins_with("key_")
	if _is_story:
		add_to_group(STORY_GROUP)
	_story.visible = _is_story
	_wisp.scale = Vector3.ONE * 0.2
	create_tween().tween_property(_wisp, ^"scale", Vector3.ONE, BALANCE.loot_pick_delay).set_trans(Tween.TRANS_BACK)


func _physics_process(delta: float) -> void:
	_time += delta
	_wisp.position.y = _wisp_height + sin(_time * TAU * BOB_RATE) * BOB_HEIGHT
	_wisp.rotation.y += delta * 1.2
	if _time < BALANCE.loot_pick_delay:
		return
	var player := get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player == null or player.health.is_dead():
		return
	if _is_story and _time >= BALANCE.loot_fly_delay:
		_speed += FLY_ACCELERATION * delta
		global_position = global_position.move_toward(
				player.global_position + Vector3.UP * FLY_HEIGHT, _speed * delta)
	var offset := player.global_position - global_position
	if Vector2(offset.x, offset.z).length() <= BALANCE.loot_pick_range and absf(offset.y) <= PICK_HEIGHT:
		_pick_up()


func _pick_up() -> void:
	if is_queued_for_deletion():
		return
	set_physics_process(false)
	for id: StringName in items:
		GameState.give_item(id, items[id])
	AudioManager.play_sfx_3d(PICK_UP, global_position)
	queue_free()
