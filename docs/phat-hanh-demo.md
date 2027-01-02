# Phát hành Demo

> **Mục đích:** các bước đưa Demo Hồi 1 ra ngoài: mở Steamworks, nộp phí, thuế, trang cửa hàng, Demo trên Steam và itch.io; việc nào phải bắt đầu sớm vì còn chờ người khác.
> **Dùng khi:** làm S13-08 (mở tài khoản), S20 (trang Steam, trailer, itch.io), tuần đệm trước cổng M3.
> **Nguồn:** tài liệu Steamworks đọc ngày 02/01/2027, link ở mục 9; [sprint-gd3-gd4.md](sprint-gd3-gd4.md), S13, S20, mục 6.2.
> **Cập nhật:** 02/01/2027

Ký hợp đồng, nộp phí, khai thuế, gửi giấy tờ là việc **bạn** phải tự làm, trợ lý không làm thay được. Phí và luật của Steam hay đổi: đọc lại trang gốc trước khi bấm trả tiền.

## 1. Mốc phải giữ

Tính ngược từ ngày định phát hành Demo, 25/04/2027 (cổng M3):

| Việc | Chậm nhất | Vì sao |
|---|---|---|
| Chốt CQ-07: bán hay chỉ làm portfolio | Trước khi nộp phí | 100 USD không hoàn lại. Nếu chỉ làm portfolio thì itch.io là đủ, bỏ qua mục 2 đến mục 5 |
| Ký hợp đồng, gửi thông tin ngân hàng, thuế, giấy tờ | 01/03/2027 | Xác minh thuế có thể mất tới 30 ngày, và hay bị hỏi thêm giấy tờ |
| Nộp phí 100 USD | 04/04/2027 | Phải qua 21 ngày từ lúc nộp phí mới được phát hành |
| Gửi duyệt trang game | 31/03/2027 nếu Demo cũng bị tính luật hai tuần; không thì cuối S20 (11/04) | Duyệt mất 1–5 ngày, Valve khuyên gửi trước 7 ngày làm việc; trang "coming soon" phải mở ít nhất hai tuần trước khi phát hành game |
| Phát hành Demo trên itch.io | 25/04/2027 | Không phải chờ ai duyệt |
| Phát hành Demo trên Steam | 25/04/2027, hoặc muộn hơn khoảng một tuần | Tùy câu trả lời số 1 ở mục 8 |

**Nên làm mục 2 và mục 3 ngay khi chốt CQ-07**, không chờ tới tháng 3: phần lớn thời gian ở đây là chờ Valve, không phải làm.

## 2. Chuẩn bị trước khi mở tài khoản

- [ ] Tài khoản Steam dùng lâu dài, đã bật Steam Guard. Ai nộp phí thì lượt tạo game gắn với tài khoản Steam của người đó, và chỉ người đó kích hoạt được.
- [ ] Họ tên đúng như ở ngân hàng, viết **không dấu**: Steamworks không nhận ký tự ngoài tiếng Anh. Không dùng tên studio hay biệt danh ở ô tên pháp lý.
- [ ] Tài khoản ngân hàng **đứng tên bạn**, nhận được USD từ nước ngoài. Hỏi ngân hàng ba thứ: mã SWIFT, địa chỉ ngân hàng bằng tiếng Anh, phí nhận tiền quốc tế.
- [ ] Giấy tờ tùy thân còn hạn. Ảnh phải là **bạn cầm giấy tờ**, thấy rõ mặt và đủ bốn góc giấy tờ, không đội mũ, không đeo kính (trừ khi ảnh trên giấy tờ cũng vậy), lưu JPEG. Trang công khai không ghi loại giấy tờ nào được nhận: xem danh sách ở chính bước gửi ảnh, có hộ chiếu thì để sẵn cùng căn cước.
- [ ] Số định danh cá nhân 12 số trên căn cước: từ 01/07/2025 số này thay mã số thuế cá nhân, và là thứ điền vào ô *Foreign TIN*.
- [ ] Thẻ hoặc cách trả tiền mà Steam nhận ở Việt Nam, trừ tiền trong Ví Steam. Chuẩn bị dư vài chục USD: Valve có thể cộng thêm thuế VAT.

## 3. Mở tài khoản và nộp phí

1. Vào [partner.steamgames.com/steamdirect](https://partner.steamgames.com/steamdirect), đăng nhập bằng tài khoản Steam ở mục 2.
2. Loại công ty chọn **Sole Proprietorship** (cá nhân kinh doanh). Ô *Company Name* điền họ tên pháp lý.
3. Đọc và ký hai văn bản: NDA và Steam Distribution Agreement. Lưu bản PDF của cả hai.
4. Nộp phí 100 USD cho một App ID. Chỉ người có quyền Admin trong Steamworks trả được. Phí không hoàn, nhưng được trừ lại sau khi game đạt 1.000 USD doanh thu điều chỉnh.
5. Điền ngân hàng: mã SWIFT hoặc routing, số tài khoản, địa chỉ ngân hàng. Tên chủ tài khoản phải trùng tên ở bước 2.
6. Làm phần thuế (mục 4) và gửi ảnh giấy tờ.
7. Theo dõi email mỗi ngày: Valve hỏi thêm giấy tờ qua email. Trong lúc đang xác minh thì không sửa được thông tin thuế, nên kiểm kỹ trước khi gửi.

**Xong khi:** trang Steamworks không còn mục nào báo thiếu, và có một App ID cho game. Ghi ngày nộp phí vào nhật ký sprint để tính mốc 21 ngày. Không ghi App ID, số tài khoản hay giấy tờ vào repo.

## 4. Thuế và tiền về

- Mẫu dùng cho cá nhân ngoài Mỹ là **W-8BEN**, điền ngay trên web dưới dạng hỏi đáp. Mẫu nhận mã số thuế nước ngoài, không bắt buộc có mã số thuế Mỹ.
- Hiệp định thuế Việt Nam – Mỹ ký năm 2015 nhưng chưa có hiệu lực (theo các hãng tư vấn thuế, chưa đối chiếu với IRS). Nước không có hiệp định thì Valve giữ 30% phần chia từ doanh số **bán ở Mỹ**. Demo miễn phí nên chưa ảnh hưởng; tính tới khi đặt giá bán game.
- Tiền về mỗi tháng một lần, cuối tháng sau, khi đã đủ 100 USD; chỉ trả USD bằng chuyển khoản SWIFT. Ngân hàng trung gian có thể trừ phí. Đổi thông tin ngân hàng thì làm trước ngày 15.
- Thu nhập từ Steam khai thuế ở Việt Nam thế nào thì hỏi người làm thuế trước khi bán bản chính thức. Tài liệu này không trả lời câu đó.

## 5. Trang game và Demo trên Steam

Demo là một App ID riêng, gắn với App ID của game. Muốn phát hành Demo thì trang game phải đang mở ở dạng "coming soon".

**Trang game (S20-03)** cần:

| Món | Yêu cầu |
|---|---|
| Ảnh bìa | 920 × 430, 462 × 174, 1232 × 706, 748 × 896 |
| Ảnh chụp | Ít nhất 5 ảnh, từ 1920 × 1080, tỉ lệ 16:9; ít nhất 4 ảnh hợp mọi lứa tuổi |
| Ảnh nền trang | 1438 × 810, không bắt buộc |
| Chữ | Mô tả ngắn, mô tả dài, tên nhà phát triển, tên nhà phát hành, yêu cầu cấu hình |
| Khảo sát nội dung | Bạo lực, máu; và nội dung do AI tạo mà người chơi nhìn, nghe, đọc thấy. Mô hình, tranh, âm, lời thoại do trợ lý dựng thuộc diện phải khai ([sprint-gd3-gd4.md](sprint-gd3-gd4.md), S20) |

- Tên nhà phát triển và nhà phát hành điền ở tab *Basic Info* của trang, là ô riêng, không phải ô tên pháp lý. Trang hướng dẫn không nói thẳng là hai tên được khác nhau: câu 2 ở mục 8.
- Ảnh chụp phải là cảnh chơi thật. Lệnh chụp ảnh của S13-05 ([kiem-thu.md](kiem-thu.md), mục 4) ra ảnh 960 × 540 không HUD, chỉ để soát cảnh: ảnh đăng Steam chụp lại ở 1920 × 1080 từ bản đẹp.
- Trước khi gửi duyệt: tìm "Thiên Mạc" và "Heavenveil" trên Steam và trên cổng tra cứu nhãn hiệu, xem có ai dùng chưa (CQ-06).

**Demo:**

1. Tạo App ID Demo từ trang game, tải build qua SteamPipe, hoàn thành danh sách kiểm của Demo.
2. Trang cửa hàng riêng cho Demo là tùy chọn. Nếu làm thì phải có trailer và ít nhất 5 ảnh chỉ thuộc Demo. Đề xuất: **không làm trang riêng**, để nút tải Demo nằm trên trang game, wishlist dồn về một chỗ.
3. Gửi duyệt cả trang và build, duyệt xong mới hiện nút *Release Demo*.

## 6. Trang itch.io (S20-05)

- Không phí, không ai duyệt, nên đây là nơi phát hành chắc chắn kịp ngày 25/04.
- Cần: ảnh bìa, 3–5 ảnh chụp, mô tả ngắn, file zip cho Windows và Linux, đánh dấu *Demo*, khai nội dung do AI tạo nếu trang hỏi.
- Link sang trang Steam để nhận wishlist.

## 7. Trailer, devlog và kiểm tra cuối

**Trailer 60–90 giây (S20-04):** 5 giây đầu là cảnh đánh, không mở bằng logo. Thứ tự gợi ý (đề xuất): đòn Đoạt Mệnh, đầm lúc sương, ba vũ khí, Tụ Nghĩa Trại, hạ Hà Bá, tên game và chữ "Demo". Nhạc phải là bài có quyền dùng trong trailer ([nhac-demo.md](nhac-demo.md), mục 3).

**Devlog:** một bài khi mở trang Steam, một bài khi phát hành Demo. Mẫu cách viết: [devlog-02.md](devlog/devlog-02.md).

**Trước khi bấm phát hành:**

- [ ] `check-project` sạch, mọi bài thử đạt, save của bản `0.2.x` mở được (S20-06).
- [ ] Bản build chạy trên một máy chưa từng cài Godot, cả Windows và Linux.
- [ ] Không còn cảnh thử, lệnh debug, sổ ghi buổi chơi trong bản công khai; F8 báo lỗi thì giữ (QĐ-013).
- [ ] Giấy phép của phông chữ, addon, nhạc nằm trong bản build; [CREDITS.md](../CREDITS.md) khớp với file thật.
- [ ] Số phiên bản `0.3.0`, [CHANGELOG.md](../CHANGELOG.md) có mục của bản này.
- [ ] Có chỗ nhận báo lỗi: email hoặc form, ghi trên cả hai trang.

## 8. Câu phải hỏi lại trong Steamworks

Các trang công khai không trả lời. Vào được Steamworks thì gửi Valve qua mục hỗ trợ đối tác, trả lời xong ghi vào đây.

1. Demo có bị tính luật 21 ngày và luật trang mở trước hai tuần như game không?
2. Tên nhà phát triển trên trang cửa hàng có được là tên studio, khác họ tên pháp lý của người ký không?
3. App ID của Demo có tốn thêm phí không? (Trang hướng dẫn không nhắc tới phí nào.)

## 9. Nguồn

Đọc ngày 02/01/2027:

- Steamworks: [Onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding), [Onboarding FAQ](https://partner.steamgames.com/doc/gettingstarted/faq), [Steam Direct](https://partner.steamgames.com/steamdirect), [Steam Direct Fee](https://partner.steamgames.com/doc/gettingstarted/appfee), [Identification Documents](https://partner.steamgames.com/doc/gettingstarted/documents), [Tax FAQ](https://partner.steamgames.com/doc/finance/taxfaq), [Payments FAQ](https://partner.steamgames.com/doc/finance/payments_salesreporting/faq), [Demos](https://partner.steamgames.com/doc/store/application/demos), [Coming Soon](https://partner.steamgames.com/doc/store/coming_soon), [Graphical Assets](https://partner.steamgames.com/doc/store/assets/standard), [Creator Homepages](https://partner.steamgames.com/doc/store/creator_homepage).
- Hiệp định thuế: [PwC Vietnam](https://taxsummaries.pwc.com/vietnam/individual/foreign-tax-relief-and-tax-treaties), [Greenback](https://www.greenbacktaxservices.com/country-guide/us-taxes-vietnam-americans/).
- Số định danh thay mã số thuế (Thông tư 86/2024/TT-BTC, Điều 38): [KPMG](https://kpmg.com/vn/vi/home/phan-tich-chuyen-sau/2025/07/pin-as-tax-code-for-vietnamese-and-e-identification-for-foreigners.html), [LuatVietnam](https://luatvietnam.vn/tin-van-ban-moi/tu-01-7-2025-so-dinh-danh-ca-nhan-thay-the-hoan-toan-ma-so-thue-ca-nhan-186-100501-article.html).

Chỗ các nguồn nói khác nhau: thời gian xác minh ghi "tới 30 ngày" ở trang Onboarding và "15–30 ngày" ở trang Steam Direct, một bản cũ ghi 2–7 ngày làm việc; thời gian duyệt trang ghi 1–5 ngày ở trang Onboarding và 3–5 ngày làm việc ở trang Release Process. Bảng mục 1 lấy số dài hơn.
