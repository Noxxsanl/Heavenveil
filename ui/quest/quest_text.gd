class_name QuestText
extends RefCounted
## Chữ và hình của nhiệm vụ, dùng chung cho nhật ký và dòng nhắc trên HUD.

const KINDS: Dictionary[StringName, String] = {
	&"chinh": "Chủ tuyến", &"dao_lo": "Đạo lộ", &"huynh_de": "Huynh đệ", &"phu": "Phụ tuyến",
	&"lap": "Lặp lại", &"di_tich": "Di tích",
}
const ICONS: Dictionary[StringName, Texture2D] = {
	&"chinh": preload("res://art/ui/icon_nhiem_vu_chinh.png"),
	&"huynh_de": preload("res://art/ui/icon_nhiem_vu_huynh_de.png"),
}
const OTHER_ICON := preload("res://art/ui/icon_nhiem_vu_phu.png")


static func icon(quest: QuestData) -> Texture2D:
	return ICONS.get(quest.kind, OTHER_ICON)


## Nhiệm vụ thuộc phần nào của truyện.
static func chapter(quest: QuestData) -> String:
	if quest.is_trial:
		return TranslationServer.translate("Bản đồ thử")
	if quest.act == 0:
		return TranslationServer.translate("Mở đầu")
	return TranslationServer.translate("Hồi %d") % quest.act


## Phần của truyện kèm chỗ đang làm tới: "Mở đầu · bước 2/6". Bước là null khi nhiệm vụ không còn làm.
static func progress(quest: QuestData, stage: QuestStage) -> String:
	if stage == null:
		return chapter(quest)
	return TranslationServer.translate("%s · bước %d/%d") % [
			chapter(quest), quest.stages.find(stage) + 1, quest.stages.size()]


## Mục tiêu kèm tiến độ: "Hạ lính Chấp Pháp 1/3". Chỉ phải làm một lần thì không ghi số.
static func goal(target: QuestManager.Goal) -> String:
	var hint := TranslationServer.translate(target.objective.hint)
	if target.objective.count == 1:
		return hint
	return "%s %d/%d" % [hint, target.current, target.objective.count]


## Phần thưởng ghi trong nhiệm vụ, mỗi thứ một dòng. Phần được thêm tùy lựa chọn thì không ghi ở đây.
static func rewards(quest: QuestData) -> String:
	var parts: PackedStringArray = []
	if quest.reward_linh_thach > 0:
		parts.append(TranslationServer.translate("%s Linh Thạch") % StatText.number(quest.reward_linh_thach))
	for id: StringName in quest.reward_items:
		parts.append("%s ×%d" % [
				TranslationServer.translate((Database.get_data(id) as ItemData).name), quest.reward_items[id]])
	for id: StringName in quest.reward_reputation:
		parts.append(TranslationServer.translate("Danh vọng %s %+d") % [
				TranslationServer.translate((Database.get_data(id) as FactionData).name),
				quest.reward_reputation[id]])
	return "\n".join(parts)
