# Chơi thử (playtest)

> **Mục đích:** cách tổ chức các buổi chơi thử để qua cổng M1 và M2: chuẩn bị, kịch bản buổi chơi, phiếu hỏi, cách ghi và tổng hợp kết quả.
> **Dùng khi:** S6-02, S6-03 (cổng M1); S12 (cổng M2); mỗi lần tự chơi thử sau khi chỉnh số liệu.
> **Nguồn:** [sprint-gd0-gd2.md](sprint-gd0-gd2.md), S6 và S12.
> **Cập nhật:** 24/12/2026

## 1. Các đợt chơi thử

| Đợt | Khi | Người chơi | Bản build | Câu hỏi chính |
|---|---|---|---|---|
| M1 | S6, 01–14/03/2027 | 3–5 người | Đấu trường 10 phút và boss mẫu Hà Bá, phiên bản `0.1.x` | Đánh có "đã tay" không? Thua có thấy công bằng không? |
| M2 | S12, 24/05–06/06/2027 | 2–3 người mới, chưa chơi bản M1 | Bản đồ thử đủ hệ thống, phiên bản `0.2.x` | Người mới có tự đi hết một vòng được không? |
| Tự chơi thử | Sau mỗi lần chỉnh số liệu (S6-04 trở đi) | Bạn | Bản build mới nhất | Chỗ vừa sửa có khá hơn không? |

## 2. Chọn người chơi thử

- Trộn các nhóm: 1–2 người hay chơi game kiểu Souls, 1–2 người chơi game hành động thường, 1 người ít chơi game.
- Bạn bè thường khen cho vui lòng: tin vào điều họ **làm** hơn điều họ **nói**.
- Ở xa thì chơi qua mạng: gửi file zip bản build, họ chia sẻ màn hình (Discord, Google Meet) hoặc tự quay rồi gửi video.
- Người dưới 18 tuổi cần phụ huynh đồng ý.

## 3. Chuẩn bị

- [ ] Xuất bản build theo [kiem-thu.md](kiem-thu.md), mục 7: bỏ "Export With Debug" (chỉ còn F8 báo lỗi); ghi số phiên bản.
- [ ] Chạy thử chính file zip sẽ gửi, trên một máy khác nếu có.
- [ ] Độ khó Tu Sĩ (checklist cổng M1).
- [ ] Tay cầm đã cắm và nhận; âm thanh bật.
- [ ] Phần mềm quay: Xbox Game Bar (`Win + Alt + R` bắt đầu và dừng quay, `Win + Alt + M` bật mic) hoặc OBS Studio. Quay màn hình và giọng nói, không quay mặt.
- [ ] In hoặc mở sẵn bảng quan sát (mục 6) và phiếu hỏi (mục 7, mục 8).
- [ ] Đồng hồ bấm giờ; đếm số lần thử boss.
- [ ] Xóa save và thư mục báo lỗi cũ trong `%APPDATA%\Heavenveil\` để bắt đầu sạch.

## 4. Xin đồng ý

Đọc cho người chơi trước khi bắt đầu:

> "Mình đang thử game, không phải thử bạn: chỗ nào bạn thấy khó là lỗi của game. Mình sẽ quay màn hình và giọng nói để xem lại; video chỉ mình xem, không đăng lên mạng, và sẽ xóa sau khi xong đợt thử này. Trong ghi chép bạn là một mã số, không có tên. Bạn dừng lúc nào cũng được. Bạn đồng ý chứ?"

- Muốn dùng đoạn video trong devlog thì hỏi riêng, sau buổi chơi, và chỉ dùng khi họ đồng ý rõ ràng.

## 5. Kịch bản buổi M1 (khoảng 40 phút)

| Phút | Việc | Lời dẫn |
|---|---|---|
| 0–3 | Giới thiệu, xin đồng ý | "Vừa chơi vừa nói to điều bạn đang nghĩ: định làm gì, thấy gì lạ." |
| 3–13 | Đấu trường 10 phút | "Dùng tay cầm hoặc bàn phím, chơi như ở nhà." Không giải thích nút |
| 13–30 | Boss mẫu Hà Bá: tối đa 6 lần thử hoặc 15 phút | "Giờ thử đánh boss." |
| 30–40 | Phiếu hỏi (mục 7), hỏi thêm về những lúc đáng chú ý | "Lúc phút thứ 8 bạn dừng lại, lúc đó bạn nghĩ gì?" |

**Quy tắc khi quan sát**

- Không giúp, không giải thích. Người chơi kẹt quá 3 phút mới gợi ý, và ghi lại lần gợi ý đó.
- Người chơi hỏi "nút nào làm gì" thì trả lời ngắn và ghi lại: checklist M1 tính số lần hỏi.
- Không cãi, không giải thích ý đồ thiết kế. Hỏi "bạn mong nó làm gì?" thay vì "bạn có biết là…".
- Ghi giờ trên video cạnh mỗi ghi chú để sau này tua lại.

## 6. Bảng quan sát

Mỗi người chơi một bảng.

```markdown
**Mã:** P1 · **Ngày:** … · **Phiên bản:** 0.1.x · **Thiết bị:** tay cầm / bàn phím
**Số lần hỏi nút:** … · **Số lần gợi ý:** … · **Số lần thử boss:** … · **Thắng boss:** có / không

| Phút | Chuyện gì xảy ra | Người chơi nói | Loại |
|---|---|---|---|
| 04:30 | Né liên tục tới hết Thể Lực rồi bị đánh | "Sao không né được nữa?" | bối rối |
```

Loại: **bối rối** (không hiểu), **khó chịu**, **thích**, **lỗi**. Ghi thêm đòn nào làm người chơi chết, vì số liệu boss chỉnh theo đó (S6-04).

## 7. Phiếu hỏi M1

**Thông tin chung** (không ghi tên)

1. Bạn thường chơi game gì? Đã chơi game kiểu Souls (Dark Souls, Elden Ring, Sekiro, Hollow Knight…) chưa?
2. Bạn quen chơi bằng tay cầm hay bàn phím?

**Năm câu của kế hoạch sprint**

1. Đánh có "đã tay" không? (1–5)
2. Có hiểu nút nào làm gì không? (1–5)
3. Thua boss có thấy công bằng không? (1–5)
4. Lúc nào khó chịu nhất?
5. Có muốn chơi tiếp không, vì sao?

**Hỏi thêm nếu còn thời gian:** Né Chuẩn có dễ nhận ra không? Đòn nào của boss khó đọc nhất?

## 8. Kịch bản và phiếu hỏi M2

**Nhiệm vụ giao cho người chơi**, đọc một lần, không giải thích thêm: "Tạo nhân vật, đánh vài con quái, lên một cấp, rèn vũ khí ở Lò Rèn, nhận một nhiệm vụ, rồi lưu, thoát game và vào lại."

- Quan sát chỗ người chơi dừng lại không biết làm gì tiếp, menu nào phải mở đi mở lại.
- Sau khi họ tải lại, bạn tự kiểm tra: chỉ số, túi đồ, nhiệm vụ, cờ thế giới, Linh Thạch đang rơi có giữ đúng không (checklist M2).

**Phiếu hỏi**

1. Có lúc nào bạn không biết phải làm gì tiếp không? Lúc nào?
2. Màn hình hoặc menu nào khó dùng nhất?
3. Lên cấp và rèn đồ: bạn có hiểu mình được thêm gì không? (1–5)
4. Chữ trong game có dễ đọc không? (1–5)
5. Khi có nội dung thật, bạn có muốn chơi tiếp không, vì sao?

## 9. Tổng hợp (S6-03)

Viết lại ghi chép trong vòng 24 giờ sau mỗi buổi, khi còn nhớ. Sau buổi cuối, gom vào một bảng:

| # | Vấn đề | Số người gặp | Mức | Bằng chứng | Quyết định | Việc |
|---|---|---|---|---|---|---|
| 1 | Không nhận ra đòn đỏ của Hà Bá | 3/5 | Nặng | P1 12:40, P3 18:05, P4 22:10 | Sửa | Âm báo to hơn, vòng tròn rõ hơn |

- **Quyết định** là một trong ba: **giữ** (đúng ý đồ, người chơi chỉ cần quen), **sửa**, **bỏ**.
- Từ 2 người trở lên gặp cùng một vấn đề thì coi là vấn đề thật. Một người gặp thì ghi lại, theo dõi ở đợt sau.
- Tin hành vi hơn lời nói: người chơi nói "dễ" nhưng chết 8 lần là khó.
- Phân biệt **khó** với **không công bằng**: chết vì không kịp đọc đòn là không công bằng; chết vì tham đánh là khó.
- Mỗi vấn đề "sửa" thành một việc của S6-04 trong nhật ký sprint, xếp theo số người gặp và mức độ.

## 10. Lưu kết quả và riêng tư

- Kết quả tổng hợp ghi vào `docs/nhat-ky/playtest-M1.md` (đợt M2: `playtest-M2.md`), theo mẫu dưới.
- Trong repo chỉ có mã P1, P2…; không ghi tên, tuổi chính xác, liên lạc của người chơi.
- Video, phiếu hỏi gốc, thư mục báo lỗi F8 lưu **ngoài repo**; xóa sau khi review cổng như đã hứa với người chơi.
- Lỗi tìm được ghi vào mục "Lỗi" của nhật ký sprint theo [kiem-thu.md](kiem-thu.md), mục 8.

```markdown
# Playtest M1 — dd/mm/yyyy

**Phiên bản:** 0.1.x · **Số người:** 5 · **Độ khó:** Tu Sĩ

## Người chơi
| Mã | Kinh nghiệm | Thiết bị | Lần thử boss | Thắng | Số lần hỏi nút |
|---|---|---|---|---|---|

## Điểm phiếu hỏi
| Câu | P1 | P2 | P3 | P4 | P5 | Trung bình |
|---|---|---|---|---|---|---|

## Vấn đề và quyết định
(bảng ở mục 9)

## Câu nói đáng nhớ

## Kết luận cổng M1
- [ ] Ít nhất 3/5 người muốn đánh tiếp sau 10 phút.
- [ ] Thắng boss mẫu sau 3–6 lần thử ở mức Tu Sĩ.
- [ ] Không ai phải hỏi "nút nào làm gì" quá một lần.
- [ ] Giữ 60 FPS khi đánh đông quái (đo riêng: kiem-thu.md, mục 10).

Quyết định: qua cổng / thêm 1 sprint chỉnh.
```

## 11. Đọc kết quả so với cổng

| Kết quả | Hướng xử lý |
|---|---|
| Thắng boss trong dưới 3 lần thử | Boss quá dễ: tăng sát thương hoặc rút ngắn khoảng thở |
| Quá 6 lần vẫn chưa thắng | Xem bảng quan sát: chết vì đòn khó đọc thì sửa báo đòn ([dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 13); chết vì thiếu máu thì giảm sát thương |
| Nhiều người hỏi nút | Thêm gợi ý nút trên màn hình, xem lại sơ đồ phím |
| Dưới 3/5 người muốn chơi tiếp | Đừng sang GĐ2: thêm 1 sprint chỉnh cảm giác (rủi ro đã ghi trong S6) |
