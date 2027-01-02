class_name StatusEffectComponent
extends Node
## Hiệu ứng trạng thái trên người chơi hoặc kẻ địch (docs/dac-ta/chien-dau.md, mục 16). Mỗi hiệu ứng một thanh
## tích: đòn trúng cộng điểm, đầy thì phát tác. Ở đây giữ thanh và đếm giờ; mất máu, đầy Thế, choáng, đi chậm
## thì nhân vật sở hữu tự làm theo signal. Nhân vật gọi setup() khi vào cảnh và add() mỗi khi trúng đòn.

## Hiệu ứng vừa phát tác.
signal status_triggered(status: StatusData)
## Hiệu ứng kéo dài vừa hết, hoặc bị xóa.
signal status_ended(status: StatusData)
## Hiệu ứng vừa lấy chừng này phần Khí Huyết tối đa.
signal health_drained(status: StatusData, part: float)

## Vai của người chơi trong các bảng số ghi theo vai của người trúng; vai khác là EnemyData.role.
const PLAYER_ROLE := &"nguoi_choi"
## Trúng độc, thiêu đốt lấy máu thành từng nhịp cách nhau chừng này giây, để thấy rõ từng lần mất.
const DRAIN_STEP := 0.5
# Cộng dồn số lẻ qua nhiều nhịp thì lệch một chút, không để lệch đó làm hụt nhịp lấy máu cuối
const SLACK := 0.0001

@export var balance: BalanceConfig
## Đang bất tử (Đoạt Mệnh, cảnh truyện, boss gầm hay lặn) thì hiệu ứng đứng yên: không lấy máu, không trôi giờ.
@export var hurtbox: Hurtbox

var _role := PLAYER_ROLE
# ID hiệu ứng → thanh của nó; chỉ có thanh đang có điểm hoặc đang phát tác
var _gauges: Dictionary[StringName, Gauge] = {}
# ID hiệu ứng → đã phát tác mấy lần
var _counts: Dictionary[StringName, int] = {}


## Thanh tích của một hiệu ứng.
class Gauge:
	extends RefCounted
	var status: StatusData
	var points := 0.0
	var threshold := 1.0
	## Còn phát tác bao lâu; 0 là đang tích.
	var time_left := 0.0
	var decay_wait := 0.0
	var drain_wait := 0.0


	func is_active() -> bool:
		return time_left > 0.0


	## Phần thanh cần vẽ, 0..1: đang tích thì dài dần, đang phát tác thì cạn theo giờ còn lại.
	func part() -> float:
		return time_left / status.duration if is_active() else minf(points / threshold, 1.0)


func _physics_process(delta: float) -> void:
	if _gauges.is_empty() or _is_paused():
		return
	for gauge: Gauge in _gauges.values():
		if _gauges.get(gauge.status.id) != gauge:
			# Thanh đứng trước vừa lấy nốt máu, nhân vật chết và mọi thanh đã bị xóa
			continue
		if gauge.is_active():
			_run(gauge, delta)
		elif gauge.decay_wait > 0.0:
			gauge.decay_wait -= delta
		else:
			gauge.points -= gauge.threshold * balance.status_decay_rate * delta
			if gauge.points <= 0.0:
				_gauges.erase(gauge.status.id)


## Đặt vai và xóa sạch: vào cảnh, về chỗ, đánh lại từ đầu.
func setup(role: StringName) -> void:
	_role = role
	_counts.clear()
	clear()


## Cộng điểm vào thanh của hiệu ứng này, đầy thì phát tác. Hiệu ứng đang phát tác thì không cộng. status null là
## đòn không gây hiệu ứng nào.
func add(status: StatusData, points: float) -> void:
	if status == null or points <= 0.0 or is_active(status.id):
		return
	var gauge := _open_gauge(status)
	gauge.points += points
	gauge.decay_wait = balance.status_decay_delay
	if gauge.points >= gauge.threshold:
		trigger(status)


## Phát tác ngay, không cần đầy thanh. Đang phát tác thì tính lại giờ từ đầu.
func trigger(status: StatusData) -> void:
	_counts[status.id] = _counts.get(status.id, 0) + 1
	var gauge := _open_gauge(status)
	gauge.points = 0.0
	gauge.time_left = status.duration
	gauge.drain_wait = DRAIN_STEP
	if status.duration <= 0.0:
		_gauges.erase(status.id)
	status_triggered.emit(status)
	if status.duration <= 0.0:
		_drain(status, 1.0)


func is_active(id: StringName) -> bool:
	return _gauges.has(id) and _gauges[id].is_active()


## Các thanh đang có điểm hoặc đang phát tác, cái có trước đứng trước.
func gauges() -> Array[Gauge]:
	return _gauges.values()


## Thanh của hiệu ứng này; null là chưa có điểm nào.
func gauge_of(id: StringName) -> Gauge:
	return _gauges.get(id)


## Xóa mọi thanh, hết mọi hiệu ứng. Số lần đã phát tác thì vẫn nhớ, setup() mới quên.
func clear() -> void:
	if _gauges.is_empty():
		return
	var running: Array[StatusData] = []
	for gauge: Gauge in _gauges.values():
		if gauge.is_active():
			running.append(gauge.status)
	_gauges.clear()
	for status: StatusData in running:
		status_ended.emit(status)


## Tốc độ còn chừng này phần vì các hiệu ứng đang phát tác.
func speed_mult() -> float:
	var result := 1.0
	for gauge: Gauge in _gauges.values():
		if gauge.is_active():
			result *= gauge.status.speed_mult
	return result


## Như speed_mult(), cho phòng ngự.
func defense_mult() -> float:
	var result := 1.0
	for gauge: Gauge in _gauges.values():
		if gauge.is_active():
			result *= gauge.status.defense_mult
	return result


## Như speed_mult(), cho tốc độ hồi Thể Lực; chỉ người chơi có Thể Lực.
func stamina_regen_mult() -> float:
	var result := 1.0
	for gauge: Gauge in _gauges.values():
		if gauge.is_active():
			result *= gauge.status.stamina_regen_mult
	return result


## Điểm để hiệu ứng này phát tác lần tới. Kẻ địch mỗi lần phát tác xong thì khó dính lại hơn.
func threshold_of(id: StringName) -> float:
	var threshold := balance.status_threshold[_role]
	if _role == PLAYER_ROLE:
		return threshold
	return threshold * pow(balance.status_growth, _counts.get(id, 0))


## Khung bất tử của cú né thì không tính: người chơi lăn đi lửa vẫn cháy.
func _is_paused() -> bool:
	return hurtbox != null and (hurtbox.invulnerable or (hurtbox.iframes and _role != PLAYER_ROLE))


func _open_gauge(status: StatusData) -> Gauge:
	if not _gauges.has(status.id):
		var gauge := Gauge.new()
		gauge.status = status
		gauge.threshold = threshold_of(status.id)
		_gauges[status.id] = gauge
	return _gauges[status.id]


func _run(gauge: Gauge, delta: float) -> void:
	gauge.time_left -= delta
	gauge.drain_wait -= delta
	if gauge.drain_wait <= SLACK:
		gauge.drain_wait += DRAIN_STEP
		_drain(gauge.status, DRAIN_STEP / gauge.status.duration)
	# Nhịp lấy máu vừa rồi cũng có thể đã giết nhân vật
	if gauge.time_left <= SLACK and _gauges.get(gauge.status.id) == gauge:
		gauge.time_left = 0.0
		_gauges.erase(gauge.status.id)
		status_ended.emit(gauge.status)


## Lấy chừng này phần của tổng Khí Huyết mà hiệu ứng lấy từ vai này.
func _drain(status: StatusData, share: float) -> void:
	var loss: float = status.health_loss.get(_role, 0.0)
	if loss > 0.0:
		health_drained.emit(status, loss * share)
