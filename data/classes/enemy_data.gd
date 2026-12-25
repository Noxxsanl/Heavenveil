class_name EnemyData
extends Resource
## Chỉ số một loại kẻ địch: docs/du-lieu.md, mục 4.12. S3 mới có ba chỉ số bù nhìn cần; cột khác thêm
## vào khi S4 làm quái. Tới S6 tạo tay; từ S7 importer CSV ghi đè, nên giữ đúng tên cột.

@export var id: StringName
## Tên hiển thị.
@export var name: String

## Khí Huyết tối đa.
@export var health := 1.0
@export var defense := 0.0
## Sức công: sát thương thô = sức công × hệ số đòn.
@export var attack_power := 0.0
