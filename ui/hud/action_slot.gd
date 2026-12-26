class_name ActionSlot
extends Control
## Một ô thao tác ở góc dưới HUD: hình, tên phím, con số (lượt hồ lô còn lại, Linh Lực phải tốn). Không
## dùng được thì xỉn màu; bấm mà bị từ chối thì ô nháy.

const BLINK_TIME := 0.5
const BLINK_STEP := 0.1
const DULL := Color(0.42, 0.42, 0.46, 0.8)

@export var icon: Texture2D
@export var action: StringName

var _blink_left := 0.0

@onready var _icon: TextureRect = %Icon
@onready var _number: Label = %Number
@onready var _key: Label = %Key
@onready var _blink: ColorRect = %Blink


func _ready() -> void:
	_icon.texture = icon
	show_key()


func _process(delta: float) -> void:
	if _blink_left <= 0.0:
		return
	_blink_left -= delta
	_blink.visible = _blink_left > 0.0 and int(_blink_left / BLINK_STEP) % 2 == 0


func show_number(text: String) -> void:
	_number.text = text


## Viết tên phím của thiết bị đang dùng.
func show_key() -> void:
	_key.text = InputPrompt.name_of(action)


func set_usable(usable: bool) -> void:
	_icon.modulate = Color.WHITE if usable else DULL
	_number.modulate = Color.WHITE if usable else DULL


func blink() -> void:
	_blink_left = BLINK_TIME
