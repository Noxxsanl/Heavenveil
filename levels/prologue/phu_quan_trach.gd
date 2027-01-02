class_name PhuQuanTrach
extends Level
## Phù Quan Trạch, khu thứ hai của Mở đầu (docs/dac-ta/mo-dau.md, mục 5): tỉnh dậy trong quan tài, gặp Đăng Nhi, thắp
## ngôi sao đầu tiên ở Linh Đài, rồi lên đò. Từ lúc nghỉ ở Linh Đài này thì mọi thứ như khu thường.

const LID_FLAG := &"f_h0_mo_nap"
const MET_FLAG := &"f_h0_gap_dang_nhi"
const STAR_FLAG := &"f_h0_ngoi_sao_dau"
const LID_OPEN_DEGREES := -112.0
const LID_TIME := 0.9
const WAKE_TIME := 1.1
const DARK := 0.94

@export var linh_dai: LinhDai
## Gốc của nắp ở bản lề.
@export var lid: Node3D
## Thân quan tài, chặn đường từ lúc đã ra ngoài.
@export var coffin_shape: CollisionShape3D
## Chỗ nằm, trong quan tài.
@export var bed: Marker3D
## Phủ tối cả cảnh, nằm dưới HUD.
@export var darkness: ColorRect

var _lying := false


func _ready() -> void:
	super()
	if player == null:
		return
	EventBus.linh_dai_rested.connect(_on_rested)
	EventBus.level_up.connect(_on_level_up)
	EventBus.flag_changed.connect(_on_flag_changed)
	MapMark.attach(linh_dai, MapMark.HIDDEN, [STAR_FLAG], 2.2)
	linh_dai.set_open(GameState.has_flag(MET_FLAG))
	darkness.color.a = 0.0
	lid.rotation.x = deg_to_rad(LID_OPEN_DEGREES)


func map_targets() -> Array[StringName]:
	return super() + [STAR_FLAG]


func place_player(spawn_id: StringName) -> void:
	# Ai chạy qua bàn rượu mà không nhặt thì vẫn phải có hồ lô: không có đường quay lại Trảm Tiên Đài
	GameState.receive_flask()
	if GameState.has_flag(LID_FLAG):
		if player.health.is_dead():
			player.respawn(start.global_position, -start.global_basis.z)
		super(spawn_id)
		return
	# Vừa rơi khỏi đài, hoặc tải lại khi chưa mở nắp
	_lying = true
	coffin_shape.set_deferred(&"disabled", true)
	lid.rotation.x = 0.0
	darkness.color.a = DARK
	player.respawn(bed.global_position, -bed.global_basis.z)
	player.hold(&"dead")
	GameState.refill_flask()
	camera_rig.snap_to_target()
	EventBus.line_spoken.emit("", "Mùi gỗ ướt. Tiếng nước vỗ ngay sau lưng.")
	EventBus.lesson_started.emit(ControlHints.LID, 1)


func _unhandled_input(event: InputEvent) -> void:
	if _lying and not SceneManager.is_busy and Settings.pressed(event, &"interact"):
		get_viewport().set_input_as_handled()
		_push_lid()


func _push_lid() -> void:
	_lying = false
	EventBus.lesson_started.emit(&"", 0)
	GameState.set_flag(LID_FLAG)
	AudioManager.play_ui(preload("res://audio/sfx/sfx_mo_ruong.wav"))
	var tween := create_tween()
	tween.tween_property(darkness, ^"color:a", 1.0, LID_TIME * 0.4)
	tween.tween_callback(_step_out)
	tween.tween_property(darkness, ^"color:a", 0.0, WAKE_TIME)
	create_tween().tween_property(lid, ^"rotation:x", deg_to_rad(LID_OPEN_DEGREES), LID_TIME).set_trans(
			Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


## Màn đang đen hẳn: ra đứng trên bờ.
func _step_out() -> void:
	player.place(start.global_position, -start.global_basis.z)
	camera_rig.snap_to_target()
	coffin_shape.set_deferred(&"disabled", false)
	EventBus.title_shown.emit("Phù Quan Trạch", "Đầm quan tài nổi")


func _on_flag_changed(id: StringName, _value: Variant) -> void:
	if id == MET_FLAG:
		linh_dai.set_open(GameState.has_flag(MET_FLAG))


## Nghỉ lần đầu: lên Điểm Tinh, và có đủ Linh Thạch cho một cấp. Linh Đài gọi trước khi mở menu.
func _on_rested(id: StringName) -> void:
	if id != linh_dai.linh_dai_id or GameState.has_flag(STAR_FLAG):
		return
	if GameState.realm_id == GameState.PROLOGUE_REALM:
		GameState.advance_realm(&"")
	var missing := StatScaling.level_cost(GameState.level(), GameState.BALANCE) - GameState.linh_thach
	if missing > 0:
		GameState.add_linh_thach(missing)


func _on_level_up(_level: int) -> void:
	GameState.set_flag(STAR_FLAG)
