# Đặc tả: Kẻ địch và boss

> **Phạm vi:** S4 (EnemyBase, Thủy tặc, lính Chấp Pháp), S5 (BossBase, Hà Bá bản khối xám), khung cho quái tinh anh; S12C (Ngục Tốt, Đao Phủ Thiên Lao: bảng số và chiêu ở [mo-dau.md](mo-dau.md), mục 3, 4).
> **Nguồn:** [thiet-ke.md](../thiet-ke.md), mục "Chiến đấu" và "Quái, yêu thú & ma thú"; [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), S4–S5.
> **Số liệu:** v0 đề xuất. Cột dữ liệu: `EnemyData` và `AttackData` ở [du-lieu.md](../du-lieu.md), mục 4.11–4.12.
> **Cập nhật:** 02/01/2027

## 1. Nguyên tắc công bằng

1. Mọi đòn có báo trước theo quy ước ở [chien-dau.md](chien-dau.md), mục 13.
2. Sau mỗi đòn có khoảng hở để đánh trả: quái thường ít nhất 0,5 giây.
3. Cùng lúc tối đa **2 quái cận chiến và 1 quái đánh xa** được tấn công (vé tấn công, mục 2). Các quái khác đi vòng chờ.
4. Không tấn công từ ngoài màn hình mà không có âm báo. Quái thường: chỉ bắt đầu ra đòn khi đang ở trong khung hình.
5. Ngừng xoay theo người chơi 0,15 giây trước khung hiệu lực.
6. Boss có khoảng thở đủ dài để uống hồ lô (0,9 giây) sau mỗi chuỗi đòn.

## 2. EnemyBase (S4-04)

**Thành phần:** `CharacterBody3D`, mô hình 3D toon (QĐ-019 trong [quyet-dinh.md](../quyet-dinh.md)), `AnimationPlayer`, `HealthComponent`, `PoiseComponent` (chỉ tinh anh và boss), `StatusEffectComponent` (S13, luật ở [chien-dau.md](chien-dau.md), mục 16), `Hitbox`, `Hurtbox`, `NavigationAgent3D`, `StateMachine`. Chỉ số lấy từ `EnemyData`, đòn từ `AttackData`.

| Trạng thái | Làm gì | Chuyển đi |
|---|---|---|
| Idle | Đứng gác tại chỗ | Thấy người chơi → Chase |
| Patrol (tùy chọn) | Đi tuần giữa các điểm đặt sẵn, tới mỗi điểm nghỉ 2,5 giây | Thấy người chơi → Chase |
| Chase | Đuổi bằng `NavigationAgent3D`, mất dấu thì tới chỗ thấy lần cuối rồi nhìn quanh | Trong tầm một chiêu và có vé → Attack; mất dấu 6 giây, xa chỗ đứng quá `leash_range`, hoặc người chơi đã chết → Return |
| Attack | Chọn chiêu (mục 5), chạy animation | Hết đòn → Recover |
| Recover | Đứng hở, trả vé tấn công | Hết thời gian hồi của đòn → Chase |
| Hurt | Khựng 0,3 giây, bị đẩy lùi. Không vào Hurt từ lúc chớp báo tới hết khung hiệu lực (QĐ-029), và khi có thanh Thế. Chấn động phát tác thì choáng 1,2 giây, kể cả đang ra đòn (S13) | Hết → Chase |
| Stagger | Chỉ tinh anh và boss: choáng khi Thế đầy | Hết → Chase |
| Return | Chạy về chỗ đứng ban đầu, không để ý người chơi; có người đứng chắn thì lách qua | Tới nơi, hoặc tới sát bên khi có người đứng đúng chỗ đó → hồi đầy máu, Thế về 0, hết hiệu ứng trạng thái → Idle; bị đánh → Chase |
| Dead | Phát `enemy_killed`, cộng Linh Thạch, tắt va chạm; rơi đồ từ S10 | Nằm 2 giây rồi chìm xuống đất, biến mất; boss ngã xong còn nằm 0,8 giây |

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
- Khi `EventBus.linh_dai_rested`: xóa quái còn sống, tạo lại toàn bộ. Boss không đi qua `EnemySpawner`: `BossArena` tạo nó, và không tạo nếu `GameState` có cờ đã hạ.
- `test_arena` vẫn dùng `EnemyPost` (chết 3 giây và người chơi đi xa thì dựng lại), vì sân thử không có Linh Đài.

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

Tên của `atk_chap_phap_ban` bay ngang ở độ cao 1,2 m nên qua được mặt nước (khối chặn nước cao 1 m), chạm vách thì cắm lại 1,2 giây, bay hết 18 m (`projectile_range`) thì mất. Tên bay về chỗ người chơi đang đứng lúc ngừng xoay, không đón đầu. Đứng cao thấp hơn nhau quá 0,2 m (lính trên gò, người dưới dốc) thì tên bay chếch tới ngực người chơi (đề xuất (S11)); trúng người thì mất, bị né thì bay tiếp.

**Hành vi riêng**

- **Thủy tặc:** tiến thẳng tới người chơi. Đòn lao tới có thời gian hồi dài (0,9 giây) — cơ hội phản đòn rõ ràng cho người mới.
- **Lính Chấp Pháp:** giữ khoảng cách 7–10 m. Người chơi tới gần dưới 4 m thì lùi (3 m/giây), lùi tối đa 2 lần rồi mới đá. Mỗi lần lùi dài nhất 1,2 giây; hết chỗ lùi thì tính như đã lùi hết lượt. Hết lượt thì tiến lại để đá, đá xong mới được lùi tiếp. Tên bay thẳng, không đổi hướng; không bắn khi mũi tên trước còn đang bay, hoặc khi có vách che: lúc đó đi tìm chỗ bắn được.

**Ước lượng với Kiếm Khách cấp 8:** khoảng 5 đòn chém để hạ Thủy tặc; Thủy tặc cần khoảng 7 đòn chém ngang để hạ Kiếm Khách (Khí Huyết 510). Cách tính ở [du-lieu.md](../du-lieu.md), mục 5.5.

**Ngục Tốt** `enm_nguc_tot` (S12C) là quái dễ nhất: một đòn bổ côn báo trước 0,7 giây, chỉ gặp ở Mở đầu, không có bảng rơi đồ.

## 4. Quái tinh anh (khung từ S4, nội dung ở Giai đoạn 3)

- Dùng lại scene của quái thường; đổi màu bằng shader; thêm 1 chiêu và thanh Thế (thiết kế).
- v0: Khí Huyết ×2,5, sức công ×1,3, Linh Thạch ×5.
- **Bản thử của S4** (QĐ-030): Thủy tặc tinh anh `enm_thuy_tac_tinh_anh` (scene `thuy_tac_tinh_anh.tscn`, kế thừa `thuy_tac.tscn`), đổi màu, to hơn một chút và có thanh Thế, chưa thêm chiêu. Khí Huyết 1.125, sức công 130, Thế 80. Hai combo đủ gây 94 Thế và khoảng 688 sát thương, Đoạt Mệnh khoảng 470, tổng 1.158: đánh đúng bài thì vừa đủ hạ.

## 5. BossBase (S5-01)

Kế thừa EnemyBase, thêm:

- **Phase** theo ngưỡng Khí Huyết.
- **Chọn chiêu** theo phase, khoảng cách, hồi chiêu, trọng số; không dùng một chiêu quá 2 lần liền (sprint S5).
- **Chuỗi đòn:** một chiêu có thể gồm nhiều `AttackData` nối nhau.
- **Khoảng thở:** sau mỗi chuỗi, boss đứng nhìn hoặc đi vòng quanh người chơi 1,2–2,0 giây (phase 1), 0,8–1,5 giây (phase 2), không kể phần hồi của chiêu. Không tấn công liên tục quá 4 giây, tính từ khung hiệu lực đầu tới khung hiệu lực cuối của chuỗi.
- **Chuyển phase:** boss bất tử 2,0 giây, gầm (ai trong 8 m bị đẩy lùi 2 m, không gây sát thương), đấu trường đổi, xóa hồi chiêu.
- **Đấu trường:** vào thì cửa sương đóng; thanh máu lớn ở đáy màn hình cùng thanh Thế (S5-03). Mở cửa khi boss chết. Khung hình lệch về phía boss ([chien-dau.md](chien-dau.md), mục 11).
- **Người chơi chết:** trận đó thua, từ lúc ấy không gì hạ được boss nữa ([chien-dau.md](chien-dau.md), mục 16). Boss đứng lại, rồi lúc người chơi hồi sinh thì về chỗ cũ, hồi đầy, nước rút. Tàn Niệm đặt trước cửa sương thay vì trong đấu trường, để nhặt lại không phải đánh nhau (đề xuất).

**Boss đơn giản** (S12C): Đao Phủ Thiên Lao chỉ có một phase, không có ngưỡng đổi phase nên không gầm giữa trận, đấu trường phẳng không có nước. Chết trong trận này không theo luật trên: truyện đi tiếp ([mo-dau.md](mo-dau.md), mục 4).

Code: `actors/enemies/boss_base.gd`, trạng thái ở `actors/enemies/states/boss_*.gd`, đấu trường ở `levels/boss_arena.gd` ([kien-truc.md](../kien-truc.md), mục 3, 7 và 8).

**Chọn chiêu:** hết khoảng thở, đang nhìn về người chơi và đang ở trong khung hình thì lọc các chiêu hợp phase, hợp khoảng cách, đã hồi, không phải chiêu vừa dùng hai lần liền, rồi bốc theo trọng số. Không còn chiêu nào thì tới gần (hoặc lùi ra) cho cách người chơi 3,5 m (`boss_preferred_range`), nơi nhiều chiêu dùng được nhất, và chọn lại mỗi nhịp.

**Đổi phase:** máu vừa xuống tới ngưỡng thì bỏ dở chiêu đang làm để gầm. Đang choáng hoặc đang bị Đoạt Mệnh thì đợi xong rồi mới gầm. Gầm mở trận cũng là động tác đó.

**Thế của boss:** mỗi lần choáng xong, Thế tối đa nhân thêm 1,15 (`poise_growth`), nên lần sau khó phá hơn.

## 6. Hà Bá — bản khối xám (S5-02, bảng chiêu là việc S5-10)

Thủy thần hóa điên vì linh khí ô uế, boss cuối Hồi 1 (thiết kế). Ở Giai đoạn 1 là mô hình tạm dựng từ khối, để thử cơ chế: thân người, đầu cá sấu, đuôi rắn ([phong-cach-art.md](../phong-cach-art.md), mục 3). Scene: `actors/enemies/ha_ba/ha_ba.tscn`; đấu trường: `levels/arenas/arena_ha_ba.tscn`; chơi thử trong `test_boss_ha_ba`.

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

**Đấu trường:** hình tròn bán kính 12 m, vòng nước nông quanh mép. Phase 2 nước dâng trong 2,5 giây: vòng ngoài thành nước sâu (chạy chậm 30%, quãng né −20%); đảo giữa bán kính 5 m vẫn khô. Không có vật cản ở giữa.

| ID | Chiêu | Phase | Khoảng cách | Báo đòn | Hiệu lực | Hồi | Hệ số đòn | Chớp | Trọng số | Hồi chiêu | Cách né |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `atk_ha_ba_quat_duoi` | Quật đuôi, vòng cung 180° | 1, 2 | 0–4 m | 0,7 giây | 0,25 giây | 0,8 giây | 1,0 | Trắng | 3 | 3 giây | Né ra trước hoặc xuyên qua |
| `atk_ha_ba_vo` | Vồ cắn, lao 5 m | 1, 2 | 0–8 m | 0,6 giây | 0,2 giây | 1,0 giây | 1,2 | Trắng | 3 | 2 giây | Né ngang |
| `atk_ha_ba_phun` | Phun tia nước quét 60° | 1, 2 | 4–12 m | 0,9 giây | 1,2 giây, mỗi 0,2 giây một nhát | 1,0 giây | 0,3 mỗi nhát | Trắng | 2 | 6 giây | Chạy theo chiều quét hoặc né qua |
| `atk_ha_ba_lan` | Lặn, bóng nước dưới chân người chơi 1,2 giây, trồi lên vùng tròn 2,5 m | 1, 2 | Mọi khoảng | 1,0 giây lặn + 1,2 giây | 0,3 giây | 1,5 giây | 1,4 | Đỏ | 1 | 12 giây | Chạy ra khỏi vùng bóng nước |
| `atk_ha_ba_song` | Sóng cao 3 m chạy ngang đấu trường, 8 m/giây | 2 | Mọi khoảng | 1,0 giây | Tới khi sóng qua hết | 1,2 giây | 0,8 | Trắng | 2 | 8 giây | Né xuyên qua sóng |
| `atk_ha_ba_combo` | Quật đuôi rồi vồ | 2 | 0–4 m | 0,6 giây | 0,25 + 0,2 giây | 1,2 giây | 1,0 + 1,2 | Trắng ×2 | 2 | 5 giây | Né hai lần |
| `atk_ha_ba_xoay` | Xoáy nước hút về giữa 2 giây, rồi đập vùng 3 m | 2 | Mọi khoảng | 1,0 giây + 2,0 giây hút | 0,3 giây | 1,8 giây | 1,6 | Đỏ | 1 | 15 giây | Chạy ngược chiều hút, né ra ngoài lúc đập |

- Phase 2 bắt đầu ở 50% Khí Huyết.
- Vồ cắn dùng được cả khi áp sát (đề xuất S5; kế hoạch ghi 3–8 m). Để 3 m thì người chơi áp sát suốt phase 1 chỉ phải gặp quật đuôi và lặn, còn boss đứng không 3–4 giây giữa hai chiêu.
- Cú vồ dừng lại khi tâm hai bên còn cách nhau 1,7 m (`lunge_stop`, đề xuất S5). Lao đủ 5 m thì boss vọt qua người đứng gần, chạy vòng sát quanh nó là không bao giờ trúng mà chẳng cần né.
- Combo là `atk_ha_ba_combo` (quật đuôi) nối sang `atk_ha_ba_combo_2` (vồ, báo đòn riêng 0,5 giây). Sóng dâng lên ở mép sau lưng boss rồi chạy theo hướng boss đang nhìn.

**Vùng gây đòn** (v0, đề xuất S5):

| Chiêu | Vùng | Bước tiến | Đẩy lùi | Khựng hình (giây) | Rung |
|---|---|---|---|---|---|
| Quật đuôi | Hình quạt 4,2 m, 175° | — | 1,8 m | 0,08 | 0,40 |
| Vồ cắn | Hình quạt 2,6 m, 70° | Tối đa 5,0 m, dừng khi còn cách 1,7 m | 1,5 m | 0,08 | 0,45 |
| Phun tia nước | Dải rộng 1,1 m, dài 11 m, quét 60° | — | 0,2 m | 0,03 | 0,20 |
| Lặn rồi trồi | Hình tròn 2,5 m | Tới dưới chân người chơi | 2,5 m | 0,10 | 0,60 |
| Sóng | Ôm trọn bề ngang đấu trường, dày 0,9 m, 8 m/giây | — | 2,0 m, theo chiều sóng | 0,08 | 0,40 |
| Combo | Quạt 4,2 m, 175°; rồi quạt 2,6 m, 70° | —; tối đa 4,0 m, dừng khi còn cách 1,7 m | 0,8 m; 1,5 m | 0,08 | 0,40; 0,45 |
| Xoáy nước | Hút 2,5 m/giây trong 2 giây, đập hình tròn 3 m | Lướt về giữa | 2,5 m | 0,10 | 0,70 |

**Né lúc nào** (đo bằng bài thử tự động: bấm né ở từng khung quanh lúc đòn bắt đầu có hiệu lực, đếm số khung bấm vào thì không mất máu; càng nhiều khung càng dễ):

| Chiêu | Cách né dễ nhất | Cách khác |
|---|---|---|
| Quật đuôi | Lùi ra: 39 khung | Ngang: 30; xuyên qua, tại chỗ: 9 |
| Vồ cắn | Ngang: 18; ở cách 5 m trở ra thì lùi: 30 | Tại chỗ: 15; xuyên qua, hoặc lùi lúc đứng gần: 12. Chạy mà không né thì vẫn trúng, trừ khi đang ở cách 5 m và chạy ra xa |
| Phun tia nước | Chạy theo chiều quét | Né qua tia: 9–27; đứng yên trúng 2 nhát |
| Lặn rồi trồi | Chạy hoặc né ra ngoài vòng: 33. Trong nước sâu thì chạy rồi né thêm một cú | Tại chỗ: không thoát |
| Sóng | Né về phía sóng: 33–36 | Ngang, tại chỗ: 15–24; chạy cùng chiều sóng: không thoát |
| Combo | Né hai lần | |
| Xoáy nước | Chạy ngược chiều hút, hoặc né lùi: 33 | Hướng khác: không thoát |

- Sát thương lên Kiếm Khách cấp 8 (phòng ngự 34): quật đuôi ~132, vồ ~163, lặn ~194, xoáy ~226, sóng ~101, tia nước ~28 mỗi nhát. Trúng 3–4 đòn lớn là chết (Khí Huyết 510); mỗi lượt hồ lô hồi ~178.
- Khoảng thở, thời gian ép và thời lượng trận đo được: [can-bang.md](../can-bang.md), mục 4.
- S5 làm đủ 7 chiêu và nước dâng, không phải cắt gì.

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
- [ ] Hà Bá: mỗi chiêu đều có cách né rõ ràng (không có đòn "không thể né") (`test_boss_attacks`); chuyển phase đúng ở 50% (`test_boss_flow`).
- [ ] Sau mỗi chuỗi đòn của Hà Bá có khoảng thở đủ uống hồ lô (`test_boss_flow`).
- [ ] Boss không dùng một chiêu quá hai lần liền; quái thường hồi sinh khi nghỉ, boss đã hạ thì không (`test_boss_flow`, `test_linh_dai`).
- [ ] Đao Phủ: thua hay thắng đều sang Phù Quan Trạch (`test_prologue`, `test_prologue_ends`).

## 9. Câu hỏi mở

- Quái có hồi máu khi quay về chỗ cũ không? Đề xuất: có, như các game cùng thể loại.
- Tàn Niệm khi chết trong trận boss: đặt trước cửa sương (đề xuất) hay đúng chỗ chết?
- Có dùng vé tấn công cho boss khi có quái phụ trong trận không? Hà Bá chưa có quái phụ, xem lại ở Giai đoạn 3.
