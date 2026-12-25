class_name BalanceConfig
extends Resource
## Hằng số cân bằng dùng chung (bản v0): docs/du-lieu.md, mục 7. Giá trị nằm trong
## data/balance.tres, không viết trong code; từ S7 importer CSV ghi đè file đó.
## Mỗi key thêm vào đây khi sprint đầu tiên cần tới nó, đúng tên trong du-lieu.md. Thời gian là giây
## của thời gian game. Cách dùng từng số: docs/dac-ta/chien-dau.md.

## Tốc độ chạy, m/giây.
@export var move_speed: float

@export_group("Bộ đệm và tụ lực")
## Bộ đệm phím: bấm sớm chừng này vẫn được nhận.
@export var input_buffer: float
## Giữ nút Đánh quá mức này là tụ lực.
@export var charge_threshold: float
## Giữ tới mức này là tụ lực đầy.
@export var charge_max_time: float
## Tốc độ đi khi đang tụ lực, so với move_speed.
@export var charge_move_scale: float

@export_group("Ra đòn")
## Bước tiến, và tư thế đứng chờ khi còn giữ nút Đánh, bắt đầu trước khung hiệu lực chừng này khung.
@export var swing_lead_f: int
## Vừa chạy vừa ra đòn thì tốc độ đang có giảm chừng này mỗi giây, m/giây².
@export var attack_braking: float

@export_group("Né")
@export var dodge_duration: float
## Quãng né có hướng, mét.
@export var dodge_distance: float
## Phần quãng né dồn về đầu: 0 là đi đều, 1 là tới cuối cú né thì dừng hẳn.
@export var dodge_burst: float
## Quãng lùi khi né không bấm hướng, so với dodge_distance.
@export var backstep_scale: float
@export var dodge_stamina: float
## Khung bất tử, tính từ lúc bắt đầu né.
@export var iframes_start: float
@export var iframes_end: float
## Từ mốc này của cú né được Đánh hoặc Né tiếp.
@export var dodge_cancel_from: float

@export_group("Thể Lực")
## Hồi mỗi giây.
@export var stamina_regen: float
## Chờ sau lần tiêu cuối rồi mới hồi.
@export var stamina_regen_delay: float

@export_group("Trúng đòn")
## Tốc độ thời gian khi khựng hình.
@export var hitstop_scale: float
## Người chơi trúng đòn thì choáng nhẹ trong khoảng này.
@export var player_hitstun: float
## Đang choáng nhẹ, từ mốc này được né.
@export var hurt_dodge_from: float
## Hết choáng xong, trong khoảng này đòn kế tiếp không gây choáng lại.
@export var stun_immunity: float
