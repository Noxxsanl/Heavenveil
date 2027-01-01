class_name MapImage
extends RefCounted
## Ảnh nhìn từ trên xuống của một khu, mỗi ô GridMap một điểm ảnh, để vẽ bản đồ nhỏ. Màu lấy thẳng từ vật liệu
## của khối trên cùng, nên khu mới dựng bằng khối khác thì bản đồ tự đúng theo.

## Nhóm khối không phải mặt đất trong MeshLibrary: cỏ, lau, sen đặt lên trên.
const PLANTS := &"Cây"
const ALBEDO := &"albedo"
const ALBEDO_TEXTURE := &"albedo_texture"
## Nước không có ảnh mặt, chỉ có màu này trong shader.
const WATER_COLOR := &"middle_color"
const UNKNOWN := Color(0.45, 0.42, 0.38)
## Mỗi mét cao hơn thì sáng thêm, và ô nằm dưới chân một ô cao hơn thì tối đi.
const HEIGHT_LIGHT := 0.08
const SHADE := 0.28

var texture: ImageTexture
## Khoảng đất mà ảnh phủ, tính bằng mét theo (x, z) của thế giới.
var area := Rect2()

var _colors: Dictionary[int, Color] = {}


## Ảnh của các GridMap nằm dưới node này; null khi không có ô nào.
static func of(level: Node) -> MapImage:
	var map := MapImage.new()
	var tops: Dictionary[Vector2i, float] = {}
	var colors: Dictionary[Vector2i, Color] = {}
	for node: Node in level.find_children("*", "GridMap", true, false):
		map._read(node as GridMap, tops, colors)
	if tops.is_empty():
		return null
	map._paint(tops, colors)
	return map


func _read(grid: GridMap, tops: Dictionary[Vector2i, float], colors: Dictionary[Vector2i, Color]) -> void:
	_colors.clear()
	for cell: Vector3i in grid.get_used_cells():
		var item := grid.get_cell_item(cell)
		if grid.mesh_library.get_item_category(item) == PLANTS:
			continue
		var at := grid.to_global(grid.map_to_local(cell))
		var key := Vector2i(floori(at.x), floori(at.z))
		if tops.has(key) and tops[key] >= at.y:
			continue
		if not _colors.has(item):
			_colors[item] = _top_color(grid.mesh_library.get_item_mesh(item))
		tops[key] = at.y
		colors[key] = _colors[item]


func _paint(tops: Dictionary[Vector2i, float], colors: Dictionary[Vector2i, Color]) -> void:
	var bounds := Rect2i(tops.keys()[0], Vector2i.ONE)
	for key: Vector2i in tops:
		bounds = bounds.merge(Rect2i(key, Vector2i.ONE))
	var image := Image.create(bounds.size.x, bounds.size.y, false, Image.FORMAT_RGBA8)
	# Chỗ không có ô nào là sàn dựng bằng mô hình riêng, như sân đấu boss
	image.fill(UNKNOWN)
	for key: Vector2i in tops:
		var color := colors[key].lightened(clampf(tops[key] * HEIGHT_LIGHT, 0.0, 0.4))
		for side: Vector2i in [Vector2i.LEFT, Vector2i.UP]:
			if tops.get(key + side, -INF) > tops[key] + 0.5:
				color = color.darkened(SHADE)
				break
		image.set_pixelv(key - bounds.position, Color(color, 1.0))
	texture = ImageTexture.create_from_image(image)
	area = Rect2(bounds)


## Màu của mặt trên: lấy bề mặt có phần ngửa lên trời rộng nhất.
func _top_color(mesh: Mesh) -> Color:
	var best := 0.0
	var color := UNKNOWN
	for surface: int in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(surface)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
		var facing_up := 0.0
		for i: int in range(0, indices.size() - 2, 3):
			var normal := (points[indices[i + 2]] - points[indices[i]]).cross(points[indices[i + 1]] - points[indices[i]])
			facing_up += maxf(normal.y, 0.0)
		if facing_up > best:
			best = facing_up
			color = _color_of(mesh.surface_get_material(surface) as ShaderMaterial)
	return color


func _color_of(material: ShaderMaterial) -> Color:
	if material == null:
		return UNKNOWN
	var water: Variant = _parameter(material, WATER_COLOR)
	if water is Color:
		return water
	var tint: Variant = _parameter(material, ALBEDO)
	var color: Color = tint if tint is Color else Color.WHITE
	var picture := material.get_shader_parameter(ALBEDO_TEXTURE) as Texture2D
	return color if picture == null else color * _average(picture)


## Giá trị trong vật liệu, hoặc giá trị mặc định của shader khi vật liệu để trống.
func _parameter(material: ShaderMaterial, parameter: StringName) -> Variant:
	var value: Variant = material.get_shader_parameter(parameter)
	if value == null and material.shader != null:
		value = RenderingServer.shader_get_parameter_default(material.shader.get_rid(), parameter)
	return value


func _average(picture: Texture2D) -> Color:
	var image := picture.get_image()
	if image == null or image.is_empty():
		return UNKNOWN
	if image.is_compressed():
		image.decompress()
	var sum := Color(0, 0, 0, 0)
	for y: int in image.get_height():
		for x: int in image.get_width():
			sum += image.get_pixel(x, y)
	return Color(sum / float(image.get_width() * image.get_height()), 1.0)
