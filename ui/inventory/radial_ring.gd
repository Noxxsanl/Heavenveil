class_name RadialRing
extends Control
## Tám ô vòng chọn xếp thành vòng tròn, ô 0 ở trên cùng, đếm theo chiều kim đồng hồ: HUD dùng để hiện vòng
## chọn, túi đồ dùng để chọn ô gán. Khi interactive thì mỗi ô là một nút.

signal pressed(index: int)
signal pointed(index: int)

const RADIUS := 150.0

## Đặt trước khi vào cảnh.
@export var interactive := false

var slots: Array[ItemSlot] = []


func _init() -> void:
	custom_minimum_size = Vector2.ONE * (RADIUS * 2.0 + ItemSlot.SIZE)


func _ready() -> void:
	for i: int in GameState.RADIAL_SIZE:
		var slot := ItemSlot.new()
		var direction := Vector2.UP.rotated(TAU * i / GameState.RADIAL_SIZE)
		slot.position = custom_minimum_size * 0.5 + direction * RADIUS - Vector2.ONE * ItemSlot.SIZE * 0.5
		slot.size = Vector2.ONE * ItemSlot.SIZE
		if interactive:
			slot.pressed.connect(pressed.emit.bind(i))
			slot.focus_entered.connect(pointed.emit.bind(i))
		else:
			slot.focus_mode = Control.FOCUS_NONE
			slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(slot)
		slots.append(slot)
	refresh()


## Vẽ lại theo GameState.radial. chosen: ô tô sáng, −1 là không ô nào.
func refresh(chosen := -1) -> void:
	for i: int in slots.size():
		var id := GameState.radial[i]
		var item := null if id == &"" else Database.get_data(id) as ItemData
		if item == null:
			slots[i].show_item(null)
		else:
			slots[i].show_item(item.icon, amount_text(item))
			slots[i].set_usable(GameState.has_item(id))
		slots[i].set_chosen(i == chosen)


## Số lượng còn lại của đồ tiêu hao; phép, pháp bảo thì không ghi.
static func amount_text(item: ItemData) -> String:
	return str(GameState.count_of(item.id)) if item is ConsumableData else ""
