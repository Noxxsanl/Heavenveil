extends Node
## Autoload EventBus: chỉ khai báo signal cho những hệ thống ở xa nhau, không chứa logic. Ai phát, ai
## nghe: bảng ở docs/kien-truc.md, mục 5. Sự kiện nội bộ của chiến đấu là signal của component.

## Người chơi chết và đã ngã xong.
@warning_ignore("unused_signal")
signal player_died()
## Đã đứng dậy ở Linh Đài; linh_dai_id rỗng là hồi sinh ở đầu khu vì chưa nghỉ ở đâu.
@warning_ignore("unused_signal")
signal player_respawned(linh_dai_id: StringName)
## Nghỉ ở Linh Đài, kể cả lần nghỉ do hồi sinh.
@warning_ignore("unused_signal")
signal linh_dai_rested(linh_dai_id: StringName)
## Thắp Linh Đài lần đầu.
@warning_ignore("unused_signal")
signal linh_dai_discovered(linh_dai_id: StringName)
@warning_ignore("unused_signal")
signal enemy_killed(enemy_id: StringName, role: StringName)
## Trận boss bắt đầu; boss là BossBase.
@warning_ignore("unused_signal")
signal boss_fight_started(boss: Node)
## Trận boss hết, vì boss chết hoặc vì người chơi chết.
@warning_ignore("unused_signal")
signal boss_fight_ended(boss_id: StringName)
@warning_ignore("unused_signal")
signal boss_defeated(boss_id: StringName)
@warning_ignore("unused_signal")
signal linh_thach_changed(total: int)
@warning_ignore("unused_signal")
signal flask_changed(charges: int, maximum: int)
@warning_ignore("unused_signal")
signal tan_niem_recovered(amount: int)
