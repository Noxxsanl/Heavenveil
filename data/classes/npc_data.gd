@tool
class_name NpcData
extends Resource
## Một nhân vật nói chuyện được: docs/du-lieu.md, mục 4.13. Đứng ở đâu, nói gì là việc của scene Npc.

@export var id: StringName
## Tên hiển thị. Trong file thoại, tên trước dấu hai chấm phải đúng tên này thì khung thoại mới tìm ra chân
## dung.
@export var name: String
@export_multiline var description: String
## Chân dung trong khung thoại.
@export var icon: Texture2D
