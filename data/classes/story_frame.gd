@tool
class_name StoryFrame
extends Resource
## Một tranh trong cảnh truyện (StoryReel): tranh, lời kể hiện lần lượt, và hướng lia chậm.

@export var image: Texture2D
## Từng câu, mỗi câu tối đa hai dòng (khoảng 100 ký tự).
@export var lines: Array[String] = []
## Tranh trôi chừng này điểm ảnh trong suốt thời gian hiện. Tranh rộng hơn khung hình 48 × 28 điểm, nên trôi tối đa
## chừng đó.
@export var drift := Vector2.ZERO
## Tiếng vang lên khi tranh hiện; bỏ trống thì thôi.
@export var sound: AudioStream
