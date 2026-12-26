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

@export_group("Né Chuẩn và Phản kích")
## Bị đánh trúng trong khoảng này, tính từ lúc bắt đầu né, là Né Chuẩn.
@export var perfect_window: float
## Tốc độ thời gian khi Né Chuẩn, và chậm trong bao lâu (giây thực).
@export var perfect_slow_scale: float
@export var perfect_slow_duration: float
## Né Chuẩn xong, đòn Đánh trong khoảng này thành Phản kích.
@export var counter_window: float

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

@export_group("Thế và Đoạt Mệnh")
## Phá Thế thì khựng hình và rung chừng này, thay cho số của đòn đánh.
@export var poise_break_hitstop: float
@export var poise_break_shake: float
## Không bị đánh trong khoảng này thì Thế bắt đầu giảm.
@export var poise_decay_delay: float
## Phần Thế tối đa giảm mỗi giây.
@export var poise_decay_rate: float
## Quái tinh anh choáng bao lâu khi bị Phá Thế.
@export var stagger_time_elite: float
## Đứng trong khoảng này quanh địch đang choáng thì Đánh thành Đoạt Mệnh, mét.
@export var execution_range: float
## Đoạt Mệnh bước tới cách địch chừng này, giữa hai tâm, mét.
@export var execution_gap: float

@export_group("Nhắm mục tiêu")
## Tự nhắm mềm: cả góc của hình nón quanh hướng đánh (độ), và tầm (mét).
@export var soft_lock_angle: float
@export var soft_lock_range: float
## Mục tiêu đang khóa xa hơn chừng này (mét) thì nhả khóa.
@export var lock_on_range: float
## Mục tiêu đang khóa khuất tầm nhìn quá chừng này giây thì nhả khóa.
@export var lock_break_time: float

@export_group("Kẻ địch")
## Quái thường trúng đòn thì khựng chừng này.
@export var enemy_hitstun: float
## Góc nhìn, độ.
@export var enemy_view_angle: float
## Cả góc của hình nón trước mặt, độ: người chơi ở trong đó thì quái mới ra đòn.
@export var enemy_aim_angle: float
## Đi tuần tới một điểm thì nghỉ chừng này giây rồi đi tiếp.
@export var enemy_patrol_rest: float
## Nghe tiếng đánh nhau trong chừng này (mét) thì quay sang, nhìn chừng này giây.
@export var enemy_hear_range: float
@export var enemy_listen_time: float
## Phát hiện người chơi thì báo cho quái khác trong chừng này, mét.
@export var enemy_alert_range: float
## Mất dấu người chơi chừng này giây thì quay về chỗ.
@export var enemy_lose_time: float
## Số quái cận chiến, quái đánh xa được ra đòn cùng lúc.
@export var melee_tickets: int
@export var ranged_tickets: int
## Quái cận chiến có vé mà áp sát chừng này giây vẫn chưa ra được đòn thì nhường vé, và nghỉ chừng này
## giây rồi mới xin lại.
@export var enemy_press_time: float
@export var enemy_press_rest: float
## Quái cận chiến chờ lượt thì đi vòng quanh người chơi ở khoảng này, mét.
@export var circle_min: float
@export var circle_max: float
## Quái chết thì chừng này giây sau biến mất.
@export var enemy_corpse_time: float
## Quái cách người chơi xa hơn chừng này thì tắt AI, mét.
@export var enemy_active_range: float
