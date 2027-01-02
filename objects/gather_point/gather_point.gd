class_name GatherPoint
extends Node3D
## Điểm thu thập: mỏ, cây thuốc (docs/dac-ta/trang-bi-va-che-tao.md, mục 11). Tương tác thì người chơi cúi
## xuống hái, đồ vào thẳng túi. Điểm thường mọc lại sau mỗi lần nghỉ ở Linh Đài, điểm hiếm thì không bao giờ.
## Mỗi loại là một scene kế thừa scene này, có node Ripe là phần mất đi khi đã hái.

## Dạng gather_<khu>_<số>, không trùng trong cả game.
@export var uid: StringName
## ID bảng rơi đồ (LootTableData).
@export var loot_table: StringName
## Hái một lần rồi thôi.
@export var rare := false

var _mark: MapMark

@onready var _interactable: Interactable = %Interactable
@onready var _ripe: Node3D = %Ripe


func _ready() -> void:
	if uid == &"" or not Database.has_data(loot_table):
		push_error("%s: chưa gán uid, hoặc bảng rơi đồ không có" % get_path())
		return
	_interactable.interacted.connect(func(by: Player) -> void: by.start_gather(self))
	_mark = MapMark.attach(self, MapMark.HIDDEN, map_targets(), 1.2)
	EventBus.linh_dai_rested.connect(func(_id: StringName) -> void: _refresh())
	_refresh()


## ID mà mục tiêu nhiệm vụ nhắm tới ở đây: các món hái được.
func map_targets() -> Array[StringName]:
	return (Database.get_data(loot_table) as LootTableData).item_ids()


## Hái xong: đồ vào túi. Trạng thái Gather của người chơi gọi.
func take(by: Player) -> void:
	if GameState.is_gathered(uid):
		push_error("%s: uid %s trùng với một điểm khác" % [get_path(), uid])
		_refresh()
		return
	GameState.mark_gathered(uid, rare)
	_refresh()
	var table := Database.get_data(loot_table) as LootTableData
	var found := table.roll(LootDrop.rng, by.stats.value(&"item_drop_mult"))
	for id: StringName in found:
		GameState.give_item(id, found[id])


func _refresh() -> void:
	var is_ripe := not GameState.is_gathered(uid)
	_ripe.visible = is_ripe
	_interactable.enabled = is_ripe
	_mark.active = is_ripe
