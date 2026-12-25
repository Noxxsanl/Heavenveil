class_name GraphicsPreset
extends Resource
## Một mức chất lượng hình ảnh (S2-04). File: data/graphics/thap.tres (GPU tích hợp) và chuan.tres
## (GTX 1650). LevelLook áp vào cảnh; từ S6, Settings chọn mức theo khóa video/preset. Các mức khác
## nhau ở đâu: docs/kien-truc.md, mục 16.

## Giá trị lưu ở khóa video/preset của file cài đặt.
@export var id: StringName
## Tên hiện trong màn cài đặt và bảng FPS.
@export var display_name: String

@export_group("Ánh sáng và bóng")
## Cạnh của bản đồ bóng mặt trời.
@export_enum("1024:1024", "2048:2048", "4096:4096") var shadow_map_size: int = 4096
## Cách lọc mép bóng. Bóng toon cắt gọn nên mức thấp chỉ làm mép hơi răng cưa.
@export var shadow_filter: RenderingServer.ShadowQuality = (
		RenderingServer.SHADOW_QUALITY_SOFT_LOW)
## Đèn lồng có đổ bóng không.
@export var lamp_shadows := true

@export_group("Không khí")
@export var volumetric_fog := true
## Quầng sáng quanh đèn lồng, đốm sao và đốm nắng trên nước.
@export var glow := true
## Làm mờ tiền cảnh và hậu cảnh.
@export var tilt_shift := true
## Tỉ lệ hạt trang trí (bông lau) so với lúc đầy đủ.
@export_range(0.0, 1.0, 0.05) var particle_ratio := 1.0

@export_group("Nước")
## Bóng in của cảnh trên mặt nước.
@export var water_reflections := true
