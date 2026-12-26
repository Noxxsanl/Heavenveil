class_name DamageNumbers
extends Node3D
## Số sát thương nổi lên từ vị trí của node này, để thử đòn và cân bằng. Chỉ có trong bản debug. Chữ
## vẽ trên lớp UI nên vẫn nét khi cảnh dựng ở ảnh thấp. Kẻ địch chỉ hiện số khi bật F1; bù nhìn để
## always_on nên lúc nào cũng hiện.

const POOL_SIZE := 8
## Nằm trên thanh máu của kẻ địch (EnemyBars, lớp 5).
const LAYER := 6
const LIFETIME := 0.8
## Quãng nổi lên, mét.
const RISE := 0.7

@export var health: HealthComponent
@export var always_on := false

## Phím F1 bật tắt, chung cho mọi kẻ địch, kể cả con sinh ra sau khi bấm.
static var enabled := false

var _labels: Array[Label] = []
# Mỗi nhãn: đã hiện bao lâu, và lệch sang ngang bao nhiêu mét để hai số liền nhau không đè lên nhau
var _ages: PackedFloat32Array = []
var _shifts: PackedFloat32Array = []
var _next := 0


func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	var layer := CanvasLayer.new()
	layer.layer = LAYER
	add_child(layer)
	for i: int in POOL_SIZE:
		var label := Label.new()
		label.visible = false
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_constant_override(&"outline_size", 8)
		label.add_theme_color_override(&"font_outline_color", Color(0.12, 0.09, 0.11))
		layer.add_child(label)
		_labels.append(label)
		_ages.append(LIFETIME)
		_shifts.append(0.0)
	health.damaged.connect(_on_damaged)


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	for i: int in POOL_SIZE:
		if not _labels[i].visible:
			continue
		_ages[i] += delta
		_place(i, camera)


func _on_damaged(info: DamageInfo) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or not (always_on or enabled):
		return
	var label := _labels[_next]
	label.text = str(roundi(info.amount))
	label.visible = true
	label.reset_size()
	_ages[_next] = 0.0
	_shifts[_next] = 0.28 if _next % 2 == 0 else -0.28
	_place(_next, camera)
	_next = (_next + 1) % POOL_SIZE


func _place(i: int, camera: Camera3D) -> void:
	var part := _ages[i] / LIFETIME
	_labels[i].visible = part < 1.0
	# Lên nhanh rồi chậm dần, mờ đi ở nửa sau
	var height := RISE * (1.0 - (1.0 - part) * (1.0 - part))
	var point := global_position + Vector3.UP * height + camera.global_basis.x * _shifts[i]
	_labels[i].position = camera.unproject_position(point) - _labels[i].size * 0.5
	_labels[i].modulate.a = clampf((1.0 - part) * 2.0, 0.0, 1.0)
