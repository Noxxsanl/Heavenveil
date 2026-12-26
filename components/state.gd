class_name State
extends Node
## Một trạng thái của nhân vật, là node con của StateMachine (docs/kien-truc.md, mục 7). Mỗi trạng
## thái một file trong thư mục states/ của nhân vật. Tên node là tên trạng thái. Muốn đổi trạng thái
## thì gọi machine.transition_to(), không gọi enter() hay exit() của trạng thái khác.

## Do StateMachine gán.
var machine: StateMachine
## Nhân vật sở hữu: node gốc của scene chứa StateMachine.
var actor: Node


## msg: thông tin kèm theo của lần chuyển, ví dụ hướng né.
func enter(_msg: Dictionary = {}) -> void:
	pass


func exit() -> void:
	pass


func update(_delta: float) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass


func handle_input(_event: InputEvent) -> void:
	pass


## Đồng hồ cộng dồn delta đã tới mốc này chưa, bỏ qua sai số làm tròn của phép cộng.
func reached(time: float, mark: float) -> bool:
	return time > mark - 0.0001
