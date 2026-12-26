class_name EnemyDirector
extends Node
## Điều phối quái trong một khu, mỗi level đặt một node này (docs/dac-ta/ke-dich-va-boss.md, mục 2):
## chia vé tấn công để không bị cả đám đánh cùng lúc, và chuyền tin khi quái phát hiện người chơi
## hoặc có tiếng đánh nhau.

## Node của khu đang chơi; null khi khu không có quái.
static var active: EnemyDirector

@export var balance: BalanceConfig

var _melee_holders: Array[EnemyBase] = []
var _ranged_holders: Array[EnemyBase] = []


func _enter_tree() -> void:
	active = self


func _exit_tree() -> void:
	if active == self:
		active = null


## Xin vé tấn công. Đang giữ vé thì vẫn trả về true; hết vé thì false.
func request_ticket(enemy: EnemyBase) -> bool:
	var holders := _holders_like(enemy)
	if holders.has(enemy):
		return true
	var limit := balance.ranged_tickets if enemy.data.is_ranged() else balance.melee_tickets
	if holders.size() >= limit:
		return false
	holders.append(enemy)
	return true


func release_ticket(enemy: EnemyBase) -> void:
	_holders_like(enemy).erase(enemy)


func has_ticket(enemy: EnemyBase) -> bool:
	return _holders_like(enemy).has(enemy)


## Một con vừa phát hiện người chơi: báo cho quái ở gần. Con được báo không báo tiếp.
func share_alert(from: EnemyBase, player: Player) -> void:
	for enemy: EnemyBase in _enemies_near(from.global_position, balance.enemy_alert_range):
		if enemy != from:
			enemy.hear_alert(player)


## Có tiếng đánh nhau ở đây: quái chưa vào trận mà đứng gần thì quay sang nhìn.
func make_noise(at: Vector3) -> void:
	for enemy: EnemyBase in _enemies_near(at, balance.enemy_hear_range):
		enemy.hear_noise(at)


func _holders_like(enemy: EnemyBase) -> Array[EnemyBase]:
	return _ranged_holders if enemy.data.is_ranged() else _melee_holders


func _enemies_near(at: Vector3, distance: float) -> Array[EnemyBase]:
	var result: Array[EnemyBase] = []
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		var enemy := node as EnemyBase
		if enemy.global_position.distance_to(at) <= distance:
			result.append(enemy)
	return result
