class_name MapMark
extends Node3D
## Một chỗ đáng biết trong khu: bản đồ nhỏ vẽ nó, và QuestGuide tìm đích của nhiệm vụ trong số này (docs/dac-ta/
## nhiem-vu-va-hoi-thoai.md, mục 12). NPC, Linh Đài, trạm, quái… tự gắn lúc sẵn sàng bằng attach(), rồi đổi
## active khi mình có mặt hay vắng mặt. Node nào làm đích được thì có hàm map_targets(), để bảng đường giữa các khu
## (WorldMap) biết nó ở khu nào mà không cần mở khu đó ra.

const GROUP := &"map_marks"
const NPC := &"npc"
const LINH_DAI := &"linh_dai"
const STATION := &"station"
const EXIT := &"exit"
const TAN_NIEM := &"tan_niem"
## Chỉ hiện khi đang là đích của nhiệm vụ: quái, điểm hái, cột cờ, vùng cần tới.
const HIDDEN := &"hidden"

var kind := HIDDEN
## Các ID mà mục tiêu nhiệm vụ có thể nhắm tới ở đây: NPC, kẻ địch, khu, cờ, món hái được.
var targets: Array[StringName] = []
## Đang có mặt.
var active := true
## Linh Đài đã thắp.
var is_lit := false
## Lối sang khu khác: đường dẫn của khu đó.
var leads_to := ""


## Gắn một dấu vào node này; height là chỗ treo dấu chỉ đường, tính từ gốc của node.
static func attach(to: Node3D, mark_kind: StringName, ids: Array[StringName], height: float) -> MapMark:
	var mark := MapMark.new()
	mark.name = "MapMark"
	mark.kind = mark_kind
	mark.targets = ids
	mark.position.y = height
	mark.add_to_group(GROUP)
	to.add_child(mark)
	return mark


## Dấu này còn dùng được: đang có mặt, và khu chứa nó chưa bị dỡ. Nhận Variant vì node đã xóa thì không còn là MapMark.
static func is_here(mark: Variant) -> bool:
	return is_instance_valid(mark) and (mark as MapMark).is_inside_tree() and (mark as MapMark).active
