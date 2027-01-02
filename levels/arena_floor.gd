class_name ArenaFloor
extends GroundBody
## Mặt sàn đấu trường Hà Bá: đảo giữa lát đá, vòng ngoài trũng xuống thành lòng nước, mép ngoài lên lại
## bằng mặt đất. Mặt tròn xoay quanh trục đứng; mesh và va chạm dựng sẵn đúng theo height_at().

## Bán kính → độ cao, mét, nối mềm giữa các mốc. Phải lên gần bằng mặt đất trước bán kính 11,7: nền đất xung quanh bắt
## đầu từ 12, người chơi rộng 0,3 chạm mép đó lúc còn đứng thấp hơn 0,1 m thì bị chặn lại, không đi ra được.
const PROFILE: Array[Vector2] = [
	Vector2(0.0, 0.0), Vector2(5.0, 0.0), Vector2(8.2, -0.72), Vector2(10.0, -0.72), Vector2(11.5, -0.04),
]
## Trong chừng này mét là đá lát, ra ngoài là bùn.
const PAVED_RADIUS := 4.9

## Mặt nước đang ngập sàn; DeepWater gán.
var water_level := -1.0


## Độ cao của sàn ở cách tâm radius mét, so với tâm sàn.
static func height_at(radius: float) -> float:
	for i: int in range(1, PROFILE.size()):
		if radius < PROFILE[i].x:
			var part := (radius - PROFILE[i - 1].x) / (PROFILE[i].x - PROFILE[i - 1].x)
			return lerpf(PROFILE[i - 1].y, PROFILE[i].y, smoothstep(0.0, 1.0, part))
	return PROFILE[-1].y


func surface_at(point: Vector3) -> StringName:
	var radius := _radius_of(point)
	if height_at(radius) < water_level - 0.02:
		return &"nuoc"
	return &"da" if radius < PAVED_RADIUS else &"bun"


## Độ cao trong thế giới của mặt sàn, hoặc mặt nước nếu chỗ đó đang ngập.
func top_at(point: Vector3) -> float:
	return global_position.y + maxf(height_at(_radius_of(point)), water_level)


func _radius_of(point: Vector3) -> float:
	return Vector2(point.x - global_position.x, point.z - global_position.z).length()
