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


## Đọc lại từ file lưu. Món không còn dữ liệu thì trả về null để nơi đọc bỏ qua. Không ghi phẩm, Bí Kỹ thì
## lấy theo dữ liệu gốc.
static func from_dict(saved: SaveReader) -> ItemInstance:
	var id := saved.id("id")
	var item := Database.get_data(id) as ItemData if Database.has_data(id) else null
	if item == null or saved.whole("uid") <= 0:
		return null
	var instance := create(saved.whole("uid"), item, maxi(saved.whole("count", 1), 1) if item.is_stackable() else 1)
	instance.grade = clampi(saved.whole("grade", item.grade), 0, 5)
	instance.enhance = maxi(saved.whole("enhance"), 0)
	var wanted := saved.id("affinity")
	if Database.has_data(wanted) and Database.get_data(wanted) is AffinityData:
		instance.affinity = wanted
	if saved.has("art"):
		wanted = saved.id("art")
		instance.art_id = wanted if Database.has_data(wanted) and Database.get_data(wanted) is SkillData else &""
	return instance
