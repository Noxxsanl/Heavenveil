extends RefCounted
## Khung vẽ pixel cho ảnh khối: mỗi điểm lưu số thứ tự màu trong bảng màu. Ảnh lặp liền theo chiều
## ngang; chiều dọc lặp khi wrap_y = true (mặt trên của khối), không lặp với mặt bên.

const ArtPalette := preload("res://tools/art/art_palette.gd")

var width: int
var height: int
var wrap_y: bool
var rng := RandomNumberGenerator.new()

var _palette: ArtPalette
var _pixels: PackedInt32Array = []


func _init(palette: ArtPalette, size: Vector2i, wraps_y: bool, seed_value: int) -> void:
	_palette = palette
	width = size.x
	height = size.y
	wrap_y = wraps_y
	rng.seed = seed_value
	_pixels.resize(width * height)


func fill(color_name: String) -> void:
	_pixels.fill(_palette.index(color_name))


func put(x: int, y: int, color_name: String) -> void:
	var row: int = posmod(y, height) if wrap_y else y
	if row < 0 or row >= height:
		return
	_pixels[row * width + posmod(x, width)] = _palette.index(color_name)


func get_name_at(x: int, y: int) -> String:
	var row: int = posmod(y, height) if wrap_y else clampi(y, 0, height - 1)
	return _palette.names[_pixels[row * width + posmod(x, width)]]


func rect(x: int, y: int, size: Vector2i, color_name: String) -> void:
	for dy: int in size.y:
		for dx: int in size.x:
			put(x + dx, y + dy, color_name)


## Trường nhiễu mềm lặp liền, xếp lại theo thứ hạng để giá trị trải đều 0..1: tô từ 0,8 trở lên thì
## đúng 20% diện tích. cells: số ô lưới của tầng nhiễu thô nhất theo mỗi chiều.
func noise(cells: Vector2i, octaves: int = 2) -> PackedFloat32Array:
	var total: PackedFloat32Array = []
	total.resize(width * height)
	var weight: float = 1.0
	for octave: int in octaves:
		var grid: Vector2i = cells * (1 << octave)
		var values: PackedFloat32Array = []
		for i: int in grid.x * grid.y:
			values.append(rng.randf())
		for y: int in height:
			for x: int in width:
				var p := Vector2(x, y) * Vector2(grid) / Vector2(width, height)
				total[y * width + x] += _lattice(values, grid, p) * weight
		weight *= 0.5
	return _ranked(total)


## Tô những điểm có giá trị trong [from, to). only: chỉ tô đè lên các màu này, rỗng là tô hết.
func paint(
		field: PackedFloat32Array, from: float, to: float, color_name: String,
		only: PackedStringArray = []
) -> void:
	var value: int = _palette.index(color_name)
	for i: int in _pixels.size():
		if field[i] < from or field[i] >= to:
			continue
		if only.is_empty() or only.has(_palette.names[_pixels[i]]):
			_pixels[i] = value


## Bỏ điểm lẻ loi: điểm có ít hơn min_same láng giềng cùng màu thì lấy màu nhiều nhất quanh nó.
func clean(min_same: int = 2, passes: int = 1) -> void:
	for step: int in passes:
		var source: PackedInt32Array = _pixels.duplicate()
		for y: int in height:
			for x: int in width:
				var here: int = source[y * width + x]
				var counts: Dictionary[int, int] = {}
				for offset: Vector2i in [
						Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
						Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
					var row: int = y + offset.y
					row = posmod(row, height) if wrap_y else clampi(row, 0, height - 1)
					var other: int = source[row * width + posmod(x + offset.x, width)]
					counts[other] = counts.get(other, 0) + 1
				if counts.get(here, 0) >= min_same:
					continue
				var best: int = here
				for key: int in counts:
					if counts[key] > counts.get(best, 0):
						best = key
				_pixels[y * width + x] = best


## Chia mặt thành các mảnh đa giác quanh những điểm rải đều có xê dịch. Mỗi phần tử trả về:
## x là số thứ tự mảnh, y là khoảng cách tới mép mảnh (pixel), z và w là vị trí so với tâm mảnh.
func shards(columns: int, rows: int, jitter: float) -> Array[Vector4]:
	var centers: PackedVector2Array = []
	var cell := Vector2(float(width) / columns, float(height) / rows)
	for row: int in rows:
		for column: int in columns:
			var shift: float = 0.5 if row % 2 == 1 else 0.0
			var center := Vector2(column + 0.5 + shift, row + 0.5)
			center += Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * jitter * 0.5
			centers.append(center * cell)
	var result: Array[Vector4] = []
	for y: int in height:
		for x: int in width:
			result.append(_nearest_shard(Vector2(x + 0.5, y + 0.5), centers))
	return result


func to_image() -> Image:
	var image := Image.create_empty(width, height, false, Image.FORMAT_RGB8)
	for y: int in height:
		for x: int in width:
			image.set_pixel(x, y, _palette.colors[_pixels[y * width + x]])
	return image


func _nearest_shard(p: Vector2, centers: PackedVector2Array) -> Vector4:
	var best: float = INF
	var second: float = INF
	var best_id: int = 0
	var best_offset := Vector2.ZERO
	for i: int in centers.size():
		var offset: Vector2 = p - centers[i]
		offset.x = wrapf(offset.x, -width * 0.5, width * 0.5)
		if wrap_y:
			offset.y = wrapf(offset.y, -height * 0.5, height * 0.5)
		var distance: float = offset.length()
		if distance < best:
			second = best
			best = distance
			best_id = i
			best_offset = offset
		elif distance < second:
			second = distance
	return Vector4(best_id, (second - best) * 0.5, best_offset.x, best_offset.y)


func _lattice(values: PackedFloat32Array, grid: Vector2i, p: Vector2) -> float:
	var x0: int = floori(p.x)
	var y0: int = floori(p.y)
	var fx: float = smoothstep(0.0, 1.0, p.x - x0)
	var fy: float = smoothstep(0.0, 1.0, p.y - y0)
	var x1: int = (x0 + 1) % grid.x
	var y1: int = (y0 + 1) % grid.y
	var top: float = lerpf(values[y0 * grid.x + x0], values[y0 * grid.x + x1], fx)
	var bottom: float = lerpf(values[y1 * grid.x + x0], values[y1 * grid.x + x1], fx)
	return lerpf(top, bottom, fy)


func _ranked(field: PackedFloat32Array) -> PackedFloat32Array:
	var order: Array = range(field.size())
	order.sort_custom(func(a: int, b: int) -> bool: return field[a] < field[b])
	var result: PackedFloat32Array = []
	result.resize(field.size())
	for rank: int in order.size():
		result[order[rank]] = float(rank) / order.size()
	return result
