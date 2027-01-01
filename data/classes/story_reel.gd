@tool
class_name StoryReel
extends Resource
## Một cảnh truyện: các tranh kèm lời kể, StoryPlayer chiếu (docs/dac-ta/mo-dau.md, mục 2). File nằm trong
## data/story/, ID tiền tố rel_.

@export var id: StringName
@export var frames: Array[StoryFrame] = []
## Nhạc hoặc âm nền chạy suốt cảnh; bỏ trống thì giữ âm đang có.
@export var music: AudioStream
