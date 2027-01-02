class_name StatNames
## Tên trong code của thuộc tính, hệ, bậc ăn theo và chỉ số nhận được modifier: docs/thuat-ngu.md, mục 3
## và 5; docs/du-lieu.md, mục 6. Importer dùng để bắt lỗi gõ sai trong bảng tính.

## Tám thuộc tính theo thứ tự chuẩn: cột bảng tính, giao diện, file lưu đều theo thứ tự này.
const ATTRIBUTES: Array[StringName] = [
	&"can_cot", &"than_thuc", &"nai_luc", &"luc_dao", &"than_phap", &"ngo_tinh", &"tin_niem", &"co_duyen",
]
## Khóa ăn theo của Đoạn Kiếm: lấy thuộc tính cao nhất của người chơi.
const HIGHEST := &"cao_nhat"
## Bậc ăn theo từ thấp tới cao; thăng phẩm là lên một nấc.
const LETTERS: Array[StringName] = [&"E", &"D", &"C", &"B", &"A", &"S"]
const ELEMENTS: Array[StringName] = [
	&"vat_ly", &"kim", &"moc", &"thuy", &"hoa", &"tho", &"thanh", &"huyet",
]
const WEAPON_TYPES: Array[StringName] = [&"kiem", &"dai_dao", &"con", &"thuong", &"song_doan"]
## Ô mang đồ (docs/dac-ta/trang-bi-va-che-tao.md, mục 2).
const EQUIP_SLOTS: Array[StringName] = [
	&"weapon_1", &"weapon_2", &"catalyst", &"head", &"body", &"arms", &"legs",
	&"talisman_1", &"talisman_2", &"talisman_3", &"talisman_4",
]
## Độ khó, từ dễ tới khó (docs/du-lieu.md, mục 5.11).
const DIFFICULTIES: Array[StringName] = [&"pham_nhan", &"tu_si", &"nghich_thien"]
## Kháng theo hệ: tên chỉ số là resist_ cộng tên hệ. Gốc bằng 0, nên modifier phải là cộng phẳng.
const RESISTS: Array[StringName] = [
	&"resist_kim", &"resist_moc", &"resist_thuy", &"resist_hoa", &"resist_tho", &"resist_huyet",
]
## Kháng hiệu ứng trạng thái theo hệ: điểm tích nhận vào giảm chừng này phần. Gốc bằng 0 như RESISTS; kháng
## hệ cũng giảm điểm tích, hai phần cộng lại.
const STATUS_RESISTS: Array[StringName] = [
	&"status_resist_kim", &"status_resist_moc", &"status_resist_thuy", &"status_resist_hoa",
	&"status_resist_tho", &"status_resist_huyet",
]
## Điểm tích hiệu ứng trạng thái gây ra theo hệ; gốc 1,0.
const STATUS_BUILDS: Array[StringName] = [
	&"status_build_kim", &"status_build_moc", &"status_build_thuy", &"status_build_hoa",
	&"status_build_tho", &"status_build_huyet",
]
## Giá trị tính từ thuộc tính, cấp và giáp.
const DERIVED: Array[StringName] = [
	&"max_health", &"max_mana", &"max_stamina", &"max_equip_load", &"defense",
]
## Hệ số có gốc 1,0; thường nhận modifier phần trăm.
const MULTIPLIERS: Array[StringName] = [
	&"damage_mult", &"physical_damage_mult", &"counter_damage_mult", &"poise_damage_mult",
	&"basic_damage_mult", &"skill_damage_mult",
	&"damage_taken_mult", &"stamina_regen_mult", &"dodge_stamina_mult", &"dodge_distance_mult",
	&"mana_on_hit_mult", &"art_mana_cost_mult", &"perfect_window_mult", &"charge_time_mult",
	&"cast_speed_mult", &"flask_heal_mult", &"linh_thach_drop_mult", &"item_drop_mult",
]
## Số lượt hồ lô cộng thêm vào số của GameState; gốc bằng 0.
const FLASK_MAX := &"flask_max"


## Mọi chỉ số nhận được modifier.
static func all_stats() -> Array[StringName]:
	var result: Array[StringName] = []
	for group: Array[StringName] in [
		ATTRIBUTES, DERIVED, RESISTS, MULTIPLIERS, STATUS_RESISTS, STATUS_BUILDS,
	]:
		result.append_array(group)
	result.append(FLASK_MAX)
	return result


## Chỉ số có gốc bằng 0: modifier phải cộng phẳng, vì phần trăm của 0 vẫn là 0.
static func starts_at_zero(stat: StringName) -> bool:
	return RESISTS.has(stat) or STATUS_RESISTS.has(stat) or stat == FLASK_MAX


## Hệ số có gốc 1,0: modifier phải viết phần trăm.
static func is_multiplier(stat: StringName) -> bool:
	return MULTIPLIERS.has(stat) or STATUS_BUILDS.has(stat)
