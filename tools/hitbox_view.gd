class_name HitboxView
extends Node
## Phím F1: hiện vùng gây đòn (đỏ, chỉ trong khung hiệu lực) và vùng nhận đòn (xanh lam; đang bất tử thì
## mờ đi). DebugKeys tạo node này khi bật và xóa khi tắt.

## Mọi khối hiển thị nằm trong nhóm này.
const GROUP := &"debug_shape"
const HITBOX_COLOR := Color(0.95, 0.2, 0.15)
const HURTBOX_COLOR := Color(0.25, 0.55, 1.0)

var _views: Dictionary[CollisionShape3D, MeshInstance3D] = {}
# Hình mà mỗi khối đang vẽ; Hitbox đổi hình theo từng đòn
var _drawn: Dictionary[CollisionShape3D, Shape3D] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _exit_tree() -> void:
	for view: MeshInstance3D in get_tree().get_nodes_in_group(GROUP):
		view.queue_free()


# Trong nhịp vật lý, để không bỏ sót đòn chỉ bật vài khung
func _physics_process(_delta: float) -> void:
	for node: Node in get_tree().get_nodes_in_group(Hitbox.GROUP):
		_show(node as Area3D, HITBOX_COLOR, 0.45)
	for node: Node in get_tree().get_nodes_in_group(Hurtbox.GROUP):
		var hurtbox := node as Hurtbox
		var safe := hurtbox.iframes or hurtbox.invulnerable
		_show(hurtbox, HURTBOX_COLOR, 0.08 if safe else 0.3)


func _show(area: Area3D, color: Color, opacity: float) -> void:
	for child: Node in area.get_children():
		var shape_node := child as CollisionShape3D
		if shape_node == null:
			continue
		if not is_instance_valid(_views.get(shape_node)):
			_views[shape_node] = _create(shape_node, color)
			_drawn.erase(shape_node)
		var view := _views[shape_node]
		view.visible = not shape_node.disabled
		if _drawn.get(shape_node) != shape_node.shape:
			_drawn[shape_node] = shape_node.shape
			view.mesh = shape_node.shape.get_debug_mesh()
		(view.material_override as StandardMaterial3D).albedo_color.a = opacity


func _create(shape_node: CollisionShape3D, color: Color) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = color
	var view := MeshInstance3D.new()
	view.name = "DebugShape"
	view.material_override = material
	view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_to_group(GROUP)
	shape_node.add_child(view)
	return view
