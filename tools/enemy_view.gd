class_name EnemyView
extends CanvasLayer
## Phím F3: AI của quái. Trên đầu mỗi con là trạng thái, số khung của đòn, vé tấn công, Thế, chiêu
## định ra và hồi chiêu. Trên mặt đất: đường xanh lam là vùng phát hiện (chưa vào trận thì chỉ có
## phần trong góc nhìn), vành cam là tầm của chiêu định ra, đường trắng nối quái với chỗ nó tin là
## có người chơi. DebugKeys tạo node này khi bật và xóa khi tắt.

const SIGHT_COLOR := Color(0.35, 0.65, 1.0)
const RANGE_COLOR := Color(1.0, 0.55, 0.15)
const TARGET_COLOR := Color(1.0, 1.0, 1.0)
## Vẽ cao hơn mặt đất chừng này mét để không chìm vào nền.
const HEIGHT := 0.08
const CIRCLE_POINTS := 48
## Chữ đứng cao hơn bàn chân quái chừng này mét.
const TEXT_HEIGHT := 2.5

var _labels: Array[Label] = []
var _lines := MeshInstance3D.new()
var _mesh := ImmediateMesh.new()


func _ready() -> void:
	layer = 99
	process_mode = Node.PROCESS_MODE_ALWAYS
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.disable_fog = true
	_lines.mesh = _mesh
	_lines.material_override = material
	_lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_lines)


func _process(_delta: float) -> void:
	_mesh.clear_surfaces()
	var enemies := get_tree().get_nodes_in_group(EnemyBase.GROUP)
	var taken: Array[Rect2] = []
	for i: int in maxi(enemies.size(), _labels.size()):
		if i >= _labels.size():
			_labels.append(_create_label())
		if i >= enemies.size():
			_labels[i].visible = false
			continue
		var enemy := enemies[i] as EnemyBase
		_draw_ranges(enemy)
		_write(_labels[i], enemy, taken)


func _draw_ranges(enemy: EnemyBase) -> void:
	var center := enemy.global_position + Vector3.UP * HEIGHT
	var sight := TAU
	if enemy.target == null:
		sight = deg_to_rad(enemy.balance.enemy_view_angle)
	_draw_arc(center, enemy.facing, sight, enemy.data.detect_range, SIGHT_COLOR)
	if enemy.target == null:
		return
	if enemy.plan != null:
		for distance: float in [enemy.plan.range_min, enemy.plan.range_max]:
			if distance > 0.0:
				_draw_arc(center, enemy.facing, TAU, distance, RANGE_COLOR)
	_begin(TARGET_COLOR)
	_mesh.surface_add_vertex(center)
	_mesh.surface_add_vertex(enemy.last_seen + Vector3.UP * HEIGHT)
	_mesh.surface_end()


## Cung tròn quanh center, mở đều hai bên hướng facing; chưa đủ vòng thì vẽ thêm hai cạnh về tâm.
func _draw_arc(center: Vector3, facing: Vector3, angle: float, radius: float, color: Color) -> void:
	var is_full := is_equal_approx(angle, TAU)
	_begin(color)
	if not is_full:
		_mesh.surface_add_vertex(center)
	for i: int in CIRCLE_POINTS + 1:
		var turn := (float(i) / CIRCLE_POINTS - 0.5) * angle
		_mesh.surface_add_vertex(center + facing.rotated(Vector3.UP, turn) * radius)
	if not is_full:
		_mesh.surface_add_vertex(center)
	_mesh.surface_end()


func _begin(color: Color) -> void:
	_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	_mesh.surface_set_color(color)


## taken: chỗ các nhãn khác đã chiếm; đè lên nhau thì nhãn này xếp lên trên.
func _write(label: Label, enemy: EnemyBase, taken: Array[Rect2]) -> void:
	var camera := get_viewport().get_camera_3d()
	label.visible = camera != null and enemy.is_on_screen()
	if not label.visible:
		return
	var state := String(enemy.machine.current.name)
	if enemy.action.is_playing():
		state += " · khung %d" % enemy.action.frame()
	if EnemyDirector.active != null and EnemyDirector.active.has_ticket(enemy):
		state += " · CÓ VÉ"
	var lines: PackedStringArray = [state]
	if enemy.poise.is_broken():
		lines.append("choáng còn %.1f giây" % enemy.poise.stagger_left)
	elif enemy.data.poise > 0.0:
		lines.append("Thế %d/%d" % [floori(enemy.poise.current), enemy.data.poise])
	if enemy.lost_time > 0.0:
		lines.append("mất dấu %.1f giây" % enemy.lost_time)
	if enemy.plan != null:
		lines.append("định ra: %s" % enemy.plan.id)
	for attack: AttackData in enemy.data.attacks:
		if enemy.cooldown_left(attack) > 0.0:
			lines.append("hồi %s: %.1f giây" % [attack.id, enemy.cooldown_left(attack)])
	label.text = "\n".join(lines)
	label.reset_size()
	var at := camera.unproject_position(enemy.global_position + Vector3.UP * TEXT_HEIGHT)
	var rect := Rect2(at - Vector2(label.size.x * 0.5, label.size.y), label.size)
	for other: Rect2 in taken:
		if rect.intersects(other):
			rect.position.y = other.position.y - rect.size.y
	taken.append(rect)
	label.position = rect.position


func _create_label() -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override(&"font_size", 22)
	label.add_theme_constant_override(&"outline_size", 8)
	label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.04, 0.08, 0.9))
	add_child(label)
	return label
