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
## Bí Kỹ ở ô 1 và ô 2 của vũ khí; rỗng là ô trống.
var art_id: StringName
var art_2_id: StringName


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


## Bí Kỹ ở ô 1; null là ô trống.
func art() -> SkillData:
	return null if art_id == &"" else Database.get_data(art_id) as SkillData


## Bí Kỹ ở ô 2; null là ô trống.
func art_2() -> SkillData:
	return null if art_2_id == &"" else Database.get_data(art_2_id) as SkillData


## ID Bí Kỹ ở ô này, slot là 0 hoặc 1; rỗng là ô trống.
func art_at(slot: int) -> StringName:
	return art_id if slot == 0 else art_2_id


func put_art(slot: int, id: StringName) -> void:
	if slot == 0:
		art_id = id
	else:
		art_2_id = id


func to_dict() -> Dictionary:
	return {
		"uid": uid, "id": String(data_id), "count": count, "grade": grade, "enhance": enhance,
		"affinity": String(affinity), "art": String(art_id), "art_2": String(art_2_id),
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
		instance.art_id = _known_art(saved.id("art"))
	instance.art_2_id = _known_art(saved.id("art_2"))
	if instance.art_2_id == instance.art_id:
		instance.art_2_id = &""
	return instance


## ID này nếu còn là một Bí Kỹ trong game; không thì rỗng.
static func _known_art(id: StringName) -> StringName:
	return id if Database.has_data(id) and Database.get_data(id) is SkillData else &""
