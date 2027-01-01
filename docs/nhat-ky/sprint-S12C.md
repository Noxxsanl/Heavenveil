# Nhật ký sprint S12C — Mở đầu chơi được

> **Thời gian:** 01/01 – 17/01/2027 · GĐ3 · bạn 6,5 giờ
> **Mục đích:** theo dõi trạng thái từng việc, số đo, việc bạn cần thử và bàn giao.
> **Kế hoạch:** [sprint-gd3-gd4.md](../sprint-gd3-gd4.md), mục S12C. Đặc tả và kịch bản: [mo-dau.md](../dac-ta/mo-dau.md). Quyết định: QĐ-053, QĐ-057 trong [quyet-dinh.md](../quyet-dinh.md).
> **Demo cuối sprint:** từ phim mở đầu, tạo nhân vật, thoát Trảm Tiên Đài, thua hoặc thắng Đao Phủ, tới ngôi sao đầu tiên ở Linh Đài.
> **Cập nhật:** 02/01/2027

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S12C-01 | Kịch bản Mở đầu, từng cảnh | 0,5 | | Xong | Bạn duyệt 01/01; ghi ở [mo-dau.md](../dac-ta/mo-dau.md) |
| S12C-02 | Khung cảnh truyện: tranh, lời kể, thoại, chuyển cảnh; bỏ qua được | 0,25 | | Chờ test | `ui/story/`, `data/story/`; bỏ qua ở mọi lúc đều không kẹt (`test_story`) |
| S12C-03 | Phim mở đầu | 0,75 | | Chờ test | Sáu tranh, 64 giây nếu không bấm gì; tranh là bản tạm |
| S12C-04 | Trảm Tiên Đài, gợi ý nút từng chặng | 0,75 | | Chờ test | `levels/prologue/tram_tien_dai.tscn` |
| S12C-05 | Đao Phủ Thiên Lao: thua hay thắng đều đi tiếp | 1 | | Chờ test | Công 160 thay cho 200 đã duyệt, mục 5 |
| S12C-06 | Quan tài, Đăng Nhi, Linh Đài đầu tiên | 0,5 | | Chờ test | `levels/prologue/phu_quan_trach.tscn` |
| S12C-07 | Thoại Mở đầu; chân dung Đăng Nhi | 0,75 | | Chờ test | Khoảng 800 chữ, chưa tới 2.000 như kế hoạch; chờ bạn đọc lại |
| S12C-08 | Thẻ tên, nhật ký ghi bước mấy trên mấy, câu báo hết Hồi | 0,25 | | Chờ test | "Chủ tuyến · Mở đầu · bước 2/6" |
| S12C-09 | Chơi mới vào Mở đầu; Gò Hoang ghi rõ là bản đồ thử | 0,25 | | Chờ test | Nhân vật thứ hai trở đi được chọn đi thẳng tới Gò Hoang |
| S12C-10 | Bạn chơi bản cuối sprint bằng hai xuất thân | 1,5 | | Chưa làm | Phần của bạn, mục 3 |

Cột "Giờ dự kiến" là giờ của bạn.

## 2. Thứ tự làm

Kế hoạch đã duyệt (01/01): cả năm nhóm, làm lần lượt, chưa commit.

1. S12C-01, S12C-02, S12C-07: kịch bản vào tài liệu, khung cảnh truyện, thoại.
2. S12C-03: phim mở đầu.
3. S12C-04: Trảm Tiên Đài.
4. S12C-05: Đao Phủ.
5. S12C-06, S12C-08, S12C-09: Phù Quan Trạch, thẻ tên, nối vào Chơi mới, xuất bản chơi thử.

## 3. Việc bạn cần thử

Chạy `build/s12c/windows/Heavenveil.exe`, chọn Chơi mới. Khoảng một giờ rưỡi cho cả mục. Đừng đọc trước đặc tả: mình cần biết chỗ nào bạn lúng túng.

**A. Chơi lần đầu, như người mới** (một xuất thân bạn thích, khoảng 20 phút)

| Làm | Đúng thì thấy |
|---|---|
| Xem hết phim, không bấm gì | Chữ đọc kịp, tranh lia chậm, hết phim thì tới màn tạo nhân vật |
| Chơi từ pháp trường tới Đao Phủ, chỉ nhìn dòng gợi ý lớn ở dưới màn hình | Lúc nào cũng biết phải đi đâu, bấm gì |
| Đánh Đao Phủ thật lòng | Thua thì màn tối rồi truyện đi tiếp, không có màn "đã chết" |
| Mở nắp quan tài, nói chuyện với Đăng Nhi, thắp sao, lên đò | Lên được đúng một cấp; "Hết Mở đầu" rồi tới Gò Hoang |
| Mở Nhật ký ở mỗi khu | Ghi đang ở Mở đầu, bước mấy trên mấy; việc ở Gò Hoang ghi "Bản đồ thử" |

Ghi lại: mất bao nhiêu phút, chỗ nào đứng lại không biết làm gì, chỗ nào thấy dài.

**B. Lần hai: tay cầm, xuất thân khác** (khoảng 20 phút)

| Làm | Đúng thì thấy |
|---|---|
| Chơi mới ở ô khác | Có câu hỏi "Bắt đầu từ đâu"; chọn "Từ Mở đầu" |
| Bấm B giữa phim | Tới ngay màn tạo nhân vật |
| Đi hết bằng tay cầm | Gợi ý ghi nút tay cầm; không lúc nào phải với tới bàn phím |
| Cố thắng Đao Phủ | Thắng thì có Nghịch Mệnh Bội trong túi |

**C. Tắt ngang:** thoát game ở sân canh, ở cầu đá, ngay lúc vừa gục trước Đao Phủ, và trước khi thắp sao. Bấm Tiếp tục thì đứng đúng khu, đúng mốc gần nhất, còn đủ đồ.

**D. Nhìn:** mình chưa xem được hai khu này trong cửa sổ game, chỉ xem bằng bản vẽ phần mềm. Cho biết: Trảm Tiên Đài có quá tối không; có thấy rõ đòn của Ngục Tốt và Đao Phủ không; chín tranh có dùng tạm được tới S15 không; FPS ở Trảm Tiên Đài (khoảng hai mươi cột lửa có bóng) — bật "Hiện FPS" trong Cài đặt.

**E. Đọc lại lời thoại:** các câu ghi *(đề xuất)* trong [mo-dau.md](../dac-ta/mo-dau.md), mục 3 đến 5. Câu nào không hợp thì sửa thẳng vào bảng rồi báo mình.

**F. Quyết định:** các dòng "(S12C)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4.

**G. Nhân vật cũ của bạn:** bấm Tiếp tục thì vẫn đứng ở chỗ cũ, đủ đồ, đủ hồ lô.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 01/01 – 02/01/2027 | | S12C-01 đến S12C-09; bốn bài thử mới | Chỉ chạy `--headless`. Không tải, không cài gì |
| | | | |

## 5. Số đo và kiểm tra

- **Bài thử:** 55 bài, 3.441 mục đều đạt (02/01), chạy sau lần sửa cuối. Mới: `test_prologue` 96, `test_prologue_ends` 70, `test_story` 21 mục. `test_shake_pixels` chưa chạy vì cần mở cửa sổ game; `test_duel`, `test_duel_headsman`, `test_waves` chỉ để đo.
- **`check-project`:** 346 script, 519 scene và resource, 0 lỗi, 0 cảnh báo.
- **Importer:** 270 file khớp CSV, 0 lỗi, 9 cảnh báo cũ. Bảng tính dựng lại đủ 31 tab.
- **Rà soát độc lập:** một lỗi nặng, bảy lỗi nhẹ, đã sửa hết (mục 6).
- **Đao Phủ** (người chơi máy, ba trận mỗi ô): người mới gục sau 57–89 giây với Kiếm Khách, 66–81 Võ Phu, 58–83 Tăng Nhân; người giỏi hạ được mà không gục, trong 29–54 giây. Đạo Sĩ, Vô Căn gục sớm hơn. Bảng đủ: [can-bang.md](../can-bang.md), mục 4.5.
- **Độ dài:** phim 64 giây, cảnh sao rơi 24 giây nếu không bấm gì. Máy chạy thẳng, bỏ qua lời thoại, hết cả Mở đầu trong 1,4 phút. Người mới chắc khoảng 10–12 phút, sát mức dưới của 10–20 phút; bạn đo giúp.
- **Chữ:** khoảng 800 chữ lời kể, thoại và chữ đọc được.
- **Ô lưu cũ:** file bản 1 và bản 2 mở được, giữ cảnh giới, hồ lô, chỗ đứng (`test_save`). File lưu thật của bạn không bị đụng tới.
- **Bản xuất:** `build/s12c/windows/Heavenveil.exe`, 116 MB, không commit. Chạy `--headless` tới màn hình chính không lỗi; soát trong file thấy đủ hai khu, chín tranh, thoại, nhiệm vụ, Đao Phủ. Chưa ai mở nó bằng cửa sổ.

## 6. Lỗi

Tự tìm ra và đã sửa:

| Lỗi | Cách sửa |
|---|---|
| Game treo cứng lúc gục trước Đao Phủ: lưu game gọi chốt cái chết, chốt cái chết lại xin lưu | Chỉ chốt khi chưa có cờ `f_h0_qua_dao_phu` |
| Chiêu vòng của Đao Phủ báo lỗi script vì chưa chuẩn bị vệt chém | `EnemyBase.prepare_trail()` |
| Vào được sân canh khi còn tay không | Thêm một cổng, lấy vũ khí thì mở |
| Ván cầu ở Phù Quan Trạch hụt một ô, rơi xuống nước | Kéo dài ván ở ba chỗ |
| Người mới gục trước Đao Phủ sau 20–50 giây, sớm hơn mốc đã duyệt | Công 200 xuống 160, bớt hệ số ba chiêu nặng |
| Chạy qua bàn rượu mà không nhặt hồ lô thì mất hồ lô vĩnh viễn (rà soát tìm ra) | Tới Phù Quan Trạch thì được nhận, nếu chưa có |
| Mở F8 giữa phim: phim tự hết, màn tạo nhân vật giành con trỏ của ô ghi chú (rà soát) | Đang viết báo lỗi thì phim đứng lại |
| Lời Đao Phủ còn hiện khi đã nằm trong quan tài (rà soát) | Đổi khu thì xóa phụ đề |
| Tiếng ngân của cảnh truyện kêu tiếp sang khu sau; âm nền đầm kêu ở Trảm Tiên Đài (rà soát) | Hết cảnh thì tắt; khu không có âm nền thì im |
| Cầm tay cầm giữa phim, dòng nhắc vẫn ghi phím bàn phím (rà soát) | `Settings.read_device()` |
| Gợi ý "Tương tác" tắt khi mới bấm phím, chưa lấy vũ khí (rà soát) | Dạy tới khi lấy được đồ |
| Xác Ngục Tốt còn báo động; đi đò lần hai lại hiện "Hết Mở đầu" (rà soát) | Bỏ qua con đã chết; thẻ tên chỉ hiện lần đầu |

Chưa làm, đã biết:

- Trận Đao Phủ dùng tạm nhạc của Hà Bá, tiếng quát dùng tạm tiếng lính phát hiện; Trảm Tiên Đài chưa có âm nền (S15-08).
- Trảm Tiên Đài và Phù Quan Trạch ghép từ khối của đầm; khối và đồ vật bản cuối ở S15-01.
- `test_boss_flow` bốc số theo hạt giống cố định: gặp chuỗi xui thì báo hỏng giả. Đã cho gieo lại ở mỗi lượt đo.
- Chưa dạy chiêu 2 (giữ nút Bí Kỹ) và vòng chọn phép ở Mở đầu.

## 7. Checklist cuối sprint

- [ ] Người chưa đọc hướng dẫn đi hết Trảm Tiên Đài.
- [ ] Đi hết Mở đầu bằng tay cầm.
- [ ] Mở đầu dài 10–20 phút.
- [x] Thua và thắng Đao Phủ đều đi tiếp, lưu và tải đúng: `test_prologue`, `test_prologue_ends`.
- [x] Bỏ qua phim ở mọi lúc đều tới màn tạo nhân vật: `test_story`.
- [x] Lên được cấp đầu tiên ngay ở Linh Đài Phù Quan, cả khi thua trận: `test_prologue`.
- [x] Nhân vật cũ giữ nguyên cảnh giới, hồ lô, chỗ đứng: `test_save`.

## 8. Review S12C (bản nháp)

- **Đã xong:** chín việc đầu, việc code đều "Chờ test". Còn S12C-10 là phần của bạn.
- **Khác với số đã duyệt:** Đao Phủ công 160 thay cho 200, ba hệ số chiêu thấp hơn. Phim 64 giây thay cho khoảng 90. Thêm một cổng ở sân canh.
- **Điều học được:** mỗi cái chết trong game đều đi qua `SaveManager`, nên khu nào đổi luật chết thì phải thử tắt ngang đúng lúc gục. Lỗi treo cứng nằm ở đó, chơi bình thường không thấy.
- **Rủi ro còn lại:** chưa ai nhìn hai khu mới trong cửa sổ game; độ tối và FPS của Trảm Tiên Đài là hai chỗ dễ phải chỉnh nhất.
- **Tiếp theo:** bạn chơi thử, mình sửa theo lời bạn, rồi đóng gói bản chơi thử M1, M2 (QĐ-055).

## 9. Bàn giao

- Ngày 02/01/2027: S12C-01 đến S12C-09 xong, việc code "Chờ test", đã commit và push lên `main`. Bối cảnh cho phiên sau: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3 ở trên.
- Phiên sau của trợ lý: sửa theo lời bạn sau khi chơi, rồi viết lại hướng dẫn và đóng gói bản chơi thử cho M1, M2 ([playtest.md](../playtest.md)).
