class_name AreaClock
extends Node
## Bản debug đếm mỗi khu đã chơi bao nhiêu phút, chạy bao nhiêu mét, hạ bao nhiêu con, để lập bảng số phút từng khu khi
## chơi thử một Hồi (docs/dac-ta/khu-hoi-1.md, mục 5). Gõ area trong console để xem. Lúc game dừng thì không đếm; tắt
## game là mất. DebugKeys tạo node này.

## Một nhịp mà xa hơn chừng này mét là bị dời chỗ, không phải chạy.
const LONGEST_STEP := 1.0

## Tên file của khu → (giây, mét, số con đã hạ), theo thứ tự ghé lần đầu.
static var totals: Dictionary[String, Vector3] = {}

var player: Player

var _last := Vector3.INF


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	EventBus.enemy_killed.connect(func(_id: StringName, _role: StringName) -> void: _add(Vector3(0, 0, 1)))


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or not player.is_inside_tree():
		return
	var here := player.global_position * Vector3(1, 0, 1)
	var step := here.distance_to(_last)
	_last = here
	# Đồng hồ treo tường: lúc khựng hình và lúc gõ speed vẫn tính đủ
	_add(Vector3(delta / maxf(Engine.time_scale, 0.01), step if step < LONGEST_STEP else 0.0, 0))


## Bảng hiện giờ, mỗi khu một dòng.
static func report() -> String:
	if totals.is_empty():
		return "Chưa đo được gì"
	var lines: PackedStringArray = []
	var sum := Vector3.ZERO
	for area: String in totals:
		lines.append("%s: %s" % [area, _describe(totals[area])])
		sum += totals[area]
	lines.append("Tổng: %s" % _describe(sum))
	return "\n".join(lines)


static func _describe(total: Vector3) -> String:
	return "%.1f phút · %.0f m · %d con" % [total.x / 60.0, total.y, total.z]


func _add(amount: Vector3) -> void:
	if Level.active == null:
		return
	var area := Level.active.scene_file_path.get_file().get_basename()
	totals[area] = totals.get(area, Vector3.ZERO) + amount
