# Nhật ký sprint S6 — Chơi thử, chỉnh cảm giác, trợ năng cơ bản (cổng M1)

> **Thời gian:** 08/03 – 21/03/2027 · GĐ1 · 31 giờ dự kiến. Làm sớm: bắt đầu 26/12/2026, khi S3, S4, S5 đang chờ bạn chơi thử.
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S6. Chỗ đã được thay: [quyet-dinh.md](../quyet-dinh.md), mục 1.
> **Demo cuối sprint:** bản build Windows đấu trường 10 phút đã qua chơi thử.
> **Cập nhật:** 26/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S6-01 | Xuất build Windows; phím F8 chụp màn hình kèm ghi chú lỗi ra file | 2 | | Chờ test | `build/Heavenveil_v0.1.0_windows.zip`, 42 MB, giải nén là chơi. Đã chạy file `.exe`: vào Thí Luyện, vào trận Hà Bá, F8 lưu ảnh, ghi chú và thông tin máy. Chưa thử trên máy khác |
| S6-02 | Chơi thử 3–5 người: quay màn hình, phiếu hỏi | 5 | | Chưa làm | Cần người chơi thật. Đã chuẩn bị: file zip, hướng dẫn kèm trong zip, kịch bản ([playtest.md](../playtest.md), mục 5), mẫu ghi kết quả ([playtest-M1.md](playtest-M1.md)) |
| S6-03 | Tổng hợp: giữ, sửa, bỏ, xếp ưu tiên | 2 | | Chưa làm | Sau S6-02 |
| S6-04 | Chỉnh số liệu: thời gian đòn, khung bất tử, cửa sổ Né Chuẩn, độ hung hăng của quái, sát thương boss | 8 | | Đang làm | Đã đặt và đo bộ 12 đợt của Thí Luyện bằng người chơi máy. Chưa đổi số nào của đòn, né, boss: đợi S6-03. Nghe gì thì chỉnh số nào: [can-bang.md](../can-bang.md), mục 6.3 |
| S6-05 | Trợ năng cơ bản: màn đổi phím, đòn nặng ở nút riêng, tắt rung màn hình | 6 | | Chờ test | Đổi phím có hiệu lực ngay, phím trùng thì đổi chỗ. Thêm âm lượng, đồ họa, cửa sổ. Tay cầm mới thử bằng nút giả lập |
| S6-06 | Sửa lỗi | 5 | | Chờ test | Không còn lỗi chặn nào đã biết. Danh sách ở mục 6 |
| S6-07 | Devlog số 1 (GIF chiến đấu) | 2 | | Đang làm | Bản nháp [devlog-01.md](../devlog/devlog-01.md) và hai GIF đã xong; bạn đọc lại rồi đăng |
| S6-08 | Review giai đoạn, quyết định qua cổng M1 | 1 | | Chưa làm | Nháp ở mục 8. Quyết định là của bạn, sau khi có kết quả chơi thử |
| | **Tổng** | **31** | | | |

## 2. Thứ tự làm

Kế hoạch đã duyệt (26/12): bạn cho làm hết S6 theo đề xuất, báo lại khi xong.

1. S6-05, `Settings`: autoload đọc và ghi `user://settings.cfg`, menu tạm dừng, màn Cài đặt, màn Đổi phím.
2. S6-01: màn hình chính, Thí Luyện, F8, bản build phát hành.
3. S6-06, S6-04: chạy lại mọi bài thử, sửa lỗi còn treo từ S5, đo Thí Luyện bằng người chơi máy, đo FPS với 12 quái.
4. S6-07, S6-08, phần chuẩn bị của S6-02, S6-03: devlog, mẫu ghi, review.
5. Rà soát độc lập, sửa, xuất lại bản build.

**Còn lại, theo thứ tự:** bạn chơi thử (mục 3) → S6-02 → S6-03 → phần còn lại của S6-04 → đăng devlog → S6-08.

## 3. Việc bạn cần thử hoặc quyết

**A. Tự chơi trước khi gửi cho ai.** Giải nén `build/Heavenveil_v0.1.0_windows.zip` ra một thư mục ngoài dự án rồi mở `Heavenveil.exe`. Làm luôn được phần chơi thử của S3, S4, S5.

| Làm | Đúng thì thấy |
|---|---|
| Mở game | Màn hình chính "Thiên Mạc", toàn màn hình, góc dưới có "Bản thử 0.1.0" |
| Thí Luyện, chơi đủ 10 phút | Đợt 1 có một con, tới đợt 12 có 12 con. Chết thì đánh lại đợt đó. Hết giờ hiện bảng kết quả với ba lựa chọn |
| Nhìn mép phải màn hình lúc mới vào | Có bảng gợi ý phím; làm đủ ba lần một việc thì dòng đó mất |
| Đánh Hà Bá tới lúc thắng | Bảng "Đã hạ Hà Bá" ghi số lần thử |
| Esc (tay cầm: Start) → Cài đặt → Đổi phím; đổi nút Né | Dùng được ngay, tên phím trên HUD đổi theo. Chọn phím đang dùng thì game hỏi đổi chỗ |
| Bật "Đòn nặng ở nút riêng" | Giữ F (tay cầm: RT) mới tụ lực; giữ nút Đánh thì không |
| Tắt "Rung màn hình" rồi chém | Vẫn khựng hình, không rung |
| F8 giữa trận, gõ vài chữ, Lưu | Game dừng, lưu xong chỉ chỗ để file. Bấm Chơi tiếp thì chạy lại |

**Cần tay và tai của bạn, máy không kiểm được:** tay cầm thật (nút, độ nhạy cần gạt, F8 không có nút trên tay cầm), âm lượng và sáu âm giao diện mới, cảm giác đánh, chữ có dễ đọc trên màn hình của bạn không.

**B. Mời 3–5 người chơi** theo [playtest.md](../playtest.md): gửi file zip, dùng kịch bản ở mục 5, ghi vào [playtest-M1.md](playtest-M1.md). Game tự ghi sổ cho mỗi buổi chơi nên khỏi đếm số lần chết, số lần thử boss. Hai người chơi chung một máy thì thoát hẳn game giữa hai lượt.

**C. Đọc lại và đăng devlog số 1.** GIF 8,7 MB và 6,9 MB; nơi đăng giới hạn dung lượng thì dùng bản MP4 trong `build/s6/devlog/`.

**D. Duyệt đề xuất:** QĐ-034 đến QĐ-037 và các dòng ghi "(S6)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4. Đã làm theo đề xuất, đổi lại được.

**E. Quyết định cổng M1** (mục 7 và 8), sau khi có kết quả chơi thử.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 26/12/2026 | | Review S5, mở S6; `Settings` và các menu, Thí Luyện, F8, bản build 0.1.0; năm bài thử mới; đo FPS, đo Thí Luyện; devlog nháp, tài liệu; rà soát độc lập rồi sửa (mục 6) | S6-02, S6-03, S6-08 cần người chơi thật nên dừng ở phần chuẩn bị. Không cài hay tải thêm gì |
| | | | |

## 5. Số đo

**FPS với 12 quái cùng đánh.** Cảnh `test_thi_luyen`, bản build debug, 1920×1061, tắt V-Sync, ngày 26/12/2026.

| GPU | Mức đồ họa | Trung bình | 1% chậm nhất | GPU mỗi khung |
|---|---|---|---|---|
| GTX 1650 | Thấp | 99 | 65 | 2,1 ms |
| GTX 1650 | Chuẩn | 84 | 59 | 3,1 ms |
| AMD Radeon tích hợp | Thấp | 72 | 54 | 4,8 ms |
| AMD Radeon tích hợp | Chuẩn | 57 | 34 | 9,0 ms |

- Đạt mức 60 FPS của cổng M1 ở cả hai mức trên GTX 1650, và ở mức Thấp trên GPU tích hợp. Máy chỉ có GPU tích hợp thì game tự chọn mức Thấp.
- GPU còn rảnh nhiều: chỗ nghẽn là CPU, chủ yếu do AI của quái.

**Thí Luyện đo bằng người chơi máy:** [can-bang.md](../can-bang.md), mục 6.2.

**Kiểm tra tự động (26/12/2026):** 25 bài thử trong sân đạt hết. `check-project`: 167 script, 149 scene và resource, 0 lỗi, 0 cảnh báo.

## 6. Lỗi

Mỗi lỗi một mục theo mẫu ở [kiem-thu.md](../kiem-thu.md), mục 8. Tất cả đã sửa ngày 26/12/2026.

**Có sẵn từ sprint trước:**

- P0: ngồi xuống Linh Đài bằng tay cầm thì không đứng dậy được. Godot 4.8 không gán sẵn nút A, B cho `ui_accept`, `ui_cancel` (`test_menus`).
- P1: bóp cò hoặc đẩy cần một lần bị tính thành nhiều lần nhấn, vì trục tay cầm gửi nhiều sự kiện. Giờ hỏi qua `Settings.pressed()` (`test_settings`).
- P2: gọi `Fader` khi lần trước chưa xong thì chỗ đang chờ treo luôn; rời trận Hà Bá giữa chừng thì nhạc boss kêu tiếp. Hai lỗi này S5 để lại cho S11, S6 cần nên sửa luôn.

**Rà soát code độc lập (S6-01, S6-04, S6-05):**

- P0: mở F8 đè lên menu Tạm dừng rồi bấm B hoặc Start trên tay cầm thì game đứng vĩnh viễn. Giờ chỉ `TimeScale.hold_pause()` được dừng game (QĐ-037; `test_bug_report`).
- P1: gạt cần trái ở ô chọn trong Cài đặt thì giá trị nhảy liên tục (`test_menus`).
- P2: hết giờ lúc đang nghỉ vẫn thả đợt mới; hết giờ rồi chết thì phải đánh lại mãi mới tới bảng kết quả (`test_thi_luyen`).
- P2: bảng kết quả nhận phím ngay lúc hiện ra, nên người đang né bấm nhầm. Giờ nút ngủ 0,8 giây đầu (`test_thi_luyen`).
- P2: quái bị đẩy khỏi sân hoặc ra trong vách thì đợt không bao giờ hết. Giờ chỗ ra được kéo về navmesh, con nào rơi khỏi sân thì tính là đã hạ.
- P2: console và F8 mở chồng thì giẫm nhau; chọn "Cửa sổ" rồi mở lại game thì sai cỡ.
- P3: file cài đặt hỏng một phần thì mất phím mặc định; F8 lưu không được mà không báo; báo cáo hiện tên người dùng Windows trong đường dẫn; bài thử để lại rác trong `user://playtest/`.

**Bài thử `test_boss_flow` hỏng oan khoảng một lần trong năm lượt:** bài thử dời boss và người chơi trong cùng một nhịp vật lý. Giờ chờ hai nhịp, chạy 12 lượt đều đạt.

**Biết mà chưa sửa:** bảng gợi ý phím chỉ hiện lại từ đầu khi mở lại game. Thoát hẳn game giữa hai người chơi thử là đủ.

## 7. Checklist cổng M1

- [ ] Ít nhất 3/5 người muốn đánh tiếp sau 10 phút.
- [ ] Thắng boss mẫu sau 3–6 lần thử ở mức Tu Sĩ.
- [ ] Không ai phải hỏi "nút nào làm gì" quá một lần.
- [x] Giữ 60 FPS khi đánh đông quái: mục 5.

## 8. Review S6 và Giai đoạn 1 (bản nháp)

Soạn ngày 26/12/2026, trước khi có người chơi thử. Sửa lại khi có [playtest-M1.md](playtest-M1.md).

- **Đã xong:** code của S3 đến S6; bản build 0.1.0 có Thí Luyện 10 phút và trận Hà Bá; đổi phím, đòn nặng ở nút riêng, tắt rung.
- **Chưa xong (lý do):** S6-02, S6-03, S6-08 và phần chỉnh cảm giác đánh của S6-04 cần người chơi thật; devlog chờ bạn đăng; các việc S3 đến S6 đã code xong đều chờ bạn chơi thử.
- **Giờ dự kiến / thực tế:** 31 / chưa ghi.
- **Bằng chứng cho cổng M1 tới lúc này:** một trong bốn ý đạt (FPS). Ba ý còn lại máy không trả lời thay người được.
- **Đáng để ý khi chơi thử:** trận Hà Bá có thể ngắn: máy hạ nó trong 1,3–3,0 phút, mục tiêu là 2,5–4 phút ([can-bang.md](../can-bang.md), mục 4). Đợt 10 và 12 của Thí Luyện là hai chỗ máy tay nghề thấp chết nhiều nhất.
- **Điều học được:** hai lỗi nặng nhất của sprint chỉ gặp khi dùng tay cầm trong menu. Màn nào mới cũng phải có bài thử đi hết bằng tay cầm.
- **Đề xuất:** chưa kết luận cổng M1 tới khi có ít nhất ba người chơi. S7 làm lớp dữ liệu, không đụng cảm giác đánh, nên làm song song trong lúc chờ được. Nếu người chơi chê phần đánh thì dừng S7, dành một sprint để chỉnh, đúng như mục "Rủi ro" của kế hoạch.

**Quyết định cổng M1:** … (qua cổng / thêm 1 sprint chỉnh), ngày …

## 9. Bàn giao

- Ngày 26/12/2026: S6-01, S6-05, S6-06 code xong, "Chờ test". S6-04, S6-07 xong phần làm được bằng máy. S6-02, S6-03, S6-08 chờ người chơi. Bối cảnh cho S7: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3, từ A tới E.
- Có kết quả chơi thử thì gõ `/start-task S6-03`: đọc [playtest-M1.md](playtest-M1.md), chỉnh số theo [can-bang.md](../can-bang.md), mục 6.3, xuất bản 0.1.1. Muốn sang S7 trong lúc chờ thì gõ `/next-sprint`.
