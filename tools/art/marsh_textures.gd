extends RefCounted
## Vẽ ảnh các khối đầm (S1-09, S2-07). Mỗi ảnh 48×96: nửa trên là mặt trên, nửa dưới là mặt bên
## (docs/phong-cach-art.md, mục 5). Số ngẫu nhiên đặt cố định, nên chạy lại cho ra đúng ảnh cũ.

const ArtPalette := preload("res://tools/art/art_palette.gd")
const PixelCanvas := preload("res://tools/art/pixel_canvas.gd")

const TILE := 48
## Tên file ảnh (không đuôi), cũng là tên vật liệu trong MeshLibrary.
const NAMES: PackedStringArray = [
	"dat_01", "bun_01", "mep_nuoc_01", "lau_01", "van_go_01", "da_01", "da_lat_01", "da_bac_01",
	"coc_go_01",
]

var _palette: ArtPalette


func _init(palette: ArtPalette) -> void:
	_palette = palette


## Tên file (không đuôi) → ảnh.
func build_all() -> Dictionary[String, Image]:
	return {
		"dat_01": _join(_moss_top(), _soil_side(11, "reu")),
		"bun_01": _join(_mud_top(), _mud_side()),
		"mep_nuoc_01": _join(_moss_top(), _bank_side()),
		"lau_01": _join(_straw_top(), _soil_side(12, "lau")),
		"van_go_01": _join(_plank_top(), _plank_side()),
		"da_01": _join(_rock_top(), _masonry_side()),
		"da_lat_01": _join(_paving_top(), _soil_side(13, "reu")),
		"da_bac_01": _join(_slab_top(), _slab_side()),
		"coc_go_01": _join(_log_end(), _bark_side()),
	}


func _canvas(seed_value: int, is_top: bool) -> PixelCanvas:
	return PixelCanvas.new(_palette, Vector2i(TILE, TILE), is_top, seed_value)


func _join(top: PixelCanvas, side: PixelCanvas) -> Image:
	var image := Image.create_empty(TILE, TILE * 2, false, Image.FORMAT_RGB8)
	var area := Rect2i(0, 0, TILE, TILE)
	image.blit_rect(top.to_image(), area, Vector2i.ZERO)
	image.blit_rect(side.to_image(), area, Vector2i(0, TILE))
	return image


## Các điểm rải đều, cách nhau xa nhất có thể mà vẫn ngẫu nhiên (lặp liền qua mép ảnh).
func _scatter(canvas: PixelCanvas, count: int) -> Array[Vector2i]:
	var points: Array[Vector2i] = []
	for i: int in count:
		var best := Vector2i.ZERO
		var best_distance: float = -1.0
		for attempt: int in 12:
			var p := Vector2i(
					canvas.rng.randi_range(0, TILE - 1), canvas.rng.randi_range(0, TILE - 1))
			var nearest: float = INF
			for other: Vector2i in points:
				var dx: float = wrapf(p.x - other.x, -TILE * 0.5, TILE * 0.5)
				var dy: float = wrapf(p.y - other.y, -TILE * 0.5, TILE * 0.5)
				nearest = minf(nearest, Vector2(dx, dy).length())
			if nearest > best_distance:
				best_distance = nearest
				best = p
		points.append(best)
	return points


# --- Mặt trên ---


## Nền đất phủ rêu: gần như một màu, vì cỏ dựng bằng mô hình mọc lên trên và mảng lớn trong một ô
## sẽ lộ lưới khi lặp. Bờ nước dùng chung mặt này để nối liền với đất.
func _moss_top() -> PixelCanvas:
	var c := _canvas(101, true)
	c.fill("reu_3")
	var tone: PackedFloat32Array = c.noise(Vector2i(7, 7))
	c.paint(tone, 0.0, 0.13, "reu_2")
	c.paint(tone, 0.88, 1.0, "reu_4")
	c.clean(3, 2)
	for p: Vector2i in _scatter(c, 20):
		_tuft(c, p, "reu_2", "reu_4")
	return c


func _mud_top() -> PixelCanvas:
	var c := _canvas(102, true)
	c.fill("bun_2")
	var height: PackedFloat32Array = c.noise(Vector2i(6, 6))
	c.paint(height, 0.8, 1.0, "bun_3")
	c.paint(height, 0.0, 0.22, "bun_1")
	c.paint(height, 0.0, 0.07, "nuoc_2")
	c.clean(3, 2)
	# Ánh nước ở mép trên của mỗi vũng
	for y: int in TILE:
		for x: int in TILE:
			if c.get_name_at(x, y) == "nuoc_2" and c.get_name_at(x, y - 1) == "bun_1":
				c.put(x, y, "nuoc_3")
	for p: Vector2i in _scatter(c, 5):
		_tuft(c, p, "reu_1", "reu_2")
	return c


## Thảm lau khô: những cọng rơm nằm chồng nhau trên đất.
func _straw_top() -> PixelCanvas:
	var c := _canvas(104, true)
	c.fill("lau_1")
	var tone: PackedFloat32Array = c.noise(Vector2i(7, 7))
	c.paint(tone, 0.0, 0.14, "dat_2")
	c.clean(3, 2)
	for i: int in 110:
		var p := Vector2(c.rng.randf() * TILE, c.rng.randf() * TILE)
		var direction := Vector2.from_angle(c.rng.randf_range(-0.8, 0.8))
		var color_name: String = "lau_2" if i % 4 > 0 else "lau_3"
		for step: int in c.rng.randi_range(4, 9):
			var q: Vector2 = p + direction * step
			c.put(floori(q.x), floori(q.y), color_name)
			if step % 3 == 0 and i % 3 == 0:
				c.put(floori(q.x), floori(q.y) + 1, "dat_2")
	return c


func _plank_top() -> PixelCanvas:
	var c := _canvas(105, true)
	var plank: int = floori(TILE / 4.0)
	for row: int in 4:
		var y0: int = row * plank
		var base: String = ["go_3", "go_4", "go_3", "go_4"][row]
		var dark: String = "go_2" if base == "go_3" else "go_3"
		var light: String = "go_4" if base == "go_3" else "go_5"
		c.rect(0, y0, Vector2i(TILE, plank), base)
		for i: int in 7:
			var x: int = c.rng.randi_range(0, TILE - 1)
			var y: int = y0 + c.rng.randi_range(2, plank - 3)
			c.rect(x, y, Vector2i(c.rng.randi_range(7, 18), 1), dark if i % 3 > 0 else light)
		if row % 2 == 0:
			_knot(c, Vector2i(c.rng.randi_range(0, TILE - 1), y0 + 6), dark)
		c.rect(0, y0, Vector2i(TILE, 1), light)
		c.rect(0, y0 + plank - 1, Vector2i(TILE, 1), "go_1")
		# Chỗ nối hai tấm, kèm đinh
		var seam: int = [9, 33, 21, 45][row]
		c.rect(seam, y0, Vector2i(1, plank), "go_1")
		for side: int in [-3, 3]:
			c.rect(seam + side, y0 + 3, Vector2i(1, 1), "da_2")
			c.rect(seam + side, y0 + plank - 4, Vector2i(1, 1), "da_2")
	var moss: PackedFloat32Array = c.noise(Vector2i(6, 6))
	c.paint(moss, 0.8, 1.0, "reu_2", ["go_1"])
	return c


func _rock_top() -> PixelCanvas:
	var c := _canvas(106, true)
	_stones(c, 3, 3, 0.8, 1.1, "da_1", ["da_2", "da_3", "da_3", "da_4"])
	var moss: PackedFloat32Array = c.noise(Vector2i(6, 6))
	c.paint(moss, 0.86, 1.0, "reu_2")
	c.paint(moss, 0.91, 1.0, "reu_3")
	return c


## Đá lát cũ: phiến to, khe rộng mọc rêu.
func _paving_top() -> PixelCanvas:
	var c := _canvas(107, true)
	_stones(c, 2, 3, 0.55, 2.2, "reu_2", ["da_3", "da_3", "da_3", "da_2"])
	var gap: PackedFloat32Array = c.noise(Vector2i(5, 5))
	c.paint(gap, 0.55, 1.0, "reu_3", ["reu_2"])
	var moss: PackedFloat32Array = c.noise(Vector2i(3, 3))
	c.paint(moss, 0.92, 1.0, "reu_3")
	for p: Vector2i in _scatter(c, 9):
		if c.get_name_at(p.x, p.y).begins_with("reu"):
			_tuft(c, p, "reu_2", "reu_5")
	return c


## Mặt bậc đá đẽo phẳng.
func _slab_top() -> PixelCanvas:
	var c := _canvas(108, true)
	c.fill("da_4")
	var tone: PackedFloat32Array = c.noise(Vector2i(7, 7))
	c.paint(tone, 0.0, 0.16, "da_3")
	c.clean(3, 2)
	for p: Vector2i in _scatter(c, 9):
		c.rect(p.x, p.y, Vector2i(c.rng.randi_range(3, 6), 1), "da_3")
	var moss: PackedFloat32Array = c.noise(Vector2i(5, 5))
	c.paint(moss, 0.93, 1.0, "reu_3")
	return c


## Đầu cọc gỗ: vòng tuổi quanh tâm ảnh.
func _log_end() -> PixelCanvas:
	var c := _canvas(109, true)
	for y: int in TILE:
		for x: int in TILE:
			var r: float = Vector2(x - 23.5, y - 23.5).length() + c.rng.randf_range(-0.6, 0.6)
			c.put(x, y, "go_5" if int(r / 3.0) % 2 == 0 else "go_4")
			if r > 20.0:
				c.put(x, y, "go_2")
	return c


# --- Mặt bên ---


## Vách đất: cỏ hoặc rơm phủ xuống ở mép trên, đá và rễ lẫn trong đất.
func _soil_side(seed_value: int, cover: String) -> PixelCanvas:
	var c := _canvas(seed_value, false)
	c.fill("dat_3")
	var tone: PackedFloat32Array = c.noise(Vector2i(3, 6))
	c.paint(tone, 0.0, 0.4, "dat_2")
	c.paint(tone, 0.88, 1.0, "dat_4")
	c.clean(3, 2)
	for y: int in range(34, TILE):
		for x: int in TILE:
			if c.get_name_at(x, y) == "dat_3" and c.rng.randf() < (y - 33) / 14.0:
				c.put(x, y, "dat_2")
	c.clean(3)
	for p: Vector2i in _scatter(c, 5):
		_pebble(c, Vector2i(p.x, 12 + floori(p.y * 30.0 / TILE)), c.rng.randi_range(2, 3), "da_3", "dat_1")
	for i: int in 3:
		_root(c, Vector2i(c.rng.randi_range(0, TILE - 1), 5), c.rng.randi_range(8, 16))
	_overhang(c, cover)
	return c


func _mud_side() -> PixelCanvas:
	var c := _canvas(21, false)
	c.fill("bun_1")
	var tone: PackedFloat32Array = c.noise(Vector2i(5, 3))
	c.paint(tone, 0.6, 1.0, "bun_2")
	c.clean(3, 2)
	for x: int in TILE:
		var drip: int = 4 + roundi(4.0 * absf(sin(x * TAU / TILE * 3.0)) + c.rng.randf() * 3.0)
		c.rect(x, 0, Vector2i(1, drip), "bun_2")
		c.rect(x, 0, Vector2i(1, 2), "bun_3")
	return c


## Vách bờ sát nước: đất ướt, sẫm dần xuống dưới, rễ cây thò ra.
func _bank_side() -> PixelCanvas:
	var c := _canvas(22, false)
	c.fill("dat_2")
	var tone: PackedFloat32Array = c.noise(Vector2i(4, 5))
	c.paint(tone, 0.72, 1.0, "dat_3")
	c.paint(tone, 0.0, 0.3, "bun_1")
	c.clean(3, 2)
	c.rect(0, 30, Vector2i(TILE, TILE - 30), "bun_2")
	var wet: PackedFloat32Array = c.noise(Vector2i(4, 4))
	for y: int in range(30, TILE):
		for x: int in TILE:
			if wet[y * TILE + x] > 0.6:
				c.put(x, y, "bun_1")
			elif wet[y * TILE + x] < 0.15:
				c.put(x, y, "bun_3")
	for i: int in 5:
		_root(c, Vector2i(c.rng.randi_range(0, TILE - 1), 4), c.rng.randi_range(5, 11))
	_overhang(c, "reu")
	return c


func _plank_side() -> PixelCanvas:
	var c := _canvas(23, false)
	for row: int in 3:
		var y0: int = row * 16
		c.rect(0, y0, Vector2i(TILE, 16), "go_3")
		c.rect(0, y0, Vector2i(TILE, 2), "go_4")
		c.rect(0, y0 + 11, Vector2i(TILE, 4), "go_2")
		c.rect(0, y0 + 15, Vector2i(TILE, 1), "go_1")
		for i: int in 5:
			var x: int = c.rng.randi_range(0, TILE - 1)
			c.rect(x, y0 + c.rng.randi_range(3, 12), Vector2i(c.rng.randi_range(6, 15), 1), "go_2")
		c.rect([14, 38, 26][row], y0, Vector2i(1, 16), "go_1")
	return c


## Tường đá xếp ba hàng so le, rêu rủ từ mép trên.
func _masonry_side() -> PixelCanvas:
	var c := _canvas(24, false)
	c.fill("da_1")
	for row: int in 3:
		var x: int = [3, 12, 0][row]
		for width: int in ([17, 13, 18] if row % 2 == 0 else [14, 19, 15]):
			var base: String = ["da_2", "da_3", "da_3"][c.rng.randi_range(0, 2)]
			_brick(c, Vector2i(x, row * 16), Vector2i(width - 1, 15), base)
			x += width
	var moss: PackedFloat32Array = c.noise(Vector2i(4, 4))
	c.paint(moss, 0.9, 1.0, "reu_2")
	_overhang(c, "reu", 3)
	return c


func _slab_side() -> PixelCanvas:
	var c := _canvas(25, false)
	c.fill("da_3")
	var tone: PackedFloat32Array = c.noise(Vector2i(5, 5))
	c.paint(tone, 0.0, 0.4, "da_2")
	c.clean(3, 2)
	c.rect(0, 0, Vector2i(TILE, 2), "da_4")
	for p: Vector2i in _scatter(c, 8):
		c.rect(p.x, p.y, Vector2i(1, c.rng.randi_range(2, 5)), "da_2")
	var moss: PackedFloat32Array = c.noise(Vector2i(4, 4))
	c.paint(moss, 0.86, 1.0, "reu_2")
	return c


## Vỏ cọc: thớ dọc, vài vết nứt.
func _bark_side() -> PixelCanvas:
	var c := _canvas(26, false)
	c.fill("go_3")
	for x: int in TILE:
		var tone: String = ["go_2", "go_3", "go_3", "go_4"][c.rng.randi_range(0, 3)]
		var y: int = 0
		while y < TILE:
			var length: int = c.rng.randi_range(8, 24)
			c.rect(x, y, Vector2i(1, length), tone)
			y += length + c.rng.randi_range(0, 4)
	c.clean(2)
	for i: int in 4:
		c.rect(c.rng.randi_range(0, TILE - 1), c.rng.randi_range(0, 24),
				Vector2i(1, c.rng.randi_range(10, 20)), "go_1")
	return c


# --- Chi tiết nhỏ ---


func _tuft(c: PixelCanvas, p: Vector2i, dark: String, light: String) -> void:
	c.put(p.x, p.y, dark)
	c.put(p.x + 1, p.y, dark)
	c.put(p.x - 1, p.y - 1, light)
	c.put(p.x, p.y - 1, light)
	c.put(p.x + 2, p.y - 1, light)
	c.put(p.x - 1, p.y - 2, light)
	c.put(p.x + 2, p.y - 2, light)


func _pebble(c: PixelCanvas, p: Vector2i, radius: int, base: String, shadow: String) -> void:
	for y: int in range(-radius, radius + 1):
		for x: int in range(-radius - 1, radius + 2):
			var d: float = Vector2(x / (radius + 0.9), y / (radius + 0.1)).length()
			if d <= 1.0:
				c.put(p.x + x, p.y + y, base)
				if y == radius or (y > 0 and x > radius - 1):
					c.put(p.x + x, p.y + y, "da_2")
				elif y <= -radius + 1 and x < radius:
					c.put(p.x + x, p.y + y, "da_4")
	c.rect(p.x - radius, p.y + radius + 1, Vector2i(radius * 2 + 2, 1), shadow)


func _knot(c: PixelCanvas, p: Vector2i, color_name: String) -> void:
	for q: Vector2i in [Vector2i(-2, 0), Vector2i(2, 0), Vector2i(-1, -1), Vector2i(0, -1),
			Vector2i(1, -1), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0)]:
		c.put(p.x + q.x, p.y + q.y, color_name)


func _root(c: PixelCanvas, start: Vector2i, length: int) -> void:
	var x: float = start.x
	for y: int in length:
		c.put(roundi(x), start.y + y, "dat_4")
		c.put(roundi(x) + 1, start.y + y, "dat_1")
		x += c.rng.randf_range(-0.7, 0.7)


## Lớp phủ rủ xuống mép trên vách: "reu" là cỏ rêu, "lau" là rơm. Dài ngắn không đều, đáy có bóng.
func _overhang(c: PixelCanvas, cover: String, base_length: int = 4) -> void:
	var tones: PackedStringArray = ["reu_4", "reu_3", "reu_2"]
	if cover == "lau":
		tones = ["lau_3", "lau_2", "lau_1"]
	var length: float = base_length
	for x: int in TILE:
		var target: float = base_length + 2.5 * sin(x * TAU / TILE * 2.0 + 1.0)
		length = lerpf(target + c.rng.randf_range(-2.5, 3.0), length, 0.25)
		var pixels: int = maxi(roundi(length), 2)
		for y: int in pixels:
			var tone: String = tones[1]
			if y == 0:
				tone = tones[0]
			elif y >= pixels - 2:
				tone = tones[2]
			c.put(x, y, tone)
		c.put(x, pixels, "dat_1")


## Mặt đá chia mảnh: khe tối rộng gap pixel, mỗi mảnh một sắc độ, sáng ở mép trên – trái.
func _stones(
		c: PixelCanvas, columns: int, rows: int, jitter: float, gap: float, joint: String,
		tones: PackedStringArray
) -> void:
	var shards: Array[Vector4] = c.shards(columns, rows, jitter)
	var speckle: PackedFloat32Array = c.noise(Vector2i(8, 8), 1)
	for y: int in TILE:
		for x: int in TILE:
			var i: int = y * TILE + x
			var shard: Vector4 = shards[i]
			if shard.y < gap:
				c.put(x, y, joint)
				continue
			var base: String = tones[int(shard.x) % tones.size()]
			var level: int = base.right(1).to_int()
			var lit: float = -(shard.z + shard.w)
			if shard.y < gap + 1.4 and lit > 3.0:
				level += 1
			elif shard.y < gap + 1.4 and lit < -3.0:
				level -= 1
			elif speckle[i] > 0.93:
				level -= 1
			c.put(x, y, "da_%d" % clampi(level, 1, 5))


func _brick(c: PixelCanvas, p: Vector2i, size: Vector2i, base: String) -> void:
	var level: int = base.right(1).to_int()
	c.rect(p.x, p.y, size, base)
	c.rect(p.x, p.y, Vector2i(size.x, 1), "da_%d" % (level + 1))
	c.rect(p.x, p.y, Vector2i(1, size.y), "da_%d" % (level + 1))
	c.rect(p.x, p.y + size.y - 2, Vector2i(size.x, 2), "da_%d" % maxi(level - 1, 1))
	c.rect(p.x + size.x - 1, p.y + 1, Vector2i(1, size.y - 1), "da_%d" % maxi(level - 1, 1))
	for i: int in 3:
		c.rect(p.x + c.rng.randi_range(2, size.x - 5), p.y + c.rng.randi_range(3, size.y - 5),
				Vector2i(c.rng.randi_range(1, 3), 1), "da_%d" % maxi(level - 1, 1))
