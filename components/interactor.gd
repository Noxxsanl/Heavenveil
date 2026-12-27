class_name Interactor
extends Area3D
## Phần của người chơi trong tương tác: tìm Interactable đang bật ở gần nhất. Mask là layer
## interactable, monitorable tắt.

## Vật tương tác được vừa đổi; null là không còn gì ở gần.
signal target_changed(target: Interactable)

var target: Interactable
## Tắt thì không tương tác được với gì, chữ nhắc cũng ẩn: lúc đã chết.
var enabled := true

# So bằng số của node chứ không so node: node đã bị xóa so với null thì vẫn ra bằng nhau
var _target_id := 0


func _physics_process(_delta: float) -> void:
	var nearest: Interactable = null
	var nearest_distance := INF
	for area: Area3D in get_overlapping_areas():
		var other := area as Interactable
		if not enabled or other == null or not other.enabled:
			continue
		var distance := global_position.distance_squared_to(other.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = other
	var nearest_id := 0 if nearest == null else nearest.get_instance_id()
	if nearest_id != _target_id:
		_target_id = nearest_id
		target = nearest
		target_changed.emit(target)
