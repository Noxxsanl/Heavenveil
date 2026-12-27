# Nhật ký sprint S9 — Túi đồ, trang bị, vòng chọn

> **Thời gian:** 19/04 – 02/05/2027 · GĐ2 · 30,5 giờ dự kiến. Làm sớm: 27/12/2026, trong lúc S3 đến S8 đang chờ bạn chơi thử.
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S9. Chỗ đã được thay: [quyet-dinh.md](../quyet-dinh.md), mục 1.
> **Demo cuối sprint:** mặc đồ, đổi vũ khí, thấy kiểu né đổi theo tải trọng, dùng vòng chọn 8 ô.
> **Cập nhật:** 27/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S9-01 | Mô hình túi đồ: `ItemInstance`, gộp chồng, phân loại, dạng dễ lưu | 5 | | Chờ test | `data/classes/inventory.gd`, `item_instance.gd`; `GameState.give_item()`, `remove_item()`. Ghi ra, đọc lại y nguyên (`test_inventory`) |
| S9-02 | Ô trang bị và áp chỉ số; đánh tay không | 4 | | Chờ test | `GameState.equip()`, `actors/player/loadout.gd`. Hai ô dược dẫn của hồ lô để S10, cùng Đan Phòng. Tay không có sáu đòn riêng |
| S9-03 | Tải trọng → kiểu né nhanh, thường, nặng, quá tải | 2 | | Chờ test | `combat/dodge_profile.gd`, `states/dodge.gd`; bốn mức đo được trong `test_gear`. Cảm giác né thì cần bạn thử |
| S9-04 | Phạt thiếu yêu cầu thuộc tính; đổi vũ khí | 2,5 | | Chờ test | Dấu "!" và chữ "Thiếu Lực Đạo 16" trên HUD và trong bảng trang bị; `states/swap_weapon.gd` |
| S9-05 | Lắp Bí Kỹ và đổi Phú Linh | 3 | | Chờ test | Menu Linh Đài, mục Bí Kỹ. `test_gear_menus` lắp bằng tay cầm rồi bấm Y ra đúng chiêu |
| S9-06 | Vòng chọn 8 ô | 6 | | Chờ test | `actors/player/radial_selector.gd`, `ui/hud/radial_menu.gd`. Máy thử bằng nút tay cầm và chuột giả lập; tay cầm thật thì cần bạn thử. Lệnh bài triệu hồi có từ Giai đoạn 3 |
| S9-07 | Màn túi đồ dạng lưới; bảng trang bị có so sánh | 6 | | Chờ test | `ui/inventory/`, mở từ menu Tạm dừng. Đo bố cục bằng máy: không tràn, không cắt chữ; đẹp hay chưa thì cần bạn nhìn |
| S9-08 | Dữ liệu thử: 10 vũ khí, 6 Bí Kỹ, 8 phép, 6 ngọc bội | 2 | | Chờ test | Đủ số lượng, thêm 9 Phú Linh, 3 bộ giáp, 3 pháp khí, 2 pháp bảo, 4 đan; nhập 0 lỗi |
| | **Tổng** | **30,5** | | | |

## 2. Thứ tự làm

Kế hoạch đã duyệt (27/12): bạn cho làm hết S9 theo đề xuất, báo lại khi xong, kể cả cài hay tải gì.

1. S9-08, S9-01: class và bảng tính của pháp khí, pháp bảo, Phú Linh, Bí Kỹ, phép, giáp; `ItemInstance` và túi đồ trong `GameState`.
2. S9-02, S9-03, S9-04: ô trang bị, tay không, kiểu né, phạt thiếu yêu cầu, đổi vũ khí.
3. S9-05, S9-06: Bí Kỹ, phép, pháp bảo, đan dùng được trong trận; vòng chọn; HUD.
4. S9-07: màn Trang bị, Túi Càn Khôn; các mục mới của menu Linh Đài.
5. Bài thử, rà soát độc lập, tài liệu.

## 3. Việc bạn cần thử hoặc quyết

Mở game (F5 trong Godot). Bản 0.1.0 đã gửi người chơi thử chưa có các phần này. Muốn có đủ đồ để thử: mở console bằng phím `` ` ``, gõ `give all`.

**A. Mặc đồ, đổi vũ khí.** Trong trận Hà Bá: Esc → Trang bị.

| Làm | Đúng thì thấy |
|---|---|
| Chọn ô Vũ khí 1, đi qua từng vũ khí | Bảng bên phải đổi theo; số tăng màu xanh kèm ↑, giảm màu đỏ kèm ↓ |
| Cầm Khai Sơn Đao | Dòng "! Thiếu Lực Đạo 16", trên HUD có dấu "!"; đánh chậm và yếu hơn |
| Lắp một vũ khí vào ô 2, ra trận bấm 1 hoặc 2 (D-pad trái, phải) | Đổi vũ khí, mô hình trên tay đổi theo |
| Cởi hết vũ khí | Đấm, đá; nút Bí Kỹ báo không dùng được |

**B. Ba kiểu né.** Đây là việc quan trọng nhất của lần thử này.

| Mặc | Kiểu né |
|---|---|
| Đồ khởi đầu | Nhanh: ngắn thời gian, đi xa |
| Bốn món bộ Chấp Pháp | Thường: như bản 0.1.0 |
| Bốn món Thiết Giáp, hai vũ khí nặng | Nặng: chậm, đi gần; nặng nữa thì quá tải, không né được |

Đánh Hà Bá với cả ba kiểu. Né nặng phải khó hơn rõ mà vẫn thắng được; máy đo chưa thấy khác biệt (mục 5).

**C. Vòng chọn.** Giữ nút Pháp (Q, hoặc B trên tay cầm).

| Làm | Đúng thì thấy |
|---|---|
| Giữ quá 0,25 giây | Thời gian chậm lại, vòng tám ô hiện ra |
| Gạt cần phải, hoặc đưa chuột ra ngoài tâm, rồi thả | Ô vừa trỏ thành món ở góc trái dưới; chưa dùng món nào |
| Chạm nhanh | Dùng món đang chọn |
| Cài đặt → Vòng chọn → Nhấn nút | Nhấn Pháp là mở, không phải giữ; nhấn lần nữa thì đóng và dùng luôn món đang trỏ; bấm Đánh thì chỉ chọn |

**D. Linh Đài.** Ngồi xuống, vào Tâm Khiếu lắp phép, vào Bí Kỹ đổi chiêu và Phú Linh, rồi ra đánh thử. Có Tinh Hạch Hà Bá trong túi (`give key_tinh_hach_ha_ba`) thì hiện mục Đột phá, có Tẩy Tủy Đan thì hiện mục Tẩy tủy.

**E. Nhìn và nghe:** 36 icon món đồ, bốn mô hình vũ khí, các động tác Bí Kỹ, phép mới, sáu âm mới. Đều là bản tạm.

**F. Duyệt đề xuất:** QĐ-045 và các dòng "(S9)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 27/12/2026 | | Mở S9; S9-01 đến S9-08: túi đồ, trang bị, tay không, kiểu né, Bí Kỹ, phép, pháp bảo, vòng chọn, sáu màn hình, icon, âm, sáu bài thử mới; rà soát độc lập rồi sửa (mục 6); tài liệu | Chỉ chạy `--headless`, không mở cửa sổ game lần nào. Không cài hay tải thêm gì |
| | | | |

## 5. Số đo và kiểm tra

- **Bài thử:** 37 bài, 1.732 mục đều đạt (27/12, sau khi sửa điểm rà soát). `test_shake_pixels` chưa chạy vì cần mở cửa sổ game.
- **`check-project`:** 240 script, 274 scene và resource, 0 lỗi, 0 cảnh báo.
- **Importer:** 131 file khớp CSV, 0 lỗi. 9 cảnh báo là ba cảnh giới Giai đoạn 3 mà các Thiên Phú sau trỏ tới.
- **Bản xuất release** (`build/s9/`, không commit): đọc đủ 86 mục dữ liệu và hình từ gói của file `.exe`; mặc Thiết Giáp thì né nặng, cầm Khai Sơn Đao thiếu Lực Đạo thì công 78; mở được bốn màn hình mới. Kiểm bằng `--headless`, chưa ai chơi bản này.
- **Bảng tính:** dựng lại đủ 21 tab, tách ngược ra CSV y nguyên.
- **Bố cục:** `test_gear_layout` đo ở 1600×1080 và 1920×1080: không gì tràn khung, không cắt chữ.
- **Đánh Hà Bá bằng máy**, tay nghề 0,6, mỗi kiểu né 3 trận: kiểu nào cũng thắng.

| Kiểu né | Số nhát trúng trung bình mỗi trận |
|---|---|
| Nhanh | 26 |
| Thường | 22 |
| Nặng | 23 |

Số này chưa nói được kiểu nào khó hơn: các trận lệch nhau nhiều hơn các kiểu, và máy canh giờ theo né thường, không dùng tới quãng né dài. Phải là người chơi mới biết.

## 6. Lỗi

Rà soát độc lập (27/12): một điểm P1, hai điểm P2 và năm điểm P3, đã sửa hết.

| Mức | Lỗi | Cách sửa |
|---|---|---|
| P1 | Chém một nhát, mở menu Tạm dừng thay vũ khí, đóng menu rồi bấm Đánh thì nhân vật kẹt cứng, lỗi đỏ mỗi nhịp | Chuỗi đòn đã khác thì không nối nữa, xong nhát đang đánh là rảnh tay |
| P2 | Đang khóa mục tiêu, thả nút Pháp khi cần phải còn gạt thì khóa nhảy sang địch khác | Vòng đóng rồi cần phải về giữa mới đổi được mục tiêu |
| P2 | Trong túi đồ, rê chuột từ ô món sang nút "Mặc vào" mà đi ngang ô khác thì nút biến mất, món đổi | Đang chọn việc thì ô khác không nhận chuột rê; bấm hẳn vào mới đổi |
| P3 | Định Thân Phù mà mục tiêu vừa chết vẫn chớp và kêu như đã dùng | Báo lý do, không chớp, không kêu, không tốn hồi chiêu |
| P3 | Quái chưa thấy người chơi mà bị giữ thì hết giờ lại đứng gác như không có gì | Cử động lại được thì đuổi theo |
| P3 | Túi không có vũ khí nào thì màn Bí Kỹ vẫn cho đứng vào nút Phú Linh | Chỗ trống không nhận focus |
| P3 | Bảng gợi ý phím không nhắc nút đổi vũ khí nếu lắp vũ khí thứ hai sau khi vào cảnh | Nghe `equipment_changed` rồi thêm dòng |
| P3 | Tầm của Chưởng Tâm Lôi khi không có ai để nhắm viết cứng trong code; bảng trạng thái thiếu `SwapWeapon`, `UseItem`, `Bound` | `blind_strike_range` trong `balance.csv`; thêm vào hai bảng |

Mỗi lỗi về hành vi có ca thử. Với điểm P1 và hai điểm P2, bỏ bản sửa đi thì bài thử báo hỏng đúng chỗ.

Tự tìm ra khi kiểm:

- Chế độ nhấn của vòng chọn vẫn bắt giữ 0,25 giây để mở, trái với [thiet-ke.md](../thiet-ke.md) ("mở và đóng bằng nhấn"). Đổi thành nhấn để mở, nhấn lần nữa để đóng và dùng.
- Mở vòng bằng chuột thì ô bị chọn ngay theo chỗ con trỏ đang nằm, thường là chỗ con quái. Giờ chuột phải nhích đi mới tính.
- Hết vũ khí rồi mở lại màn Bí Kỹ thì danh sách Bí Kỹ của vũ khí cũ vẫn còn, bấm lùi là lỗi. Đã dọn lúc mở.
- Hai chỗ chữ bị cắt ở bảng Trang bị và màn Bí Kỹ: nới cột.

Còn để lại, chưa sửa:

- Thay vũ khí trong menu đúng giữa Huyết Ảnh thì nhát sau tính công của vũ khí mới. Rất khó gặp, không gây lỗi.
- Phệ Huyết Trảo hút máu theo mọi đòn trúng trong lúc nó diễn ra, kể cả viên đạn bắn trước đó.

## 7. Checklist cuối sprint

- [x] Thay vũ khí, giáp thì chỉ số và kiểu né đổi đúng: `test_gear`, `test_stats`.
- [x] Thiếu yêu cầu thì có cảnh báo và giảm sát thương: `test_gear` đo đòn trúng thật.
- [ ] Vòng chọn dùng được bằng tay cầm, chuột và chế độ nhấn: `test_radial` đạt với nút giả lập; tay cầm thật thì bạn thử (mục 3, C).

## 8. Review S9 (bản nháp)

- **Đã xong:** cả tám việc, đều "Chờ test".
- **Giờ dự kiến / thực tế:** 30,5 / chưa ghi.
- **Bằng chứng demo:** `test_gear_menus` mặc đồ, đổi vũ khí, lắp Bí Kỹ bằng nút tay cầm; `test_gear` đo ba kiểu né; `test_radial` dùng vòng chọn. Bạn tự làm theo mục 3.
- **Điều học được:** menu mở được giữa trận nghĩa là đồ có thể đổi ở bất cứ khung hình nào; hệ thống mới đọc đồ đang mặc thì phải thử cả ca đó.
- **Rủi ro còn lại:** né nặng có thể chưa đủ khó hoặc chưa đáng dùng; chưa ai nhìn các màn hình mới trong game thật; chưa có cách kiếm đồ ngoài console.
- **Tiếp theo:** S10, rèn, luyện đan, cửa hàng, rơi đồ. Bối cảnh: [context.md](../context.md), mục 6. Có kết quả chơi thử của S6 thì làm S6-03 trước.

## 9. Bàn giao

- Ngày 27/12/2026: S9-01 đến S9-08 code xong, "Chờ test". Bối cảnh cho S10: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3 ở trên; mục 3 của [sprint-S08.md](sprint-S08.md), [sprint-S07.md](sprint-S07.md) và [sprint-S06.md](sprint-S06.md) nếu chưa làm.
- Muốn sang S10 thì gõ `/next-sprint`.
