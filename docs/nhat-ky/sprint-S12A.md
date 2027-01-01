# Nhật ký sprint S12A — Sửa nền sau buổi chơi thử

> **Thời gian:** 01/01 – 03/01/2027 · GĐ3 · bạn khoảng 2 giờ
> **Mục đích:** theo dõi trạng thái từng việc, số đo, việc bạn cần thử và bàn giao.
> **Kế hoạch:** [sprint-gd3-gd4.md](../sprint-gd3-gd4.md), mục S12A. Quyết định: QĐ-048 đến QĐ-051 trong [quyet-dinh.md](../quyet-dinh.md).
> **Demo cuối sprint:** tạo nhân vật trên một trang, mỗi xuất thân một vẻ ngoài; vào Gò Hoang thấy bản đồ nhỏ và dấu chỉ đường.
> **Cập nhật:** 01/01/2027

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S12A-01 | Linh Lực thêm 50 gốc, tự hồi | 0 | | Chờ test | `mana_growth`, `mana_regen`, `mana_regen_delay`; `test_skills` |
| S12A-02 | Màn tạo nhân vật một trang | 0,25 | | Chờ test | `character_menu`; `test_character`, `test_title` |
| S12A-03 | Mười hai vẻ ngoài | 0,5 | | Chờ test | `actors/human_model/outfits/`, `tools/art/build_outfits.gd` |
| S12A-04 | Bản đồ nhỏ, dấu chỉ đường | 0,25 | | Chờ test | `minimap`, `goal_marker`, `quest_guide`, `MapMark`; `test_guide` |
| S12A-05 | Tài liệu, xếp lại kế hoạch | 0,25 | | Chờ test | Chen S12B, S12C trước S13 |
| S12A-06 | Bạn chơi lại bản sửa | 0,75 | | Chưa làm | Mục 3 |

Cột "Giờ dự kiến" là giờ của bạn.

## 2. Thứ tự làm

Kế hoạch đã duyệt (01/01): "đợt 1" của bản đề xuất, gồm sửa code, số liệu Linh Lực, tài liệu thiết kế và xếp lại kế hoạch sprint.

1. S12A-01 và S12A-03.
2. S12A-02.
3. S12A-04.
4. S12A-05, kiểm tra, xuất bản chơi thử.

## 3. Việc bạn cần thử

Chạy `build/s12a/windows/Heavenveil.exe`, khoảng 30 phút. Nhân vật cũ của bạn ở ô 1 vẫn dùng được, tính là nam.

**A. Màn tạo nhân vật** (Chơi mới → một ô còn trống)

| Làm | Đúng thì thấy |
|---|---|
| Vào màn, bấm Bắt đầu ngay | Vào Gò Hoang, không phải chọn gì thêm |
| Lướt qua sáu xuất thân bên trái | Nhân vật ở giữa, chỉ số bên phải đổi theo ngay |
| Ở mỗi người, đổi Dáng giữa Nam và Nữ; thử vài Màu | Mười hai dáng khác nhau, nhìn là biết ai. Ghi lại bộ nào chưa vừa ý, chỗ nào |
| Làm lại tất cả bằng tay cầm | Không kẹt ở đâu |

**B. Ra sân**

| Làm | Đúng thì thấy |
|---|---|
| Nhìn nhân vật lúc đứng, chạy, né, đánh | Áo, tóc, áo choàng không xuyên qua người quá nhiều; nhìn từ trên vẫn nhận ra mình |
| Nói chuyện với Lão Ngư, rồi đi theo dấu vàng | Mũi tên quanh người chỉ đúng hướng, số mét giảm dần; tới gần thành viên thoi trên đích |
| Nhìn bản đồ nhỏ góc phải trên | Đường chấm vàng dẫn qua cầu; Linh Đài là thoi xanh, trạm là ô cam, người có việc mới là dấu chấm than |
| Nhận "Bàn Tay Sắt", "Tiếng Sáo Trong Lau", đổi nhiệm vụ theo dõi trong nhật ký | Dấu đổi theo nhiệm vụ đang theo dõi |
| Để ý góc phải và mép trái | Linh Thạch, nhiệm vụ nằm dưới bản đồ; bảng gợi ý phím ở mép trái, không che tầm nhìn |

**C. Linh Lực:** chơi Võ Phu, dùng Bí Kỹ liên tục. Giờ được năm lần liền (trước là ba), ngừng 2 giây thì thanh tự đầy lại. Vẫn thấy ít, hay đã nhiều quá, thì cho biết.

**D. Quyết định**

- Các dòng "(S12A)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4.
- Đã quyết (01/01): chơi thử M1 và M2 bằng bản sau S12C thay cho bản 0.1.0 (QĐ-055).
- Lịch mới: M3 lùi từ 18/04 sang 25/04.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 01/01/2027 | | S12A-01 đến S12A-05; một bài thử mới | Chỉ chạy `--headless`. Không tải, không cài gì. Ảnh để soát dáng người vẽ bằng script, không phải ảnh chụp trong game |
| | | | |

## 5. Số đo và kiểm tra

- **Bài thử:** 49 bài, 2.948 mục đều đạt (01/01). Mới: `test_guide`, 61 mục; `test_character` viết lại phần màn tạo nhân vật. `test_shake_pixels` chưa chạy vì cần mở cửa sổ game.
- **`check-project`:** 303 script, 390 scene và resource, 0 lỗi, 0 cảnh báo.
- **Importer:** 196 file khớp CSV, 0 lỗi, 9 cảnh báo cũ. Bảng tính dựng lại đủ 29 tab.
- **Linh Lực lúc đầu:** Kiếm Khách 150, Võ Phu 140, Đạo Sĩ 175, Tăng Nhân 165, Thợ Săn Yêu 150, Vô Căn 150. Trước đây ít hơn mỗi người 50.
- **Vẽ nền bản đồ nhỏ:** 16–32 ms mỗi khu, một lần lúc màn hình đang tối để sang khu.
- **Ô lưu cũ:** nhân vật tạo trước S12A tải được, chỉ số và đồ giữ nguyên (`test_save`, thử thêm trên một bản chép của ô lưu thật).
- **Bản xuất:** `build/s12a/windows/Heavenveil.exe`, 114 MB, không commit. Chạy `--headless` tới màn hình chính không lỗi; soát trong file thấy đủ mười hai vẻ ngoài, màn tạo, HUD, số Linh Lực mới. Chưa ai mở nó bằng cửa sổ.

## 6. Lỗi

Tự tìm ra và đã sửa:

| Lỗi | Cách sửa |
|---|---|
| Bản đầu của màn tạo xếp xuất thân thành lưới nằm trên các lựa chọn khác: đi xuống là lỡ đổi xuất thân | Cho xuất thân đứng riêng một cột, danh sách vòng lại |
| Mũi tên chỉ đường đè lên bảng gợi ý phím ở cửa sổ 1600 × 1080 | Thu hình bầu dục mà mũi tên chạy quanh |
| Đổi khu thì dấu của khu vừa bỏ còn sót một nhịp, báo lỗi script | Hỏi `MapMark.is_here()` trước khi dùng |

Chưa làm, đã biết:

- Đích ở khu khác thì chưa chỉ gì (làm ở S13-04).
- Chưa có bản đồ cả khu (S16-07).
- Chưa nhìn trong cửa sổ game thật: màu, độ che khuất của HUD và độ "đã mắt" của dáng người chờ bạn.

## 7. Checklist cuối sprint

- [ ] Bạn chơi lại và không còn chỗ nào "không biết làm gì" ở Gò Hoang.
- [ ] Nhìn bóng người là biết xuất thân nào.
- [x] Bấm Bắt đầu ngay là vào game: `test_character`, `test_title`.
- [x] Cả ba nhiệm vụ mẫu: dấu chỉ đúng chỗ ở mọi bước: `test_guide`.
- [x] Nhân vật cũ tải được: `test_save`.

## 8. Review S12A (bản nháp)

- **Đã xong:** năm việc đầu, đều "Chờ test". Còn S12A-06 là phần của bạn.
- **Điều học được:** mười hai sprint đầu không có ai chơi, và ngay buổi chơi đầu tiên bạn tìm ra tám chỗ vướng mà bài thử máy không thể thấy. Từ giờ mỗi sprint phải có một lần bạn chơi trước khi mở sprint sau.
- **Rủi ro còn lại:** mười hai vẻ ngoài mới chỉ xem qua ảnh dựng bằng script.
- **Tiếp theo:** S12B. Việc đầu tiên là danh sách tên sách công pháp để bạn duyệt.

## 9. Bàn giao

- Ngày 01/01/2027: S12A-01 đến S12A-05 xong, "Chờ test", đã commit và push lên `main`. Bối cảnh cho phiên sau: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3 ở trên.
- Phiên sau của trợ lý: S12B-01, soạn danh sách sách công pháp, chiêu, phép, tâm pháp (tên, tác dụng, con số, nhặt ở đâu), **gửi bạn duyệt rồi mới viết code**.
- Lệnh `sprint S12B` chưa chạy được: `context.gd` chưa đọc kế hoạch mới và chưa hiểu mã có chữ. Tới khi sửa, mở mục S12B trong `docs/sprint-gd3-gd4.md` bằng cách dò tiêu đề `### S12B`.
