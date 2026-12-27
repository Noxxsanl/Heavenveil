class_name ItemInstance
extends RefCounted
## Một món cụ thể trong túi (docs/kien-truc.md, mục 10): trỏ tới dữ liệu gốc bằng ID, giữ những gì riêng của
## món đó. Chỉ GameState được sửa. Ghi vào file lưu bằng to_dict().

## Số của món, tăng dần từ 1, không dùng lại.
var uid := 0
var data_id: StringName
## Số món trong chồng; đồ không gộp chồng thì luôn bằng 1.
var count := 1
## Phẩm hiện tại, 0 tới 5.
var grade := 0
## Cấp cường hóa.
var enhance := 0
## ID kiểu Phú Linh; rỗng là chưa phú linh.
var affinity: StringName
## Bí Kỹ đang lắp trên vũ khí; rỗng là không có.
var art_id: StringName


static func create(item_uid: int, item: ItemData, amount := 1, item_grade := -1) -> ItemInstance:
	var instance := ItemInstance.new()
	instance.uid = item_uid
	instance.data_id = item.id
	instance.count = amount
	instance.grade = item.grade if item_grade < 0 else item_grade
	if item is WeaponData:
		instance.art_id = (item as WeaponData).default_art
	return instance


func data() -> ItemData:
	return Database.get_data(data_id) as ItemData


## Kiểu Phú Linh; null là chưa phú linh.
func affinity_data() -> AffinityData:
	return null if affinity == &"" else Database.get_data(affinity) as AffinityData


## Bí Kỹ đang lắp; null là không có.
func art() -> SkillData:
	return null if art_id == &"" else Database.get_data(art_id) as SkillData


func to_dict() -> Dictionary:
	return {
		"uid": uid, "id": String(data_id), "count": count, "grade": grade, "enhance": enhance,
		"affinity": String(affinity), "art": String(art_id),
	}


## Đọc lại từ file lưu. JSON trả số nguyên về dạng số thực nên phải đổi kiểu. Món không còn dữ liệu thì trả
## về null để nơi đọc bỏ qua.
static func from_dict(saved: Dictionary) -> ItemInstance:
	var id := StringName(saved.get("id", ""))
	if not Database.has_data(id) or Database.get_data(id) is not ItemData:
		return null
	var instance := ItemInstance.new()
	instance.uid = int(saved.get("uid", 0))
	instance.data_id = id
	instance.count = maxi(int(saved.get("count", 1)), 1)
	instance.grade = clampi(int(saved.get("grade", 0)), 0, 5)
	instance.enhance = maxi(int(saved.get("enhance", 0)), 0)
	instance.affinity = _known(saved.get("affinity", ""))
	instance.art_id = _known(saved.get("art", ""))
	return instance


static func _known(id: String) -> StringName:
	return StringName(id) if Database.has_data(StringName(id)) else &""
