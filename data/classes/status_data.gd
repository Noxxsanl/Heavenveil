@tool
class_name StatusData
extends Resource
## Một hiệu ứng trạng thái: đòn mang hệ nào thì dồn thanh tích của hiệu ứng hệ đó, đầy thì phát tác
## (docs/dac-ta/chien-dau.md, mục 16; docs/du-lieu.md, mục 4.17). StatusEffectComponent giữ thanh và đếm giờ,
## nhân vật trúng hiệu ứng tự áp các con số ở đây lên mình.

@export var id: StringName
## Tên hiển thị.
@export var name: String
@export_multiline var description: String
@export var icon: Texture2D
## Đòn hệ này thì tích.
@export_custom(PROPERTY_HINT_ENUM, "kim,moc,thuy,hoa,tho,huyet") var element: StringName = &"kim"
## Màu của thanh tích, và màu chớp trên người lúc phát tác.
@export var color := Color.WHITE
## Tiếng lúc phát tác.
@export var sound: AudioStream
## Kéo dài bao lâu; 0 là xảy ra rồi hết ngay.
@export_range(0.0, 120.0, 0.5, "suffix:s") var duration := 0.0
## Vai của người trúng → phần Khí Huyết tối đa bị lấy, tính cho cả thời gian kéo dài.
@export var health_loss: Dictionary[StringName, float] = {}
## Trong lúc kéo dài, phòng ngự còn chừng này phần.
@export_range(0.0, 1.0, 0.01) var defense_mult := 1.0
## Như trên, cho tốc độ đi. Với kẻ địch thì cả tốc độ xoay và hồi chiêu.
@export_range(0.1, 1.0, 0.01) var speed_mult := 1.0
## Như trên, cho tốc độ hồi Thể Lực của người chơi.
@export_range(0.0, 1.0, 0.01) var stamina_regen_mult := 1.0

@export_group("Xảy ra một lần")
## Cộng ngay chừng này phần Thế tối đa.
@export_range(0.0, 1.0, 0.01) var poise_part := 0.0
## Kẻ địch không có thanh Thế thì choáng chừng này.
@export_range(0.0, 10.0, 0.1, "suffix:s") var stun_time := 0.0
## Người chơi mất ngay chừng này phần Thể Lực tối đa.
@export_range(0.0, 1.0, 0.01) var stamina_part := 0.0
