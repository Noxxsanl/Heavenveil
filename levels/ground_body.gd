class_name GroundBody
extends StaticBody3D
## Mặt đất dựng riêng, không thuộc GridMap: cho biết mỗi chỗ là mặt gì, để phát đúng tiếng bước chân.


## cỏ co, bùn bun, gỗ go, đá da, nước nuoc: tên các mặt đất trong GroundSound.
func surface_at(_point: Vector3) -> StringName:
	return &"bun"
