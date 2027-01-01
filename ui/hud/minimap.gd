class_name Minimap
extends Control
## Bản đồ nhỏ ở góc phải trên (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 12): nền đất quanh người chơi, xoay theo
## camera nên phía trên bản đồ là phía trên màn hình; người, Linh Đài, trạm, lối sang khu khác, Tàn Niệm; đích của
## nhiệm vụ kèm đường đi chấm chấm. Không hiện quái, trừ con mà nhiệm vụ bảo hạ. Khu không có GridMap thì ẩn.

## Mỗi mét là chừng này điểm trên màn hình.
const SCALE := 5.0
## Đích ở ngoài khung thì đứng ở mép, cách mép chừng này.
const EDGE := 12.0
## Mỗi chừng này mét đường đi có một chấm.
const DOT_STEP := 1.4
## Đích nhấp nháy mỗi giây chừng này lần.
const PULSE_RATE := 1.2
const INK := Color(0.122, 0.094, 0.114)
const OUTSIDE := Color(0.137, 0.165, 0.196)
const PAPER := Color(0.933, 0.902, 0.812)
const GOLD := Color(1.0, 0.878, 0.627)
const TEAL := Color(0.463, 0.82, 0.76)
const ORANGE := Color(0.969, 0.643, 0.29)
const SKY := Color(0.62, 0.78, 0.93)
const PURPLE := Color(0.78, 0.66, 0.95)

var player: Player
var guide: QuestGuide

var _image: MapImage
# Khu mà ảnh này vẽ
var _drawn_level: Node
var _time := 0.0
# Từ mặt đất (x, z), tính từ chỗ người chơi, ra điểm trên bản đồ
var _to_map := Transform2D()

## Cả khung, kể cả viền.
@onready var _frame: Control = %MapFrame


func _process(delta: float) -> void:
	_time += delta
	var level := _level()
	if level != _drawn_level:
		_drawn_level = level
		_image = MapImage.of(level) if level != null else null
	_frame.visible = _image != null
	if _frame.is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	var camera := get_viewport().get_camera_3d()
	if _image == null or player == null or guide == null or camera == null:
		return
	var right := _flat(camera.global_basis.x).normalized()
	var up := _flat(-camera.global_basis.z).normalized()
	_to_map = Transform2D(Vector2(right.x, -up.x) * SCALE, Vector2(right.y, -up.y) * SCALE, size * 0.5)
	draw_rect(Rect2(Vector2.ZERO, size), OUTSIDE)
	draw_set_transform_matrix(_to_map)
	draw_texture_rect(_image.texture, Rect2(_image.area.position - _flat(player.global_position), _image.area.size), false)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_draw_path()
	for node: Node in get_tree().get_nodes_in_group(MapMark.GROUP):
		var mark := node as MapMark
		if mark.active and mark.kind != MapMark.HIDDEN:
			_draw_mark(mark, to_map(mark.global_position))
	var swell := 1.0 + 0.25 * sin(_time * TAU * PULSE_RATE)
	for mark: MapMark in guide.goals:
		if MapMark.is_here(mark):
			_draw_goal(edge_point(to_map(mark.global_position)), swell if mark == guide.nearest else 0.75)
	_draw_player()


## Chỗ trên bản đồ của một điểm trong khu.
func to_map(world: Vector3) -> Vector2:
	return _to_map * (_flat(world) - _flat(player.global_position))


## Kéo một điểm ngoài khung về mép, vẫn đúng hướng nhìn từ giữa bản đồ.
func edge_point(point: Vector2) -> Vector2:
	var half := size * 0.5 - Vector2.ONE * EDGE
	var offset := point - size * 0.5
	var over := maxf(absf(offset.x) / half.x, absf(offset.y) / half.y)
	return point if over <= 1.0 else size * 0.5 + offset / over


func _draw_path() -> void:
	var left := DOT_STEP
	for i: int in range(1, guide.path.size()):
		var from := guide.path[i - 1]
		var length := from.distance_to(guide.path[i])
		while left < length:
			var at := to_map(from.lerp(guide.path[i], left / length)).round()
			draw_rect(Rect2(at - Vector2(2, 2), Vector2(4, 4)), INK)
			draw_rect(Rect2(at - Vector2(1, 1), Vector2(3, 3)), GOLD)
			left += DOT_STEP
		left -= length


func _draw_mark(mark: MapMark, at: Vector2) -> void:
	at = at.round()
	match mark.kind:
		MapMark.NPC:
			_dot(at, 5.0, PAPER)
			if mark.targets.any(guide.givers.has):
				_draw_offer(at - Vector2(0, 17))
		MapMark.LINH_DAI:
			_diamond(at, 7.0, TEAL if mark.is_lit else OUTSIDE)
			if not mark.is_lit:
				_diamond(at, 3.0, TEAL)
		MapMark.STATION:
			draw_rect(Rect2(at - Vector2(6, 6), Vector2(12, 12)), INK)
			draw_rect(Rect2(at - Vector2(4, 4), Vector2(8, 8)), ORANGE)
		MapMark.EXIT:
			_arrow(at, Vector2.RIGHT, 8.0, SKY)
		MapMark.TAN_NIEM:
			_dot(at, 6.0, PURPLE)
			_dot(at, 2.0, PAPER)


## Dấu chấm than: người này có nhiệm vụ mới.
func _draw_offer(at: Vector2) -> void:
	draw_rect(Rect2(at - Vector2(4, 9), Vector2(8, 18)), INK)
	draw_rect(Rect2(at - Vector2(2, 7), Vector2(4, 8)), GOLD)
	draw_rect(Rect2(at + Vector2(-2, 3), Vector2(4, 4)), GOLD)


func _draw_goal(at: Vector2, swell: float) -> void:
	_diamond(at, 9.0 * swell, GOLD)
	_diamond(at, 3.5 * swell, INK)


func _draw_player() -> void:
	var direction := _to_map.basis_xform(_flat(player.facing)).normalized()
	_arrow(size * 0.5, direction if direction != Vector2.ZERO else Vector2.UP, 9.0, Color.WHITE)


func _dot(at: Vector2, radius: float, color: Color) -> void:
	draw_circle(at, radius + 2.0, INK)
	draw_circle(at, radius, color)


func _diamond(at: Vector2, radius: float, color: Color) -> void:
	for part: Array in [[radius + 2.5, INK], [radius, color]]:
		var reach: float = part[0]
		draw_colored_polygon(PackedVector2Array([
				at + Vector2(0, -reach), at + Vector2(reach, 0), at + Vector2(0, reach), at + Vector2(-reach, 0)]), part[1])


func _arrow(at: Vector2, direction: Vector2, length: float, color: Color) -> void:
	var side := direction.orthogonal()
	for part: Array in [[length + 3.5, INK], [length, color]]:
		var reach: float = part[0]
		draw_colored_polygon(PackedVector2Array([
				at + direction * reach, at - direction * reach * 0.8 + side * reach * 0.75,
				at - direction * reach * 0.3, at - direction * reach * 0.8 - side * reach * 0.75]), part[1])


func _level() -> Node:
	return Level.active if Level.active != null else get_tree().current_scene


func _flat(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)
