class_name WaveSet
extends Resource
## Các đợt quái và nhịp nghỉ của Thí Luyện. WaveDirector đọc.

@export var waves: Array[WaveData] = []
## Hết danh sách thì quay lại từ đợt này (đợt đầu là 1).
@export_range(1, 50, 1) var loop_from := 1
## Hết chừng này giây thì xong lượt, sau khi đánh nốt đợt đang dở. Giờ nghỉ cũng tính.
@export_range(10.0, 3600.0, 10.0, "suffix:s") var duration := 600.0

@export_group("Nhịp")
## Thở trước đợt đầu, để đọc bảng gợi ý phím; và giữa hai đợt.
@export_range(0.0, 60.0, 0.5, "suffix:s") var first_rest := 10.0
@export_range(0.0, 60.0, 0.5, "suffix:s") var rest_time := 8.0
## Hai con ra cách nhau chừng này: đỡ dồn việc dựng quái vào một khung hình, và kịp nhìn ra chúng.
@export_range(0.05, 5.0, 0.05, "suffix:s") var spawn_step := 0.35
## Quái chỉ ra ở chỗ cách người chơi ít nhất chừng này.
@export_range(0.0, 30.0, 0.5, "suffix:m") var spawn_distance := 7.0

@export_group("Quái trong sân")
## Thay cho tầm phát hiện và tầm rời chỗ của từng loài: vào sân là đánh tới cùng, không bỏ về.
@export_range(0.0, 200.0, 1.0, "suffix:m") var detect_range := 40.0
@export_range(0.0, 200.0, 1.0, "suffix:m") var leash_range := 80.0
