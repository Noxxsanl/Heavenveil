class_name NpcPose
extends ActionPlayer
## Giữ một NPC ở một tư thế có sẵn trong thư viện động tác, ví dụ ngồi, thay cho dáng đứng. Đặt làm con của scene NPC,
## gán model và source.

## Thư viện có tư thế đó. Chỉ lấy các góc khớp: tiếng kêu, vùng chém của nhân vật chiến đấu thì NPC không có.
@export var source: AnimationLibrary
@export var pose := &"rest"


func _ready() -> void:
	super()
	var animation := source.get_animation(pose).duplicate() as Animation
	for track: int in range(animation.get_track_count() - 1, -1, -1):
		var type := animation.track_get_type(track)
		if type != Animation.TYPE_ROTATION_3D and type != Animation.TYPE_POSITION_3D:
			animation.remove_track(track)
	var library := AnimationLibrary.new()
	library.add_animation(pose, animation)
	add_animation_library(&"", library)
	start(pose, 0.0)
	advance(animation.length)
