# Nhật ký sprint S12B — Chiêu thức: sách công pháp, đại đao, côn

> **Thời gian:** 01/01 – 10/01/2027 · GĐ3 · bạn 6,75 giờ
> **Mục đích:** theo dõi trạng thái từng việc, số đo, việc bạn cần thử và bàn giao.
> **Kế hoạch:** [sprint-gd3-gd4.md](../sprint-gd3-gd4.md), mục S12B. Đặc tả: [cong-phap.md](../dac-ta/cong-phap.md). Quyết định: QĐ-052, QĐ-056 trong [quyet-dinh.md](../quyet-dinh.md).
> **Demo cuối sprint:** nhặt một cuốn sách, học chiêu mới, dùng hai chiêu trên một vũ khí, đổi tâm pháp.
> **Cập nhật:** 01/01/2027

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S12B-01 | Danh sách sách công pháp | 1 | | Xong | Bạn duyệt 01/01; ghi ở [cong-phap.md](../dac-ta/cong-phap.md) |
| S12B-02 | Hệ sách: đọc, học mãi, lưu | 0,25 | | Chờ test | `test_books` |
| S12B-03 | Hai chiêu trên một vũ khí | 0,5 | | Chờ test | Nút riêng cho chiêu 2: C, LT |
| S12B-04 | Sáu Bí Kỹ mới | 0,75 | | Chờ test | `test_new_arts` |
| S12B-05 | Ba phép mới | 0,5 | | Chờ test | `test_new_spells` |
| S12B-06 | Bốn tâm pháp | 0,5 | | Chờ test | `test_inner_arts` |
| S12B-07 | Bộ đòn đại đao | 0,75 | | Chờ test | `test_movesets` |
| S12B-08 | Bộ đòn côn | 0,75 | | Chờ test | `test_movesets` |
| S12B-09 | Đặt sách ở Gò Hoang; icon, âm | 0,25 | | Chờ test | Icon và âm là bản tạm dựng bằng script |
| S12B-10 | Bài thử; cân bằng bằng người chơi máy | 0 | | Chờ test | Số đo ở mục 5 |
| S12B-11 | Bạn chơi bản cuối sprint | 1,5 | | Chưa làm | |

Cột "Giờ dự kiến" là giờ của bạn.

## 2. Thứ tự làm

Kế hoạch đã duyệt (01/01): cả năm nhóm, làm lần lượt, chưa commit.

1. S12B-01, S12B-07, S12B-08: tên vào tài liệu, hai bộ đòn.
2. S12B-02, S12B-03: hệ sách, hai chiêu một vũ khí.
3. S12B-04: sáu chiêu.
4. S12B-05, S12B-06: ba phép, bốn tâm pháp.
5. S12B-09, S12B-10: đặt sách, icon, âm, cân bằng, xuất bản chơi thử.

Quá nhiều việc thì bỏ Ngự Kiếm Thuật trước.

## 3. Việc bạn cần thử

Chạy `build/s12b/windows/Heavenveil.exe`, khoảng 45 phút: Võ Phu, Tăng Nhân, Kiếm Khách mỗi người 10 phút, rồi làm lại vài bước bằng tay cầm. Nhân vật cũ của bạn mở ra dùng được ngay, ô Bí Kỹ thứ hai để trống.

**A. Ba loại vũ khí** (cả ba người)

| Làm | Đúng thì thấy |
|---|---|
| Võ Phu: đánh bù nhìn và Thủy tặc bằng ba đòn liền, rồi giữ nút để tụ lực | Đại đao chậm và nặng hơn kiếm thấy rõ, quét rộng, địch lung lay nhanh |
| Tăng Nhân: như trên | Côn nhanh, tầm vừa, đẩy địch lùi; không giống kiếm đổi hình |
| Kiếm Khách: như trên | Như cũ |

Ghi lại đòn nào nhìn không ra đang làm gì, đòn nào thấy trễ tay.

**B. Nhặt sách, học chiêu**

| Làm | Đúng thì thấy |
|---|---|
| Mở rương trên gò | Có "Tâm Quyết: Tích Vân" trong Túi Càn Khôn, tab Công pháp |
| Chọn cuốn đó → Đọc | Báo đã học và đang vận dụng; cuốn sách mất khỏi túi |
| Hạ tên tinh anh trong trại | Rơi Võ Phổ hợp vũ khí đang cầm |
| Đọc Võ Phổ đó | Chiêu mới vào ô trống của vũ khí; HUD có hai ô Bí Kỹ |
| Mua một cuốn ở chợ trại | Mua xong và đọc rồi thì dòng đó ghi "Đã học" |
| Tìm hai rương mới: trong trại cướp, và ở bãi lau ven nước | Bàn Thạch; Độn Thổ |

**C. Hai chiêu trên một vũ khí**

| Làm | Đúng thì thấy |
|---|---|
| Bấm nhanh nút Bí Kỹ (chuột phải, Y), rồi giữ một phần tư giây | Bấm ra chiêu 1, giữ ra chiêu 2, không lần nào nhầm |
| Cài đặt → bật "Chiêu 2 ở nút riêng" | Chiêu 2 ở C và LT, chiêu 1 ra ngay lúc bấm |
| Linh Đài → Bí Kỹ: đổi chỗ hai chiêu | HUD đổi theo |

**D. Nhìn từng chiêu mới:** sáu Bí Kỹ, ba phép (bảng ở [cong-phap.md](../dac-ta/cong-phap.md), mục 3 và 4). Mình chưa xem được hiệu ứng trong game: vết nứt của Liệt Địa Trảm, kiếm bay của Ngự Kiếm Thuật, đất tung của Độn Thổ, lá bùa của Phục Địa Phù. Ghi lại chiêu nào nhìn không hiểu, chiêu nào thấy thừa.

**E. Tâm pháp:** ở Linh Đài, mục Tâm Pháp, đổi lần lượt các cái đã học rồi đánh một trận. Cái nào không thấy khác gì thì cho biết.

**F. Quyết định:** các dòng "(S12B)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4.

Độn Thổ và Phục Địa Phù cần 10 Cơ Duyên: Võ Phu dùng được ngay, Kiếm Khách thiếu 1, Tăng Nhân thiếu 4. Ngự Kiếm Thuật cần 14 Ngộ Tính: chỉ Đạo Sĩ dùng được ngay. Thiếu thì game báo "Chưa đủ …", thắp sao ở Linh Đài cho đủ.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 01/01/2027 | | S12B-01 đến S12B-10; năm bài thử mới | Chỉ chạy `--headless`. Không tải, không cài gì |
| | | | |

## 5. Số đo và kiểm tra

- **Bài thử:** 51 bài đều đạt (01/01). Sửa ngày 02/01: bản trước ghi 52 bài là sai, `test_inventory` bị sót ở lần chạy cuối. Nó còn đếm 6 Bí Kỹ và 8 phép của S9 nên sẽ báo hỏng; game không sai, số đếm đã sửa ở S12C. Mới: `test_movesets` 66, `test_books` 57, `test_new_arts` 76, `test_new_spells` 30, `test_inner_arts` 46 mục. `test_shake_pixels` chưa chạy vì cần mở cửa sổ game; `test_duel`, `test_waves` chỉ để đo.
- **`check-project`:** 319 script, 462 scene và resource, 0 lỗi, 0 cảnh báo.
- **Importer:** 259 file khớp CSV, 0 lỗi, 9 cảnh báo cũ. Bảng tính dựng lại đủ 31 tab.
- **Hạ Hà Bá, chỉ đánh thường:** Kiếm Khách 123 giây, Võ Phu 134, Tăng Nhân 130: ba bộ đòn ngang nhau. Từng chiêu: [can-bang.md](../can-bang.md), mục 4.4.
- **Ô lưu cũ:** file bản 1 mở được, lên bản 2 (`test_save`). File lưu thật của bạn không bị đụng tới.
- **Bản xuất:** `build/s12b/windows/Heavenveil.exe`, 115 MB, không commit. Chạy `--headless` tới màn hình chính không lỗi; soát trong file thấy đủ mười ba cuốn sách, bốn tâm pháp, ba bộ đòn, các cảnh hiệu ứng. Chưa ai mở nó bằng cửa sổ.

## 6. Lỗi

Tự tìm ra và đã sửa:

| Lỗi | Cách sửa |
|---|---|
| Mở màn Tâm Khiếu khi chưa học phép nào thì báo lỗi script | Xét ô trống trước khi đọc tên phép |
| Lạc Nham Côn rơi xuống rồi còn trượt thêm 1,4 m | Chạm đất là đứng lại |
| Bùa chôn nổ xong, danh sách bùa còn giữ node đã xóa | Dọn danh sách trước khi đếm |
| Ngự Kiếm Thuật hạ Hà Bá trong 70 giây, các phép khác 134 đến 177 giây | Sức mạnh mỗi thanh từ 70 xuống 50, còn 94 giây |
| Người chơi máy của `test_duel` chết thật thì hồi sinh ngoài đấu trường, trận đứng lại tới hết giờ | Nâng mốc "sắp gục", thêm chỗ tự dừng khi trận đứng lại |
| Sách đã học vẫn mua được ở cửa hàng | Người bán xét thứ sách dạy, không chỉ xét cuốn sách |

Chưa làm, đã biết:

- Bát Phương Côn đánh một con boss thì chậm hơn cả đánh thường. Đề xuất 0,35 lên 0,5 mỗi nhát, chờ bạn chơi thử ([can-bang.md](../can-bang.md), mục 4.4).
- Thương và song đoản vẫn vung như kiếm (S22-05, S22-06).
- Sách của các chiêu và phép có từ S9 đã có dữ liệu nhưng chưa đặt ở đâu: đặt vào khu thật từ S13.
- Chưa nhìn hiệu ứng trong cửa sổ game.

## 7. Checklist cuối sprint

- [ ] Bạn chơi ba người, thấy ba lối đánh khác nhau.
- [ ] Nửa giờ ở Gò Hoang nhặt được ít nhất ba cuốn.
- [x] Không có tên nào bạn chưa duyệt (QĐ-056).
- [x] Ba loại vũ khí, mỗi loại một bộ đòn riêng; Võ Phu và Tăng Nhân dùng đúng bộ của vũ khí khởi đầu: `test_movesets`.
- [x] Mọi chiêu mới có báo thiếu Linh Lực, né hủy được, có bài thử: `test_new_arts`, `test_new_spells`.
- [x] Mười ba cuốn đều có chỗ lấy, hai rương mới đi bộ tới được và mở được: `test_world`.
- [x] Nhân vật cũ tải được, ô Bí Kỹ thứ hai trống: `test_save`.

## 8. Review S12B (bản nháp)

- **Đã xong:** mười việc đầu, việc code đều "Chờ test". Còn S12B-11 là phần của bạn.
- **Khác với số đã duyệt:** chỉ một chỗ. Ngự Kiếm Thuật từ 70 xuống 50 mỗi thanh, vì bản 70 hạ Hà Bá nhanh gấp đôi các phép khác.
- **Điều học được:** người chơi máy từng đếm số nhát chứ không đếm thời gian, nên đại đao trông mạnh gần gấp đôi kiếm. Sửa cách đếm thì ba bộ đòn ngang nhau. Số đo lạ thì soát cách đo trước khi chỉnh game.
- **Rủi ro còn lại:** chưa ai nhìn các chiêu mới trong game; Bát Phương Côn có thể quá yếu khi đánh boss.
- **Tiếp theo:** bạn chơi thử, rồi S12C. Việc đầu tiên của S12C là kịch bản Mở đầu để bạn duyệt từng cảnh.

## 9. Bàn giao

- Ngày 01/01/2027: S12B-01 đến S12B-10 xong, việc code "Chờ test", đã commit và push lên `main`. Bối cảnh cho phiên sau: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3 ở trên, cùng mục 3 của [nhật ký S12A](sprint-S12A.md) nếu chưa thử.
- Phiên sau của trợ lý: sửa theo lời bạn sau khi chơi, rồi mở S12C (Mở đầu).
