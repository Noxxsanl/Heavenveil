# Nhật ký sprint S4 — Né Chuẩn, thanh Thế, 2 quái đầu

> **Thời gian:** 25/01 – 21/02/2027 (nghỉ Tết 01/02 – 14/02) · GĐ1 · 32,5 giờ dự kiến. Làm sớm: bắt đầu 25/12/2026, khi S3 đang chờ bạn chơi thử.
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S4. Chỗ đã được thay: [quyet-dinh.md](../quyet-dinh.md), mục 1.
> **Demo cuối sprint:** đánh 2 quái cùng lúc; Né Chuẩn làm chậm thời gian; phá Thế rồi Đoạt Mệnh.
> **Cập nhật:** 26/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S4-01 | Né Chuẩn và Phản kích | 4 | | Chờ test | Thử đòn chạm ở từng nhịp của cú né: 0–0,15 giây là Né Chuẩn, 0,15–0,40 giây không mất máu, sau đó mất máu, không nhịp nào sai. Đòn chớp đỏ không né chuẩn được. Phản kích quay về kẻ vừa đánh, nối được sang Chém 2. Cảnh tập: `levels/test/test_dodge.tscn` |
| S4-02 | `PoiseComponent`, choáng, Đoạt Mệnh | 4 | | Chờ test | Từ đầy máu: hai combo phá Thế ở nhát thứ sáu, nhát kế tiếp là Đoạt Mệnh 470 sát thương, tổng 1.158, vừa đủ hạ con tinh anh 1.125 máu. Ra được từ mọi phía trong 2,0 m; hai bên khớp động tác, chết thì ngã lúc rút kiếm |
| S4-03 | Tự nhắm mềm, khóa mục tiêu | 4 | | Chờ test | 40 nhát, cần lệch tới 30°, địch đứng hướng bất kỳ: xoay về và trúng 40/40 mà không khóa. Khóa, đổi, nhả bằng chuột và bằng tín hiệu tay cầm giả lập; tay cầm thật chưa có |
| S4-04 | `EnemyBase` và các trạng thái của quái | 5 | | Chờ test | `actors/enemies/`. Đuổi, đánh, mất dấu 6 giây hoặc xa chỗ đứng 20 m thì về chỗ và hồi đầy. Ba Thủy tặc đuổi 45 giây: nhiều nhất hai con cùng ra đòn, con nào cũng được lượt |
| S4-05 | Thủy tặc, lính Chấp Pháp | 5 | | Chờ test | Lên Kiếm Khách cấp 8: chém 74,6, đâm 103,0, tên 57,1, đá 25,6 máu, đúng công thức. Tên bay 18 m/giây ở độ cao 1,2 m, né chuẩn được; bị vách che thì lính đi tìm chỗ bắn khác |
| S4-06 | Hệ báo đòn | 3 | | Chờ test | `vfx/telegraph.tscn`. Bốn đòn của quái đều chớp đúng khung trong bảng; cú đá chớp ở bàn chân. Chớp đỏ đã chạy được nhưng mới dùng ở `test_dodge`: hai quái của S4 không có đòn đỏ |
| S4-07 | Navmesh cho cảnh GridMap | 1,5 | | Chờ test | 115 đường ở sân thử và 119 đường ở góc đầm, không đường nào quẹt vách. Đổi bố cục thì phải nướng lại ([kien-truc.md](../kien-truc.md), mục 3). Chưa có đường lên gò cao 1 m của góc đầm |
| S4-08 | Mô hình, động tác tạm của 2 quái; chớp báo đòn | 5 | | Chờ test | Mô hình 3D thay cho sprite 3 hướng của kế hoạch (QĐ-019). Tám động tác cho quái, hai động tác mới cho người chơi, đao, cung, mũi tên, 15 file âm thanh tạm. Tự làm hết, không tải gì |
| S4-09 | Quy ước báo đòn, số liệu Né Chuẩn | 1 | | Chờ test | [chien-dau.md](../dac-ta/chien-dau.md), mục 6 và 13; [ke-dich-va-boss.md](../dac-ta/ke-dich-va-boss.md), mục 3 |
| | **Tổng** | **32,5** | | | |

## 2. Thứ tự làm

1. S4-09 → S4-01: Né Chuẩn và Phản kích trong `test_dodge.tscn`, vùng chớp trắng xen vùng chớp đỏ.
2. S4-07 → S4-04 → S4-06, phần Thủy tặc của S4-05 và S4-08: đánh được quái cận chiến, có F3.
3. Phần lính Chấp Pháp của S4-05 và S4-08, rồi S4-03: đánh một cận chiến và một bắn tên cùng lúc, có tự nhắm và khóa mục tiêu.
4. S4-02: Phá Thế rồi Đoạt Mệnh trên Thủy tặc tinh anh.

## 3. Việc bạn cần thử hoặc quyết

**Chơi thử.** Mở cảnh trong Godot rồi bấm F6. Phím: WASD đi, chuột trái đánh, Space né, chuột giữa khóa mục tiêu, lăn chuột đổi mục tiêu; tay cầm: cần trái, X, A, R3, gạt cần phải.

| Cảnh, chỗ đứng | Làm | Đúng thì thấy |
|---|---|---|
| `test_dodge`, đứng trong vòng | Lượt chớp trắng: thấy chớp thì bấm Space | Thời gian chậm lại, tiếng chuông, vệt sáng xanh quanh người, không mất máu |
| | Ngay sau đó bấm chuột trái | Phản kích: người lao về phía bù nhìn hoặc kẻ vừa đánh, tiếng khác hẳn, số sát thương to hơn |
| | Lượt chớp đỏ, có âm trầm: cũng bấm Space như vậy | Không có chậm thời gian. Bấm quá sát thì mất máu |
| `test_arena`, góc dưới màn hình: hai Thủy tặc | Đánh hai con cùng lúc | Con nào sắp đánh cũng lóe trắng ở lưỡi đao; con chưa tới lượt đi vòng quanh |
| | Chạy xa hẳn, hoặc nấp sau trụ đá hơn 6 giây | Chúng bỏ cuộc, về chỗ và hồi đầy máu |
| `test_arena`, góc trái: Thủy tặc và lính bắn tên | Đánh cả hai cùng lúc, thử nấp sau vách đá và trụ đá | Tên bay qua vách 1 m, cắm vào trụ 2 m. Áp sát thì lính lùi hai lần rồi đá |
| `test_arena`, góc phải: Thủy tặc tinh anh (áo tím, đai hổ phách) | Đánh hai combo liền | Tiếng cồng, nó đứng choáng và nhấp nháy hổ phách |
| | Đứng gần, bấm chuột trái | Đoạt Mệnh: đâm xuyên, rút kiếm, nó ngã |
| Bất kỳ | Chuột giữa khi con trỏ ở gần một con, rồi lăn chuột | Dấu ▼ trên đầu nó, mặt luôn nhìn nó dù chạy hướng nào; lăn chuột thì sang con kế |
| Bất kỳ | F3, F2 | Trạng thái của quái; cửa sổ Né Chuẩn (người ánh vàng) |

**Cần bạn cho biết sau khi đánh thử:**

- Chớp trắng có kịp để né không. Máy đo với cú chém: bấm Né 0,10–0,23 giây sau chớp là Né Chuẩn, từ 0,25 giây trở đi là trúng đòn; người thường phản xạ cỡ 0,2–0,25 giây, nên phải đoán thêm từ lúc quái giơ đao. Thấy gấp quá thì tăng cột `flash_before_f` (đang là 15 khung) lên 18–21.
- Thủy tặc tinh anh có mềm quá không: máy bấm Đánh liên tục, không cần né, hạ nó trong khoảng 3 giây và nó chỉ kịp ra một đòn. Số là v0 bạn đã duyệt, mình chưa đổi.
- Ba Thủy tặc cùng đuổi thì khoảng mỗi giây một đòn: có dồn dập quá không.
- Bốn đòn kiếm của S3 giờ bước tới ngắn hơn 0,1–0,5 m so với bản bạn có thể đã thử, vì trước đó trượt dài hơn bảng. Thấy hụt thì tăng cột `lunge`.

**Cần bạn quyết:**

- Đòn cận chiến có xuyên vách không: CQ-10 trong [quyet-dinh.md](../quyet-dinh.md), mục 2. Hiện nay có, cả của bạn lẫn của quái. Đề xuất: vách cao quá ngực thì chặn.

**Chờ duyệt:** mũi tên đẩy lùi 0,3 m (chưa có trong bảng bạn duyệt) và các dòng ghi "(S4)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 25/12/2026 | | Đọc đặc tả, soạn kế hoạch S4; bạn duyệt ba chỗ sửa đặc tả và bảng số ([quyet-dinh.md](../quyet-dinh.md), QĐ-028 đến QĐ-030) | |
| 26/12/2026 | | S4-01 đến S4-09: code, mô hình, động tác, âm thanh tạm, sáu bài thử mới, tài liệu. Rà soát độc lập, sửa các lỗi ở mục 6. Bản build `build/s4`, đo FPS | Bước tiến chạy đều rồi mới phanh nên cú đâm 3 m của Thủy tặc trượt tới 4,3 m; đổi sang nhanh dần chậm, tổng đúng bằng bảng. Mũi tên đúng tỉ lệ thì mỏng hơn 1 pixel, phải vẽ to hơn 1,7 lần |
| | | | |

## 5. Số đo

Bản build debug, 1080p, tắt V-Sync, nhân vật đứng yên, đo một lượt bằng `--do-fps` ([kiem-thu.md](../kiem-thu.md), mục 10), ngày 26/12/2026, cảnh `test_arena`. Bản build của S3 được đo lại cùng lúc để so: số trong nhật ký S3 đo khi cửa sổ nằm ngoài màn hình nên thấp hơn.

| GPU | Mức đồ họa | S4: trung bình / 1% chậm nhất / GPU mỗi khung | S3 đo lại |
|---|---|---|---|
| GTX 1650 | Chuẩn | 163 / 114 / 2,9 ms | 200 / 144 / 2,9 ms |
| GTX 1650 | Thấp | 189 / 117 / 1,4 ms | 248 / 183 / 1,4 ms |
| AMD Radeon (tích hợp) | Thấp | 117 / 75 / 4,3 ms | 144 / 104 / 4,2 ms |
| AMD Radeon (tích hợp) | Chuẩn | 88 / 65 / 8,5 ms | 89 / 71 / 8,3 ms |

Quái vây đánh người chơi bất tử, chạy bằng Godot chứ không phải bản build, trung bình / 1% chậm nhất:

| Số quái đang chạy AI | GTX 1650, Chuẩn | AMD Radeon, Thấp |
|---|---|---|
| 0 | 195 / 145 | 144 / 95 |
| 5 | 140 / 83 | 107 / 66 |
| 12 | 91 / 54 | 77 / 53 |

Vẫn đạt mục tiêu của QĐ-024 khi có 12 con, số tối đa của một khu. Mỗi con tốn khoảng 0,5 ms CPU mỗi khung hình, GPU gần như không đổi: S5, S6 mà tụt FPS thì xem CPU trước.

## 6. Lỗi

Mỗi lỗi một mục theo mẫu ở [kiem-thu.md](../kiem-thu.md), mục 8.

**Rà soát code độc lập (26/12/2026, S4-01 đến S4-09):** không có lỗi P0. Các lỗi dưới đây đã sửa; lỗi nào về hành vi cũng dựng lại được trước khi sửa và có thêm bài thử.

- P1: tinh anh sống sót sau Đoạt Mệnh, vừa tỉnh thì bị đòn thường hạ: đứng sững, không ngã, không biến mất, chỗ đó không ra con mới. Đánh liên tục là dễ gặp (`test_poise`).
- P2: quái về chỗ hoặc đi tuần mà có người đứng chắn đúng giữa đường, hay đứng đúng chỗ cần tới, thì kẹt luôn (`test_navigation`).
- P2: quái ở xa người chơi ngay từ lúc vào cảnh vẫn chạy AI (`test_enemies`).
- P3: thấy người chơi ở bên kia nước thì quái đứng quay lưng và giữ vé mãi (`test_navigation`).
- P3: quái sinh ra sau khi bật F1 không hiện số sát thương (`test_enemies`).
- P3: sáu số cân bằng của AI còn nằm trong code, chuyển vào `BalanceConfig` và `EnemyData`. Số làm mượt chuyển động (gia tốc, khoảng dạt nhau, đà ngã) vẫn để trong code.

**Chưa sửa, để ý ở S5:**

- P3: nạp cảnh lần thứ hai thì hai nhịp đầu quái chưa có bản đồ đường đi. Lính bắn tên đứng cách người chơi dưới 4 m đúng lúc đó thì mất lượt lùi. `EnemySpawner` nên chờ bản đồ sẵn sàng rồi mới tạo quái.
- Tên bay ngang, nên lính bắn tên đứng trên gò 1 m sẽ bắn qua đầu người đứng dưới. Chưa đặt con nào ở chỗ cao.

**Script kiểm tra, sửa theo ý bạn ngày 26/12/2026:** trước đây `check-project` đếm thành lỗi mỗi khi cảnh thoát đúng lúc còn tiếng đang phát (`test_dodge` lần nào cũng dính vì âm trầm, `test_arena` thỉnh thoảng dính vì tiếng bước chân). Giờ nó bỏ qua dòng "resources still in use at exit" khi mọi thứ còn sót đều là luồng âm thanh; sót node hay resource khác thì vẫn báo. Đã thử bằng bảy cảnh cố tình để sót. Ba cảnh `test_arena`, `test_dodge`, `test_marsh` không còn dòng `LỖI` hay `CẢNH BÁO` nào.

**Bài thử `test_stress` báo hỏng oan, đã sửa cùng ngày:** nó chờ 20 nhịp rồi xem tốc độ thời gian đã về 1 chưa. Từ khi có Né Chuẩn, đoạn chậm kéo dài 0,5 giây thực, còn 20 nhịp chạy nhanh chỉ mất vài chục mili giây, nên cứ khoảng ba lượt bấm loạn thì một lượt kết thúc khi thời gian còn đang chậm. Giờ bài thử chờ theo giờ thực. Đo 326 lượt: tốc độ luôn về 1 trong 0,5 giây.

## 7. Checklist cuối sprint

- [ ] Né Chuẩn kích hoạt ổn định, không kích hoạt khi né quá sớm hoặc quá muộn.
- [ ] Thế đầy → choáng → Đoạt Mệnh chạy đúng.
- [ ] 2 quái đuổi, đánh, đi vòng vật cản, không kẹt.
- [ ] Mọi đòn của quái có báo trước.

## 8. Review S4

Soạn ngày 26/12/2026 khi mở S5, lấy từ nhật ký; phần chờ bạn chơi thử thì ghi rõ.

- **Đã xong:** code của cả chín việc, từ S4-01 tới S4-09. 16 bài thử tự động đều đạt lúc mở S5.
- **Chưa xong (lý do):** chín việc còn "Chờ test": bạn chưa chơi thử theo mục 3. Bốn ý của checklist ở mục 7 máy đã kiểm, bạn tích sau khi chơi.
- **Giờ dự kiến / thực tế:** 32,5 / chưa ghi. Bạn điền cột "Giờ thực tế" nếu muốn theo dõi.
- **Điều học được:** nhịp chớp báo và khựng đòn phải tính cùng nhịp combo của người chơi (QĐ-029), nếu không quái bị đánh liên tục sẽ không bao giờ ra được đòn. Đo quãng bước tới bằng máy mới thấy đòn kiếm của S3 trượt dài hơn bảng.
- **Điều chỉnh cho sprint sau:** S5 làm luôn mà chưa chờ chơi thử S3 và S4. Chơi thử thấy số nào chưa ổn thì sửa một lượt cho cả ba sprint. CQ-10 chốt trong S5 theo đề xuất (a).

## 9. Bàn giao

- Chín việc đã code xong ngày 26/12/2026, đều "Chờ test". Bối cảnh cho S5: [context.md](../context.md).
- Việc kế tiếp: bạn chơi thử theo mục 3 và chốt CQ-10, rồi gõ `/next-sprint` để review S4 và mở S5.
