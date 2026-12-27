class_name ActionPlayer
extends AnimationPlayer
## AnimationPlayer của nhân vật dùng ActorModel: chạy đòn đánh, né, trúng đòn (QĐ-026). Mỗi
## animation khóa góc các khớp của mô hình; ngoài ra có track bật hitbox, tiếng vung, gọi hàm mở cửa
## sổ nối đòn. Khớp nào animation có track thì mô hình nhường, khớp còn lại vẫn theo dáng đứng,
## đi. Đồng hồ của một đòn là frame(), nên khựng hình thì đòn cũng đứng lại.

## Đầu mỗi nhịp vật lý: Hitbox (−1) và các trạng thái (0) đọc được khung vừa tới.
const PHYSICS_PRIORITY := -2
## Thời gian chuyển từ animation về dáng đứng, đi.
const RELEASE_FADE := 0.12

@export var model: ActorModel

## Tốc độ của động tác đang chạy: vũ khí thiếu yêu cầu thì đánh chậm hơn. Bước tiến tính theo khung phải
## nhân thêm số này để đi đúng quãng.
var rate := 1.0

# Khớp mà từng animation có track
var _joints: Dictionary[StringName, Array] = {}
var _in_action := false


func _ready() -> void:
	callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	callback_mode_method = AnimationMixer.ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE
	process_physics_priority = PHYSICS_PRIORITY


## Chạy animation từ khung 0; tư thế đang có chuyển dần sang nó trong fade giây.
func start(animation: StringName, fade: float, speed := 1.0) -> void:
	rate = speed
	_restore_props()
	model.set_animated_joints(_joints_in(animation), fade)
	_in_action = true
	speed_scale = rate
	if assigned_animation == animation:
		# Vẫn là animation lần trước thì play() chạy tiếp từ chỗ nó dừng, nên đưa về khung 0
		stop(true)
	play(animation)
	# Nhịp đầu sau play() không tiến khung nào; tiến 0 giây ngay bây giờ để nhịp sau là khung 1
	advance(0.0)


## Trả các khớp về dáng đứng, đi.
func release() -> void:
	if not _in_action:
		return
	_restore_props()
	_in_action = false
	model.set_animated_joints([], RELEASE_FADE)
	if is_playing():
		pause()


## Đứng lại ở khung hiện tại, giữ tư thế.
func hold() -> void:
	speed_scale = 0.0


func resume() -> void:
	speed_scale = rate


## Khung hiện tại, 60 khung mỗi giây, đếm từ 0. Chạy hết thì đứng ở khung cuối; không chạy động tác
## nào thì bằng 0.
func frame() -> int:
	if not _in_action:
		return 0
	return roundi(current_animation_position * AttackData.FRAMES_PER_SECOND)


## So animation của đòn với bảng thông số, báo chỗ lệch. Chỉ cần gọi trong bản debug. hitbox_shape: null
## là đòn tự lo vùng gây đòn (AttackMove), chỉ so độ dài.
func check_attack(attack: AttackData, hitbox_shape: CollisionShape3D) -> void:
	if not has_animation(attack.animation):
		push_warning("%s: chưa có animation %s" % [attack.id, attack.animation])
		return
	var animation := get_animation(attack.animation)
	_compare(attack, "độ dài", animation.length, attack.total_f())
	if hitbox_shape == null:
		return
	var root := get_node(root_node)
	var shape_path := NodePath("%s:disabled" % root.get_path_to(hitbox_shape))
	var shape_track := animation.find_track(shape_path, Animation.TYPE_VALUE)
	if shape_track < 0:
		# Đòn bắn đạn thì đạn mang hitbox riêng
		if attack.projectile == null:
			push_warning("%s: animation không bật hitbox" % attack.id)
	else:
		for key: int in animation.track_get_key_count(shape_track):
			var time := animation.track_get_key_time(shape_track, key)
			if not animation.track_get_key_value(shape_track, key):
				_compare(attack, "bật hitbox", time, attack.startup_f)
			elif time > 0.0:
				_compare(attack, "tắt hitbox", time, attack.startup_f + attack.active_f)
	for track: int in animation.get_track_count():
		if animation.track_get_type(track) != Animation.TYPE_METHOD:
			continue
		for key: int in animation.track_get_key_count(track):
			if animation.method_track_get_name(track, key) == &"open_combo_window":
				var time := animation.track_get_key_time(track, key)
				_compare(attack, "mở cửa sổ nối đòn", time, attack.combo_from_f)


## Đưa các thuộc tính mà động tác vừa rồi bật tắt (mũi tên cầm tay, dây cung, vùng chém) về giá trị
## ở khung 0. Động tác có thể bị cắt ngang lúc chúng còn đang bật.
func _restore_props() -> void:
	if not _in_action:
		return
	var animation := get_animation(assigned_animation)
	var root := get_node(root_node)
	for track: int in animation.get_track_count():
		if animation.track_get_type(track) != Animation.TYPE_VALUE:
			continue
		var path := animation.track_get_path(track)
		var node := root.get_node(NodePath(path.get_concatenated_names()))
		node.set_indexed(
				NodePath(path.get_concatenated_subnames()), animation.track_get_key_value(track, 0))


func _compare(attack: AttackData, what: String, time: float, expected_f: int) -> void:
	if not is_equal_approx(time * AttackData.FRAMES_PER_SECOND, expected_f):
		push_warning("%s: %s ở khung %.1f, bảng thông số ghi %d" % [
			attack.id, what, time * AttackData.FRAMES_PER_SECOND, expected_f])


func _joints_in(animation_name: StringName) -> Array[Node3D]:
	if not _joints.has(animation_name):
		var animation := get_animation(animation_name)
		var root := get_node(root_node)
		var joints: Array[Node3D] = []
		for track: int in animation.get_track_count():
			var type := animation.track_get_type(track)
			if type != Animation.TYPE_ROTATION_3D and type != Animation.TYPE_POSITION_3D:
				continue
			var joint := root.get_node(animation.track_get_path(track)) as Node3D
			if not joints.has(joint):
				joints.append(joint)
		_joints[animation_name] = joints
	return _joints[animation_name]
