extends SceneTree
## Dựng lại toàn bộ hình ảnh của đầm từ bảng màu: ảnh khối, MeshLibrary, bụi lau, đèn lồng, thuyền.
## Chạy lại sau khi sửa file .gpl hoặc các script vẽ trong thư mục này. Từ thư mục gốc dự án, ba
## lệnh theo thứ tự (<godot> là bản console, docs/SETUP.md, mục 3):
##   <godot> --headless --path . --script tools/art/build_marsh.gd -- anh
##   <godot> --headless --path . --import
##   <godot> --headless --path . --script tools/art/build_marsh.gd -- khoi
## Bước giữa để Godot nhập ảnh mới. Chạy lại sẽ ghi đè file cũ, kể cả chỗ đã sửa tay trong đó.

const ArtPalette := preload("res://tools/art/art_palette.gd")
const MarshTextures := preload("res://tools/art/marsh_textures.gd")
const MarshBlocks := preload("res://tools/art/marsh_blocks.gd")
const MarshProps := preload("res://tools/art/marsh_props.gd")

const PALETTE_PATH := "res://art/palette/main.gpl"
const FOLDER := "res://art/environment/marsh/"
const LIBRARY_PATH := FOLDER + "marsh_blocks.tres"
const WATER_PATH := FOLDER + "nuoc_01.tres"

var _failed := false


func _initialize() -> void:
	var palette := ArtPalette.new()
	if not palette.load_gpl(PALETTE_PATH):
		push_error("Không đọc được bảng màu %s" % PALETTE_PATH)
		quit(1)
		return
	var step: String = "".join(OS.get_cmdline_user_args())
	match step:
		"anh":
			_build_textures(palette)
		"khoi":
			_build_meshes(palette)
		_:
			push_error("Thiếu tên bước: anh hoặc khoi")
			_failed = true
	quit(1 if _failed else 0)


func _build_textures(palette: ArtPalette) -> void:
	var images: Dictionary[String, Image] = MarshTextures.new(palette).build_all()
	for image_name: String in images:
		_report(images[image_name].save_png(FOLDER + image_name + ".png"), image_name + ".png")


func _build_meshes(palette: ArtPalette) -> void:
	var textures: Dictionary[String, Texture2D] = {}
	for image_name: String in MarshTextures.NAMES:
		var texture := load(FOLDER + image_name + ".png") as Texture2D
		if texture == null:
			# Dừng trước khi ghi, để không lưu thư viện khối thiếu ảnh
			push_error("Chưa có hoặc chưa nhập %s.png: chạy bước anh rồi --import" % image_name)
			_failed = true
			return
		textures[image_name] = texture
	var water: ShaderMaterial = build_water(palette)
	_report(ResourceSaver.save(water, WATER_PATH), WATER_PATH)
	water.take_over_path(WATER_PATH)
	var library: MeshLibrary = MarshBlocks.new(palette, textures, water).build()
	_report(ResourceSaver.save(library, LIBRARY_PATH), LIBRARY_PATH)
	var props: Dictionary[String, ArrayMesh] = MarshProps.new(palette).build_all()
	for mesh_name: String in props:
		_report(ResourceSaver.save(props[mesh_name], FOLDER + mesh_name + ".tres"), mesh_name)


## Vật liệu nước: giữ các số đã chỉnh trong file cũ, chỉ thay màu theo bảng màu.
static func build_water(palette: ArtPalette) -> ShaderMaterial:
	var water: ShaderMaterial
	if ResourceLoader.exists(WATER_PATH):
		water = load(WATER_PATH) as ShaderMaterial
	else:
		water = ShaderMaterial.new()
		water.shader = load("res://shaders/water.gdshader") as Shader
		water.render_priority = -1
	water.set_shader_parameter("shallow_color", palette.color("nuoc_4"))
	water.set_shader_parameter("middle_color", palette.color("nuoc_3"))
	water.set_shader_parameter("deep_color", palette.color("nuoc_2"))
	water.set_shader_parameter("ripple_color", palette.mix("nuoc_4", "nuoc_5", 0.5))
	water.set_shader_parameter("foam_color", palette.color("nuoc_5"))
	return water


func _report(error: Error, label: String) -> void:
	if error == OK:
		print("Đã ghi ", label)
	else:
		_failed = true
		push_error("Không ghi được %s: %s" % [label, error_string(error)])
