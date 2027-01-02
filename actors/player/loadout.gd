class_name Loadout
extends Node
## Đồ người chơi đang mặc, đọc từ GameState (docs/dac-ta/trang-bi-va-che-tao.md, mục 2 đến 5): đưa modifier
## vào StatsComponent, chọn bộ chiêu, Bí Kỹ, kiểu né, và tính mọi con số của vũ khí với pháp khí. Player gọi
## refresh() khi nhân vật hoặc trang bị đổi.

## Đồ, vũ khí đang cầm hoặc chỉ số vừa đổi; mọi biến ở đây đã là của bộ mới.
signal changed

## Nguồn của modifier là tiền tố này cộng tên ô.
const SOURCE_PREFIX := "equip:"
## Loại đòn, để biết chỉ số nào nhân vào: đòn thường là combo, tụ lực, Phản kích; chiêu là Bí Kỹ, phép. Đoạt
## Mệnh không thuộc loại nào.
const BASIC := &"basic_damage_mult"
const SKILL := &"skill_damage_mult"
const EXECUTION := &""

@export var stats: StatsComponent
@export var inner: InnerArtComponent
@export var balance: BalanceConfig
@export var movesets: Array[MovesetData] = []
## Chỗ treo mô hình vũ khí ở hai tay. Mỗi node con tên là một weapon_type, chỉ loại đang cầm hiện ra.
@export var racks: Array[Node3D] = []

## Vũ khí đang cầm, lúc nào cũng có: ô trống thì là tay không, và instance bằng null.
var weapon: WeaponData
var instance: ItemInstance
## Phú Linh, pháp khí; null là không có.
var affinity: AffinityData
var catalyst: CatalystData
## Chiêu 1 và chiêu 2 của nút Bí Kỹ. Vũ khí chỉ lắp một Bí Kỹ thì nó là chiêu 1, dù nằm ở ô nào.
var art: SkillData
var art_2: SkillData
var moveset: MovesetData
## Tổng trọng lượng đang mang.
var weight := 0.0

# Tạo một lần, vì nơi khác so sánh vũ khí bằng chính đối tượng này
var _bare: WeaponData


func refresh() -> void:
	if _bare == null:
		_bare = StatScaling.bare_hands(balance)
	weight = weight_of(GameState.equipment)
	instance = GameState.weapon_in_hand()
	weapon = weapon_at(instance)
	affinity = null if instance == null else instance.affinity_data()
	art = null if instance == null else instance.art()
	art_2 = null if instance == null else instance.art_2()
	if art == null:
		art = art_2
		art_2 = null
	var worn_catalyst := GameState.equipped(&"catalyst")
	catalyst = null if worn_catalyst == null else worn_catalyst.data() as CatalystData
	moveset = _moveset_of(weapon)
	for rack: Node3D in racks:
		for model: Node in rack.get_children():
			(model as Node3D).visible = model.name == weapon.weapon_type
	# Chỉ số đổi sau cùng: ai nghe stats_changed cũng thấy đồ mới
	stats.replace_sources(SOURCE_PREFIX, sources_of(GameState.equipment))
	changed.emit()


func is_bare_handed() -> bool:
	return instance == null


## Vũ khí của món này; null thì là tay không.
func weapon_at(item: ItemInstance) -> WeaponData:
	return _bare if item == null else item.data() as WeaponData


# --- Tính cho một bộ đồ bất kỳ, để màn trang bị xem trước ---


## Modifier của bộ đồ này, theo nguồn. equipment: ô → uid.
static func sources_of(equipment: Dictionary[StringName, int]) -> Dictionary[StringName, Array]:
	var sources: Dictionary[StringName, Array] = {}
	for slot: StringName in equipment:
		var item := GameState.inventory.find(equipment[slot]).data()
		sources[StringName(SOURCE_PREFIX + slot)] = item.equip_modifiers()
	return sources


static func weight_of(equipment: Dictionary[StringName, int]) -> float:
	var total := 0.0
	for slot: StringName in equipment:
		total += GameState.inventory.find(equipment[slot]).data().weight
	return total


# --- Tải trọng ---


## Kiểu né theo tải trọng: tên trong StatScaling.LOAD_KINDS.
func load_kind() -> StringName:
	return StatScaling.load_kind(weight, stats.value(&"max_equip_load"), balance)


func is_overloaded() -> bool:
	return load_kind() == &"qua_tai"


# --- Vũ khí ---


## Sức công lúc này. Tính lại mỗi lần hỏi, vì thuộc tính đổi được giữa trận.
func attack_power() -> float:
	return power_of(weapon, instance)


## Sức công của một vũ khí bất kỳ nếu nhân vật này cầm; item null là bản gốc. with: bộ chỉ số khác, để
## xem trước.
func power_of(data: WeaponData, item: ItemInstance, with := stats) -> float:
	if item == null:
		return with.weapon_power(data)
	return with.weapon_power(data, item.grade, item.enhance, item.affinity_data())


## Hệ của đòn đánh: theo Phú Linh, không có thì theo vũ khí.
func element() -> StringName:
	return affinity.element if affinity != null and affinity.element != &"" else weapon.element


## Tốc độ các đòn bằng vũ khí, 1 là bình thường.
func attack_speed() -> float:
	var speed := 1.0 if missing().is_empty() else balance.unmet_speed_mult
	return speed * (affinity.attack_speed_mult if affinity != null else 1.0)


## Các thuộc tính vũ khí đang cầm đòi mà nhân vật còn thiếu.
func missing() -> Array[StringName]:
	return stats.unmet(weapon.requirements)


## Hệ số nhân thêm vào một đòn. kind: BASIC, SKILL hoặc EXECUTION. with_weapon: đòn bằng vũ khí thì tính cả
## Phú Linh; phép thì không.
func strike_bonus(
		strike_element: StringName, kind: StringName, is_counter: bool, with_weapon: bool) -> StrikeBonus:
	var bonus := StrikeBonus.new()
	bonus.damage_mult = stats.value(&"damage_mult") * inner.rage_mult()
	if kind != EXECUTION:
		bonus.damage_mult *= stats.value(kind)
	bonus.poise_mult = stats.value(&"poise_damage_mult")
	bonus.mastered = GameState.mastered_species()
	bonus.mastery_mult = 1.0 + balance.bestiary_bonus
	for stat: StringName in StatNames.STATUS_BUILDS:
		bonus.status_mults[StringName(stat.trim_prefix("status_build_"))] = stats.value(stat)
	if strike_element == &"vat_ly":
		bonus.damage_mult *= stats.value(&"physical_damage_mult")
	if is_counter:
		bonus.damage_mult *= stats.value(&"counter_damage_mult")
	if with_weapon and affinity != null:
		bonus.poise_mult *= affinity.poise_mult
		bonus.bane_family = affinity.bane_family
		bonus.bane_mult = affinity.bane_mult
	return bonus


# --- Phép ---


func spell_power(spell: SkillData) -> float:
	return stats.spell_power(spell, catalyst)


## Tốc độ niệm, 1 là bình thường.
func cast_speed() -> float:
	var speed := stats.value(&"cast_speed_mult")
	if catalyst != null and not stats.unmet(catalyst.requirements).is_empty():
		speed *= balance.unmet_speed_mult
	return speed


## Câu báo vì sao không niệm được phép này; rỗng là niệm được. Không xét Linh Lực.
func spell_refusal(spell: SkillData) -> String:
	var lacking := stats.unmet(spell.requirements)
	if not lacking.is_empty():
		return tr("Chưa đủ %s") % tr(StatText.ATTRIBUTES[lacking[0]])
	if GameState.dao_tam < spell.dao_tam_min or GameState.dao_tam > spell.dao_tam_max:
		return tr("Đạo Tâm chưa hợp với phép này")
	return ""


func _moveset_of(data: WeaponData) -> MovesetData:
	for candidate: MovesetData in movesets:
		if candidate.id == data.moveset:
			return candidate
	push_error("Loadout: không có bộ chiêu %s của %s" % [data.moveset, data.id])
	return movesets[0]
