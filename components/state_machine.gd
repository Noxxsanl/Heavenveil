class_name StateMachine
extends Node
## Máy trạng thái dùng chung cho người chơi, quái, boss (docs/kien-truc.md, mục 7). Mỗi node con là
## một State; chỉ đổi trạng thái qua transition_to().

signal state_changed(from: StringName, to: StringName)

## Số lần chuyển trạng thái tối đa trong một nhịp, để hai trạng thái chuyển qua lại không treo game.
const MAX_CHANGES := 4

@export var initial_state: State

## Trạng thái hiện tại; null cho tới khi nhân vật sẵn sàng.
var current: State

# Đếm số lần chuyển, vì một trạng thái cũng chuyển sang chính nó được (đòn kế trong combo)
var _changes := 0


func _ready() -> void:
	for child: Node in get_children():
		var state := child as State
		if state != null:
			state.machine = self
			state.actor = owner
	# Chờ nhân vật sẵn sàng, để các biến @onready của nó đã có giá trị
	if not owner.is_node_ready():
		await owner.ready
	if initial_state == null:
		push_error("%s: chưa gán initial_state" % get_path())
		return
	current = initial_state
	current.enter()


func _process(delta: float) -> void:
	if current != null:
		current.update(delta)


func _physics_process(delta: float) -> void:
	if current == null:
		return
	# Vừa chuyển thì chạy luôn trạng thái mới trong nhịp này, để không mất một nhịp đứng yên. Vì vậy
	# trạng thái phải chuyển trước khi di chuyển nhân vật, rồi return
	for i: int in MAX_CHANGES:
		var changes := _changes
		current.physics_update(delta)
		if _changes == changes:
			return


func _unhandled_input(event: InputEvent) -> void:
	if current != null:
		current.handle_input(event)


func transition_to(state_name: StringName, msg: Dictionary = {}) -> void:
	var next := get_node_or_null(NodePath(state_name)) as State
	if next == null:
		push_error("%s: không có trạng thái %s" % [get_path(), state_name])
		return
	var from: StringName = &""
	if current != null:
		from = current.name
		current.exit()
	current = next
	_changes += 1
	# Báo trước enter(): enter() có chuyển tiếp sang trạng thái khác thì thứ tự báo vẫn đúng
	state_changed.emit(from, next.name)
	next.enter(msg)
