extends RefCounted
## Khung vẽ cho tranh của cảnh truyện (build_story.gd): chuyển màu bằng chấm xen kẽ theo bảng màu chung, bóng núi,
## hình đa giác, người đứng xa. Mỗi điểm giữ số thứ tự màu, nên ảnh chỉ có đúng màu của bảng.

@warning_ignore_start("integer_division")

const ArtPalette := preload("res://tools/art/art_palette.gd")
## Ma trận chấm 4 × 4, mỗi ô một ngưỡng.
const BAYER: Array[int] = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var width: int
var height: int
var rng := RandomNumberGenerator.new()

var _palette: ArtPalette
var _pixels: PackedInt32Array = []


func _init(palette: ArtPalette, size: Vector2i, seed_value: int) -> void:
	_palette = palette
	width = size.x
	height = size.y
	rng.seed = seed_value
	_pixels.resize(width * height)


func put(x: int, y: int, color_name: String) -> void:
	if x >= 0 and x < width and y >= 0 and y < height:
		_pixels[y * width + x] = _palette.index(color_name)


## Điểm giữa hai màu của ramp, amount 0..1 chạy từ màu đầu tới màu cuối.
func shade(x: int, y: int, ramp: Array[String], amount: float) -> void:
	if x < 0 or x >= width or y < 0 or y >= height:
		return
	var at := clampf(amount, 0.0, 0.9999) * (ramp.size() - 1)
	var step := int(at)
	var limit := (BAYER[(y % 4) * 4 + x % 4] + 0.5) / 16.0
	_pixels[y * width + x] = _palette.index(ramp[step + 1] if at - step > limit else ramp[step])


## Chuyển màu từ trên xuống, giữa hai hàng này.
func gradient(ramp: Array[String], from_y := 0, to_y := -1) -> void:
	var last := height if to_y < 0 else to_y
	for y: int in range(from_y, last):
		for x: int in width:
			shade(x, y, ramp, float(y - from_y) / (last - from_y))


## Quầng sáng: giữa là màu cuối của ramp, ra mép thì nhạt dần vào nền.
func glow(center: Vector2, radius: float, ramp: Array[String], strength := 1.0) -> void:
	for y: int in range(floori(center.y - radius), ceili(center.y + radius)):
		for x: int in range(floori(center.x - radius), ceili(center.x + radius)):
			var far := Vector2(x + 0.5, y + 0.5).distance_to(center) / radius
			if far >= 1.0:
				continue
			var amount := pow(1.0 - far, 1.6) * strength
			var limit := (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0
			var at := amount * ramp.size()
			if at > limit:
				put(x, y, ramp[mini(int(at - limit), ramp.size() - 1)])


## Đường gấp khúc ngẫu nhiên lặp liền: độ cao của bóng núi ở mỗi cột, cao thấp quanh base.
func ridge(base: float, height_range: float, roughness := 0.55, start_step := 128) -> PackedFloat32Array:
	var heights: PackedFloat32Array = []
	heights.resize(width)
	heights.fill(base)
	var step := start_step
	var amount := height_range
	while step >= 4:
		var knots: PackedFloat32Array = []
		for i: int in width / step + 2:
			knots.append(rng.randf_range(-amount, amount))
		for x: int in width:
			var at := float(x) / step
			heights[x] += lerpf(knots[int(at)], knots[int(at) + 1], at - int(at))
		step /= 2
		amount *= roughness
	return heights


## Tô từ đường này xuống tới đáy, nhạt dần theo ramp trong depth điểm.
func land(top: PackedFloat32Array, ramp: Array[String], depth := 60.0) -> void:
	for x: int in width:
		for y: int in range(maxi(roundi(top[x]), 0), height):
			shade(x, y, ramp, (y - top[x]) / depth)


## Tô từ đỉnh ảnh xuống tới đường này.
func ceiling(bottom: PackedFloat32Array, ramp: Array[String], depth := 60.0) -> void:
	for x: int in width:
		for y: int in range(0, mini(roundi(bottom[x]), height)):
			shade(x, y, ramp, (bottom[x] - y) / depth)


func rect(x: int, y: int, w: int, h: int, color_name: String) -> void:
	for dy: int in h:
		for dx: int in w:
			put(x + dx, y + dy, color_name)


func polygon(points: PackedVector2Array, color_name: String) -> void:
	var box := Rect2(points[0], Vector2.ZERO)
	for point: Vector2 in points:
		box = box.expand(point)
	for y: int in range(floori(box.position.y), ceili(box.end.y) + 1):
		for x: int in range(floori(box.position.x), ceili(box.end.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				put(x, y, color_name)


func line(from: Vector2, to: Vector2, color_name: String, thick := 1) -> void:
	var count := maxi(ceili(from.distance_to(to)), 1)
	for i: int in count + 1:
		var at := from.lerp(to, float(i) / count)
		rect(roundi(at.x) - thick / 2, roundi(at.y) - thick / 2, thick, thick, color_name)


func disc(center: Vector2, radius: float, color_name: String) -> void:
	for y: int in range(floori(center.y - radius), ceili(center.y + radius) + 1):
		for x: int in range(floori(center.x - radius), ceili(center.x + radius) + 1):
			if Vector2(x + 0.5, y + 0.5).distance_to(center) <= radius:
				put(x, y, color_name)


## Ngôi sao bốn cánh; size 0 là một chấm.
func star(at: Vector2i, size: int, core: String, arm: String) -> void:
	for i: int in range(1, size + 1):
		for way: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			put(at.x + way.x * i, at.y + way.y * i, arm)
	put(at.x, at.y, core)


func stars(count: int, to_y: int, names: Array[String]) -> void:
	for i: int in count:
		put(rng.randi_range(0, width - 1), rng.randi_range(0, to_y), names[rng.randi() % names.size()])


## Vệt sao rơi: đầu sáng ở at, đuôi kéo về hướng tail.
func comet(at: Vector2, tail: Vector2, ramp: Array[String], thick := 1) -> void:
	var count := ceili(tail.length())
	for i: int in range(count, -1, -1):
		var amount := 1.0 - float(i) / count
		var spot := at + tail * (float(i) / count)
		for side: int in range(-thick / 2, thick / 2 + 1):
			if absi(side) <= thick * 0.5 * amount + 0.01:
				shade(roundi(spot.x) + side, roundi(spot.y), ramp, amount)


func to_image() -> Image:
	var image := Image.create_empty(width, height, false, Image.FORMAT_RGB8)
	for y: int in height:
		for x: int in width:
			image.set_pixel(x, y, _palette.colors[_pixels[y * width + x]])
	return image
