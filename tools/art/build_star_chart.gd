extends SceneTree
## Vẽ hình của màn Tinh Đồ (S8-07) thành PNG trong art/ui/: tám icon thuộc tính 16×16, nền trời sao và đĩa
## tinh bàn. Màu lấy theo tên từ art/palette/main.gpl. Muốn sửa tay thì sửa thẳng file PNG và đừng chạy
## lại script này. Từ thư mục gốc dự án:
##   <godot> --headless --path . --script tools/art/build_star_chart.gd

const ArtPalette := preload("res://tools/art/art_palette.gd")
const PixelCanvas := preload("res://tools/art/pixel_canvas.gd")
const PALETTE_PATH := "res://art/palette/main.gpl"
const FOLDER := "res://art/ui/"
const ICON_SIZE := 16
## Nền phóng 2 lần thành 1920×1080, đĩa phóng 2 lần thành 800×800.
const SKY_SIZE := Vector2i(960, 540)
const DISC_SIZE := 400
## Tám sao nằm trên vòng này của đĩa; phải khớp StarRing.RADIUS (gấp đôi).
const STAR_RADIUS := 135.0
## Ngưỡng của lưới chấm 4×4, để chuyển màu bằng chấm thay vì pha màu ngoài bảng.
const DITHER: Array[int] = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

## Ký hiệu trong hình → tên màu. Dấu chấm là trong suốt; viền tối quanh hình do script tự thêm.
const INKS: Dictionary[String, String] = {
	"W": "vai_4", "w": "vai_3", "v": "vai_2", "u": "vai_1",
	"B": "nuoc_5", "b": "nuoc_4", "n": "nuoc_3", "m": "nuoc_2",
	"S": "da_5", "s": "da_4", "d": "da_3", "k": "da_2",
	"G": "reu_5", "g": "reu_4",
	"F": "nguoi_3", "f": "nguoi_2", "h": "nguoi_1",
	"R": "son_2", "r": "son_1",
	"Y": "den_2", "y": "den_1", "o": "go_4", "O": "go_3",
	"P": "sen_2", "p": "sen_1",
}
## Mỗi icon 14×14, viền thêm một điểm mỗi bên. Tên file là icon_<thuộc tính>.png.
const ICONS: Dictionary[StringName, Array] = {
	# Căn Cốt: khúc xương
	&"can_cot": [
		"..........WW..",
		".........WWWw.",
		".........WWWWW",
		".........WWWWW",
		"........WWWWw.",
		".......WWWw...",
		"......WWWw....",
		".....WWWw.....",
		"....WWWw......",
		".WWWWWw.......",
		"WWWWWw........",
		"WWwWWw........",
		".wWWw.........",
		"..ww..........",
	],
	# Thần Thức: mắt mở, con ngươi sáng
	&"than_thuc": [
		"......bb......",
		"......bb......",
		"..b........b..",
		"...b......b...",
		".....WWWW.....",
		"...WWnnnnWW...",
		"..WWnnmmnnWW..",
		".WWWnmBBmnWWW.",
		".wWWnmBBmnWWw.",
		"..wWnnmmnnWw..",
		"...wwnnnnww...",
		".....wwww.....",
		"..............",
		"..............",
	],
	# Nại Lực: núi đá
	&"nai_luc": [
		"..............",
		"......S.......",
		".....SSs......",
		".....SSsd.....",
		"....SSssd.....",
		"....Sssddd....",
		"...SSssddd.S..",
		"...Ssssdddsdd.",
		"..SSsssddkddd.",
		"..Ssssdddkddkk",
		".SSsssddkkddkk",
		".GGgsGgddkgGgk",
		"GGGGGGGGgGGGGg",
		"gggggggggggggg",
	],
	# Lực Đạo: nắm đấm
	&"luc_dao": [
		"..............",
		"...FF.FF.FF...",
		"..FFfFFfFFfF..",
		"..FffFffFffFf.",
		"..FffFffFffFf.",
		"..FffFffFffFf.",
		"..hfhhfhhfhFf.",
		".FFFFFFFfhfff.",
		".FfffffffhffF.",
		"..hhhhhhffffh.",
		"...fffffffhh..",
		"....rRRRRRr...",
		"....rRRRRRr...",
		"....rrrrrrr...",
	],
	# Thân Pháp: lông vũ
	&"than_phap": [
		"...........BBB",
		".........BBBBb",
		".......BBBBWb.",
		"......BBBBWbb.",
		".....BBBBWbb..",
		"....BBBBWbbb..",
		"....BBBWbbb...",
		"...BBBWbbbb...",
		"...BBWbbbb....",
		"...BWbbbn.....",
		"...Wbbnn......",
		"..W...........",
		".W............",
		"W.............",
	],
	# Ngộ Tính: sách mở
	&"ngo_tinh": [
		"..............",
		"..............",
		"..WWWW..WWWW..",
		".WWWWWWWWWWWW.",
		".WuuuWwwWuuuW.",
		".WWWWWwwWWWWW.",
		".WuuuWwwWuuuW.",
		".WWWWWwwWWWWW.",
		".WuuWWwwWuuWW.",
		".WWWWWwwWWWWW.",
		"nwwwwWwwWwwwwn",
		"nnnnnwwwwnnnnn",
		".mmmmmnnmmmmm.",
		"..............",
	],
	# Tín Niệm: hoa sen
	&"tin_niem": [
		"..............",
		"......PP......",
		".....PPPP.....",
		".....PPPp.....",
		"..P.PPPPpp.P..",
		".PPpPPPPpppPP.",
		".PPPpPPPppPPp.",
		"PpPPPpPPpPPpPp",
		"PPpPPPppPPPppp",
		".PPpPPPPPPppp.",
		"..PPppPPpppp..",
		"....pppppp....",
		"...ggGGGGgg...",
		".....gggg.....",
	],
	# Cơ Duyên: đồng tiền xâu dây đỏ
	&"co_duyen": [
		".....yyyy.....",
		"...yYYYYYYy...",
		"..yYYyyyyYYo..",
		".yYYyyyyyyyoo.",
		".YYyyyyyyyyyo.",
		"yYyyy....yyyoo",
		"yYyyy....yyyoo",
		"yYyyy....yyyoo",
		"yYyyy....yyyoo",
		".YyyyyyyyyyyO.",
		".yyyyyyyyyyoO.",
		"..oyyyyyyooO..",
		"...ooyyooOO...",
		".....OOOO.....",
	],
}

var _palette := ArtPalette.new()


func _initialize() -> void:
	if not _palette.load_gpl(PALETTE_PATH):
		push_error("Không đọc được bảng màu %s" % PALETTE_PATH)
		quit(1)
		return
	for attribute: StringName in ICONS:
		_save(_draw_icon(ICONS[attribute]), "icon_%s.png" % attribute)
	_save(_draw_sky(), "nen_tinh_do.png")
	_save(_draw_disc(), "tinh_ban.png")
	print("Đã vẽ %d ảnh vào %s" % [ICONS.size() + 2, FOLDER])
	quit()


func _draw_icon(rows: Array) -> Image:
	var image := _blank(Vector2i(ICON_SIZE, ICON_SIZE))
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in row.length():
			if row[x] != ".":
				image.set_pixel(x + 1, y + 1, _palette.color(INKS[row[x]]))
	var shape := image.duplicate() as Image
	for y: int in ICON_SIZE:
		for x: int in ICON_SIZE:
			if shape.get_pixel(x, y).a == 0.0 and _touches(shape, x, y):
				image.set_pixel(x, y, _palette.color("toc_1"))
	return image


## Có điểm nào kề bên (trên, dưới, trái, phải) đã tô không.
func _touches(shape: Image, x: int, y: int) -> bool:
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var near := Vector2i(x, y) + step
		if near.x < 0 or near.y < 0 or near.x >= shape.get_width() or near.y >= shape.get_height():
			continue
		if shape.get_pixelv(near).a > 0.0:
			return true
	return false


## Trời đêm: xanh đen, sáng dần xuống dưới, một dải ngân hà vắt chéo và sao lác đác.
func _draw_sky() -> Image:
	const BANDS: Array[String] = ["toc_1", "bun_1", "nuoc_1", "nuoc_2"]
	var canvas := PixelCanvas.new(_palette, SKY_SIZE, false, 81)
	var haze := canvas.noise(Vector2i(6, 4), 4)
	for y: int in SKY_SIZE.y:
		for x: int in SKY_SIZE.x:
			# Khoảng cách tới đường chéo của dải ngân hà, tính theo chiều cao ảnh
			var off := absf(y - lerpf(470.0, 60.0, float(x) / SKY_SIZE.x)) / SKY_SIZE.y
			var glow := maxf(1.0 - off / 0.28, 0.0)
			var light := 0.55 + 0.45 * y / SKY_SIZE.y
			light += glow * (0.35 + 1.05 * haze[y * SKY_SIZE.x + x]) + (haze[y * SKY_SIZE.x + x] - 0.5) * 0.5
			var step := light + (DITHER[(y % 4) * 4 + x % 4] + 0.5) / 16.0 - 0.5
			canvas.put(x, y, BANDS[clampi(floori(step), 0, BANDS.size() - 1)])
	for i: int in 420:
		var at := Vector2i(canvas.rng.randi_range(2, SKY_SIZE.x - 3), canvas.rng.randi_range(2, SKY_SIZE.y - 3))
		var bright := canvas.rng.randf()
		canvas.put(at.x, at.y, "nuoc_3" if bright < 0.6 else ("nuoc_4" if bright < 0.9 else "nuoc_5"))
		if bright > 0.965:
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				canvas.put(at.x + step.x, at.y + step.y, "nuoc_3")
	return canvas.to_image()


## Đĩa tinh bàn, nền trong suốt: ba vòng tròn, vạch chia độ, nan nối tám sao vào tâm.
func _draw_disc() -> Image:
	var image := _blank(Vector2i(DISC_SIZE, DISC_SIZE))
	var center := Vector2.ONE * (DISC_SIZE * 0.5)
	for i: int in 8:
		var way := Vector2.UP.rotated(TAU * i / 8.0)
		# Nan đứt đoạn cho nhẹ, chừa chỗ cho hình sao ở đầu
		for step: int in range(44, int(STAR_RADIUS) - 26):
			if step % 6 < 3:
				_dot(image, center + way * step, "nuoc_2")
		var next := Vector2.UP.rotated(TAU * (i + 1) / 8.0)
		for step: int in range(0, 104):
			var along := (way * STAR_RADIUS).lerp(next * STAR_RADIUS, step / 103.0)
			if step > 25 and step < 78 and step % 8 < 5:
				_dot(image, center + along, "nuoc_3")
	_ring(image, center, STAR_RADIUS, "nuoc_1")
	_ring(image, center, 38.0, "go_4")
	_ring(image, center, 41.0, "go_2")
	_ring(image, center, 190.0, "go_4")
	_ring(image, center, 186.0, "go_2")
	# 72 vạch chia; vạch ở mỗi phần tám dài gấp đôi
	for i: int in 72:
		var way := Vector2.UP.rotated(TAU * i / 72.0)
		for step: int in (10 if i % 9 == 0 else 5):
			_dot(image, center + way * (184.0 - step), "go_4" if i % 9 == 0 else "go_2")
	# Ngôi sao bốn cánh ở tâm
	for reach: int in 26:
		var half := floori((26 - reach) / 7.0)
		for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			for side: int in range(-half, half + 1):
				_dot(image, center + way * reach + way.orthogonal() * side, "den_2" if absi(side) < half else "den_1")
	return image


func _ring(image: Image, center: Vector2, radius: float, color_name: String) -> void:
	var steps := ceili(TAU * radius * 1.5)
	for i: int in steps:
		_dot(image, center + Vector2.from_angle(TAU * i / steps) * radius, color_name)


func _dot(image: Image, at: Vector2, color_name: String) -> void:
	image.set_pixelv(Vector2i(at.floor()), _palette.color(color_name))


func _blank(size: Vector2i) -> Image:
	return Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)


func _save(image: Image, file_name: String) -> void:
	if image.save_png(FOLDER + file_name) != OK:
		push_error("Không ghi được %s" % (FOLDER + file_name))
