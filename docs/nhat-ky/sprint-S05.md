# Nhật ký sprint S5 — Boss mẫu Hà Bá, hồ lô, Linh Đài

> **Thời gian:** 22/02 – 07/03/2027 · GĐ1 · 31,5 giờ dự kiến. Làm sớm: bắt đầu 26/12/2026, khi S3 và S4 đang chờ bạn chơi thử.
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S5. Chỗ đã được thay: [quyet-dinh.md](../quyet-dinh.md), mục 1.
> **Demo cuối sprint:** đánh boss Hà Bá bản khối xám; chết, hồi sinh ở Linh Đài, quay lại nhặt Linh Thạch.
> **Cập nhật:** 26/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S5-01 | `BossBase`: phase, chọn chiêu, khoảng thở | 5 | | Chờ test | `actors/enemies/boss_base.gd`. Đổi phase đúng lúc còn 2.500 máu; hai phase chạy 45 giây mỗi phase: không chiêu nào ra quá hai lần liền, khoảng thở 1,20–1,93 và 0,80–1,48 giây, đánh liên tục lâu nhất 3,2 giây |
| S5-02 | Hà Bá bản khối xám, 2 phase, nước dâng | 6 | | Chờ test | Đủ bảy chiêu và nước dâng, không phải cắt gì. Vồ cắn dùng được từ 0 m, kế hoạch ghi 3–8 m, và lao tới sát bạn thì dừng (đề xuất). Chiêu nào cũng có cách né: thử bấm né ở từng khung quanh lúc đòn có hiệu lực ([ke-dich-va-boss.md](../dac-ta/ke-dich-va-boss.md), mục 6) |
| S5-03 | UI boss: thanh máu lớn và thanh Thế | 2 | | Chờ test | `ui/hud/boss_bar.tscn`, đáy màn hình; hiện lúc vào trận, ẩn khi boss chết hoặc bạn hồi sinh |
| S5-04 | Hồ lô | 2 | | Chờ test | 3 lượt, hồi 35% Khí Huyết. Trừ lượt ở 0,3 giây; đã trừ thì hồi đủ dù bị đánh. HUD hiện số lượt |
| S5-05 | Linh Đài, `EnemySpawner`, điểm hồi sinh | 3 | | Chờ test | Nghỉ thì hồi đầy và quái thường sống lại; boss đã hạ thì không. Menu mới có nút Rời đi: thắp sao, truyền tống thuộc S8, S11 |
| S5-06 | Linh Thạch, chết, Tàn Niệm | 3 | | Chờ test | Chết, hồi sinh, nhặt lại đủ số; chết lần hai thì cái cũ mất. Chết trong trận boss thì Tàn Niệm nằm ngoài cửa sương |
| S5-07 | Linh Lực, Nhất Thiểm, Hỏa Phù | 4 | | Chờ test | Nhất Thiểm tốn 20, lướt 4 m xuyên qua địch; Hỏa Phù tốn 15, bay 12 m. Ba nhát combo hồi 4, 4, 6 Linh Lực |
| S5-08 | Mô hình tạm của boss, hồ lô, Linh Đài | 4 | | Chờ test | Mô hình 3D thay cho sprite 128 px của kế hoạch (QĐ-019). Hà Bá có đuôi bảy khúc uốn bằng code. Tự làm hết, không tải gì |
| S5-09 | Âm trúng đòn theo vật liệu, tiếng gầm boss | 1,5 | | Chờ test | 33 hiệu ứng, 3 âm nền, 4 đoạn nhạc, tổng hợp bằng script. Bước chân đổi tiếng theo cỏ, đá, gỗ, nước |
| S5-10 | Bảng chiêu boss, khoảng thở | 1 | | Chờ test | [ke-dich-va-boss.md](../dac-ta/ke-dich-va-boss.md), mục 6; số đo ở [can-bang.md](../can-bang.md), mục 4 |
| | **Tổng** | **31,5** | | | |

## 2. Thứ tự làm

1. S5-04, phần Linh Lực của S5-07: `EventBus`, `GameState`, `AudioManager`, hồ lô, HUD mới; CQ-10.
2. S5-07: Bí Kỹ Nhất Thiểm, phép Hỏa Phù.
3. S5-05, S5-06: Linh Đài, hồi sinh quái, chết rồi nhặt lại Tàn Niệm.
4. S5-10, S5-01, S5-08, S5-02, S5-03: Hà Bá, đấu trường, thanh máu boss.
5. S5-09, phím F6 và console, bài thử tự động, rà soát.

## 3. Việc bạn cần thử hoặc quyết

**Chơi thử.** Mở `levels/test/test_boss_ha_ba.tscn` trong Godot rồi bấm F6. Muốn thử bản build thì chạy `build/s5/Heavenveil.console.exe -- --scene=res://levels/test/test_boss_ha_ba.tscn`; mở thẳng file `.exe` thì vào cảnh đầm lầy. Phím mới của S5; các phím khác như S4:

| Việc | Bàn phím, chuột | Tay cầm |
|---|---|---|
| Uống hồ lô | R | LB |
| Bí Kỹ Nhất Thiểm | Chuột phải | Y |
| Phép Hỏa Phù | Q | B |
| Nghỉ ở Linh Đài | E | RB |
| Bất tử; cộng 10.000 Linh Thạch; console (chỉ bản debug) | F4; F6; `` ` `` | |

| Làm | Đúng thì thấy |
|---|---|
| Đứng cạnh Linh Đài, bấm E | Nhân vật ngồi xuống, lửa xanh ngọc thắp lên, menu có nút Rời đi |
| Hạ hai Thủy tặc rồi nghỉ | Mỗi con cho 40 Linh Thạch; nghỉ xong cả hai đứng lại chỗ cũ |
| Bấm R lúc mất máu, thử bị đánh giữa chừng | Uống mất 0,9 giây; qua mốc nuốt thì vẫn hồi đủ |
| Chuột phải về phía địch; Q về phía địch ở xa | Lướt chém xuyên qua, ra sau lưng nó; bùa lửa bay ra rồi nổ. Hết Linh Lực thì thanh nháy, có tiếng báo |
| Đi qua cửa sương | Cửa đóng, Hà Bá gầm, nhạc nổi, thanh boss hiện ở đáy, khung hình lệch về phía nó |
| Đánh tới nửa máu | Nó gầm và đẩy bạn ra, nước dâng, nhạc thêm trống, vằn trên thân sáng lên. Ra vòng ngoài thì chạy chậm và né ngắn hơn |
| Đánh đầy thanh Thế rồi bấm Đánh | Đoạt Mệnh trên boss |
| Chết trong trận | Hồi sinh ở Linh Đài, Tàn Niệm nằm ngay ngoài cửa sương, nhặt được mà không phải vào trận |
| Chết thêm lần nữa trước khi nhặt | Chỉ còn Tàn Niệm mới |

**Cần bạn cho biết sau khi đánh thử:**

- Trận Hà Bá có ngắn quá không. Máy đánh thử hạ nó trong 3,0 phút khi tay nghề mới, 2,0 phút khi vừa, 1,3 phút khi giỏi; mục tiêu là 2,5–4 phút. Thấy ngắn thì nâng Khí Huyết từ 5.000 lên 6.500 trong `data/enemies/boss_ha_ba.tres`.
- Chiêu nào khó đọc nhất, có chiêu nào thấy oan không. Hai chiêu chớp đỏ, lặn và xoáy nước, là chỗ đáng để ý nhất.
- Khung hình lệch về phía boss có thấy chóng mặt hay khó ngắm không.
- Nhất Thiểm và Hỏa Phù có đáng bấm không so với đánh thường.
- Tay cầm, âm lượng, nhạc và chỗ chạm giữa kiếm với thân boss: máy không kiểm được.

**Chờ duyệt:** QĐ-031 đến QĐ-033 và các dòng ghi "(S5)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4. Đã làm theo đề xuất, đổi lại được.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 26/12/2026 | | Review S4, mở S5; S5-01 đến S5-10: code, mô hình, động tác, âm thanh, đấu trường, bảy bài thử mới, tài liệu; rà soát độc lập rồi sửa (mục 6) | Hướng ngắm của phép và tầm nhìn trong trận boss chưa có trong đặc tả, chọn theo QĐ-032 và QĐ-033 |
| | | | |

## 5. Số đo

**FPS.** Cảnh `test_boss_ha_ba`, 1920×1061, tắt V-Sync, ngày 26/12/2026. Lúc vào khu thì đo bằng bản build debug; giữa trận (phase 2 với sóng, xoáy nước, tia nước) thì đo bằng bản Godot dùng để làm game. Cửa sổ nằm ngoài màn hình nên GPU tích hợp chạy chậm hơn khi chơi thật.

| GPU | Mức đồ họa | Lúc đo | Trung bình | 1% chậm nhất | GPU mỗi khung |
|---|---|---|---|---|---|
| GTX 1650 | Thấp | Vào khu | 187 | 132 | 1,7 ms |
| GTX 1650 | Thấp | Giữa trận | 156 | 77 | 1,6 ms |
| GTX 1650 | Chuẩn | Vào khu | 151 | 104 | 3,7 ms |
| GTX 1650 | Chuẩn | Giữa trận | 130 | 75 | 3,6 ms |
| AMD Radeon tích hợp | Thấp | Vào khu | 114 | 83 | 5,5 ms |
| AMD Radeon tích hợp | Thấp | Giữa trận | 104 | 56 | 5,3 ms |
| AMD Radeon tích hợp | Chuẩn | Vào khu | 68 | 54 | 11,5 ms |
| AMD Radeon tích hợp | Chuẩn | Giữa trận | 66 | 39 | 11,8 ms |

**Trận boss đo bằng người chơi máy:** [can-bang.md](../can-bang.md), mục 4.

## 6. Lỗi

Mỗi lỗi một mục theo mẫu ở [kiem-thu.md](../kiem-thu.md), mục 8.

**Rà soát code độc lập (26/12/2026, S5-01 đến S5-10):** không có lỗi P0. Các lỗi dưới đây đã sửa; lỗi nào về hành vi cũng có thêm bài thử.

- P1: Nhất Thiểm không lướt xuyên qua địch đang sống mà dồn nó đi trước 2–3,8 m (`test_skills`, `test_boss_attacks`).
- P2: xoáy nước ra lúc boss ở vành ngoài thì boss trôi quá tâm, vòng đỏ trên đất lệch với chỗ đập tới 1 m (`test_boss_attacks`).
- P2: qua cửa sương mà rẽ ngang ngay thì trận không mở, đánh boss không trúng (`test_boss_flow`).
- P2: thua boss thì camera lệch 3,4 m lúc màn sáng lại (`test_boss_flow`).
- P2: áp sát boss suốt phase 1 thì nó đứng không tới 4,3 giây. Giờ vồ cắn dùng được từ 0 m (`test_boss_flow`).
- P2: Hỏa Phù và mũi tên bắn lúc đứng sát vách thì xuyên qua vách; Hỏa Phù trúng mà không khựng hình, không rung (`test_skills`).
- P2: nhạc lúc chết và lúc thắng mất tiếng mở đầu (`test_linh_dai`); tiếng nước ở đấu trường vào sai bus (`test_rules`).
- P2: số cân bằng của boss còn nằm trong code, chuyển vào `AttackData` và `BalanceConfig`.
- P3: một viên đạn trúng hai địch; tiếng tia nước, sóng còn kêu khi chiêu đã bị cắt; bật tắt bất tử lúc đang nghỉ thì kẹt menu; chữ nhắc còn hiện khi đã chết; giữ phím console thì nó tự đóng; thanh boss mờ mất trước khi kịp cạn.

**Rà soát lần hai, sau khi sửa các lỗi trên (cùng ngày):** không có lỗi P0, P1. Đã sửa nốt:

- P2: Nhất Thiểm vào địch đứng sát vách thì người chơi kẹt giữa nó với vách và chạy tại chỗ. Bị xô vào vách cũng chạy tại chỗ. Giờ người chơi tự lách ra theo lối còn trống (`test_skills`).
- P2: chạy vòng quanh boss, cách nó 1,2–2,5 m, thì vồ cắn không bao giờ trúng, vì nó lao đủ 5 m nên vọt qua. Giờ nó dừng khi còn cách 1,7 m (`test_boss_attacks`).
- P3: địch chết giữa lúc lướt thì còn sót ngoại lệ va chạm với xác nó; tia nước chia cho 0 nếu bỏ trống `hit_step_f`; `Hitbox` còn xét thêm một nhịp dù bên nghe đã tắt nó.

**Bài thử `test_dodge` báo đạt oan, đã sửa cùng ngày:** một biến của HUD đổi tên làm bài này dừng sau 7 trong 27 điểm mà vẫn báo đạt. Giờ có lỗi script trong lúc chạy thì bài nào cũng tính là hỏng.

**Bài thử `test_boss_flow` thỉnh thoảng hỏng oan, đã sửa cùng ngày:** bài thử dời boss vào đúng chỗ người chơi còn đứng, bộ vật lý đẩy hai thân ra tới 1 m nên ngoài tầm Đoạt Mệnh (4 trong 185 lần lặp). Giờ dời người chơi ra chỗ trống trước (`park_player()` trong `kit.gd`), lặp 186 lần không hỏng lần nào.

**Chưa sửa, để ý ở S11** (bản này không gặp):

- Gọi `Fader` khi lần trước chưa xong thì chỗ đang chờ lần trước không bao giờ chạy tiếp.
- Tháo đấu trường ra giữa trận, như khi chuyển khu, thì nhạc boss vẫn kêu.

## 7. Checklist cuối sprint

Máy đã kiểm cả bốn ý, bạn tích sau khi chơi.

- [ ] Boss đổi phase đúng ngưỡng; không có chiêu nào "không thể né".
- [ ] Chết → hồi sinh → nhặt lại Linh Thạch chạy đúng; chết lần hai thì mất.
- [ ] Nghỉ ở Linh Đài hồi sinh quái thường nhưng không hồi sinh boss đã hạ.
- [ ] Bí Kỹ và Pháp tốn đúng Linh Lực.

## 8. Review S5

Soạn ngày 26/12/2026 khi mở S6, lấy từ nhật ký; phần chờ bạn chơi thử thì ghi rõ.

- **Đã xong:** code của cả mười việc, từ S5-01 tới S5-10; hai lượt rà soát độc lập, không còn lỗi P0, P1 nào chưa sửa.
- **Chưa xong (lý do):** mười việc còn "Chờ test": bạn chưa chơi thử theo mục 3. Bốn ý của checklist ở mục 7 máy đã kiểm, bạn tích sau khi chơi.
- **Giờ dự kiến / thực tế:** 31,5 / chưa ghi. Bạn điền cột "Giờ thực tế" nếu muốn theo dõi.
- **Điều học được:** người chơi máy đánh trọn trận cho biết sớm trận dài hay ngắn, chiêu nào lấy nhiều máu, trước khi có người chơi thật. Bài thử dừng giữa chừng vì lỗi script vẫn báo đạt, nên giờ lỗi script nào cũng tính là hỏng.
- **Điều chỉnh cho sprint sau:** S6 làm luôn mà chưa chờ bạn chơi thử S3, S4, S5: bản build của S6 gom cả ba vào một chỗ để thử một lượt. Khí Huyết của Hà Bá giữ 5.000 tới khi có người chơi thật.

## 9. Bàn giao

- Mười việc đã code xong ngày 26/12/2026, đều "Chờ test". Bối cảnh cho S6: [context.md](../context.md).
- Việc kế tiếp: bạn chơi thử S3, S4, S5 theo mục 3 của ba nhật ký, rồi gõ `/next-sprint` để review S5 và mở S6.
