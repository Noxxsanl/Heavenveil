@tool
class_name BalanceConfig
extends Resource
## Hằng số cân bằng dùng chung (bản v0): docs/du-lieu.md, mục 7. Giá trị nằm ở dòng cùng tên trong
## data/csv/balance.csv, importer ghi ra data/balance.tres; không viết trong code, nên các biến ở đây không
## có giá trị mặc định. Thời gian là giây của thời gian game. Cách dùng từng số: docs/dac-ta/chien-dau.md.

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
@export_range(0.0, 1.0, 0.01) var charge_move_scale: float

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
@export_range(0.0, 1.0, 0.01) var dodge_burst: float
## Quãng lùi khi né không bấm hướng, so với dodge_distance.
@export_range(0.0, 1.0, 0.01) var backstep_scale: float
@export var dodge_stamina: float
## Khung bất tử, tính từ lúc bắt đầu né.
@export var iframes_start: float
@export var iframes_end: float
## Từ mốc này của cú né được Đánh hoặc Né tiếp.
@export var dodge_cancel_from: float
## Tải trọng so với mức tối đa: dưới mốc đầu né nhanh, tới mốc hai né thường, tới mốc ba né nặng, hơn nữa
## là quá tải: không né được, chỉ đi bộ.
@export var dodge_load_limits: Array[float]
## Né nhanh, né nặng: thời lượng, quãng né, bắt đầu và hết bất tử, từ lúc nào được làm việc khác. Các số
## riêng lẻ ở trên là của né thường.
@export var dodge_fast: Array[float]
@export var dodge_heavy: Array[float]
@export var overload_speed: float

@export_group("Né Chuẩn và Phản kích")
## Bị đánh trúng trong khoảng này, tính từ lúc bắt đầu né, là Né Chuẩn.
@export var perfect_window: float
## Tốc độ thời gian khi Né Chuẩn, và chậm trong bao lâu (giây thực).
@export_range(0.0, 1.0, 0.01) var perfect_slow_scale: float
@export var perfect_slow_duration: float
## Né Chuẩn xong, đòn Đánh trong khoảng này thành Phản kích.
@export var counter_window: float

@export_group("Thể Lực")
## Hồi mỗi giây.
@export var stamina_regen: float
## Chờ sau lần tiêu cuối rồi mới hồi.
@export var stamina_regen_delay: float

@export_group("Linh Lực")
## Hồi mỗi giây.
@export var mana_regen: float
## Chờ sau lần tiêu cuối rồi mới hồi.
@export var mana_regen_delay: float

@export_group("Hồ lô")
## Số lượt lúc mới chơi, và nhiều nhất.
@export var flask_start: int
@export var flask_cap: int
## Mỗi lượt hồi chừng này phần Khí Huyết tối đa, trong chừng này giây.
@export_range(0.0, 1.0, 0.01) var flask_heal: float
@export var flask_heal_time: float
## Mỗi Linh Lộ thêm chừng này vào flask_heal, tổng nhiều nhất tới mức này.
@export_range(0.0, 1.0, 0.01) var flask_potency_step: float
@export_range(0.0, 1.0, 0.01) var flask_heal_cap: float
## Nâng hồ lô tới mốc này thì trừ lượt và bắt đầu hồi; trước đó né được để hủy.
@export var flask_commit_time: float
## Cả động tác uống, và tốc độ đi trong lúc uống so với move_speed.
@export var flask_duration: float
@export_range(0.0, 1.0, 0.01) var flask_move_scale: float
## Dùng đan, pháp bảo: tới mốc này thì có tác dụng, và cả động tác.
@export var item_commit_time: float
@export var item_duration: float

@export_group("Linh Đài và chết")
## Từ lúc gục tới lúc phát player_died, rồi màn tối dần trong chừng này giây.
@export var death_time: float
@export var death_fade_time: float
## Cứ chừng này giây lại ghi chỗ đứng an toàn, để đặt Tàn Niệm.
@export var safe_spot_interval: float

@export_group("Trúng đòn")
## Tốc độ thời gian khi khựng hình.
@export_range(0.0, 1.0, 0.01) var hitstop_scale: float
## Người chơi trúng đòn thì choáng nhẹ trong khoảng này.
@export var player_hitstun: float
## Đang choáng nhẹ, từ mốc này được né.
@export var hurt_dodge_from: float
## Hết choáng xong, trong khoảng này đòn kế tiếp không gây choáng lại.
@export var stun_immunity: float

@export_group("Thế và Đoạt Mệnh")
## Phá Thế thì khựng hình và rung chừng này, thay cho số của đòn đánh.
@export var poise_break_hitstop: float
@export_range(0.0, 1.0, 0.01) var poise_break_shake: float
## Không bị đánh trong khoảng này thì Thế bắt đầu giảm.
@export var poise_decay_delay: float
## Phần Thế tối đa giảm mỗi giây.
@export_range(0.0, 1.0, 0.01) var poise_decay_rate: float
## Quái tinh anh, boss choáng bao lâu khi bị Phá Thế.
@export var stagger_time_elite: float
@export var stagger_time_boss: float
## Thế tối đa của boss nhân thêm chừng này sau mỗi lần choáng.
@export var poise_growth: float
## Đứng trong khoảng này quanh địch đang choáng thì Đánh thành Đoạt Mệnh, mét.
@export var execution_range: float
## Đoạt Mệnh bước tới cách địch chừng này, giữa hai tâm, mét.
@export var execution_gap: float

@export_group("Nhắm mục tiêu")
## Tự nhắm mềm: cả góc của hình nón quanh hướng đánh (độ), và tầm (mét).
@export var soft_lock_angle: float
@export var soft_lock_range: float
## Tầm tự nhắm của phép, mét.
@export var spell_lock_range: float
## Mục tiêu đang khóa xa hơn chừng này (mét) thì nhả khóa.
@export var lock_on_range: float
## Mục tiêu đang khóa khuất tầm nhìn quá chừng này giây thì nhả khóa.
@export var lock_break_time: float

@export_group("Kẻ địch")
## Quái thường trúng đòn thì khựng chừng này.
@export var enemy_hitstun: float
## Ma thú đánh trúng người chơi thì hồi chừng này phần Khí Huyết tối đa của nó.
@export var ma_thu_heal: float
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

@export_group("Boss")
## Khoảng thở sau mỗi chuỗi đòn, giây: ngắn nhất và dài nhất, lần lượt cho từng phase.
@export var boss_rest_min: Array[float]
@export var boss_rest_max: Array[float]
## Một chuỗi đòn không gây đòn liên tục quá chừng này giây.
@export var boss_pressure_max: float
## Không dùng một chiêu quá chừng này lần liền.
@export var boss_max_repeat: int
## Trong khoảng thở: chừng này phần số lần đi vòng quanh người chơi ở khoảng circle_min tới circle_max
## mét, còn lại đứng nhìn. Đang đứng nhìn mà người chơi ra xa hơn stand_reach mét thì đi tới gần.
@export_range(0.0, 1.0, 0.01) var boss_circle_chance: float
@export var boss_circle_min: float
@export var boss_circle_max: float
@export var boss_stand_reach: float
## Không có chiêu nào hợp khoảng cách thì tới chỗ cách người chơi chừng này mét, nơi nhiều chiêu dùng
## được nhất.
@export var boss_preferred_range: float
## Đổi phase: bất tử và gầm trong chừng này giây; người chơi đứng trong boss_roar_range mét bị đẩy lùi
## boss_roar_push mét, không mất máu.
@export var boss_phase_time: float
@export var boss_roar_range: float
@export var boss_roar_push: float
## Lội nước sâu: tốc độ chạy và quãng né còn chừng này phần.
@export_range(0.0, 1.0, 0.01) var deep_water_run: float
@export_range(0.0, 1.0, 0.01) var deep_water_dodge: float

@export_group("Thuộc tính và cấp")
## Cấp = tổng tám thuộc tính trừ số này.
@export var level_base: int
## Giá lên từ cấp L = a × L² + b × L + c: lần lượt a, b, c.
@export var level_cost: Array[int]
## Thuộc tính cao nhất tính tới điểm này.
@export var attribute_max: int
## Hai mốc giảm hiệu quả, của Căn Cốt và của bảy thuộc tính còn lại.
@export var can_cot_soft_caps: Array[int]
@export var attr_soft_caps: Array[int]
## Chỉ số dẫn xuất: giá trị ở 0 điểm, rồi mỗi điểm cộng bao nhiêu tới mốc 1, giữa hai mốc, sau mốc 2.
@export var health_growth: Array[float]
@export var mana_growth: Array[float]
@export var stamina_growth: Array[float]
@export var equip_load_growth: Array[float]
## Phòng ngự gốc, chưa tính cấp và giáp.
@export var base_defense: float
## Tốc độ niệm phép: mỗi điểm Thân Pháp trên attribute_neutral cộng chừng này phần, nhiều nhất chừng này.
@export var cast_speed_growth: float
@export var cast_speed_growth_cap: float
## Tỉ lệ rơi đồ: mỗi điểm Cơ Duyên trên attribute_neutral cộng chừng này phần.
@export var item_drop_growth: float
## Điểm thuộc tính chưa cộng cũng chưa trừ gì vào hai chỉ số trên.
@export var attribute_neutral: int

@export_group("Vũ khí")
## Hệ số của từng bậc ăn theo.
@export var scaling_letters: Dictionary[StringName, float]
## Đường cong ăn theo: giá trị ở mốc 1, ở mốc 2 (attr_soft_caps) và ở attribute_max điểm.
@export var scaling_curve: Array[float]
## Hệ số công và cấp cường hóa tối đa của từng phẩm, từ Phàm tới Tiên.
@export var grade_mult: Array[float]
@export var max_enhance: Array[int]
## Mỗi cấp cường hóa thêm chừng này phần công gốc.
@export var enhance_bonus: float
## Thiếu yêu cầu thuộc tính: công và tốc độ đánh còn chừng này phần.
@export_range(0.0, 1.0, 0.01) var unmet_power_mult: float
@export_range(0.0, 1.0, 0.01) var unmet_speed_mult: float
## Đánh tay không: công gốc và bậc ăn theo (QĐ-042).
@export var bare_attack: float
@export var bare_scaling: Dictionary[StringName, StringName]
## Đổi vũ khí: cả động tác, và lúc vũ khí mới nằm trong tay.
@export var swap_duration: float
@export var swap_commit_time: float

@export_group("Pháp và vòng chọn")
## Phép khác hệ với pháp khí, hoặc không đeo pháp khí: công còn chừng này phần.
@export_range(0.0, 1.0, 0.01) var catalyst_mismatch: float
## Vũ khí mang hai chiêu: giữ nút Bí Kỹ quá chừng này giây thì ra chiêu 2.
@export var art_hold: float
## Phục Địa Phù: địch tới gần lá bùa chừng này mét thì nổ; chôn xong chừng này giây mới có tác dụng.
@export var mine_reach: float
@export var mine_arm_time: float
## Giữ nút Pháp quá chừng này giây thì mở vòng chọn; tốc độ thời gian trong lúc mở.
@export var radial_hold: float
@export_range(0.0, 1.0, 0.01) var radial_slow: float
## Chưởng Tâm Lôi không có ai để nhắm thì đánh xuống trước mặt chừng này mét.
@export var blind_strike_range: float
## Định Thân Phù giữ boss chừng này giây, dùng lại trong cùng một trận thì mỗi lần ngắn đi chừng này.
@export var bind_boss_time: float
@export var bind_boss_step: float

@export_group("Hệ")
## Đánh đúng hệ khắc thì sát thương và Thế nhân chừng này.
@export var element_bonus: float
## Kháng hệ nhiều nhất chừng này phần.
@export_range(0.0, 1.0, 0.01) var resist_cap: float

@export_group("Hiệu ứng trạng thái")
## Đòn hệ số 1 cộng chừng này điểm vào thanh tích.
@export var status_build: float
## Vai của người trúng → đầy thanh ở chừng này điểm.
@export var status_threshold: Dictionary[StringName, float]
## Mỗi lần phát tác thì ngưỡng lần sau của kẻ địch nhân chừng này; của người chơi giữ nguyên.
@export var status_growth: float
## Ngừng trúng chừng này giây thì thanh tích bắt đầu cạn, mỗi giây chừng này phần ngưỡng.
@export var status_decay_delay: float
@export_range(0.0, 1.0, 0.01) var status_decay_rate: float
## Mỗi điểm Căn Cốt trên attribute_neutral: điểm tích trúng độc, thiêu đốt nhận vào giảm chừng này phần.
@export var status_resist_growth: float
@export_range(0.0, 1.0, 0.01) var status_resist_growth_cap: float
## Mỗi điểm Cơ Duyên trên attribute_neutral: điểm tích chảy máu, trúng độc gây ra tăng chừng này phần.
@export var status_build_growth: float
@export var status_build_growth_cap: float

@export_group("Kinh tế")
## Bán lại được chừng này phần giá mua.
@export_range(0.0, 1.0, 0.01) var sell_ratio: float
## Linh Thạch của một con quái thường theo Hồi, bắt đầu từ Mở đầu (0).
@export var linh_thach_by_act: Array[int]
## Vai của kẻ địch → nhân thêm chừng này lần.
@export var role_mult: Dictionary[StringName, int]

@export_group("Lò Rèn, Đan Phòng")
## Giá lên từng cấp cường hóa, bắt đầu từ +1: loại đá, số đá, Linh Thạch. Nhập từ tab enhance_costs.
@export var enhance_material: Array[StringName]
@export var enhance_material_count: Array[int]
@export var enhance_linh_thach: Array[int]
## Giá lên từng phẩm, từ Linh tới Thiên: khoáng, số khoáng, lõi, số lõi, Linh Thạch. Nhập từ tab
## grade_up_costs. Tiên phẩm chỉ lên theo truyện.
@export var grade_ore: Array[StringName]
@export var grade_ore_count: Array[int]
@export var grade_core: Array[StringName]
@export var grade_core_count: Array[int]
@export var grade_linh_thach: Array[int]
## Đan hạ, trung, thượng phẩm: độ lớn của hiệu ứng nhân chừng này.
@export var quality_mult: Array[float]
## Mỗi lần luyện, mua, bán nhiều nhất chừng này món.
@export var craft_batch_max: int

@export_group("Rơi đồ, thu thập, Vạn Thú Lục")
## Đồ rơi: tới gần chừng này mét thì nhặt; vừa rơi thì chờ chừng này giây; vật phẩm truyện nằm yên chừng này
## giây rồi tự bay về người chơi.
@export var loot_pick_range: float
@export var loot_pick_delay: float
@export var loot_fly_delay: float
## Hái, đào: tới mốc này thì có đồ, và cả động tác.
@export var gather_commit_time: float
@export var gather_duration: float
## Số con phải hạ để mở mốc 1, 2, 3 của một loài.
@export var bestiary_marks: Array[int]
## Mở mốc 3 thì sát thương lên loài đó thêm chừng này phần.
@export var bestiary_bonus: float

@export_group("Độ khó")
## Mỗi số ứng với một mức trong StatNames.DIFFICULTIES. Sát thương người chơi nhận vào, Khí Huyết của địch,
## cửa sổ Né Chuẩn nhân chừng này.
@export var difficulty_enemy_damage: Dictionary[StringName, float]
@export var difficulty_enemy_health: Dictionary[StringName, float]
@export var difficulty_perfect_window: Dictionary[StringName, float]
## Lượt hồ lô nhiều nhất.
@export var difficulty_flask_cap: Dictionary[StringName, int]
## Chết thì rơi chừng này phần Linh Thạch đang mang.
@export var difficulty_death_loss: Dictionary[StringName, float]
