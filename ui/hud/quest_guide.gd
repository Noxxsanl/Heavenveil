class_name QuestGuide
extends Node
## Tìm trong khu đang chơi những chỗ cần tới cho mục tiêu đầu tiên chưa xong của nhiệm vụ đang theo dõi
## (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 12). Bản đồ nhỏ và dấu chỉ đường cùng hỏi ở đây. Ở đây không có
## đích thì chỉ tới biển sang khu có đích, theo bảng đường; không khu nào có, hoặc chưa có đường thông, thì
## không có gì để chỉ.

const WORLD: WorldMap = preload("res://data/world_map.tres")
## Tính lại mỗi chừng này giây: quái đi lại, người chơi đổi chỗ.
const REFRESH_TIME := 0.25
## Đường đi phải tới được gần đích chừng này mét mới vẽ.
const PATH_MISS := 3.0
## Mục tiêu loại này nhắm một món đồ hay một lựa chọn, nên chỗ cần tới là một người.
const NEEDS_PERSON: Array[StringName] = [&"deliver", &"choice"]

var player: Player
## Mọi chỗ làm được mục tiêu hiện tại, và chỗ gần nhất trong đó; null khi không có gì để chỉ.
var goals: Array[MapMark] = []
var nearest: MapMark
## Đường đi tới chỗ gần nhất, theo bản đồ đường đi của khu; rỗng khi không tìm được.
var path: PackedVector3Array = []
## Những người đang có nhiệm vụ mới để giao.
var givers: Array[StringName] = []

var _wait := 0.0


func _ready() -> void:
	for source: Signal in [EventBus.quest_tracked, EventBus.quest_updated, EventBus.quest_started, EventBus.quest_completed]:
		source.connect(func(_id: StringName) -> void: _wait = 0.0)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0 and player != null:
		_wait = REFRESH_TIME
		refresh()


func refresh() -> void:
	goals.clear()
	nearest = null
	var wanted := place_of(QuestManager.tracked)
	if wanted != &"":
		_gather_goals(func(mark: MapMark) -> bool: return mark.targets.has(wanted))
		if goals.is_empty() and Level.active != null:
			var next := WORLD.next_area(Level.active.scene_file_path, wanted, GameState.has_flag)
			if next != "":
				_gather_goals(func(mark: MapMark) -> bool: return mark.leads_to == next)
	path = _find_path()
	givers = _find_givers()


## ID của chỗ cần tới cho việc đang dở của nhiệm vụ này; rỗng khi không có.
static func place_of(quest_id: StringName) -> StringName:
	var goal := QuestManager.next_goal(quest_id)
	return &"" if goal == null else place_for(QuestManager.quest(quest_id), goal.objective)


static func place_for(quest: QuestData, objective: QuestObjective) -> StringName:
	if objective.place != &"":
		return objective.place
	return quest.giver if NEEDS_PERSON.has(objective.type) else objective.target


## Khoảng cách trên mặt đất từ người chơi tới dấu này.
func flat_distance(mark: MapMark) -> float:
	var offset := mark.global_position - player.global_position
	return Vector2(offset.x, offset.z).length()


## Ghi mọi dấu đang có mặt mà hợp điều kiện này vào goals, dấu gần nhất vào nearest.
func _gather_goals(fits: Callable) -> void:
	var best := INF
	for mark: MapMark in _marks():
		if not mark.active or not fits.call(mark):
			continue
		goals.append(mark)
		var distance := flat_distance(mark)
		if distance < best:
			best = distance
			nearest = mark


func _marks() -> Array[MapMark]:
	var result: Array[MapMark] = []
	result.assign(get_tree().get_nodes_in_group(MapMark.GROUP))
	return result


func _find_path() -> PackedVector3Array:
	if nearest == null or not player.is_inside_tree():
		return PackedVector3Array()
	var map := player.get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) == 0:
		return PackedVector3Array()
	var goal := nearest.global_position - Vector3.UP * nearest.position.y
	var found := NavigationServer3D.map_get_path(map, player.global_position, goal, true)
	if found.is_empty() or found[-1].distance_to(goal) > PATH_MISS:
		return PackedVector3Array()
	return found


func _find_givers() -> Array[StringName]:
	var result: Array[StringName] = []
	for id: StringName in Database.ids(QuestManager.PREFIX):
		var data := QuestManager.quest(id)
		if data.start_area == &"" and data.giver != &"" and QuestManager.can_start(id):
			result.append(data.giver)
	return result
