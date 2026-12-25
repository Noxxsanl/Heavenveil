class_name Hud
extends CanvasLayer
## HUD tạm: Khí Huyết, Thể Lực ở góc trái trên và viền tối khi người chơi trúng đòn (docs/dac-ta/
## chien-dau.md, mục 7 và 12). Linh Lực, hồ lô, Linh Thạch thêm vào từ S5.

## Thiếu Thể Lực thì thanh nháy trong BLINK_TIME giây, cứ BLINK_STEP giây đổi một lần.
const BLINK_TIME := 0.5
const BLINK_STEP := 0.1
## Viền tối tan hết sau chừng này giây.
const VIGNETTE_TIME := 0.5

@export var player: Player

var _blink_left := 0.0
var _vignette_left := 0.0

@onready var _health_bar: ProgressBar = %HealthBar
@onready var _health_label: Label = %HealthLabel
@onready var _stamina_bar: ProgressBar = %StaminaBar
@onready var _stamina_blink: ColorRect = %StaminaBlink
@onready var _vignette: TextureRect = %Vignette
@onready var _refused_sound: AudioStreamPlayer = %RefusedSound


func _ready() -> void:
	if player == null:
		push_error("%s: chưa gán player" % get_path())
		return
	# Các component của Player chỉ có sau khi nó sẵn sàng
	if not player.is_node_ready():
		await player.ready
	player.health.changed.connect(_on_health_changed)
	player.health.damaged.connect(_on_damaged)
	player.stamina.changed.connect(_on_stamina_changed)
	player.stamina.refused.connect(_warn_stamina)
	player.stamina.depleted.connect(_warn_stamina)
	_on_health_changed(player.health.current, player.health.max_health)
	_on_stamina_changed(player.stamina.current, player.stamina.max_stamina)


func _process(delta: float) -> void:
	if _blink_left > 0.0:
		_blink_left -= delta
		_stamina_blink.visible = _blink_left > 0.0 and int(_blink_left / BLINK_STEP) % 2 == 0
	if _vignette_left > 0.0:
		_vignette_left = maxf(_vignette_left - delta, 0.0)
		_vignette.modulate.a = _vignette_left / VIGNETTE_TIME


func _on_health_changed(current: float, maximum: float) -> void:
	_health_bar.max_value = maximum
	_health_bar.value = current
	# Làm tròn lên, để còn sống thì không bao giờ hiện số 0
	_health_label.text = "%d / %d" % [ceili(current), ceili(maximum)]


func _on_stamina_changed(current: float, maximum: float) -> void:
	_stamina_bar.max_value = maximum
	_stamina_bar.value = current


func _on_damaged(_info: DamageInfo) -> void:
	_vignette_left = VIGNETTE_TIME


func _warn_stamina() -> void:
	_blink_left = BLINK_TIME
	# Bấm né liên tục thì không chồng tiếng
	if not _refused_sound.playing:
		_refused_sound.play()
