extends SceneTree
## Vẽ chân dung tạm 48×48 cho khung thoại (S11-09) thành PNG trong art/portraits/, bằng màu của
## art/palette/main.gpl. Hiện ×4 trong khung thoại. Có tranh thật thì chép đè file PNG cùng tên và đừng chạy
## lại script này. Từ thư mục gốc dự án:
##   <godot> --headless --path . --script tools/art/build_portraits.gd

const ArtPalette := preload("res://tools/art/art_palette.gd")
const PALETTE_PATH := "res://art/palette/main.gpl"
const FOLDER := "res://art/portraits/"
const SIZE := 48

var _palette := ArtPalette.new()
var _image: Image
# Điểm thuộc về nhân vật, để viền tối quanh hình mà không viền nền
var _figure: Dictionary[Vector2i, bool] = {}


func _initialize() -> void:
	if not _palette.load_gpl(PALETTE_PATH):
		quit(1)
		return
	var portraits: Dictionary[String, Callable] = {
		"lao_ngu": _draw_lao_ngu, "dan_chai": _draw_dan_chai, "thiet_ty": _draw_thiet_ty,
		"hon_co_gai": _draw_hon_co_gai, "dang_nhi": _draw_dang_nhi, "lao_tu": _draw_lao_tu,
	}
	for id: String in portraits:
		_image = Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
		_figure.clear()
		portraits[id].call()
		_outline()
		var error := _image.save_png("%schan_dung_%s.png" % [FOLDER, id])
		if error != OK:
			push_error("Không ghi được chan_dung_%s.png: %s" % [id, error_string(error)])
	print("Đã vẽ %d chân dung vào %s" % [portraits.size(), FOLDER])
	quit()


## Ông lão chài: nón lá rộng vành, râu tóc bạc, áo tơi nâu.
func _draw_lao_ngu() -> void:
	_backdrop("nuoc_2", "nuoc_1")
	_shoulders("go_3", "go_2", 38)
	# Áo tơi kết lá: các vệt dọc
	for i: int in 9:
		_line(Vector2(7 + i * 4, 41 + (i % 2)), Vector2(5 + i * 4, 47), "lau_1" if i % 2 == 0 else "go_4")
	_face(Vector2(24, 25), Vector2(9, 10), "nguoi_2", "nguoi_1", "nguoi_3")
	_eyes(Vector2(24, 25), 4, "toc_1", "da_4")
	# Nếp nhăn
	_line(Vector2(17, 28), Vector2(18, 30), "nguoi_1")
	_line(Vector2(30, 28), Vector2(29, 30), "nguoi_1")
	_nose(Vector2(24, 28), "nguoi_1")
	# Tóc mai, ria và râu dài
	_rect(Rect2i(14, 22, 2, 8), "da_4")
	_rect(Rect2i(32, 22, 2, 8), "da_4")
	_polygon([Vector2(18, 31), Vector2(30, 31), Vector2(29, 38), Vector2(25, 45), Vector2(23, 45),
		Vector2(19, 38)], "da_5")
	_polygon([Vector2(26, 32), Vector2(30, 31), Vector2(29, 38), Vector2(25, 45)], "da_4")
	_line(Vector2(21, 35), Vector2(23, 42), "da_4")
	_line(Vector2(21, 32), Vector2(26, 32), "son_1")
	_line(Vector2(16, 33), Vector2(21, 30), "da_5")
	_line(Vector2(32, 33), Vector2(27, 30), "da_5")
	# Nón
	_polygon([Vector2(24, 4), Vector2(43, 19), Vector2(38, 22), Vector2(10, 22), Vector2(5, 19)], "lau_3")
	_polygon([Vector2(25, 4), Vector2(43, 19), Vector2(38, 22), Vector2(28, 22)], "lau_2")
	for i: int in 4:
		_line(Vector2(24, 5), Vector2(10 + i * 9, 21), "lau_2" if i < 2 else "lau_1")
	_line(Vector2(8, 21), Vector2(40, 21), "lau_1")
	_line(Vector2(16, 13), Vector2(32, 13), "lau_1")


## Người dân chài: khăn vấn chàm, mặt sạm nắng, áo vải bạc màu.
func _draw_dan_chai() -> void:
	_backdrop("reu_3", "reu_2")
	_shoulders("nuoc_3", "nuoc_2", 37)
	_collar("vai_3", "vai_2", "nguoi_1")
	_face(Vector2(24, 24), Vector2(9, 11), "nguoi_2", "nguoi_1", "nguoi_3")
	_ears(24, "nguoi_2", "nguoi_1")
	_eyes(Vector2(24, 24), 4, "toc_1", "toc_1")
	# Mày nhíu lại vì lo
	_line(Vector2(18, 21), Vector2(21, 20), "toc_1")
	_line(Vector2(30, 21), Vector2(27, 20), "toc_1")
	_nose(Vector2(24, 28), "nguoi_1")
	_line(Vector2(22, 32), Vector2(26, 32), "son_1")
	# Râu lún phún
	for x: int in range(19, 30, 2):
		_put(x, 34, "nguoi_1")
	# Khăn vấn hai lớp, đuôi khăn thò ra bên phải
	_ellipse(Vector2(24, 14), Vector2(11, 6), "nuoc_2")
	_ellipse(Vector2(24, 12), Vector2(10, 5), "nuoc_3")
	_line(Vector2(15, 14), Vector2(32, 9), "nuoc_1")
	_line(Vector2(14, 17), Vector2(34, 13), "nuoc_1")
	_polygon([Vector2(33, 13), Vector2(40, 16), Vector2(38, 21), Vector2(33, 17)], "nuoc_3")


## Thợ rèn vạm vỡ: hàm vuông, râu quai nón, tay sắt giơ lên trước ngực.
func _draw_thiet_ty() -> void:
	_backdrop("dat_2", "dat_1")
	# Ánh lò hắt từ dưới bên trái
	_ellipse(Vector2(4, 46), Vector2(16, 14), "son_1", false)
	_ellipse(Vector2(3, 47), Vector2(9, 8), "den_1", false)
	_polygon([Vector2(0, 47), Vector2(3, 38), Vector2(16, 33), Vector2(32, 33), Vector2(45, 38), Vector2(47, 47)],
		"nguoi_2")
	_polygon([Vector2(32, 33), Vector2(45, 38), Vector2(47, 47), Vector2(36, 47)], "nguoi_1")
	# Tạp dề da
	_polygon([Vector2(14, 47), Vector2(16, 38), Vector2(32, 38), Vector2(34, 47)], "go_3")
	_line(Vector2(16, 38), Vector2(13, 33), "go_2")
	_line(Vector2(32, 38), Vector2(35, 33), "go_2")
	_rect(Rect2i(19, 30, 10, 6), "nguoi_1")
	_polygon([Vector2(14, 13), Vector2(34, 13), Vector2(35, 27), Vector2(30, 34), Vector2(18, 34), Vector2(13, 27)],
		"nguoi_2")
	_polygon([Vector2(30, 13), Vector2(34, 13), Vector2(35, 27), Vector2(30, 34)], "nguoi_1")
	_line(Vector2(17, 16), Vector2(24, 16), "nguoi_3")
	# Tóc cắt ngắn, râu quai nón
	_polygon([Vector2(13, 17), Vector2(14, 10), Vector2(20, 7), Vector2(29, 7), Vector2(34, 10), Vector2(35, 17),
		Vector2(32, 13), Vector2(16, 13)], "toc_1")
	_polygon([Vector2(13, 24), Vector2(16, 28), Vector2(21, 29), Vector2(27, 29), Vector2(32, 28), Vector2(35, 24),
		Vector2(34, 31), Vector2(28, 37), Vector2(20, 37), Vector2(14, 31)], "toc_1")
	_line(Vector2(16, 31), Vector2(20, 35), "toc_2")
	_line(Vector2(21, 31), Vector2(27, 31), "son_1")
	_eyes(Vector2(24, 21), 4, "toc_1", "toc_1")
	_line(Vector2(17, 18), Vector2(22, 19), "toc_1")
	_line(Vector2(31, 18), Vector2(26, 19), "toc_1")
	_nose(Vector2(24, 26), "nguoi_1")
	# Vết sẹo qua má
	_line(Vector2(29, 22), Vector2(31, 27), "nguoi_3")
	# Tay sắt nắm lại
	_polygon([Vector2(31, 47), Vector2(33, 38), Vector2(43, 38), Vector2(46, 47)], "da_3")
	_rect(Rect2i(32, 31, 12, 9), "da_4")
	_rect(Rect2i(40, 31, 4, 9), "da_3")
	for i: int in 3:
		_line(Vector2(35 + i * 3, 31), Vector2(35 + i * 3, 35), "da_2")
	_line(Vector2(32, 36), Vector2(43, 36), "da_2")
	_line(Vector2(33, 32), Vector2(38, 32), "da_5")
	_line(Vector2(33, 43), Vector2(44, 43), "da_2")


## Hồn cô gái chết đuối: tóc dài ướt phủ vai, da xanh nhợt, mắt khép hờ.
func _draw_hon_co_gai() -> void:
	_backdrop("nuoc_1", "toc_1")
	_ellipse(Vector2(24, 24), Vector2(21, 21), "nuoc_2", false)
	# Tóc phía sau
	_polygon([Vector2(12, 14), Vector2(17, 7), Vector2(31, 7), Vector2(36, 14), Vector2(40, 47), Vector2(8, 47)],
		"toc_1")
	_shoulders("nuoc_5", "nuoc_4", 39)
	_collar("vai_4", "nuoc_4", "nuoc_4")
	_face(Vector2(24, 23), Vector2(8, 11), "nuoc_5", "nuoc_4", "vai_4")
	# Mắt khép, vệt nước dưới mắt
	for side: int in [-1, 1]:
		_line(Vector2(24 + side * 6, 23), Vector2(24 + side * 3, 24), "toc_1")
		_put(24 + side * 4, 22, "nuoc_3")
		_line(Vector2(24 + side * 5, 25), Vector2(24 + side * 5, 28), "nuoc_3")
	_nose(Vector2(24, 27), "nuoc_4")
	_line(Vector2(23, 31), Vector2(25, 31), "sen_1")
	# Mái rẽ giữa, hai dải tóc trước vai
	_polygon([Vector2(24, 9), Vector2(24, 13), Vector2(17, 18), Vector2(14, 28), Vector2(13, 47), Vector2(8, 47),
		Vector2(11, 16), Vector2(17, 8)], "toc_1")
	_polygon([Vector2(24, 9), Vector2(24, 13), Vector2(31, 18), Vector2(34, 28), Vector2(35, 47), Vector2(40, 47),
		Vector2(37, 16), Vector2(31, 8)], "toc_1")
	_line(Vector2(15, 14), Vector2(11, 34), "toc_2")
	_line(Vector2(33, 14), Vector2(37, 34), "toc_2")
	# Bông sen cài tóc
	_ellipse(Vector2(33, 13), Vector2(3, 2), "sen_2")
	_put(33, 13, "sen_1")
	_put(31, 12, "sen_1")
	# Đốm hồn quanh người
	for spot: Vector2i in [Vector2i(5, 12), Vector2i(42, 9), Vector2i(3, 30), Vector2i(44, 26), Vector2i(8, 4)]:
		_image.set_pixelv(spot, _palette.color("nuoc_4"))


## Người cầm đèn: nữ trẻ, tóc búi cao cài trâm, áo choàng tối, mặt được ngọn đèn lồng hắt sáng từ bên dưới.
func _draw_dang_nhi() -> void:
	_backdrop("nuoc_2", "nuoc_1")
	# Quầng đèn bên phải, mờ dần bằng chấm xen kẽ
	for y: int in SIZE:
		for x: int in SIZE:
			var far := Vector2(x, y).distance_to(Vector2(40, 38))
			if far < 9.0 or (far < 15.0 and (x + y) % 2 == 0):
				_put(x, y, "son_1" if far > 9.0 else "son_2", false)
	# Tóc sau lưng và búi
	_polygon([Vector2(13, 16), Vector2(17, 8), Vector2(31, 8), Vector2(35, 16), Vector2(36, 38), Vector2(12, 38)], "toc_1")
	_ellipse(Vector2(24, 6), Vector2(6, 4), "toc_1")
	_line(Vector2(21, 4), Vector2(26, 4), "toc_2")
	_shoulders("vai_2", "vai_1", 38)
	# Áo choàng có mũ buông sau vai
	_polygon([Vector2(4, 47), Vector2(8, 40), Vector2(17, 36), Vector2(19, 47)], "da_1")
	_polygon([Vector2(44, 47), Vector2(40, 40), Vector2(31, 36), Vector2(30, 47)], "da_1")
	_line(Vector2(17, 36), Vector2(19, 46), "da_2")
	_line(Vector2(31, 36), Vector2(30, 46), "den_1")
	_collar("vai_4", "vai_2", "nguoi_2")
	_face(Vector2(24, 23), Vector2(8, 11), "nguoi_3", "nguoi_2", "vai_4")
	# Nửa mặt phía đèn ấm lên
	_line(Vector2(29, 29), Vector2(31, 26), "den_2")
	_line(Vector2(27, 32), Vector2(30, 29), "den_2")
	# Mắt dài, mi dưới, nhìn xuống người đối diện
	for side: int in [-1, 1]:
		_line(Vector2(24 + side * 6, 22), Vector2(24 + side * 2, 23), "toc_1")
		_put(24 + side * 4, 23, "nuoc_2")
		_put(24 + side * 4, 24, "toc_1")
		_line(Vector2(24 + side * 6, 18), Vector2(24 + side * 3, 18), "toc_2")
	_nose(Vector2(24, 27), "nguoi_2")
	_line(Vector2(22, 31), Vector2(26, 31), "son_1")
	# Mái lệch, một lọn trước vai
	_polygon([Vector2(27, 9), Vector2(20, 15), Vector2(16, 21), Vector2(14, 30), Vector2(12, 30), Vector2(13, 14), Vector2(18, 8)], "toc_1")
	_polygon([Vector2(27, 9), Vector2(31, 14), Vector2(33, 21), Vector2(34, 31), Vector2(36, 31), Vector2(35, 14), Vector2(31, 8)], "toc_1")
	_line(Vector2(17, 11), Vector2(14, 20), "toc_2")
	_line(Vector2(13, 30), Vector2(14, 44), "toc_1")
	_line(Vector2(14, 30), Vector2(15, 43), "toc_1")
	# Trâm hình sao có tua
	_line(Vector2(17, 3), Vector2(31, 8), "den_1")
	_put(32, 8, "den_2")
	_line(Vector2(32, 9), Vector2(32, 13), "den_1")
	_put(32, 14, "nuoc_4")
	# Chấm sao giữa trán
	_put(24, 15, "den_2")
	# Đèn lồng giơ ngang vai
	_line(Vector2(40, 26), Vector2(40, 31), "go_2")
	_rect(Rect2i(37, 31, 7, 1), "go_1")
	_rect(Rect2i(36, 32, 9, 10), "den_1")
	_rect(Rect2i(38, 33, 5, 8), "den_2")
	_line(Vector2(38, 32), Vector2(38, 41), "son_2")
	_line(Vector2(42, 32), Vector2(42, 41), "son_2")
	_rect(Rect2i(37, 42, 7, 1), "go_1")
	_line(Vector2(40, 43), Vector2(40, 46), "son_1")


## Ông lão tử tù: gầy, tóc bạc bù xù, gông gỗ quanh cổ, mắt còn tinh.
func _draw_lao_tu() -> void:
	_backdrop("toc_2", "toc_1")
	_polygon([Vector2(11, 15), Vector2(16, 6), Vector2(32, 6), Vector2(37, 15), Vector2(39, 31), Vector2(9, 31)], "da_3")
	_shoulders("vai_1", "bun_3", 41)
	_face(Vector2(24, 23), Vector2(8, 11), "nguoi_2", "nguoi_1", "nguoi_3")
	_eyes(Vector2(24, 23), 4, "toc_1", "da_5")
	# Má hóp, nếp nhăn
	_line(Vector2(17, 27), Vector2(19, 31), "nguoi_1")
	_line(Vector2(31, 27), Vector2(29, 31), "nguoi_1")
	_line(Vector2(20, 16), Vector2(27, 16), "nguoi_1")
	_nose(Vector2(24, 27), "nguoi_1")
	# Râu thưa, miệng cười lệch
	_polygon([Vector2(19, 32), Vector2(29, 32), Vector2(27, 38), Vector2(24, 42), Vector2(21, 38)], "da_4")
	_line(Vector2(22, 34), Vector2(24, 41), "da_5")
	_line(Vector2(21, 31), Vector2(27, 30), "son_1")
	# Tóc rối xõa hai bên
	_polygon([Vector2(24, 8), Vector2(18, 13), Vector2(15, 20), Vector2(14, 32), Vector2(9, 34), Vector2(10, 14), Vector2(16, 6)], "da_4")
	_polygon([Vector2(24, 8), Vector2(30, 13), Vector2(33, 20), Vector2(34, 32), Vector2(39, 34), Vector2(38, 14), Vector2(32, 6)], "da_3")
	for spot: Vector2i in [Vector2i(17, 5), Vector2i(21, 4), Vector2i(28, 5), Vector2i(32, 4), Vector2i(10, 12)]:
		_rect(Rect2i(spot, Vector2i(2, 2)), "da_4")
	_line(Vector2(21, 9), Vector2(19, 19), "da_5")
	_line(Vector2(27, 9), Vector2(30, 18), "da_4")
	# Gông
	_rect(Rect2i(3, 38, 42, 7), "go_3")
	_rect(Rect2i(3, 38, 42, 1), "go_4")
	_rect(Rect2i(3, 44, 42, 1), "go_1")
	_line(Vector2(24, 39), Vector2(24, 43), "go_1")
	for x: int in [7, 40]:
		_rect(Rect2i(x, 40, 2, 3), "da_4")


## Nền hai mảng màu, sáng ở trên.
func _backdrop(top: String, bottom: String) -> void:
	for y: int in SIZE:
		for x: int in SIZE:
			# Chỗ giáp hai màu đan xen từng điểm
			var low := y > 32 or (y > 26 and (x + y) % 2 == 0)
			_image.set_pixel(x, y, _palette.color(bottom if low else top))


func _shoulders(light: String, dark: String, top: int) -> void:
	_rect(Rect2i(20, 32, 8, 8), "nguoi_1" if light != "nuoc_5" else "nuoc_4")
	_polygon([Vector2(4, 47), Vector2(8, top + 3), Vector2(18, top - 1), Vector2(30, top - 1), Vector2(40, top + 3),
		Vector2(44, 47)], light)
	_polygon([Vector2(30, top - 1), Vector2(40, top + 3), Vector2(44, 47), Vector2(33, 47)], dark)


## Cổ áo giao lĩnh, vạt trái đè vạt phải.
func _collar(light: String, dark: String, skin: String) -> void:
	_polygon([Vector2(19, 36), Vector2(29, 36), Vector2(24, 42)], skin)
	_line(Vector2(18, 36), Vector2(25, 44), light)
	_line(Vector2(17, 36), Vector2(25, 45), light)
	_line(Vector2(30, 36), Vector2(23, 43), dark)
	_line(Vector2(31, 36), Vector2(26, 42), dark)


func _face(center: Vector2, radius: Vector2, skin: String, shade: String, light: String) -> void:
	_ellipse(center, radius, skin)
	for y: int in range(int(center.y - radius.y), int(center.y + radius.y) + 1):
		for x: int in range(int(center.x + radius.x * 0.55), int(center.x + radius.x) + 1):
			if _inside(center, radius, x, y):
				_put(x, y, shade)
	_line(center + Vector2(-5, -5), center + Vector2(1, -5), light)
	_line(center + Vector2(-6, 2), center + Vector2(-4, 3), light)


func _ears(y: int, skin: String, shade: String) -> void:
	_rect(Rect2i(13, y, 2, 4), skin)
	_rect(Rect2i(33, y, 2, 4), shade)


func _eyes(center: Vector2, gap: int, pupil: String, brow: String) -> void:
	for side: int in [-1, 1]:
		var x := int(center.x) + side * gap
		_rect(Rect2i(x - 1, int(center.y), 3, 2), "vai_4")
		_rect(Rect2i(x if side < 0 else x - 1, int(center.y), 2, 2), pupil)
		_line(Vector2(x - 2, center.y - 1), Vector2(x + 1, center.y - 1), pupil)
		_line(Vector2(x - 2, center.y - 3), Vector2(x + 1, center.y - 3), brow)


func _nose(at: Vector2, shade: String) -> void:
	_line(at + Vector2(1, -3), at + Vector2(1, 0), shade)
	_line(at + Vector2(-1, 1), at + Vector2(1, 1), shade)


func _put(x: int, y: int, color_name: String, in_figure := true) -> void:
	if x < 0 or y < 0 or x >= SIZE or y >= SIZE:
		return
	_image.set_pixel(x, y, _palette.color(color_name))
	if in_figure:
		_figure[Vector2i(x, y)] = true


func _rect(area: Rect2i, color_name: String) -> void:
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			_put(x, y, color_name)


func _inside(center: Vector2, radius: Vector2, x: int, y: int) -> bool:
	return ((Vector2(x, y) - center) / (radius + Vector2(0.4, 0.4))).length_squared() <= 1.0


func _ellipse(center: Vector2, radius: Vector2, color_name: String, in_figure := true) -> void:
	for y: int in range(floori(center.y - radius.y), ceili(center.y + radius.y) + 1):
		for x: int in range(floori(center.x - radius.x), ceili(center.x + radius.x) + 1):
			if _inside(center, radius, x, y):
				_put(x, y, color_name, in_figure)


func _polygon(points: Array[Vector2], color_name: String) -> void:
	var shape := PackedVector2Array(points)
	var area := Rect2(points[0], Vector2.ZERO)
	for point: Vector2 in points:
		area = area.expand(point)
	for y: int in range(int(area.position.y), int(area.end.y) + 1):
		for x: int in range(int(area.position.x), int(area.end.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x, y), shape):
				_put(x, y, color_name)
	for i: int in points.size():
		_line(points[i], points[(i + 1) % points.size()], color_name)


func _line(from: Vector2, to: Vector2, color_name: String) -> void:
	for point: Vector2i in Geometry2D.bresenham_line(Vector2i(from), Vector2i(to)):
		_put(point.x, point.y, color_name)


## Viền tối ở chỗ nhân vật giáp nền, để mặt tách khỏi nền.
func _outline() -> void:
	for y: int in SIZE:
		for x: int in SIZE:
			var here := Vector2i(x, y)
			if _figure.has(here):
				continue
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if _figure.has(here + step):
					_image.set_pixelv(here, _palette.color("toc_1"))
					break
