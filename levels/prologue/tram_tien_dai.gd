class_name TramTienDai
extends Level
## Trảm Tiên Đài, khu đầu tiên của Mở đầu (docs/dac-ta/mo-dau.md, mục 3 và 4). Khác khu thường ở ba chỗ: mở cảnh bằng
## vì sao rơi đứt còng; chết thì đứng dậy ở Checkpoint mới nhất, không rơi gì; thua hay thắng Đao Phủ đều sang Phù
## Quan Trạch. Lời nói, bài học dọc đường do StoryTrigger và StoryItem đặt trong cảnh phát ra.

enum Act { NONE, VERDICT, STAR, LEAVING }

const NEXT_LEVEL := "res://levels/prologue/phu_quan_trach.tscn"
const FALL_REEL := preload("res://data/story/rel_roi_dai.tres")
const FREED_FLAG := &"f_h0_dut_cong"
const GEAR_FLAG := &"f_h0_lay_vu_khi"
const FIRST_KILL_FLAG := &"f_h0_ha_mot"
const YARD_FLAG := &"f_h0_san_trong"
const DONE_FLAG := &"f_h0_qua_dao_phu"
const PRIZE := &"tsm_nghich_menh"
const JUDGE := "Giám Trảm Quan"
const VERDICT: Array[String] = [
	"Tử tù thứ mười bảy. Không tên, không họ, hỏi gì cũng không khai.",
	"Tu luyện không phép, tội nghịch thiên. Chém.",
]
const BOSS_START := "Ba mươi năm, ta chưa để sót một cái đầu."
const BOSS_HALF := "Bọn họ đều nhắm mắt. Ngươi thì không."
const BOSS_WON := "Đừng trách ta. Trách trời."
const BOSS_LOST := "Khá lắm… Nhưng đài này không có đường xuống."
## Nghe đọc án xong thì sao rơi; cộng với thời gian đọc hai câu trên.
const VERDICT_PAUSE := 1.2
## Thắng rồi thì chừng này giây sau mới sang cảnh sao rơi, đài rung từ trước đó.
const WIN_TIME := 4.5
const WIN_TREMOR_AT := 2.4
const TREMOR := 0.8

@export var arena: BossArena
## Ba chỗ đứng của lính ở sân canh: hạ hết thì cổng mở.
@export var yard: Array[EnemySpawner] = []
@export var star: FallenStar
## Còng trên tay, hiện khi còn bị xích; và còng đã đứt nằm dưới đất.
@export var shackles: Node3D
@export var broken_shackles: Node3D

var _act := Act.NONE
var _clock := 0.0
var _shook := false
var _boss: BossBase


func _ready() -> void:
	super()
	if player == null:
		return
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.boss_fight_started.connect(_on_boss_fight_started)
	EventBus.boss_defeated.connect(_on_boss_defeated)
	EventBus.flag_changed.connect(_on_flag_changed)
	player.health.died.connect(_on_player_struck_down)
	star.landed.connect(_on_star_landed)
	MapMark.attach(arena, MapMark.HIDDEN, [DONE_FLAG], 2.0)
	_show_shackles()


func map_targets() -> Array[StringName]:
	return super() + [DONE_FLAG]


func _physics_process(delta: float) -> void:
	if _act == Act.NONE:
		return
	_clock += delta
	match _act:
		Act.VERDICT:
			if _clock >= _verdict_time():
				_go(Act.STAR)
				star.fall()
		Act.LEAVING:
			if not _shook and _clock >= WIN_TREMOR_AT:
				_shook = true
				player.feel_tremor(TREMOR)
			if _clock >= WIN_TIME:
				_go(Act.NONE)
				_leave()


## Vào khu: đứng ở mốc mới nhất; chưa đứt còng thì diễn đoạn mở cảnh.
func place_player(spawn_id: StringName) -> void:
	if spawn_id != &"":
		super(spawn_id)
		return
	var stop := _last_checkpoint()
	player.place(stop.global_position, -stop.global_basis.z)
	camera_rig.snap_to_target()
	if not GameState.has_flag(FREED_FLAG):
		_begin_verdict()


## Chết ở đây không rơi Linh Thạch. Gục dưới đao Đao Phủ thì coi như đã qua trận, kể cả khi game tắt ngay lúc đó.
func settle_death() -> void:
	# SaveManager cũng gọi tới đây mỗi lần ghi, nên chỉ làm một lần: _pass_boss() lại xin ghi
	if arena.in_fight and player.health.is_dead() and not GameState.has_flag(DONE_FLAG):
		_pass_boss()


func _on_player_died() -> void:
	settle_death()
	if GameState.has_flag(DONE_FLAG):
		_go(Act.NONE)
		_leave()
		return
	super()


func _respawn() -> void:
	var stop := _last_checkpoint()
	player.respawn(stop.global_position, -stop.global_basis.z)
	GameState.rest_at(&"")
	EventBus.player_respawned.emit(&"")
	camera_rig.snap_to_target()


func _last_checkpoint() -> Checkpoint:
	var last: Checkpoint = null
	for node: Node in find_children("*", "Checkpoint", true, false):
		if (node as Checkpoint).is_reached():
			last = node as Checkpoint
	return last


# --- Mở cảnh ---


func _begin_verdict() -> void:
	player.hold(&"rest")
	EventBus.title_shown.emit("Mở đầu", "Trảm Tiên Đài đầu rơi, đầm lau quan tài nổi")
	for line: String in VERDICT:
		EventBus.line_spoken.emit(JUDGE, line)
	_go(Act.VERDICT)


func _verdict_time() -> float:
	var time := VERDICT_PAUSE
	for line: String in VERDICT:
		time += StoryPlayer.reading_time(tr(line))
	return time


func _on_star_landed() -> void:
	_go(Act.NONE)
	GameState.set_flag(FREED_FLAG)
	player.release()
	player.feel_tremor(TREMOR)
	EventBus.line_spoken.emit("Lão Tù", (
			"Trời cũng có lúc lỡ tay. Chạy đi, nha đầu." if GameState.gender == &"nu"
			else "Trời cũng có lúc lỡ tay. Chạy đi, tiểu tử."))
	EventBus.lesson_started.emit(&"move", 2)


func _show_shackles() -> void:
	var freed := GameState.has_flag(FREED_FLAG)
	shackles.visible = not freed
	broken_shackles.visible = freed


# --- Sân canh ---


func _on_enemy_killed(_enemy_id: StringName, _role: StringName) -> void:
	if GameState.has_flag(YARD_FLAG):
		return
	var left := 0
	for spawner: EnemySpawner in yard:
		if is_instance_valid(spawner.enemy) and not spawner.enemy.health.is_dead():
			left += 1
	if left == 0:
		GameState.set_flag(YARD_FLAG)
	elif not GameState.has_flag(FIRST_KILL_FLAG):
		GameState.set_flag(FIRST_KILL_FLAG)
		EventBus.line_spoken.emit("Ngục Tốt", "Nó còn đánh được! Hai đứa một lượt!")
		for spawner: EnemySpawner in yard:
			if is_instance_valid(spawner.enemy) and not spawner.enemy.health.is_dead():
				spawner.enemy.notice(player)


# Tới một mốc thì ghi ô lưu, để tắt game giữa chừng vẫn về đúng mốc đó
func _on_flag_changed(id: StringName, _value: Variant) -> void:
	if id == FREED_FLAG:
		_show_shackles()
	elif id == GEAR_FLAG:
		# Bài Tương tác dạy tới khi lấy được đồ, chứ không tới khi bấm phím
		EventBus.lesson_started.emit(&"", 0)
	for node: Node in find_children("*", "Checkpoint", true, false):
		if (node as Checkpoint).flag == id:
			SaveManager.queue_save()


# --- Đao Phủ ---


func _on_boss_fight_started(boss: Node3D) -> void:
	_boss = boss as BossBase
	EventBus.line_spoken.emit(_boss.data.name, BOSS_START)
	if not _boss.health.changed.is_connected(_on_boss_hurt):
		_boss.health.changed.connect(_on_boss_hurt)


func _on_boss_hurt(current: float, maximum: float) -> void:
	if current > maximum * 0.5 or current <= 0.0:
		return
	_boss.health.changed.disconnect(_on_boss_hurt)
	EventBus.line_spoken.emit(_boss.data.name, BOSS_HALF)


func _on_player_struck_down() -> void:
	if arena.in_fight:
		EventBus.line_spoken.emit(_boss.data.name, BOSS_WON)


func _on_boss_defeated(_boss_id: StringName) -> void:
	_pass_boss()
	GameState.give_item(PRIZE)
	EventBus.line_spoken.emit(_boss.data.name, BOSS_LOST)
	_shook = false
	_go(Act.LEAVING)


## Trận đã xong, thua hay thắng: lần sau mở game thì thức dậy ở Phù Quan Trạch.
func _pass_boss() -> void:
	GameState.set_wake_level(NEXT_LEVEL)
	GameState.set_flag(DONE_FLAG)
	SaveManager.queue_save()


func _leave() -> void:
	AudioManager.stop_music()
	SceneManager.load_level(NEXT_LEVEL, &"", FALL_REEL)


func _go(act: Act) -> void:
	_act = act
	_clock = 0.0
