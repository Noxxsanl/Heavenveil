extends SceneTree
## Vẽ dáng của mô hình ra ảnh PNG bằng CPU, không mở cửa sổ game: soát dáng, so các loài với nhau khi chưa chạy được
## game thật. Ánh sáng chỉ gần giống; màu, viền thật thì xem trong game. Từ thư mục gốc dự án:
##   <godot> --headless --path . --script tools/art/pose_sheet.gd -- --out=dang.png [--columns=4] <ô> <ô> …
## Mỗi ô viết: đường dẫn scene | dáng | khung | quay. Dáng là idle, walk, run hoặc tên một động tác; quay là góc nhìn, độ
## (30 nếu bỏ trống). Ví dụ: "res://actors/enemies/lau_lang/lau_lang.tscn|run|40"

const CELL := Vector2i(300, 250)
const PIXELS_PER_METER := 92.0
const PITCH := 38.0
## Chân nhân vật nằm ở chỗ này của ô, tính từ góc trên trái.
const FOOT := Vector2(0.5, 0.72)
const LIGHT := Vector3(-0.45, 0.8, 0.4)
const GROUND := Color(0.36, 0.38, 0.33)
const SHADE := 0.62
const OUTLINE_GAP := 0.07
const STEP := 1.0 / 60.0

var _image: Image
var _depth: PackedFloat32Array = []
var _cell := Vector2i.ZERO
var _arrays: Dictionary[Mesh, Array] = {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var cells: Array[String] = []
	var out := "user://dang.png"
	var columns := 4
	var zoom := 1.0
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
		elif arg.begins_with("--columns="):
			columns = arg.trim_prefix("--columns=").to_int()
		elif arg.begins_with("--zoom="):
			zoom = arg.trim_prefix("--zoom=").to_float()
		else:
			cells.append(arg)
	var rows := ceili(float(cells.size()) / columns)
	_image = Image.create_empty(CELL.x * columns, CELL.y * maxi(rows, 1), false, Image.FORMAT_RGB8)
	_image.fill(GROUND)
	for i: int in cells.size():
		@warning_ignore("integer_division")
		_cell = Vector2i(i % columns, i / columns) * CELL
		await _draw_cell(cells[i], zoom)
	print("%s: %s" % [out, error_string(_image.save_png(out))])
	quit()


func _draw_cell(text: String, zoom: float) -> void:
	var parts := text.split("|")
	var actor := (load(parts[0]) as PackedScene).instantiate() as Node3D
	actor.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(actor)
	await process_frame
	var pose := parts[1] if parts.size() > 1 else "idle"
	var frames := parts[2].to_int() if parts.size() > 2 else 60
	var yaw := parts[3].to_float() if parts.size() > 3 else 30.0
	var model := (actor if actor is ActorModel else actor.find_child("Model")) as ActorModel
	var facing := Vector3.BACK.rotated(Vector3.UP, deg_to_rad(yaw))
	model.snap_facing(facing)
	var player := actor.find_child("ActionPlayer") as ActionPlayer
	# Ở đây không có đòn nào được ra thật, nên vệt chém do động tác gọi sẽ thiếu số liệu: tắt đi
	var trail := actor.find_child("SlashTrail") as SlashTrail
	if trail != null:
		trail.enabled = false
	var speed := 0.0
	if pose == "run" and "run_speed" in model:
		speed = model.get(&"run_speed")
	elif pose == "walk":
		speed = 1.6
	for i: int in 30:
		model.update_motion(Vector3.ZERO, facing, STEP)
	if player != null and player.has_animation(pose):
		player.start(pose, 0.1)
	for i: int in frames:
		if player != null and player.has_animation(pose):
			player.advance(STEP)
		actor.position += facing * speed * STEP
		model.update_motion(facing * speed, facing, STEP)
	_draw(model, actor.global_position, zoom)
	actor.queue_free()
	await process_frame


func _draw(model: Node3D, center: Vector3, zoom: float) -> void:
	_depth.resize(CELL.x * CELL.y)
	_depth.fill(1e9)
	var camera := Basis(Vector3.RIGHT, deg_to_rad(-PITCH))
	var to_camera := Transform3D(camera.inverse(), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -center)
	var light := LIGHT.normalized()
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		if part.is_visible_in_tree() and part.mesh != null:
			_draw_part(part, to_camera, light, zoom)
	_draw_outline()


func _draw_part(part: MeshInstance3D, to_camera: Transform3D, light: Vector3, zoom: float) -> void:
	var material := part.material_override as ShaderMaterial
	var color := Color.GRAY
	var glows := false
	if material != null:
		var albedo: Variant = material.get_shader_parameter(&"albedo")
		glows = albedo == null
		color = albedo if albedo != null else (material.get_shader_parameter(&"color") if material.get_shader_parameter(&"color") != null else Color(0.78, 0.9, 1.0))
	if not _arrays.has(part.mesh):
		_arrays[part.mesh] = part.mesh.surface_get_arrays(0)
	var arrays := _arrays[part.mesh]
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	# Lưới không có chỉ số thì cứ ba đỉnh liền nhau là một tam giác
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
	var place := part.global_transform
	var normal_basis := place.basis.inverse().transposed()
	var screen: PackedVector3Array = []
	var lit: PackedFloat32Array = []
	for i: int in points.size():
		var seen := to_camera * (place * points[i])
		screen.append(Vector3(
				FOOT.x * CELL.x + seen.x * PIXELS_PER_METER * zoom, FOOT.y * CELL.y - seen.y * PIXELS_PER_METER * zoom, -seen.z))
		lit.append((normal_basis * normals[i]).normalized().dot(light))
	for i: int in range(0, indices.size(), 3):
		var bright := (lit[indices[i]] + lit[indices[i + 1]] + lit[indices[i + 2]]) / 3.0
		var tone := 1.0 if glows or bright > 0.3 else lerpf(SHADE, 1.0, smoothstep(0.1, 0.3, bright))
		_fill(screen[indices[i]], screen[indices[i + 1]], screen[indices[i + 2]], Color(color.r * tone, color.g * tone, color.b * tone))


func _fill(a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	var area := (b.x - a.x) * (c.y - a.y) - (c.x - a.x) * (b.y - a.y)
	if absf(area) < 0.01:
		return
	for y: int in range(maxi(floori(minf(a.y, minf(b.y, c.y))), 0), mini(ceili(maxf(a.y, maxf(b.y, c.y))), CELL.y - 1) + 1):
		for x: int in range(maxi(floori(minf(a.x, minf(b.x, c.x))), 0), mini(ceili(maxf(a.x, maxf(b.x, c.x))), CELL.x - 1) + 1):
			var px := x + 0.5
			var py := y + 0.5
			var u := ((b.x - px) * (c.y - py) - (c.x - px) * (b.y - py)) / area
			var v := ((c.x - px) * (a.y - py) - (a.x - px) * (c.y - py)) / area
			var w := 1.0 - u - v
			if u < 0.0 or v < 0.0 or w < 0.0:
				continue
			var depth := u * a.z + v * b.z + w * c.z
			var at := y * CELL.x + x
			if depth < _depth[at]:
				_depth[at] = depth
				_image.set_pixel(_cell.x + x, _cell.y + y, color)


## Viền tối ở chỗ độ sâu đổi đột ngột, như PixelView.
func _draw_outline() -> void:
	for y: int in range(1, CELL.y - 1):
		for x: int in range(1, CELL.x - 1):
			var here := _depth[y * CELL.x + x]
			if here > 1e8:
				continue
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if _depth[(y + step.y) * CELL.x + x + step.x] > here + OUTLINE_GAP * 3.0:
					_image.set_pixel(_cell.x + x, _cell.y + y, Color(0.09, 0.08, 0.1))
					break
