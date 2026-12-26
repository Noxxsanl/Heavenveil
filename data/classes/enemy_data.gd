class_name EnemyData
extends Resource
## Chỉ số một loại kẻ địch: docs/du-lieu.md, mục 4.12. Tới S6 tạo tay; từ S7 importer CSV ghi đè,
## nên giữ đúng tên cột. Cột nào chưa có ở đây thì thêm khi sprint đầu tiên cần tới nó.

@export var id: StringName
## Tên hiển thị.
@export var name: String
## Vai, quyết định Linh Thạch rơi: thường, tinh anh, thú vương, boss.
@export_custom(PROPERTY_HINT_ENUM, "thuong,tinh_anh,thu_vuong,boss") var role: StringName = &"thuong"
## Hồi; 0 là Mở đầu.
@export_range(0, 5, 1) var act := 1
## Linh Thạch rơi; 0 là tự tính theo Hồi và vai.
@export var linh_thach := 0
## Hệ khắc nó, dùng từ S7.
@export var weakness: StringName = &""
## Boss: Khí Huyết còn dưới tỉ lệ này thì sang phase kế. Phần tử đầu là ngưỡng sang phase 2.
@export var phase_thresholds: Array[float] = []

@export_group("Chỉ số")
## Khí Huyết tối đa.
@export var health := 1.0
@export var defense := 0.0
## Sức công: sát thương thô = sức công × hệ số đòn.
@export var attack_power := 0.0
## Thế tối đa; 0 là không có thanh Thế (quái thường).
@export var poise := 0.0

@export_group("Di chuyển")
@export_range(0.0, 20.0, 0.1, "suffix:m/s") var walk_speed := 0.0
@export_range(0.0, 20.0, 0.1, "suffix:m/s") var run_speed := 0.0
## Phát hiện người chơi trong chừng này.
@export_range(0.0, 50.0, 0.5, "suffix:m") var detect_range := 0.0
## Rời chỗ đứng xa hơn chừng này thì quay về.
@export_range(0.0, 100.0, 0.5, "suffix:m") var leash_range := 0.0

@export_group("Đánh xa")
## Khoảng cách muốn giữ với người chơi; 0 là quái cận chiến.
@export_range(0.0, 50.0, 0.5, "suffix:m") var keep_min := 0.0
@export_range(0.0, 50.0, 0.5, "suffix:m") var keep_max := 0.0
## Người chơi tới gần dưới mức này thì lùi, mỗi lần dài nhất retreat_time, tối đa retreat_limit lần rồi
## mới đánh gần.
@export_range(0.0, 50.0, 0.5, "suffix:m") var retreat_range := 0.0
@export_range(0.0, 20.0, 0.1, "suffix:m/s") var retreat_speed := 0.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var retreat_time := 0.0
@export_range(0, 10, 1) var retreat_limit := 0

@export_group("Chiêu")
@export var attacks: Array[AttackData] = []


## Linh Thạch rơi khi bị hạ (docs/du-lieu.md, mục 5.9).
func linh_thach_reward(balance: BalanceConfig) -> int:
	if linh_thach > 0:
		return linh_thach
	return balance.linh_thach_by_act[act] * balance.role_mult.get(role, 1)


## Quái đánh xa giữ khoảng cách và dùng vé đánh xa.
func is_ranged() -> bool:
	return keep_max > 0.0
