# Nhật ký sprint S12 — Lưu game, cài đặt, build tự động, cổng M2

> **Thời gian:** 31/05 – 13/06/2027 · GĐ2 · 31 giờ dự kiến. Làm sớm: 01/01/2027, trong lúc S3 đến S11 đang chờ bạn chơi thử.
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S12. Chỗ đã được thay: [quyet-dinh.md](../quyet-dinh.md), mục 1.
> **Demo cuối sprint:** tạo nhân vật → đánh → lên cấp → rèn đồ → nhận nhiệm vụ → lưu, thoát, tải lại.
> **Cập nhật:** 01/01/2027

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S12-01 | SaveManager: `GameState` ↔ JSON, tự lưu, ghi an toàn | 7 | | Chờ test | `save_manager.gd`, `save_reader.gd`; `test_save` |
| S12-02 | Cài đặt: tốc độ game, độ khó, rung tay cầm, FPS | 5 | | Chờ test | Độ khó theo ô lưu; `test_difficulty`, `test_settings` |
| S12-03 | Menu chính, chọn ô lưu, tạm dừng, chơi mới | 3 | | Chờ test | `slot_menu`, `confirm_menu`, `credits_menu`; `test_title` |
| S12-04 | GitHub Actions xuất Windows, Linux khi gắn tag | 3 | | Chờ test | Giả lập được trên máy; chưa chạy thật, cần bạn push và gắn tag |
| S12-05 | Bản đồ thử: chơi trọn vòng có lưu và tải | 5 | | Chờ test | Dùng khu Gò Hoang của S11; `test_loop` |
| S12-06 | Săn lỗi | 6 | | Chờ test | Mục 5, 6 |
| S12-07 | Devlog số 2, review cổng M2, cập nhật tài liệu | 2 | | Chờ test | Bản nháp; quyết định cổng là của bạn |
| | **Tổng** | **31** | | | |

## 2. Thứ tự làm

Kế hoạch đã duyệt (01/01): bạn cho làm hết S12 theo đề xuất, báo lại khi xong, kể cả cài hay tải gì.

1. S12-01: `GameState`, `QuestManager` ↔ từ điển, `SaveManager`, các mốc tự lưu, biểu tượng lưu, F5/F9. Thử bằng `test_save`.
2. S12-02, S12-03: độ khó, tốc độ game, rung tay cầm; màn hình chính, ba ô lưu, Ghi công.
3. S12-04, S12-05: workflow, preset Linux; đi trọn vòng ở Gò Hoang có lưu, thoát, tải lại.
4. S12-06, S12-07: rà soát độc lập, sửa lỗi, devlog, review cổng M2, tài liệu.

## 3. Việc bạn cần thử hoặc quyết

Mở game (F5 trong Godot), hoặc chạy `build/s12/windows/Heavenveil.exe`. Cả phần này khoảng 40 phút; phần A là quan trọng nhất.

**A. Trọn một vòng** (bài thử máy đã đi được, giờ cần mắt và tay thật)

| Làm | Đúng thì thấy |
|---|---|
| Chơi mới → ô 1 → tạo nhân vật, để ý dòng Độ khó ở trang Xem lại → Bắt đầu | Vào Gò Hoang, góc phải dưới hiện thẻ ngọc trong chốc lát |
| Nhận việc Lão Ngư, hạ ba lính, dựng cờ, báo tin; nghỉ ở Linh Đài, lên một cấp; mua một Cường Hóa Thạch, cường hóa kiếm | Mỗi mốc lớn thẻ ngọc lại hiện |
| Tạm dừng → Thoát game. Mở lại → Tiếp tục | Đứng ở Linh Đài vừa nghỉ; cấp, kiếm +1, Linh Thạch, nhiệm vụ còn đủ |
| Để quái đánh chết, lúc đang ngã thì bấm Alt+F4. Mở lại → Tiếp tục | Linh Thạch là 0, quay lại chỗ chết nhặt được đủ |

**B. Ô lưu:** tạo thêm một nhân vật ở ô 2; màn Tải ghi đúng tên, cấp, giờ chơi của từng người. Thử ghi đè và xóa: hỏi hai lần, con trỏ đặt sẵn ở "Thôi".

**C. Cài đặt** (Tạm dừng → Cài đặt)

| Làm | Đúng thì thấy |
|---|---|
| Tốc độ game 70% | Trận đánh chậm lại, menu không chậm theo; đánh vẫn có lực |
| Rung tay cầm, cầm tay cầm thật mà đánh | Rung cùng màn hình; tắt đi thì hết. Quá mạnh hay quá yếu thì cho biết |
| Tắt Gợi ý nút | Chữ phím trên HUD biến mất, chữ "Nói chuyện" cạnh người vẫn còn |
| Đồng bộ dọc, Hiện FPS | Số FPS ở góc phải trên |
| Đổi độ khó giữa lúc đánh | Câu tả từng mức dễ hiểu; thanh máu quái giữ nguyên tỉ lệ |

**D. Chỉ dùng tay cầm** đi hết A và B, kể cả màn Ghi công (cuộn bằng D-pad).

**E. Build tự động.** Cần bạn push, vì trợ lý không tự push. Lệnh ở mục 9. Xong vào tab Actions trên GitHub: có hai file Windows và Linux là đạt. Mỗi lượt tải hết file LFS của repo, tính vào hạn mức băng thông LFS của bạn. Bản Linux: máy này không chạy thử được; GitHub sẽ tự chạy 300 khung hình.

**F. Quyết định**

- Cổng M2: mục 7 và 8.
- Các dòng "(S12)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4, và QĐ-046, QĐ-047. Quan trọng nhất: chỉ tự lưu, không có nút lưu tay.
- Tên của bạn trong màn Ghi công: muốn ghi thế nào?
- Devlog số 2 ([devlog-02.md](../devlog/devlog-02.md)) là bản nháp, còn ba chỗ chờ ảnh.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 01/01/2027 | | Mở S12; S12-01 đến S12-07: lưu game, độ khó, cài đặt, màn hình chính, ba ô lưu, Ghi công, workflow, preset Linux, bốn bài thử mới; rà soát độc lập rồi sửa (mục 6); tài liệu | Chỉ chạy `--headless`, không mở cửa sổ game lần nào. Cài thêm một file: `linux_release.x86_64` của Godot 4.8 (tải 28 MB, 72 MB trên đĩa) vào `%APPDATA%\Godot\export_templates\4.8.stable\` ở ổ C, để xuất thử bản Linux |
| | | | |

## 5. Số đo và kiểm tra

- **Bài thử:** 48 bài, 2.831 mục đều đạt (01/01, sau khi sửa điểm rà soát). Mới: `test_save`, `test_difficulty`, `test_title`, `test_loop`. `test_shake_pixels` chưa chạy vì cần mở cửa sổ game.
- **`check-project`:** 294 script, 378 scene và resource, 0 lỗi, 0 cảnh báo; mở thử `main.tscn`, màn hình chính, Gò Hoang, Hà Bá, Thí Luyện không lỗi.
- **Importer:** 196 file khớp CSV, 0 lỗi, 9 cảnh báo cũ. Bảng tính dựng lại đủ 29 tab.
- **Bản xuất release** (`build/s12/`, không commit): Windows 112 MB, chạy `--headless` không lỗi, có kèm `CREDITS.md` và giấy phép; Linux 84 MB, chưa chạy thử được trên máy này.
- **Workflow:** chạy từng bước trên một bản chép mới tinh của dự án, không có cache: nhập hai lần, xuất, chạy exe đều được. Bước chạy thử bản Linux đã kiểm bằng ba trường hợp: chạy êm, có lỗi script, văng. Chưa chạy thật trên GitHub.
- **Ngắt giữa lúc ghi:** dừng ở từng bước ghi, lần nào cũng còn ít nhất một file tải được.
- **Kích thước file lưu:** 3,4 KB với nhân vật nhiều đồ nhất trong bài thử.

## 6. Lỗi

Rà soát độc lập (01/01): không có P0, một điểm P1, hai điểm P2, sáu điểm P3, năm điểm nghi ngờ. Đã sửa P1, P2 và các điểm P3 có thể gây lỗi.

| Mức | Lỗi | Cách sửa |
|---|---|---|
| P1 | Bước chạy thử bản Linux trong workflow luôn báo đạt, kể cả khi game văng | Thêm `pipefail`, có dòng lỗi thì dừng cả lượt |
| P2 | Lưu hỏng một lần thì lần bấm "Về màn hình chính" sau rời đi luôn mà không thử lưu lại | Lần nào cũng thử lưu lại |
| P2 | Nhân vật của bản game mới hơn bị gọi là "bản lưu không đọc được", xóa là mất thật | Gọi đúng tên; xóa thì chỉ đổi tên file |
| P3 | Tải lại thì nhật ký và danh sách truyền tống xếp theo chữ cái | Ghi giữ nguyên thứ tự |
| P3 | Nhiệm vụ có bước đã bị bỏ khỏi game có thể kẹt khi tải | Bước đầu đã thỏa sẵn thì sang bước luôn |
| P3 | Tạo nhân vật mới: đồ khởi đầu có thể tính vào nhiệm vụ của nhân vật cũ | Xóa nhiệm vụ cũ trước |
| P3 | Chạy workflow bằng tay trên nhánh có dấu `/` thì không gửi được file | Đổi `/` thành `-` trong tên |

Tự tìm ra khi kiểm:

- Về màn hình chính hoặc tải lại đúng lúc màn hình đang tối dần sau khi chết thì có lỗi script. `test_loop` tìm ra.
- Hồ lô không đầy sau khi tải nếu có Thiên Phú hay ngọc bội thêm lượt.
- Dòng báo "Nhiệm vụ mới: …" bị gãy làm hai sau khi cho xuống dòng. Đã nới khung, `test_dialogue` kiểm.

Để lại, chưa sửa:

- Bấm nút X của cửa sổ đúng lúc đĩa đầy thì game tắt luôn, không kịp báo là chưa lưu được.
- Mở hai cửa sổ game cùng chơi một ô thì bên lưu sau đè bên trước.
- Mất điện ngay sau hai lần lưu cách nhau vài giây: về lý thuyết cả hai bản có thể chưa xuống đĩa. Godot không có lệnh ép ghi.

## 7. Checklist cuối sprint và cổng M2

- [ ] Người mới chơi được trọn một vòng mà không cần hướng dẫn. Máy đi được (`test_loop`), **chưa có người thật nào thử**.
- [x] Tải lại giữ đúng chỉ số, túi đồ, nhiệm vụ, cờ thế giới, Linh Thạch đang rơi: `test_save`, `test_loop`.
- [x] Đổi số liệu trong bảng tính rồi nhập là game nhận ngay: đổi `difficulty_enemy_damage` của Phàm Nhân từ 0,7 thành 0,55 trên một bản chép, nhập, `test_difficulty` chạy theo số mới.
- [x] Không còn lỗi treo game hoặc mất save mà bài thử hay rà soát tìm được; còn lại tùy kết quả chơi thử.

## 8. Review S12 (bản nháp)

- **Đã xong:** cả bảy việc, đều "Chờ test".
- **Giờ dự kiến / thực tế:** 31 / chưa ghi.
- **Bằng chứng demo:** `test_loop` tạo nhân vật, nhận việc, đánh thật, lên cấp, rèn, thoát, tải lại, chết, tắt ngang, mở lại, nhặt Tàn Niệm; chỉ dùng nút bấm.
- **Đề xuất cho cổng M2:** phần máy kiểm được đã đạt ba trên bốn điều kiện. Điều còn lại, "người mới đi trọn một vòng mà không cần hướng dẫn", chỉ người thật trả lời được. Nên **chưa qua cổng**: chơi thử với 2–3 người mới theo [playtest.md](../playtest.md), mục 8, rồi quyết.
- **Điều học được:** bài thử đi trọn vòng tìm ra lỗi mà bài thử từng phần không thấy (về màn hình chính đúng lúc đang tối dần sau khi chết). Sprint sau nên giữ một bài như vậy cho mỗi khu thật.
- **Rủi ro còn lại:** cả S7 đến S12 chưa ai nhìn trong game thật; GitHub Actions chưa chạy thật; save từ giờ là của người chơi, nên đổi cấu trúc là phải viết hàm chuyển đổi.
- **Tiếp theo:** hai đợt chơi thử và S6-04, trước khi mở S13 ([sprint-gd3-gd4.md](../sprint-gd3-gd4.md), mục 2).

## 9. Bàn giao

- Ngày 01/01/2027: S12-01 đến S12-07 code xong, "Chờ test", chưa commit. Bối cảnh cho sprint sau: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3 ở trên, cùng mục 3 của nhật ký S6 đến S11 nếu chưa làm; rồi hai đợt chơi thử M1, M2 ([playtest.md](../playtest.md)).
- Thử build tự động: sau khi commit và push `main`, chạy `git tag v0.2.0` rồi `git push origin v0.2.0`. Tag phải trùng `config/version` trong `project.godot`.
- Thư mục `E:\ci_thu_heavenveil` (158 MB) là bản chép để thử workflow, xóa được.
- Lệnh `sprint S13` chưa in được kế hoạch mới, xem mục 6 của `context.md`.
