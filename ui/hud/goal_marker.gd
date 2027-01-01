class_name GoalMarker
extends Control
## Dấu chỉ đường của nhiệm vụ đang theo dõi (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 12): đích ở trong khung hình
## thì một viên thoi vàng nhấp nhô ngay trên nó, ở ngoài thì một mũi tên quanh giữa màn hình chỉ về phía đó; cả hai
## ghi còn cách bao nhiêu mét.

## Đích còn cách mép màn hình chừng này thì coi là đã nhìn thấy: trái, trên, phải, dưới.
const MARGIN := Vector4(70, 110, 70, 170)
## Mũi tên chạy trên một hình bầu dục quanh giữa màn hình, không đè lên các góc của HUD.
const ELLIPSE := Vector2(440, 340)
## Gần hơn chừng này mét thì không ghi số nữa.
const NEAR := 4.0
const BOB_HEIGHT := 6.0
const BOB_RATE := 0.9
const RADIUS := 13.0
const LABEL_GAP := 12.0

var player: Player
var guide: QuestGuide
## Đang hiện mũi tên vì đích nằm ngoài khung hình.
var is_off_screen := false

var _time := 0.0
var _at := Vector2.ZERO
var _direction := Vector2.ZERO

@onready var _distance: Label = %GoalDistance


func _process(delta: float) -> void:
	_time += delta
	var camera := get_viewport().get_camera_3d()
	var mark := guide.nearest if guide != null else null
	visible = camera != null and MapMark.is_here(mark)
	if not visible:
		return
	var screen := size
	_at = camera.unproject_position(mark.global_position)
	var seen := (
			_at.x > MARGIN.x and _at.x < screen.x - MARGIN.z and _at.y > MARGIN.y and _at.y < screen.y - MARGIN.w)
	is_off_screen = camera.is_position_behind(mark.global_position) or not seen
	if is_off_screen:
		_direction = _screen_direction(camera, mark.global_position - player.global_position)
		_at = screen * 0.5 + _direction * ELLIPSE
	else:
		_at.y -= RADIUS + BOB_HEIGHT * (1.0 + sin(_time * TAU * BOB_RATE))
	var meters := roundi(guide.flat_distance(mark))
	_distance.visible = meters > NEAR
	_distance.text = tr("%d m") % meters
	_distance.reset_size()
	# Chữ nằm phía trong mũi tên, hoặc ngay trên viên thoi
	var label_at := _at - _direction * 44.0 if is_off_screen else _at - Vector2(0, RADIUS + LABEL_GAP + _distance.size.y * 0.5)
	_distance.position = (label_at - _distance.size * 0.5).round()
	queue_redraw()


func _draw() -> void:
	if is_off_screen:
		var side := _direction.orthogonal()
		for part: Array in [[24.0, Minimap.INK], [18.0, Minimap.GOLD]]:
			var reach: float = part[0]
			draw_colored_polygon(PackedVector2Array([
					_at + _direction * reach, _at - _direction * reach * 0.7 + side * reach * 0.8,
					_at - _direction * reach * 0.25, _at - _direction * reach * 0.7 - side * reach * 0.8]), part[1])
		return
	for part: Array in [[RADIUS + 4.0, Minimap.INK], [RADIUS, Minimap.GOLD], [RADIUS * 0.4, Minimap.INK]]:
		var reach: float = part[0]
		draw_colored_polygon(PackedVector2Array([
				_at + Vector2(0, -reach), _at + Vector2(reach * 0.8, 0), _at + Vector2(0, reach),
				_at + Vector2(-reach * 0.8, 0)]), part[1])


## Hướng trên màn hình của một quãng dời trên mặt đất, nhìn qua camera này.
func _screen_direction(camera: Camera3D, offset: Vector3) -> Vector2:
	offset.y = 0.0
	var seen := Vector2(offset.dot(camera.global_basis.x), -offset.dot(camera.global_basis.y))
	return seen.normalized() if not seen.is_zero_approx() else Vector2.UP
