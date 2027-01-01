@tool
class_name QuestData
extends Resource
## Một nhiệm vụ: docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 1. Tạo ngay trong editor thành
## data/quests/qst_<…>.tres, các bước là sub-resource nằm trong cùng file; xong thì chạy lại importer để
## nhiệm vụ có trong data/index.tres. Tiến độ do QuestManager giữ.

@export var id: StringName
@export var title: String
@export_multiline var summary: String
@export_custom(PROPERTY_HINT_ENUM, "chinh,dao_lo,huynh_de,phu,lap,di_tich") var kind: StringName = &"phu"
## Phe của nhiệm vụ; trống nếu không thuộc phe nào.
@export var faction: StringName
## NPC giao nhiệm vụ (NpcData).
@export var giver: StringName
## Hồi; 0 là Mở đầu.
@export_range(0, 5, 1) var act := 1
## Nhiệm vụ của bản đồ thử, không thuộc Hồi nào: nhật ký ghi "Bản đồ thử" thay cho số Hồi.
@export var is_trial := false

@export_group("Điều kiện mở")
@export var requires_flags: Array[StringName] = []
@export var blocked_by_flags: Array[StringName] = []
@export var requires_quests: Array[StringName] = []
@export_range(-100, 100, 1) var dao_tam_min := -100
@export_range(-100, 100, 1) var dao_tam_max := 100
## Vào khu này thì tự nhận, không cần ai giao; trống là phải nhận qua thoại. Dành cho chủ tuyến.
@export var start_area: StringName

@export_group("Nội dung")
@export var stages: Array[QuestStage] = []

@export_group("Khi xong")
@export_range(0, 1000000, 1) var reward_linh_thach := 0
## ID vật phẩm → số lượng.
@export var reward_items: Dictionary[StringName, int] = {}
## ID phe → số bậc cộng thêm.
@export var reward_reputation: Dictionary[StringName, int] = {}
@export var flags_on_complete: Array[StringName] = []


## Bước có ID này; null nếu không có.
func stage(stage_id: StringName) -> QuestStage:
	for each: QuestStage in stages:
		if each.id == stage_id:
			return each
	return null
