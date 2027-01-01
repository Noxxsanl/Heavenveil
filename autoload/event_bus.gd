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
## Loài này vừa tới mốc 1, 2 hoặc 3 trong Vạn Thú Lục.
@warning_ignore("unused_signal")
signal bestiary_advanced(enemy_id: StringName, rank: int)
## Địch vừa bị Phá Thế.
@warning_ignore("unused_signal")
signal enemy_staggered(enemy_id: StringName)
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
## Thuộc tính, cảnh giới, Thiên Phú, tâm pháp hoặc cả nhân vật vừa đổi: Player đọc lại từ GameState.
@warning_ignore("unused_signal")
signal character_changed()
@warning_ignore("unused_signal")
signal level_up(new_level: int)
@warning_ignore("unused_signal")
signal realm_advanced(realm_id: StringName)
## Nhận thêm, hoặc mất đi, chừng này món trong túi.
@warning_ignore("unused_signal")
signal item_collected(item_id: StringName, count: int)
@warning_ignore("unused_signal")
signal item_removed(item_id: StringName, count: int)
## Đọc xong cuốn sách này, và đã học được thứ nó dạy.
@warning_ignore("unused_signal")
signal book_read(book_id: StringName)
## Đồ đang mặc, vũ khí đang cầm, Bí Kỹ hoặc Phú Linh của vũ khí vừa đổi.
@warning_ignore("unused_signal")
signal equipment_changed()
## Phép trong Tâm Khiếu, món trong các ô vòng chọn, hoặc ô đang chọn vừa đổi.
@warning_ignore("unused_signal")
signal radial_changed()
@warning_ignore("unused_signal")
signal dao_tam_changed(value: int)
## Vừa bắt chuyện với NPC này; khung thoại mở ngay sau đó.
@warning_ignore("unused_signal")
signal npc_talked(npc_id: StringName)
## Người chơi vừa chọn điều này trong thoại, lần đầu và cũng là lần duy nhất.
@warning_ignore("unused_signal")
signal dialogue_choice(choice_id: StringName)
## Vào một khu, hoặc bước vào một vùng có tên trong khu.
@warning_ignore("unused_signal")
signal area_entered(area_id: StringName)
## Cờ thế giới vừa đổi; value là bool hoặc int.
@warning_ignore("unused_signal")
signal flag_changed(flag_id: StringName, value: Variant)
## Chơi lại từ đầu: cờ, Linh Đài, lựa chọn, danh vọng đã xóa hết.
@warning_ignore("unused_signal")
signal world_reset()
@warning_ignore("unused_signal")
signal quest_started(quest_id: StringName)
## Có thêm tiến độ, hoặc sang bước mới.
@warning_ignore("unused_signal")
signal quest_updated(quest_id: StringName)
@warning_ignore("unused_signal")
signal quest_completed(quest_id: StringName)
## Đổi nhiệm vụ hiện trên HUD; rỗng là không theo dõi gì.
@warning_ignore("unused_signal")
signal quest_tracked(quest_id: StringName)
@warning_ignore("unused_signal")
signal reputation_changed(faction_id: StringName, rank: int)
## Đã ghi xong ô lưu này; ô 0 là bản lưu nhanh của phím F5.
@warning_ignore("unused_signal")
signal game_saved(slot: int)
## Không ghi được ô lưu này (đầy đĩa, không có quyền): tiến độ từ lần lưu trước còn ở trong máy.
@warning_ignore("unused_signal")
signal save_failed(slot: int)
## Đã nạp xong ô lưu vào GameState và QuestManager; khu thì chưa mở.
@warning_ignore("unused_signal")
signal game_loaded(slot: int)
@warning_ignore("unused_signal")
signal difficulty_changed(difficulty: StringName)
## Người chơi vừa đổi một cài đặt. section là "input" thì key là tên hành động, hoặc rỗng khi khôi phục cả bộ.
@warning_ignore("unused_signal")
signal settings_changed(section: String, key: String)
## Người chơi vừa chuyển giữa tay cầm và bàn phím, chuột: chữ nhắc phím vẽ lại.
@warning_ignore("unused_signal")
signal input_device_changed(with_pad: bool)
## Ai đó vừa nói một câu dọc đường, không dừng game; speaker rỗng là lời kể.
@warning_ignore("unused_signal")
signal line_spoken(speaker: String, text: String)
## Dạy nút này tới khi người chơi làm đúng times lần; times 0 là tới khi có lời gọi khác. row là một dòng của
## ControlHints.LESSONS, rỗng là thôi dạy.
@warning_ignore("unused_signal")
signal lesson_started(row: StringName, times: int)
## Hiện thẻ tên giữa màn hình: dòng lớn, dòng nhỏ (rỗng thì bỏ).
@warning_ignore("unused_signal")
signal title_shown(title: String, text: String)
