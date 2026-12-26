class_name Interactable
extends Area3D
## Vùng tương tác của Linh Đài, rương, NPC, cửa (docs/kien-truc.md, mục 6). Người chơi đứng trong vùng
## thì HUD hiện chữ nhắc; bấm interact thì phát interacted. Layer interactable, không cần mask.

signal interacted(by: Player)

## Chữ nhắc sau tên phím, ví dụ "Nghỉ".
@export var prompt := ""

## Tắt thì đứng gần cũng không tương tác được.
var enabled := true


func interact(by: Player) -> void:
	if enabled:
		interacted.emit(by)
