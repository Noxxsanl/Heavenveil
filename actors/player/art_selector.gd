class_name ArtSelector
extends Node
## Nút Bí Kỹ khi vũ khí mang hai chiêu (docs/dac-ta/cong-phap.md, mục 2): bấm rồi thả ra chiêu 1, giữ quá
## art_hold giây ra chiêu 2. Chỉ mang một chiêu thì bấm là ra ngay. Trợ năng "chiêu 2 ở nút riêng" cho người
## không giữ nút được: nút Bí Kỹ luôn ra chiêu 1 ngay, chiêu 2 ở hành động art_2.

@export var balance: BalanceConfig

# Vừa nhấn, chưa biết là bấm hay giữ; và đã bao lâu từ lúc nhấn
var _undecided := false
var _held := 0.0

@onready var _player: Player = owner as Player


## Trước StateMachine trong cùng nhịp: thả nút là chiêu ra ngay nhịp này.
func _physics_process(delta: float) -> void:
	if not _undecided:
		return
	if not Input.is_action_pressed(&"art"):
		_decide(&"art")
		return
	_held += delta
	if _held > balance.art_hold - 0.0001:
		_decide(&"art_2")


## Vừa nhấn nút Bí Kỹ.
func press() -> void:
	if has_own_button() or _player.loadout.art_2 == null:
		_decide(&"art")
		return
	_undecided = true
	_held = 0.0


## Chiêu 2 có nút riêng.
static func has_own_button() -> bool:
	return Settings.is_on("gameplay", "art_2_button")


func _decide(action: StringName) -> void:
	_undecided = false
	_player.buffer.push(action, balance.input_buffer)
