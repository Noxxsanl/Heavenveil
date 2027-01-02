class_name StoryItem
extends Node3D
## Món đồ của truyện nằm sẵn trong khu, nhặt một lần (docs/dac-ta/mo-dau.md): một vật phẩm, hồ lô, hoặc vũ khí khởi
## đầu bị tịch thu. Chỉ là vùng tương tác; hình của món đồ là một node khác trong khu, gán vào prize.

enum Gift { ITEM, START_GEAR, FLASK }

## Cờ "đã nhặt".
@export var flag: StringName
@export var gift := Gift.ITEM
## Khi gift là ITEM: món nào, và cầm luôn vào ô nào nếu ô đó còn trống.
@export var item_id: StringName
@export var equip_slot: StringName
@export var prompt := "Nhặt"
## Nhặt được từ khi điều này đúng; bỏ trống là lúc nào cũng được.
@export var allowed: WorldCondition
## Hình của món đồ, ẩn đi khi đã nhặt. Với START_GEAR, mỗi node con tên theo một bộ chiêu (kiem, dai_dao, con): chỉ
## hiện node ứng với vũ khí khởi đầu của nhân vật.
@export var prize: Node3D

@export_group("Lời nói khi nhặt")
@export var speaker := ""
@export var lines: Array[String] = []

var _mark: MapMark

@onready var _interactable: Interactable = %Interactable
@onready var _sound: AudioStreamPlayer3D = %Sound


func _ready() -> void:
	if flag == &"":
		push_error("%s: chưa gán flag" % get_path())
	_interactable.prompt = prompt
	_interactable.interacted.connect(_on_interacted)
	_mark = MapMark.attach(self, MapMark.HIDDEN, map_targets(), 1.2)
	if allowed != null:
		allowed.watch(_refresh)
	else:
		EventBus.world_reset.connect(_refresh)
	EventBus.flag_changed.connect(func(id: StringName, _value: Variant) -> void:
		if id == flag:
			_refresh())
	_refresh()


## ID mà mục tiêu nhiệm vụ nhắm tới ở đây.
func map_targets() -> Array[StringName]:
	return [flag]


func _on_interacted(_by: Player) -> void:
	match gift:
		Gift.ITEM:
			GameState.give_item(item_id)
			if equip_slot != &"" and GameState.equipped(equip_slot) == null:
				GameState.equip(GameState.inventory.first(item_id).uid, equip_slot)
		Gift.START_GEAR:
			GameState.take_back_gear()
		Gift.FLASK:
			GameState.receive_flask()
	_sound.play()
	GameState.set_flag(flag)
	for line: String in lines:
		EventBus.line_spoken.emit(speaker, line)


func _refresh() -> void:
	var taken := GameState.has_flag(flag)
	_interactable.enabled = not taken and (allowed == null or allowed.is_met())
	_mark.active = not taken
	if prize == null:
		return
	prize.visible = not taken
	if gift == Gift.START_GEAR:
		var weapon := Database.get_data(GameState.origin().start_equipment.get(&"weapon_1", &"")) as WeaponData
		for shape: Node in prize.get_children():
			(shape as Node3D).visible = weapon != null and shape.name == weapon.moveset
