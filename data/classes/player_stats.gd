class_name PlayerStats
extends Resource
## Chỉ số tạm của người chơi, dùng tới khi có StatsComponent (S7) rồi xóa. Số trong
## data/player_stats.tres là của Kiếm Khách cấp 8 cầm Thanh Phong Kiếm phẩm Phàm +0, tính theo
## docs/du-lieu.md, mục 5.3 và 5.4.

@export var max_health := 1.0
@export var max_stamina := 1.0
## Linh Lực tối đa, theo Thần Thức.
@export var max_mana := 1.0
@export var defense := 0.0
## Công của vũ khí đang cầm.
@export var attack_power := 0.0
