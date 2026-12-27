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
