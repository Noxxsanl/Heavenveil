class_name ActionSlot
extends Control
## Một ô thao tác ở góc dưới HUD: hình, tên phím, con số (lượt hồ lô còn lại, Linh Lực phải tốn, số đan),
## màn che chạy dần xuống khi đang hồi chiêu, dấu "!" khi thiếu yêu cầu. Không dùng được thì xỉn màu; bấm mà
## bị từ chối thì ô nháy.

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
@onready var _cooldown: ColorRect = %Cooldown
@onready var _cooldown_time: Label = %CooldownTime
@onready var _warning: Label = %Warning


func _ready() -> void:
	_icon.texture = icon
	show_key()


func _process(delta: float) -> void:
	if _blink_left <= 0.0:
		return
	_blink_left -= delta
	_blink.visible = _blink_left > 0.0 and int(_blink_left / BLINK_STEP) % 2 == 0


## null là ô trống.
func show_icon(texture: Texture2D) -> void:
	_icon.texture = texture


func show_number(text: String) -> void:
	_number.text = text


## Màn che cao bằng phần còn phải chờ, 0..1, và số giây còn lại ở giữa.
func show_cooldown(part: float, seconds: float) -> void:
	_cooldown.visible = part > 0.0
	_cooldown.anchor_top = 1.0 - clampf(part, 0.0, 1.0)
	_cooldown_time.visible = part > 0.0
	_cooldown_time.text = str(ceili(seconds))


func set_warning(on: bool) -> void:
	_warning.visible = on


## Viết tên phím của thiết bị đang dùng, hoặc chữ này thay cho tên phím, trừ khi người chơi đã tắt gợi ý nút.
func show_key(text := "") -> void:
	_key.text = InputPrompt.name_of(action) if text == "" else text
	_key.visible = Settings.is_on("gameplay", "button_prompts")


func set_usable(usable: bool) -> void:
	_icon.modulate = Color.WHITE if usable else DULL
	_number.modulate = Color.WHITE if usable else DULL


func blink() -> void:
	_blink_left = BLINK_TIME
