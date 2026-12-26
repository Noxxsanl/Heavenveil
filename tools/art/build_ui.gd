extends SceneTree
## Vẽ khung giấy cuộn, nút phiếu giấy, khung chú thích, con trượt của giao diện (S7-07) thành PNG trong
## art/ui/, dùng trong ui/theme/scroll_theme.tres. Màu lấy theo tên từ art/palette/main.gpl. Muốn sửa tay
## thì sửa thẳng file PNG và đừng chạy lại script này. Từ thư mục gốc dự án:
##   <godot> --headless --path . --script tools/art/build_ui.gd

const ArtPalette := preload("res://tools/art/art_palette.gd")
const PixelCanvas := preload("res://tools/art/pixel_canvas.gd")
const PALETTE_PATH := "res://art/palette/main.gpl"
const FOLDER := "res://art/ui/"
## Mỗi điểm vẽ thành ô vuông chừng này điểm ảnh ở 1080p, cho cùng cỡ hạt với chữ 24 px.
const SCALE := 2

## Khung cuộn, tính bằng điểm vẽ: phần giữa lặp lại, và phần rìa mỗi bên giữ nguyên khi kéo giãn. Đổi rìa
## thì đổi texture_margin trong scroll_theme.tres (gấp SCALE lần).
const PANEL_TILE := 64
const PANEL_SIDE := 18
const PANEL_END := 20
## Trục gỗ dày chừng này, dải lụa rộng chừng này; trục thò ra ngoài lụa hai bên.
const ROLLER_HEIGHT := 9
const SILK_LEFT := 6
const SILK_WIDTH := 6
## Phần mặt giấy có vân sợi.
const FIBER := 0.07

var _palette := ArtPalette.new()


func _initialize() -> void:
	if not _palette.load_gpl(PALETTE_PATH):
		push_error("Không đọc được bảng màu %s" % PALETTE_PATH)
		quit(1)
		return
	_save(_draw_panel(), "khung_cuon.png")
	_save(_draw_slip("vai_3", "toc_2", "vai_2"), "nut_giay.png")
	_save(_draw_slip("toc_2", "toc_1", "go_4"), "nut_giay_re.png")
	_save(_draw_slip("son_1", "toc_1", "den_1"), "nut_giay_chon.png")
	_save(_draw_slip("toc_1", "toc_1", "son_2"), "nut_giay_nhan.png")
	_save(_draw_slip("vai_4", "vai_2", "vai_4"), "nut_giay_tat.png")
	_save(_draw_slip("toc_1", "toc_1", "go_4"), "khung_chu_thich.png")
	_save(_draw_bead("nuoc_2", "nuoc_3", "nuoc_5"), "con_truot.png")
	_save(_draw_bead("son_1", "son_2", "den_2"), "con_truot_chon.png")
	print("Đã vẽ 9 ảnh vào %s" % FOLDER)
	quit()


## Bức trướng treo: trục gỗ trên dưới, nẹp lụa, mặt giấy có đường viền mực.
func _draw_panel() -> Image:
	var width := PANEL_TILE + PANEL_SIDE * 2
	var height := PANEL_TILE + PANEL_END * 2
	var image := Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	var paper := _paper_tile()
	var right := width - 1 - SILK_LEFT
	for y: int in range(ROLLER_HEIGHT - 1, height - ROLLER_HEIGHT + 1):
		for x: int in range(SILK_LEFT, right + 1):
			# Khoảng cách tới mép gần nhất của dải lụa
			var edge := mini(mini(x - SILK_LEFT, right - x), mini(y - ROLLER_HEIGHT, height - 1 - ROLLER_HEIGHT - y))
			var color := paper.get_pixel(posmod(x - PANEL_SIDE, PANEL_TILE), posmod(y - PANEL_END, PANEL_TILE))
			if x == SILK_LEFT or x == right:
				color = _palette.color("toc_1")
			elif edge < SILK_WIDTH - 1:
				color = _palette.color("nuoc_1" if (x + y) % 8 == 0 or posmod(x - y, 8) == 0 else "nuoc_2")
			elif edge == SILK_WIDTH - 1:
				color = _palette.color("go_4")
			elif edge == SILK_WIDTH:
				color = _palette.color("vai_3")
			image.set_pixel(x, y, color)
	# Bóng của trục trên đổ xuống lụa
	for x: int in range(SILK_LEFT + 1, right):
		image.set_pixel(x, ROLLER_HEIGHT, _palette.color("nuoc_1"))
	_draw_ink_frame(image)
	_draw_roller(image, 0)
	_draw_roller(image, height - ROLLER_HEIGHT)
	return image


## Mặt giấy lặp liền: thớ giấy nằm ngang, nhạt để không vướng chữ.
func _paper_tile() -> Image:
	var canvas := PixelCanvas.new(_palette, Vector2i(PANEL_TILE, PANEL_TILE), true, 7)
	canvas.fill("vai_4")
	canvas.paint(canvas.noise(Vector2i(4, 16)), 1.0 - FIBER, 1.1, "lau_4")
	return canvas.to_image()


## Đường viền mực, bốn góc lõm vào như khung thư họa.
func _draw_ink_frame(image: Image) -> void:
	var ink := _palette.color("toc_2")
	var left := SILK_LEFT + SILK_WIDTH + 2
	var top := ROLLER_HEIGHT + SILK_WIDTH + 1
	var right := image.get_width() - 1 - left
	var bottom := image.get_height() - 1 - top
	const NOTCH := 3
	for x: int in range(left + NOTCH, right - NOTCH + 1):
		image.set_pixel(x, top, ink)
		image.set_pixel(x, bottom, ink)
	for y: int in range(top + NOTCH, bottom - NOTCH + 1):
		image.set_pixel(left, y, ink)
		image.set_pixel(right, y, ink)
	for step: int in NOTCH + 1:
		for corner: Vector2i in [Vector2i(left, top), Vector2i(right, top), Vector2i(left, bottom), Vector2i(right, bottom)]:
			var inward := Vector2i(1 if corner.x == left else -1, 1 if corner.y == top else -1)
			image.set_pixel(corner.x + inward.x * NOTCH, corner.y + inward.y * step, ink)
			image.set_pixel(corner.x + inward.x * step, corner.y + inward.y * NOTCH, ink)
	for corner: Vector2i in [Vector2i(left + 1, top + 1), Vector2i(right - 1, top + 1), Vector2i(left + 1, bottom - 1), Vector2i(right - 1, bottom - 1)]:
		image.set_pixelv(corner, _palette.color("son_1"))


## Trục gỗ tròn nằm ngang, hai đầu bịt sơn đỏ.
func _draw_roller(image: Image, top: int) -> void:
	const WOOD: Array[String] = ["go_1", "go_3", "go_5", "go_4", "go_4", "go_3", "go_2", "go_1"]
	const CAP: Array[String] = ["toc_1", "son_1", "son_2", "son_2", "son_1", "son_1", "son_1", "son_1", "toc_1"]
	const CAP_WIDTH := 5
	var width := image.get_width()
	for y: int in WOOD.size():
		for x: int in range(CAP_WIDTH, width - CAP_WIDTH):
			image.set_pixel(x, top + y, _palette.color(WOOD[y]))
	for y: int in CAP.size():
		for x: int in CAP_WIDTH:
			# Bo tròn góc ngoài, và viền tối hai mép
			if x == 0 and (y == 0 or y == CAP.size() - 1):
				continue
			var color := _palette.color("toc_1" if x == 0 or x == CAP_WIDTH - 1 else CAP[y])
			image.set_pixel(x, top + y, color)
			image.set_pixel(width - 1 - x, top + y, color)


## Mảnh giấy cắt góc: nền, viền ngoài, đường chỉ bên trong.
func _draw_slip(fill: String, border: String, line: String) -> Image:
	const SIZE := Vector2i(24, 20)
	var image := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			var dx := mini(x, SIZE.x - 1 - x)
			var dy := mini(y, SIZE.y - 1 - y)
			if dx + dy < 2:
				continue
			var edge := mini(dx, dy)
			var color := fill
			if edge == 0 or dx + dy == 2:
				color = border
			elif edge == 2 and dx + dy >= 5:
				color = line
			image.set_pixel(x, y, _palette.color(color))
	return image


## Hạt ngọc của thanh trượt.
func _draw_bead(dark: String, body: String, light: String) -> Image:
	const SIZE := Vector2i(8, 14)
	var image := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			var dx := mini(x, SIZE.x - 1 - x)
			var dy := mini(y, SIZE.y - 1 - y)
			if dx + dy < 2:
				continue
			var color := body
			if dx == 0 or dy == 0 or dx + dy == 2:
				color = "toc_1"
			elif x >= SIZE.x - 3 or y >= SIZE.y - 4:
				color = dark
			elif x == 2 and y >= 3 and y <= 6:
				color = light
			image.set_pixel(x, y, _palette.color(color))
	return image


func _save(image: Image, file_name: String) -> void:
	image.resize(image.get_width() * SCALE, image.get_height() * SCALE, Image.INTERPOLATE_NEAREST)
	if image.save_png(FOLDER + file_name) != OK:
		push_error("Không ghi được %s" % (FOLDER + file_name))
