class_name BalanceConfig
extends Resource
## Hằng số cân bằng dùng chung (bản v0): docs/du-lieu.md, mục 7. Giá trị nằm trong
## data/balance.tres, không viết trong code; từ S7 importer CSV ghi đè file đó.
## Mỗi key thêm vào đây khi sprint đầu tiên cần tới nó, đúng tên trong du-lieu.md.

## Tốc độ chạy, m/giây.
@export var move_speed: float
