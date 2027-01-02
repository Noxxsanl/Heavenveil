extends Node
## Autoload Database: tra dữ liệu theo ID (docs/kien-truc.md, mục 10). Danh sách file nằm ở
## data/index.tres do importer ghi, vì trong bản build quét thư mục ra tên file khác. Resource trả về là
## bản dùng chung, chỉ đọc; cần sửa thì duplicate().

const INDEX_PATH := "res://data/index.tres"

# ID → đường dẫn, theo thứ tự trong bảng tính
var _paths: Dictionary[StringName, String] = {}
var _cache: Dictionary[StringName, Resource] = {}
# Hệ → hiệu ứng trạng thái của nó
var _statuses: Dictionary[StringName, StatusData] = {}


func _ready() -> void:
	var index := load(INDEX_PATH) as DataIndex
	if index == null:
		push_error("Database: không đọc được %s, hãy chạy lại importer" % INDEX_PATH)
		return
	use_index(index)


## Đổi sang danh sách khác; bài thử dùng.
func use_index(index: DataIndex) -> void:
	_paths.clear()
	_cache.clear()
	_statuses.clear()
	for path: String in index.paths:
		_paths[StringName(path.get_file().get_basename())] = path
	# Nạp sẵn: đợi tới nhát chém đầu tiên mới nạp thì nhát đó khựng mất một khung hình
	for id: StringName in ids("sta_"):
		var status := get_data(id) as StatusData
		_statuses[status.element] = status


func has_data(id: StringName) -> bool:
	return _paths.has(id)


## Dữ liệu của ID này, đổi kiểu bằng as: Database.get_data(&"wpn_thanh_phong_kiem") as WeaponData. ID
## không có thì báo lỗi và trả về null.
func get_data(id: StringName) -> Resource:
	if _cache.has(id):
		return _cache[id]
	if not _paths.has(id):
		push_error("Database: không có %s; thêm vào bảng tính rồi chạy lại importer" % id)
		return null
	var resource := load(_paths[id])
	if resource != null:
		_cache[id] = resource
	return resource


## Mọi ID có tiền tố này ("wpn_", "org_"), theo thứ tự trong bảng tính.
func ids(prefix: String) -> Array[StringName]:
	var result: Array[StringName] = []
	for id: StringName in _paths:
		if id.begins_with(prefix):
			result.append(id)
	return result


## Hiệu ứng trạng thái mà đòn hệ này gây ra; null là hệ không gây hiệu ứng nào (vật lý, Thánh).
func status_of(element: StringName) -> StatusData:
	return _statuses.get(element)
