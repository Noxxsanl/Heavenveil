class_name RadialSelector
extends Node
## Nút Pháp và vòng chọn tám ô (docs/dac-ta/trang-bi-va-che-tao.md, mục 6). Chạm nhanh rồi thả là dùng món
## đang chọn; giữ quá radial_hold giây là mở vòng, thời gian chậm lại, thả ra thì chọn ô đang trỏ. Chế độ
## nhấn trong Cài đặt cho người không giữ nút được: nhấn là mở, nhấn lần nữa là đóng rồi dùng luôn món đang
## trỏ, bấm Đánh thì chỉ chọn. Hình vẽ do RadialMenu lo.

signal opened
signal closed
## Đang trỏ vào ô khác.
signal hovered_changed(index: int)

const SECTORS := GameState.RADIAL_SIZE
## Con trỏ cách tâm vòng dưới chừng này điểm ảnh thì giữ ô đang trỏ.
const MOUSE_DEAD_ZONE := 40.0
## Mở vòng rồi chuột phải nhích quá chừng này điểm ảnh mới tính là đang trỏ. Lúc đánh, con trỏ thường nằm
## ở chỗ con quái chứ không phải ở ô muốn chọn.
const MOUSE_WAKE := 12.0
const TIME_ID := &"radial"
## Chỉ mở, và chỉ còn mở, khi đang ở một trong hai trạng thái này.
const FREE_STATES: Array[StringName] = [&"Idle", &"Move"]

@export var balance: BalanceConfig

var is_open := false
## Ô đang trỏ, 0 ở trên cùng, đếm theo chiều kim đồng hồ.
var hovered := 0

# Vừa nhấn Pháp, chưa biết là chạm hay giữ; và đã bao lâu từ lúc nhấn
var _undecided := false
var _held := 0.0
# Con trỏ chuột ở đâu lúc mở vòng, và đã nhích đi chưa
var _mouse_from := Vector2.ZERO
var _mouse_awake := false

@onready var _player: Player = owner as Player


func _ready() -> void:
	_player.ready.connect(func() -> void: _player.machine.state_changed.connect(_on_state_changed))


func _exit_tree() -> void:
	if is_open:
		close(false)


## Trước StateMachine trong cùng nhịp: thả nút là phép ra ngay nhịp này.
func _physics_process(delta: float) -> void:
	var pressed := Input.is_action_pressed(&"cast")
	if is_open:
		_read_pointer()
		if not pressed and not by_press():
			close()
		return
	if not _undecided:
		return
	if by_press():
		_open_on_press(delta)
		return
	if not pressed:
		_undecided = false
		if _held < balance.radial_hold:
			_player.buffer.push(&"cast", balance.input_buffer)
		return
	_held += delta
	if _held >= balance.radial_hold and FREE_STATES.has(_player.machine.current.name):
		_undecided = false
		_open()


## Vừa nhấn nút Pháp.
func press() -> void:
	if is_open:
		_use_hovered()
		return
	_undecided = true
	_held = 0.0


## Vòng mở và đóng bằng nhấn, không phải giữ.
static func by_press() -> bool:
	return Settings.is_on("gameplay", "radial_toggle")


## Đóng và giữ ô đang trỏ làm món của nút Pháp; ô trống thì vẫn là món cũ.
func close(choose := true) -> void:
	if not is_open:
		return
	is_open = false
	TimeScale.release(TIME_ID)
	AudioManager.muffle(TIME_ID, false)
	_player.targeting.switching = true
	if choose and GameState.radial[hovered] != &"":
		GameState.select_radial(hovered)
	closed.emit()


## Ô ứng với hướng này. Tọa độ màn hình: y hướng xuống.
static func sector_from_vector(direction: Vector2) -> int:
	var angle := fposmod(atan2(direction.x, -direction.y), TAU)
	return roundi(angle / (TAU / SECTORS)) % SECTORS


## Chế độ nhấn: mở ngay; đang dở tay thì đợi thêm bằng bộ đệm phím như mọi nút khác.
func _open_on_press(delta: float) -> void:
	if FREE_STATES.has(_player.machine.current.name):
		_undecided = false
		_open()
		return
	_held += delta
	if _held >= balance.input_buffer:
		_undecided = false


## Chế độ nhấn, nhấn lần hai: chọn món đang trỏ rồi dùng luôn.
func _use_hovered() -> void:
	var is_empty := GameState.radial[hovered] == &""
	close()
	if is_empty:
		_player.refuse(tr("Ô đang chọn còn trống"))
	else:
		_player.buffer.push(&"cast", balance.input_buffer)


func _open() -> void:
	is_open = true
	hovered = GameState.radial_index
	_mouse_from = get_viewport().get_mouse_position()
	_mouse_awake = false
	TimeScale.request(TIME_ID, balance.radial_slow)
	AudioManager.muffle(TIME_ID, true)
	# Cần phải và con lăn lúc này là của vòng chọn
	_player.targeting.switching = false
	opened.emit()


func _read_pointer() -> void:
	var direction := Vector2.ZERO
	if Settings.with_pad:
		direction = Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down")
		if direction.is_zero_approx():
			return
	else:
		var at := get_viewport().get_mouse_position()
		_mouse_awake = _mouse_awake or at.distance_to(_mouse_from) >= MOUSE_WAKE
		direction = at - get_viewport().get_visible_rect().size * 0.5
		if not _mouse_awake or direction.length() < MOUSE_DEAD_ZONE:
			return
	var sector := sector_from_vector(direction)
	if sector != hovered:
		hovered = sector
		hovered_changed.emit(sector)


## Né, trúng đòn, ra đòn thì vòng đóng lại. Trúng đòn không tính là đã chọn.
func _on_state_changed(_from: StringName, to: StringName) -> void:
	if is_open and not FREE_STATES.has(to):
		close(to != &"Hurt" and to != &"Dead")
