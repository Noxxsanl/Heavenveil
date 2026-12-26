class_name PixelView
extends CanvasLayer
## Dựng hình 3D ở độ phân giải thấp rồi phóng lên màn hình, để mỗi pixel thành ô 2×2 ở 1080p
## (QĐ-019). Camera dựng hình chép camera của CameraRig mỗi khung hình và bám theo lưới pixel;
## phần lẻ được bù bằng cách dời ảnh khi phóng, nên camera vẫn trôi mượt mà texture không rung.
## Nằm ở CanvasLayer -1, dưới UI, nên UI vẫn nét ở độ phân giải gốc. CameraRig gọi present() mỗi
## khung hình. Tắt (F12, qua DebugKeys) thì cửa sổ tự dựng 3D ở độ phân giải gốc như trước.

## Chiều cao ảnh dựng, pixel. Khung nhìn của camera (size khi orthographic) ứng đúng chiều cao này.
const BASE_HEIGHT := 540
## Số pixel dư mỗi phía của ảnh dựng, để dời ảnh bù phần lẻ mà không lộ mép.
const PAD := 2

## Bật: dựng ở BASE_HEIGHT rồi phóng lên. Tắt: cửa sổ tự dựng 3D ở độ phân giải gốc.
@export var enabled := true:
	set(value):
		enabled = value
		_apply_enabled()

# Số điểm ảnh màn hình trên một pixel dựng, và vị trí của ảnh khi chưa dời phần lẻ
var _scale := 2.0
var _origin := Vector2.ZERO

@onready var _screen: TextureRect = %Screen
@onready var _screen_material := _screen.material as ShaderMaterial
@onready var _viewport: SubViewport = %Viewport
@onready var _render_camera: Camera3D = %RenderCamera
@onready var _edges: MeshInstance3D = %Edges


func _enter_tree() -> void:
	get_viewport().size_changed.connect(_layout)
	# Gắn lại vào cây thì cửa sổ có thể đã đổi cỡ
	_layout()


func _ready() -> void:
	_screen.texture = _viewport.get_texture()
	_layout()
	_apply_enabled()


func _exit_tree() -> void:
	get_viewport().size_changed.disconnect(_layout)
	# Rời cảnh thì trả cửa sổ về tự dựng 3D
	get_viewport().disable_3d = false


## Chép camera nguồn (camera của CameraRig) sang camera dựng hình, bám theo lưới pixel.
func present(source: Camera3D) -> void:
	if not enabled:
		return
	# Đặt lại mỗi khung hình: PixelView của cảnh cũ rời đi sau khi cảnh mới vào thì đã tắt nó
	get_viewport().disable_3d = true
	var xform := source.get_global_transform_interpolated()
	# Rung màn hình dời camera bằng hai biến này (docs/dac-ta/chien-dau.md, mục 12)
	xform.origin += xform.basis * Vector3(source.h_offset, source.v_offset, 0.0)
	var shift := Vector2.ZERO
	_render_camera.near = source.near
	_render_camera.far = source.far
	if _render_camera.attributes != source.attributes:
		_render_camera.attributes = source.attributes
	if source.projection == Camera3D.PROJECTION_ORTHOGONAL:
		# Mét trên một pixel dựng
		var texel: float = source.size / BASE_HEIGHT
		_render_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		_render_camera.size = texel * _viewport.size.y
		# Làm tròn vị trí camera trong mặt phẳng ảnh tới bội số của một pixel dựng
		var local := xform.basis.inverse() * xform.origin
		var grid := Vector2(roundf(local.x / texel), roundf(local.y / texel))
		shift = Vector2(local.x / texel - grid.x, local.y / texel - grid.y)
		xform.origin = xform.basis * Vector3(grid.x * texel, grid.y * texel, local.z)
		_screen_material.set_shader_parameter(&"grid_offset", Vector2(grid.x, -grid.y))
	else:
		# Perspective không bám lưới được (gần và xa trôi khác nhau); chỉ nới góc nhìn cho PAD
		_render_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		var half: float = tan(deg_to_rad(source.fov) * 0.5) * _viewport.size.y / BASE_HEIGHT
		_render_camera.fov = rad_to_deg(atan(half) * 2.0)
	_render_camera.global_transform = xform
	# Camera lệch phần lẻ thì dời ảnh ngược lại; trục y của màn hình hướng xuống
	_screen.position = _origin + Vector2(-shift.x, shift.y) * _scale


## Bật tắt dựng hình pixel (phím F12).
func toggle() -> void:
	enabled = not enabled


## Viewport đang dựng hình 3D: ảnh thấp khi bật, cửa sổ khi tắt.
func get_world_viewport() -> Viewport:
	return _viewport if enabled else get_viewport()


func _layout() -> void:
	# Lần đầu vào cây, hoặc cửa sổ đổi cỡ lúc cảnh đang nạp: node con chưa sẵn sàng, _ready() lo
	if not is_node_ready():
		return
	var window := get_viewport().get_visible_rect().size
	# Cửa sổ thu nhỏ hết cỡ thì cao 0
	if window.y < 1.0:
		return
	_scale = window.y / BASE_HEIGHT
	var base_width := ceili(window.x / _scale)
	_viewport.size = Vector2i(base_width + PAD * 2, BASE_HEIGHT + PAD * 2)
	_screen.size = Vector2(_viewport.size) * _scale
	var margin := (window - Vector2(base_width, BASE_HEIGHT) * _scale) * 0.5
	_origin = margin - Vector2.ONE * PAD * _scale
	_screen.position = _origin


func _apply_enabled() -> void:
	# Setter của biến export chạy cả lúc nạp scene, khi node con chưa sẵn sàng
	if not is_node_ready():
		return
	visible = enabled
	_edges.visible = enabled
	if enabled:
		_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	else:
		_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	get_viewport().disable_3d = enabled
