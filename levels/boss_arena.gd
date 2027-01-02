class_name BossArena
extends Node3D
## Đấu trường boss (docs/dac-ta/ke-dich-va-boss.md, mục 5): tạo boss, bước qua cửa sương thì đóng cửa và mở
## trận, sang phase 2 thì nước dâng và nhạc thêm lớp trống; người chơi chết thì mọi thứ về như cũ, boss
## chết thì mở cửa. Ai gục trước thì người đó thua. Boss đã hạ rồi thì không hiện lại. Đặt node này ở tâm
## đấu trường. Đấu trường phẳng, không nước thì bỏ hai node ArenaFloor và DeepWater; boss một phase thì nhạc
## có lớp trống ngay từ đầu.

const PHASE_WATER_TIME := 2.5
const RESET_WATER_TIME := 0.2
const WIN_WATER_TIME := 6.0
## Lớp trống của nhạc: tắt ở phase 1, vào dần khi sang phase 2.
const DRUM_LAYER := 1
const SILENT_DB := -60.0

@export var boss_scene: PackedScene
@export_range(1.0, 50.0, 0.5, "suffix:m") var radius := 12.0
## Nhạc trận, lớp thứ hai là trống của phase 2.
@export var music: AudioStreamSynchronized
@export var victory: AudioStream

var boss: BossBase
var in_fight := false

var _drum_tween: Tween

@onready var _floor := get_node_or_null(^"%ArenaFloor") as ArenaFloor
@onready var _water := get_node_or_null(^"%DeepWater") as DeepWater
@onready var _gate: FogGate = %FogGate
## Phủ gần kín đấu trường, nên vào từ hướng nào cũng chạm.
@onready var _entry: Area3D = %Entry
@onready var _boss_spawn: Marker3D = %BossSpawn
## Chết trong trận thì Tàn Niệm nằm ở đây, trước cửa sương.
@onready var _tan_niem_point: Marker3D = %TanNiemPoint


func _ready() -> void:
	if Level.active == null:
		push_error("%s: phải đặt trong một khu có gốc là Level, không thì thua xong trận không mở lại" % get_path())
	# Bản riêng, để đổi âm lượng lớp trống không ghi vào file nhạc
	music = music.duplicate() as AudioStreamSynchronized
	_entry.body_entered.connect(_on_entered)
	EventBus.player_respawned.connect(_on_player_respawned)
	_spawn_boss()


## Rời khu giữa trận (chết rồi về Linh Đài ở khu khác, về màn hình chính): coi như trận chưa có. Không để nhạc,
## thanh boss và camera của trận theo sang chỗ khác.
func _exit_tree() -> void:
	if not in_fight:
		return
	in_fight = false
	AudioManager.stop_music()
	_end_fight()


## ID mà mục tiêu nhiệm vụ nhắm tới ở đây. Chỉ công cụ dựng bảng đường hỏi: trong game thì chính boss tự gắn dấu.
func map_targets() -> Array[StringName]:
	var sample := boss_scene.instantiate() as BossBase
	var id := sample.data.id
	sample.free()
	return [id]


## Kéo một điểm vào trong đấu trường, cách mép ít nhất margin mét.
func clamp_inside(point: Vector3, margin: float) -> Vector3:
	var offset := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
	offset = offset.limit_length(radius - margin)
	var inside := global_position + offset
	inside.y = global_position.y + (ArenaFloor.height_at(offset.length()) if _floor != null else 0.0)
	return inside


## Độ cao của mặt đất, hoặc của mặt nước nếu chỗ đó đang ngập.
func surface_height(point: Vector3) -> float:
	return _floor.top_at(point) if _floor != null else global_position.y


func _spawn_boss() -> void:
	boss = boss_scene.instantiate() as BossBase
	if GameState.has_flag(boss.data.id):
		boss.free()
		boss = null
		return
	boss.arena = self
	boss.transform = _boss_spawn.transform
	add_child(boss)
	boss.phase_changed.connect(_on_phase_changed)
	boss.died.connect(_on_boss_died)


func _on_entered(body: Node3D) -> void:
	var player := body as Player
	if player == null or in_fight or boss == null or player.health.is_dead():
		return
	in_fight = true
	_gate.close()
	if Level.active != null:
		Level.active.tan_niem_marker = _tan_niem_point
		Level.active.camera_rig.partner = boss
	_set_drums(0.0 if boss.data.phase_thresholds.is_empty() else SILENT_DB)
	AudioManager.play_music(music, 1.0)
	if not player.health.died.is_connected(_on_player_fell):
		player.health.died.connect(_on_player_fell)
	boss.start_fight(player)
	EventBus.boss_fight_started.emit(boss)


func _on_phase_changed(_phase: int) -> void:
	if _water != null:
		_water.rise(PHASE_WATER_TIME)
	_drum_tween = create_tween()
	_drum_tween.tween_method(_set_drums, SILENT_DB, 0.0, PHASE_WATER_TIME).set_ease(
			Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)


func _on_boss_died() -> void:
	in_fight = false
	_gate.open()
	if _water != null:
		_water.recede(WIN_WATER_TIME)
	AudioManager.play_sting(victory)
	_end_fight()
	boss = null


## Người chơi gục trước thì trận này thua: lửa, độc còn trên mình boss hay phép đã bắn ra không hạ được nó nữa.
## reset_fight() đưa nó về như cũ.
func _on_player_fell() -> void:
	if in_fight:
		boss.hurtbox.invulnerable = true


## Người chơi đứng dậy ở Linh Đài: trận đang đánh dở coi như chưa có.
func _on_player_respawned(_linh_dai_id: StringName) -> void:
	if not in_fight:
		return
	in_fight = false
	if _drum_tween != null:
		_drum_tween.kill()
	boss.reset_fight()
	_gate.open()
	if _water != null:
		_water.recede(RESET_WATER_TIME)
	_end_fight()


func _end_fight() -> void:
	if Level.active != null:
		Level.active.tan_niem_marker = null
		Level.active.camera_rig.partner = null
	EventBus.boss_fight_ended.emit(boss.data.id)


func _set_drums(volume_db: float) -> void:
	music.set_sync_stream_volume(DRUM_LAYER, volume_db)
