@tool
class_name DataIndex
extends Resource
## Danh sách file dữ liệu để Database tra theo ID (docs/kien-truc.md, mục 10). Importer ghi
## data/index.tres, không sửa tay. ID là tên file không đuôi; thứ tự theo dòng trong bảng tính, nên màn
## chọn xuất thân, cửa hàng cứ thế mà xếp.

@export var paths: Array[String] = []
