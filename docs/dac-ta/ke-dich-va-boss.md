# Đặc tả: Kẻ địch và boss

> **Phạm vi:** S4 (EnemyBase, Thủy tặc, lính Chấp Pháp), S5 (BossBase, Hà Bá bản khối xám), khung cho quái tinh anh.
> **Nguồn:** [thiet-ke.md](../thiet-ke.md), mục "Chiến đấu" và "Quái, yêu thú & ma thú"; [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), S4–S5.
> **Số liệu:** v0 đề xuất. Cột dữ liệu: `EnemyData` và `AttackData` ở [du-lieu.md](../du-lieu.md), mục 4.11–4.12.
> **Cập nhật:** 26/12/2026

## 1. Nguyên tắc công bằng

1. Mọi đòn có báo trước theo quy ước ở [chien-dau.md](chien-dau.md), mục 13.
2. Sau mỗi đòn có khoảng hở để đánh trả: quái thường ít nhất 0,5 giây.
3. Cùng lúc tối đa **2 quái cận chiến và 1 quái đánh xa** được tấn công (vé tấn công, mục 2). Các quái khác đi vòng chờ.
4. Không tấn công từ ngoài màn hình mà không có âm báo. Quái thường: chỉ bắt đầu ra đòn khi đang ở trong khung hình.
5. Ngừng xoay theo người chơi 0,15 giây trước khung hiệu lực.
6. Boss có khoảng thở đủ dài để uống hồ lô (0,9 giây) sau mỗi chuỗi đòn.

## 2. EnemyBase (S4-04)

**Thành phần:** `CharacterBody3D`, mô hình 3D toon (QĐ-019 trong [quyet-dinh.md](../quyet-dinh.md)), `AnimationPlayer`, `HealthComponent`, `PoiseComponent` (chỉ tinh anh và boss), `Hitbox`, `Hurtbox`, `NavigationAgent3D`, `StateMachine`. Chỉ số lấy từ `EnemyData`, đòn từ `AttackData`.

| Trạng thái | Làm gì | Chuyển đi |
|---|---|---|
| Idle | Đứng gác tại chỗ | Thấy người chơi → Chase |
| Patrol (tùy chọn) | Đi tuần giữa các điểm đặt sẵn, tới mỗi điểm nghỉ 2,5 giây | Thấy người chơi → Chase |
| Chase | Đuổi bằng `NavigationAgent3D`, mất dấu thì tới chỗ thấy lần cuối rồi nhìn quanh | Trong tầm một chiêu và có vé → Attack; mất dấu 6 giây, xa chỗ đứng quá `leash_range`, hoặc người chơi đã chết → Return |
| Attack | Chọn chiêu (mục 5), chạy animation | Hết đòn → Recover |
| Recover | Đứng hở, trả vé tấn công | Hết thời gian hồi của đòn → Chase |
| Hurt | Khựng 0,3 giây, bị đẩy lùi. Không vào Hurt từ lúc chớp báo tới hết khung hiệu lực (QĐ-029), và khi có thanh Thế | Hết → Chase |
| Stagger | Chỉ tinh anh và boss: choáng khi Thế đầy | Hết → Chase |
| Return | Chạy về chỗ đứng ban đầu, không để ý người chơi; có người đứng chắn thì lách qua | Tới nơi, hoặc tới sát bên khi có người đứng đúng chỗ đó → hồi đầy máu, Thế về 0 → Idle; bị đánh → Chase |
| Dead | Phát `enemy_killed`, rơi đồ (cả hai từ S5), tắt va chạm | Nằm 2 giây rồi chìm xuống đất, biến mất |

**Nhận biết người chơi**

- Thấy: trong `detect_range`, trong góc nhìn 120°, và có đường nhìn (raycast chỉ chạm layer world).
- Bị đánh trúng thì biết ngay. Nghe tiếng đánh nhau trong 4 m thì quay sang nhìn 3 giây.
- Khi phát hiện người chơi, báo cho quái khác trong 6 m cùng vào trận. Con được báo không báo tiếp, để không kéo cả khu; con đang quay về chỗ thì không nghe theo.

**Chọn chiêu của quái thường**

- Quái cận chiến bốc một chiêu đã hồi theo trọng số, rồi tiến hoặc lùi cho vừa tầm chiêu đó. Đang quá gần mà có chiêu khác vừa tầm thì dùng chiêu khác.
- Hồi chiêu tính từ lúc đòn kết thúc. Đòn bị cắt trước chớp báo thì không tính hồi chiêu.
- Thấy người chơi mà không có đường tới, ví dụ ở bên kia nước, thì đứng nhìn và nhường vé.

**Vé tấn công**

- Một `EnemyDirector` trong mỗi level giữ 2 vé cận chiến và 1 vé đánh xa.
- Quái phải xin được vé mới vào Attack; trả vé khi hết Recover, khi bị choáng hoặc khi chết.
- Quái cận chiến không có vé thì giữ khoảng cách 3–5 m và đi vòng quanh người chơi. Có vé mà áp sát 3 giây vẫn chưa ra được đòn thì nhường vé, 1 giây sau mới xin lại.

**Hồi sinh**

- `EnemySpawner` tạo quái từ scene và `EnemyData`.
- Khi `EventBus.linh_dai_rested`: xóa quái còn sống, tạo lại toàn bộ. Boss đã hạ thì không tạo lại (đọc cờ trong `GameState`).

## 3. Kẻ địch Giai đoạn 1 (S4-05)

| | Thủy tặc `enm_thuy_tac` | Lính Chấp Pháp `enm_linh_chap_phap` |
|---|---|---|
| Vai trò | Cận chiến | Bắn tên |
| Khí Huyết | 450 | 300 |
| Phòng ngự | 40 | 25 |
| Sức công | 100 | 90 |
| Đi / chạy (m/giây) | 2,5 / 4,2 | 2,5 / 4,0 |
| Tầm phát hiện / rời chỗ tối đa | 8 m / 20 m | 12 m / 20 m |
| Linh Thạch | 40 | 40 |
| Bảng rơi đồ | `loot_thuy_tac` | `loot_linh_chap_phap` |

| ID | Đòn | Khoảng cách | Báo đòn | Hiệu lực | Hồi | Hệ số đòn | Trọng số | Hồi chiêu |
|---|---|---|---|---|---|---|---|---|
| `atk_thuy_tac_chem` | Chém ngang | 0–2,2 m | 0,5 giây | 0,1 giây | 0,6 giây | 1,0 | 3 | 1,5 giây |
| `atk_thuy_tac_dam` | Lao tới đâm (3 m) | 2,2–4,5 m | 0,7 giây | 0,15 giây | 0,9 giây | 1,3 | 2 | 3,0 giây |
| `atk_chap_phap_ban` | Bắn tên (18 m/giây) | 5–14 m | 0,8 giây | — | 0,5 giây | 0,9 | 3 | 2,5 giây |
| `atk_chap_phap_da` | Đá đẩy lùi 2 m | 0–1,8 m | 0,4 giây | 0,1 giây | 0,5 giây | 0,5 | 2 | 2,0 giây |

Trong `AttackData`, thời gian ghi bằng khung hình: nhân số giây với 60 (0,5 giây = 30 khung).

**Vùng đánh và di chuyển** (v0, bạn đã duyệt 25/12/2026, trừ dòng tên ghi "đề xuất"). Đòn của quái trúng người chơi: hitstop 0,06 giây, rung 0,35 ([chien-dau.md](chien-dau.md), mục 12).

| ID | Tầm (`hit_range`) | Góc quét (`hit_arc`) | Bước tiến (`lunge`) | Đẩy lùi (`knockback`) |
|---|---|---|---|---|
| `atk_thuy_tac_chem` | 2,2 m | 120° | 0,6 m | 0,5 m |
| `atk_thuy_tac_dam` | 1,6 m | 50° | 3,0 m | 0,9 m |
| `atk_chap_phap_ban` | Đạn, không có vùng chém | — | 0 | 0,3 m (đề xuất 26/12/2026) |
| `atk_chap_phap_da` | 1,8 m | 90° | 0,3 m | 2,0 m |

Tên của `atk_chap_phap_ban` bay ngang ở độ cao 1,2 m nên qua được mặt nước (khối chặn nước cao 1 m), chạm vách thì cắm lại 1,2 giây, bay hết 18 m (`projectile_range`) thì mất. Tên bay về chỗ người chơi đang đứng lúc ngừng xoay, không đón đầu; trúng người thì mất, bị né thì bay tiếp.

**Hành vi riêng**

- **Thủy tặc:** tiến thẳng tới người chơi. Đòn lao tới có thời gian hồi dài (0,9 giây) — cơ hội phản đòn rõ ràng cho người mới.
- **Lính Chấp Pháp:** giữ khoảng cách 7–10 m. Người chơi tới gần dưới 4 m thì lùi (3 m/giây), lùi tối đa 2 lần rồi mới đá. Mỗi lần lùi dài nhất 1,2 giây; hết chỗ lùi thì tính như đã lùi hết lượt. Hết lượt thì tiến lại để đá, đá xong mới được lùi tiếp. Tên bay thẳng, không đổi hướng; không bắn khi mũi tên trước còn đang bay, hoặc khi có vách che: lúc đó đi tìm chỗ bắn được.

**Ước lượng với Kiếm Khách cấp 8:** khoảng 5 đòn chém để hạ Thủy tặc; Thủy tặc cần khoảng 7 đòn chém ngang để hạ Kiếm Khách (Khí Huyết 510). Cách tính ở [du-lieu.md](../du-lieu.md), mục 5.5.

## 4. Quái tinh anh (khung từ S4, nội dung ở Giai đoạn 3)

- Dùng lại scene của quái thường; đổi màu bằng shader; thêm 1 chiêu và thanh Thế (thiết kế).
- v0: Khí Huyết ×2,5, sức công ×1,3, Linh Thạch ×5.
- **Bản thử của S4** (QĐ-030): Thủy tặc tinh anh `enm_thuy_tac_tinh_anh` (scene `thuy_tac_tinh_anh.tscn`, kế thừa `thuy_tac.tscn`), đổi màu, to hơn một chút và có thanh Thế, chưa thêm chiêu. Khí Huyết 1.125, sức công 130, Thế 80. Hai combo đủ gây 94 Thế và khoảng 688 sát thương, Đoạt Mệnh khoảng 470, tổng 1.158: đánh đúng bài thì vừa đủ hạ.

## 5. BossBase (S5-01)

Kế thừa EnemyBase, thêm:

- **Phase** theo ngưỡng Khí Huyết.
- **Chọn chiêu** theo phase, khoảng cách, hồi chiêu, trọng số; không dùng một chiêu quá 2 lần liền (sprint S5).
- **Chuỗi đòn:** một chiêu có thể gồm nhiều `AttackData` nối nhau.
- **Khoảng thở:** sau mỗi chuỗi, boss đứng hoặc đi vòng 1,2–2,0 giây (phase 1), 0,8–1,5 giây (phase 2). Không tấn công liên tục quá 4 giây.
- **Chuyển phase:** boss bất tử 2,0 giây, gầm (đẩy người chơi lùi 2 m, không gây sát thương), đấu trường đổi, xóa hồi chiêu.
- **Đấu trường:** vào thì cửa sương đóng; thanh máu lớn ở đáy màn hình cùng thanh Thế (S5-03). Mở cửa khi boss chết.
- **Người chơi chết:** boss hồi đầy. Tàn Niệm đặt trước cửa sương thay vì trong đấu trường, để nhặt lại không phải đánh nhau (đề xuất).

```gdscript
# actors/enemies/boss_base.gd (rút gọn) — chọn chiêu
func pick_attack(distance: float) -> AttackData:
	var pool: Array[AttackData] = []
	var total := 0.0
	for a in attacks:
		if not a.phase.has(current_phase):
			continue
		if distance < a.range_min or distance > a.range_max:
			continue
		if _cooldown_left.get(a.id, 0.0) > 0.0:
			continue
		if _last_two.size() == 2 and _last_two[0] == a.id and _last_two[1] == a.id:
			continue
		pool.append(a)
		total += a.weight
	if pool.is_empty():
		return null   # không có chiêu hợp lệ → đổi vị trí rồi chọn lại
	var roll := randf() * total
	for a in pool:
		roll -= a.weight
		if roll <= 0.0:
			return a
	return pool.back()
```

## 6. Hà Bá — bản khối xám (S5-02, bảng chiêu là việc S5-10)

Thủy thần hóa điên vì linh khí ô uế, boss cuối Hồi 1 (thiết kế). Ở Giai đoạn 1 chỉ là khối xám để thử cơ chế.

| Chỉ số | Giá trị |
|---|---|
| Khí Huyết | 5.000 |
| Phòng ngự | 60 |
| Thế | 300 |
| Sức công | 160 |
| Hệ, điểm yếu | Thủy; khắc bởi Thổ (thiết kế) |
| Linh Thạch | 1.600 (40 × 40) |
| Thời lượng trận mục tiêu | 2,5–4 phút ở mức Tu Sĩ |
| Cổng M1 | Thắng sau 3–6 lần thử ở mức Tu Sĩ |

**Đấu trường:** hình tròn bán kính 12 m, vòng nước nông quanh mép. Phase 2 nước dâng: vòng ngoài thành nước sâu (chạy chậm 30%, quãng né −20%); đảo giữa bán kính 5 m vẫn khô.

| ID | Chiêu | Phase | Khoảng cách | Báo đòn | Hiệu lực | Hồi | Hệ số đòn | Chớp | Trọng số | Hồi chiêu | Cách né |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `atk_ha_ba_quat_duoi` | Quật đuôi, vòng cung 180° | 1, 2 | 0–4 m | 0,7 giây | 0,25 giây | 0,8 giây | 1,0 | Trắng | 3 | 3 giây | Né ra trước hoặc xuyên qua |
| `atk_ha_ba_vo` | Vồ cắn, lao 5 m | 1, 2 | 3–8 m | 0,6 giây | 0,2 giây | 1,0 giây | 1,2 | Trắng | 3 | 2 giây | Né ngang |
| `atk_ha_ba_phun` | Phun tia nước quét 60° | 1, 2 | 4–12 m | 0,9 giây | 1,2 giây, mỗi 0,2 giây một nhát | 1,0 giây | 0,3 mỗi nhát | Trắng | 2 | 6 giây | Chạy theo chiều quét hoặc né qua |
| `atk_ha_ba_lan` | Lặn, bóng nước dưới chân người chơi 1,2 giây, trồi lên vùng tròn 2,5 m | 1, 2 | Mọi khoảng | 1,0 giây lặn + 1,2 giây | 0,3 giây | 1,5 giây | 1,4 | Đỏ | 1 | 12 giây | Chạy ra khỏi vùng bóng nước |
| `atk_ha_ba_song` | Sóng cao 3 m chạy ngang đấu trường, 8 m/giây | 2 | Mọi khoảng | 1,0 giây | Tới khi sóng qua hết | 1,2 giây | 0,8 | Trắng | 2 | 8 giây | Né xuyên qua sóng |
| `atk_ha_ba_combo` | Quật đuôi rồi vồ | 2 | 0–4 m | 0,6 giây | 0,25 + 0,2 giây | 1,2 giây | 1,0 + 1,2 | Trắng ×2 | 2 | 5 giây | Né hai lần |
| `atk_ha_ba_xoay` | Xoáy nước hút về giữa 2 giây, rồi đập vùng 3 m | 2 | Mọi khoảng | 1,0 giây + 2,0 giây hút | 0,3 giây | 1,8 giây | 1,6 | Đỏ | 1 | 15 giây | Chạy ngược chiều hút, né ra ngoài lúc đập |

- Phase 2 bắt đầu ở 50% Khí Huyết.
- Sát thương lên Kiếm Khách cấp 8 (phòng ngự 34): quật đuôi ~132, vồ ~163, lặn ~194, xoáy ~226, sóng ~101, tia nước ~28 mỗi nhát. Trúng 3–4 đòn lớn là chết (Khí Huyết 510); mỗi lượt hồ lô hồi ~178.
- **Nếu thiếu giờ ở S5** (theo rủi ro của sprint): giữ 6 chiêu (bỏ Xoáy nước), dời nước dâng sang Giai đoạn 3.

## 7. Công cụ debug cho AI

Bật bằng phím F3 trong bản debug ([kiem-thu.md](../kiem-thu.md), mục 4):

- Nhãn trạng thái hiện tại trên đầu mỗi quái.
- Vòng tầm phát hiện (chưa vào trận thì chỉ có phần trong góc nhìn) và tầm của chiêu định ra; đường nối tới chỗ quái tin là có người chơi.
- Quái nào đang giữ vé tấn công, khung của đòn, Thế, mất dấu bao lâu.
- Chiêu định ra (boss: chiêu vừa chọn) và hồi chiêu còn lại.

## 8. Chỉ tiêu chấp nhận

Ngoài checklist cuối S4 và S5 trong [kế hoạch sprint](../sprint-gd0-gd2.md). Trong ngoặc là bài thử tự động kiểm ý đó ([kiem-thu.md](../kiem-thu.md), mục 2):

- [ ] Ba Thủy tặc cùng đuổi: không bao giờ quá 2 con cùng ra đòn (`test_enemies`).
- [ ] Đứng yên sau lưng quái: quái vẫn xoay lại được trước khi ra đòn, nhưng né ngang sau chớp trắng luôn tránh được (`test_enemies`).
- [ ] Kéo quái ra xa hơn 20 m: quái quay về và hồi đầy máu (`test_enemies`).
- [ ] Quái không kẹt góc tường khi đuổi và khi về chỗ, kể cả khi có người đứng chắn (`test_navigation`).
- [ ] Lính Chấp Pháp không bắn xuyên vách, không bắn hai mũi cùng lúc; áp sát thì lùi hai lần rồi đá (`test_archer`).
- [ ] Hà Bá: mỗi chiêu đều có cách né rõ ràng (không có đòn "không thể né"); chuyển phase đúng ở 50%.
- [ ] Sau mỗi chuỗi đòn của Hà Bá có khoảng thở đủ uống hồ lô.

## 9. Câu hỏi mở

- Quái có hồi máu khi quay về chỗ cũ không? Đề xuất: có, như các game cùng thể loại.
- Tàn Niệm khi chết trong trận boss: đặt trước cửa sương (đề xuất) hay đúng chỗ chết?
- Có dùng vé tấn công cho boss khi có quái phụ trong trận không? Hà Bá chưa có quái phụ, xem lại ở Giai đoạn 3.
