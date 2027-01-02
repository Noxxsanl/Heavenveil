# Kế hoạch sprint từ Demo tới hết Hồi 5 — Thiên Mạc

> **Phạm vi:** Giai đoạn 3 (Demo: Mở đầu và Hồi 1) và Giai đoạn 4 (4a: Hồi 2, 4b: Hồi 3, 4c: Hồi 4, 4d: Hồi 5). 40 sprint: S12A, S12B, S12C, rồi S13 tới S49, nối tiếp [sprint-gd0-gd2.md](sprint-gd0-gd2.md).
> **Dùng khi:** mở một sprint từ S12A trở đi; xét cổng M3 tới M7; khi trễ và phải chọn cắt gì.
> **Giả định:** trợ lý AI viết code, dữ liệu, mô hình, thoại nháp; bạn duyệt, chơi thử và quyết. Mỗi sprint 1 tuần, cần bạn khoảng 5,75–11 giờ, trong 15–20 giờ bạn có mỗi tuần. Cách tính ở mục 1.3.
> **Lịch:** ba sprint sửa nền sau buổi chơi thử 01/01/2027, rồi chơi thử M1 và M2 (mục 2); nghỉ Tết 01/02 – 14/02/2027 như QĐ-025; S13 bắt đầu thứ Hai 15/02/2027. Bắt đầu ngày khác thì giữ thứ tự, chỉ dời ngày.
> **Nguồn:** [thiet-ke.md](thiet-ke.md); [quyet-dinh.md](quyet-dinh.md); lịch sử Git từ S1 tới S11; tài liệu Steamworks đọc ngày 31/12/2026.
> **Trạng thái:** S12A–S12C và thứ tự mới: bạn đã duyệt (01/01/2027). Từ S13 trở đi: đề xuất (31/12/2026), chờ bạn duyệt.
> **Cập nhật:** 02/01/2027

## Mục lục

1. [Các sprint lớn](#1-các-sprint-lớn)
2. [Trước S13: sửa nền, cổng M1 và M2](#2-trước-s13-sửa-nền-cổng-m1-và-m2)
3. [Chi tiết từng sprint](#3-chi-tiết-từng-sprint)
4. [Câu hỏi cần chốt](#4-câu-hỏi-cần-chốt)
5. [Rủi ro lớn](#5-rủi-ro-lớn)
6. [Phụ lục: cắt giảm, việc phải chờ người khác, sau Hồi 5](#6-phụ-lục)

---

## 1. Các sprint lớn

### 1.1 Lịch

| Sprint | Giai đoạn | Thời gian | Mục tiêu | Bản demo cuối sprint | Giờ của bạn |
|---|---|---|---|---|---|
| S12A | GĐ3 · Sửa nền | 01/01 – 03/01/2027 | Sửa chỗ vướng của buổi chơi thử | Tạo nhân vật trên một trang, mỗi xuất thân một vẻ ngoài; có bản đồ nhỏ và dấu chỉ đường | 2 |
| S12B | GĐ3 · Sửa nền | 04/01 – 10/01/2027 | Chiêu thức: sách công pháp, đại đao, côn | Nhặt một cuốn sách, học chiêu mới, dùng hai chiêu trên một vũ khí, đổi tâm pháp | 6,75 |
| S12C | GĐ3 · Sửa nền | 11/01 – 17/01/2027 | Mở đầu chơi được | Từ phim mở đầu, thoát Trảm Tiên Đài, tới Linh Đài đầu tiên; biết mình đang ở Hồi nào, bước mấy | 6,5 |
| Chơi thử | GĐ1, GĐ2 | 18/01 – 31/01/2027 | Cổng M1 và M2, chỉnh số | Người mới tự chơi, bạn ngồi xem (mục 2) | |
| S13 | GĐ3 · Demo | 15/02 – 21/02/2027 | Kịch bản Hồi 1 và khối xám cả Demo | Đi bộ từ Trảm Tiên Đài tới Tàn Kỳ Nguyên bằng khối xám, có số phút của từng khu | 9,25 |
| S14 | GĐ3 · Demo | 22/02 – 28/02/2027 | Kẻ địch Hồi 1 | Thí Luyện chạy bằng 6 loài mới, đánh bằng kiếm, đại đao, côn | 5,75 |
| S15 | GĐ3 · Demo | 01/03 – 07/03/2027 | Mở đầu bản đẹp | Mở đầu của S12C với khối, đồ vật, âm thanh thật, cả năm xuất thân đi qua được | 4,25 |
| S16 | GĐ3 · Demo | 08/03 – 14/03/2027 | Đầm Lạc Thủy và Tụ Nghĩa Trại | Từ bãi tha ma, được dân chài cứu, chiếm trại, mời đủ ba huynh đệ | 8,25 |
| S17 | GĐ3 · Demo | 15/03 – 21/03/2027 | Lạc Sương, Hà Bá bản cuối, Thiên Kiếp I | Gặp Lạc Sương, hạ Hà Bá, vượt Thiên Kiếp I, chọn Thiên Phú | 7,5 |
| S18 | GĐ3 · Demo | 22/03 – 28/03/2027 | Tàn Kỳ Nguyên, Lão Hòe và các chuỗi dài | Ban đêm ở Tàn Kỳ Nguyên, cắm cờ gọi chiến hồn, hạ Tàn Kỳ Tướng Quân, đem cổ vật cho Lão Hòe | 7,5 |
| S19 | GĐ3 · Demo | 29/03 – 04/04/2027 | Giao diện, âm thanh, cân bằng Demo | Chơi trọn Demo lần đầu, bản đẹp, có nhạc thật | 8,25 |
| S20 | GĐ3 · Demo | 05/04 – 11/04/2027 | Đóng gói Demo và trang Steam | Bản `0.3.0` chạy trên máy khác; trang Steam đã gửi duyệt | 9 |
| Đệm | GĐ3 | 12/04 – 25/04/2027 | Chơi thử, vá lỗi; tuần sau làm song song với S21 | **Cổng M3:** Demo phát hành, 7/10 người chơi hết Hồi 1 | |
| S21 | GĐ4a · Hồi 2 | 19/04 – 25/04/2027 | Kịch bản Hồi 2, bộ khối thành, khối xám | Tải save cuối Demo, đi qua 7 khu của Hồi 2, xem cùng một góc phố lúc ngày, đêm, huyết nguyệt | 8,25 |
| S22 | GĐ4a · Hồi 2 | 26/04 – 02/05/2027 | Kẻ địch Hồi 2, song đoản đao và thương | Thí Luyện với quái Hồi 2, chơi bằng Thợ Săn Yêu | 5,75 |
| S23 | GĐ4a · Hồi 2 | 03/05 – 09/05/2027 | Thương Minh | Gửi Linh Thạch, thắng một món đấu giá, hộ tống một chuyến buôn, lên Bạc Bài | 6 |
| S24 | GĐ4a · Hồi 2 | 10/05 – 16/05/2027 | Thâm nhập Thương Lan Thành | Nhận tin bộ đầu bị oan, vào thành, qua chợ đen, mời đủ ba người | 8,25 |
| S25 | GĐ4a · Hồi 2 | 17/05 – 23/05/2027 | Ngục tối, hai boss và hai đạo lộ | Xuống ngục, hạ Ngục Chủ, đánh Lạc Sương thật, chọn Thiên Mệnh hay giữ Long Mạch | 7,25 |
| S26 | GĐ4a · Hồi 2 | 24/05 – 30/05/2027 | Trầm Thành | Từ ngục xuống Trầm Thành, giải hai câu đố, gặp Cổ Thành Chủ, đọc chiếu chiêu an đầu tiên | 7 |
| S27 | GĐ4a · Hồi 2 | 31/05 – 06/06/2027 | Cướp pháp trường | Đêm huyết nguyệt, từ lúc xông vào pháp trường tới lúc chọn Thiên Phú thứ hai | 7,25 |
| S28 | GĐ4a · Hồi 2 | 07/06 – 13/06/2027 | Nội dung phụ và cân bằng Hồi 2 | Một lượt chơi liền từ Mở đầu tới hết Hồi 2 | 8 |
| Đệm | GĐ4a | 14/06 – 27/06/2027 | Chơi thử, vá lỗi, nghỉ | **Cổng M4:** chơi trọn từ Mở đầu tới hết Hồi 2 | |
| S29 | GĐ4b · Hồi 3 | 28/06 – 04/07/2027 | Kịch bản Hồi 3, bộ khối núi mây, khối xám | Đi hết Hồi 3 bằng khối xám, bay thử qua một vực giữa hai Kiếm Đài | 8,75 |
| S30 | GĐ4b · Hồi 3 | 05/07 – 11/07/2027 | Kẻ địch Hồi 3 | Từ sơn môn lên tới Kiếm Đài, đánh qua cả 5 loài | 6,25 |
| S31 | GĐ4b · Hồi 3 | 12/07 – 18/07/2027 | Đại hội Vấn Kiếm | Đăng ký, thắng ba vòng đấu, qua một kỳ khảo hạch | 7,5 |
| S32 | GĐ4b · Hồi 3 | 19/07 – 25/07/2027 | Ba huynh đệ và Phù Đường | Mời ba người, học phép ở Phù Đường, học Bí Kỹ từ Kiếm Si, truyền tống giữa các Hồi | 6,5 |
| S33 | GĐ4b · Hồi 3 | 26/07 – 01/08/2027 | Ngục yêu tộc, Lạc Sương lần 3, Kiếm Trủng | Xuống ngục, hạ Lạc Sương, chọn tha hay giết, thách đấu các đời gia chủ ở Kiếm Trủng | 8,5 |
| S34 | GĐ4b · Hồi 3 | 02/08 – 08/08/2027 | Lời chiêu an, Tông Chủ, Khai Cực | Hai save, một nhận, một từ chối, đều đánh xong Tông Chủ và lên Khai Cực | 8,75 |
| S35 | GĐ4b · Hồi 3 | 09/08 – 15/08/2027 | Nội dung phụ và cân bằng Hồi 3 | Chơi trọn Hồi 3 từ save cuối Hồi 2 | 8,5 |
| Đệm | GĐ4b | 16/08 – 29/08/2027 | Chơi thử, vá lỗi, nghỉ | **Cổng M5:** hết Hồi 3 trên cả hai nhánh | |
| S36 | GĐ4c · Hồi 4 | 30/08 – 05/09/2027 | Kịch bản hai nhánh, bộ khối vực, khối xám | Cùng một chỗ trong vực, hai save thấy hai cảnh khác nhau | 7,75 |
| S37 | GĐ4c · Hồi 4 | 06/09 – 12/09/2027 | Kẻ địch Hồi 4, Thần Thức Quét | Từ miệng vực qua rừng tinh thạch, phá ảo trận bằng Thần Thức Quét | 6,5 |
| S38 | GĐ4c · Hồi 4 | 13/09 – 19/09/2027 | Huyết Ảnh Ma Tôn, hai nhánh | Đánh Ma Tôn trên cả hai save, xem cảnh huynh đệ tử trận | 8,25 |
| S39 | GĐ4c · Hồi 4 | 20/09 – 26/09/2027 | Ba huynh đệ cuối, Long Đàn | Save giữ trung đạo có đủ 12 người ở trại; save cực đoan mất người | 7,25 |
| S40 | GĐ4c · Hồi 4 | 27/09 – 03/10/2027 | Long Cốt Nhai | Đi dọc xương sống rồng, trả lời hồn rồng, hạ Long Hồn và Cửu Anh | 8 |
| S41 | GĐ4c · Hồi 4 | 04/10 – 10/10/2027 | Trấn Tinh Bia, Tâm Ma | Đọc 107 cái tên trên bia, hạ Bia Linh, thắng Tâm Ma, lên Tự Thiên | 8,75 |
| S42 | GĐ4c · Hồi 4 | 11/10 – 17/10/2027 | Kết các đạo lộ, cân bằng Hồi 4 | Chơi trọn Hồi 4 hai lần | 9 |
| Đệm | GĐ4c | 18/10 – 31/10/2027 | Chơi thử, vá lỗi, nghỉ | **Cổng M6:** hết Hồi 4 trên cả hai nhánh | |
| S43 | GĐ4d · Hồi 5 | 01/11 – 07/11/2027 | Kịch bản Hồi 5 và bốn kết cục, khối xám | Đi qua bốn cổng theo thứ tự tùy ý, tới ngai của Đạo Tôn, bằng khối xám | 8 |
| S44 | GĐ4d · Hồi 5 | 08/11 – 14/11/2027 | Kẻ địch Hồi 5, Dị Hóa | Cổng trời đầu tiên có quái thật; save Dị Hóa cao nhìn khác hẳn | 6,75 |
| S45 | GĐ4d · Hồi 5 | 15/11 – 21/11/2027 | Bốn Thiên tướng | Hạ cả bốn theo hai thứ tự khác nhau | 8,75 |
| S46 | GĐ4d · Hồi 5 | 22/11 – 28/11/2027 | Tinh Vẫn Khanh và Ngoại Vực | Xuống hố sao rơi, gặp Khách Ngoài Trời, mang cổ vật cuối cho Lão Hòe | 8 |
| S47 | GĐ4d · Hồi 5 | 29/11 – 05/12/2027 | Đạo Tôn | Đánh Đạo Tôn từ đầu tới màn chọn, có và không có tên thật | 8,75 |
| S48 | GĐ4d · Hồi 5 | 06/12 – 12/12/2027 | Bốn kết cục và Luân Hồi | Bốn save, bốn kết, chung một cảnh sau chữ chạy | 7,75 |
| S49 | GĐ4d · Hồi 5 | 13/12 – 19/12/2027 | Khép lại và chơi trọn | Bản đủ nội dung, từ phim mở đầu tới chữ chạy | 11 |
| Đệm | GĐ4d | 20/12/2027 – 09/01/2028 | Chơi thử, vá lỗi, nghỉ | **Cổng M7:** đủ 5 Hồi, 4 kết cục | |

**Tổng:** 302 giờ của bạn trong 40 sprint, trung bình 7,6 giờ mỗi tuần, chưa kể các chặng đệm. Phần còn lại của 15–20 giờ mỗi tuần để chơi lại sau khi sửa; định mức này chưa được đo lần nào.

### 1.2 Năm cột mốc

- **M3 — 25/04/2027** (trước là 18/04): Demo (Mở đầu và Hồi 1) phát hành, chơi liền mạch 1,5–2 giờ.
- **M4 — 27/06/2027:** chơi trọn từ Mở đầu tới hết Hồi 2.
- **M5 — 29/08/2027:** hết Hồi 3, lời chiêu an rẽ được hai nhánh.
- **M6 — 31/10/2027:** hết Hồi 4 trên cả hai nhánh.
- **M7 — 09/01/2028:** đủ 5 Hồi và 4 kết cục, chính tuyến khoảng 8 giờ.

### 1.3 Nhịp làm và cách tính giờ

Kế hoạch S1–S12 tính giờ như một người tự viết hết. Thực tế đã khác, nên kế hoạch này đổi cách tính:

| | Kế hoạch cũ | Đã xảy ra |
|---|---|---|
| S1–S11 | 343 giờ, 14/12/2026 – 30/05/2027 | Commit từ 24/12 tới 28/12/2026 |
| Một sprint hệ thống | 2 tuần, khoảng 31 giờ | S7, S9, S10, S11: commit cách sprint trước 1,6–4,1 giờ |
| Phần chưa làm | | Các việc của S3–S11 còn "Chờ test"; chưa có người chơi thử nào |

- **Chỗ nghẽn là bạn, không phải code.** Vì vậy cột giờ trong bảng việc là **giờ của bạn**: duyệt, chơi, nhìn, nghe, quyết. Số 0 là việc máy tự kiểm được.
- **Giờ của trợ lý:** khoảng 2–4 giờ mỗi sprint, chia 2–3 phiên, suy từ S7–S11. Đó là các sprint hệ thống; chưa có sprint nội dung nào để đo, nên con số này phải kiểm lại ở S15-09.
- **Định mức để ước tính giờ của bạn:** duyệt kịch bản một Hồi 3 giờ; quái mới 0,25 giờ mỗi con; boss khoảng 1 giờ; khu mới 0,5–1 giờ; đọc và sửa 8.000 chữ thoại 1 giờ; duyệt gom đầu sprint và chơi bản cuối sprint 1,5–2,5 giờ.
- **Hai nhịp để chọn (CQ-12):**

| Nhịp | Bạn cần mỗi tuần | Hết Hồi 5 | Chọn khi |
|---|---|---|---|
| **1 tuần một sprint (đề xuất)** | 5,75–11 giờ | 09/01/2028 | Sau S13–S15, bạn theo kịp việc chơi thử và không còn việc nào nằm ở "Chờ test" quá một sprint |
| 2 tuần một sprint | Khoảng một nửa | Khoảng tháng 10/2028 | Việc chờ test bắt đầu dồn lại |

[thiet-ke.md](thiet-ke.md) dự tính xong cả game sau 23–28 tháng kể từ cuối 11/2026, tức 10/2028 – 03/2029. Nhịp chậm hết Hồi 5 vào đầu khoảng đó, vẫn còn chỗ cho Giai đoạn 5.

**Một tuần mẫu**

| Buổi | Bạn | Trợ lý |
|---|---|---|
| Đầu tuần, khoảng 1 giờ | Duyệt một lượt: tên, số, cách làm của cả sprint | Gom mọi đề xuất thành một danh sách |
| Giữa tuần, 2–3 phiên | Chơi phần vừa xong, ghi chỗ sai | Mỗi phiên một nhóm 2–4 việc, chạy bài thử, soát ảnh chụp |
| Cuối tuần, 2–4 giờ | Chơi bản build từ Linh Đài gần nhất; đánh dấu "Xong" hoặc trả lại | Sửa, viết bàn giao, `docs/context.md` |

### 1.4 Khối lượng mỗi Hồi

Cột "Cả game" lấy từ [thiet-ke.md](thiet-ke.md), mục "Khối lượng nội dung cần làm". Cách chia cho từng Hồi là đề xuất.

| Hạng mục | Demo | Hồi 2 | Hồi 3 | Hồi 4 | Hồi 5 | Cả game |
|---|---|---|---|---|---|---|
| Khu chính | 8 | 7 | 7 | 7 | 6 | 35 |
| Khu của đạo lộ | 0 | 1 | 2 | 3 | 2 | 8 |
| Linh Đài | 4 | 5 | 4 | 4 | 3 | 20 |
| Kẻ địch thường | 6 | 5 | 5 | 5 | 5 | 26 |
| Thú vương | 2 | 2 | 2 | 2 | 2 | 10 |
| Trận boss cốt truyện | 3 | 3 | 2 | 2 | 5 | 15 |
| Boss phụ | 1 | 1 | 2 | 2 | 2 | 8 |
| Trận đột phá | 1 | 1 | 1 | 1 | 0 | 4 |
| Huynh đệ | 3 | 3 | 3 | 3 | 0 | 12 |
| Mẫu vũ khí | 10 | 10 | 9 | 8 | 8 | 45 |
| Bí Kỹ | 12 | 5 | 6 | 4 | 4 | 31 |
| Phép | 11 | 8 | 10 | 8 | 6 | 43 |
| Tâm pháp | 4 | 0 | 0 | 0 | 0 | 4 |
| Ngọc bội | 6 | 6 | 6 | 6 | 6 | 30 |
| Bộ giáp | 8 | 5 | 5 | 4 | 3 | 25 |
| Cổ vật | 8 | 8 | 8 | 8 | 8 | 40 |
| Tranh Hồi Ức | 3 | 4 | 4 | 4 | 3 | 18 |
| Nhiệm vụ | 18 | 26 | 24 | 22 | 20 | 110 |
| Tinh Phách | 20 | 22 | 22 | 22 | 22 | 108 |
| Nhạc | 5 | 4 | 4 | 4 | 5 | 22 |
| Chân dung | 9 | 7 | 6 | 5 | 4 | 31 |
| Thoại (nghìn chữ) | 12 | 28 | 25 | 25 | 20 | 110 |

Hàng Bí Kỹ, Phép, Tâm pháp của Demo đã tính danh sách duyệt ở S12B-01 (QĐ-056): thêm sáu Bí Kỹ, ba phép, bốn tâm pháp so với [thiet-ke.md](thiet-ke.md). Tâm pháp của các Hồi sau chưa có kế hoạch.

15 trận boss cốt truyện gồm: Đao Phủ Thiên Lao, Lạc Sương lần 1, Hà Bá (Demo); Ngục Chủ Thiết Diện, Lạc Sương lần 2, Tri Phủ Huyết Nguyệt (Hồi 2); Lạc Sương lần 3, Tông Chủ và Kiếm Linh (Hồi 3); Huyết Ảnh Ma Tôn, Bia Linh Trấn Tinh (Hồi 4); bốn Thiên tướng, Đạo Tôn (Hồi 5).

### 1.5 Phụ thuộc chính

- S13 cần cổng M1: đổi nhịp đánh sau khi đã có 6 loài quái và 3 boss là phải chỉnh lại tất cả.
- Mọi sprint từ S13 cần lưu game của S12.
- Mỗi Hồi đi cùng một thứ tự: kịch bản và khối xám, kẻ địch, hệ thống mới, boss, cao trào, nội dung phụ và cân bằng. Đừng làm đẹp một khu trước khi đi hết Hồi đó bằng khối xám.
- Làm một lần, dùng nhiều lần, nên đừng đảo thứ tự: công cụ dựng khu (S13-03) cho mọi khu; khung mô hình thú (S14-01) cho mọi yêu thú; AI dùng bộ đòn của người chơi (S31-04) cho Kiếm Trủng (S33-05) và Tâm Ma (S41-03); khung Thiên tướng (S45-02) cho bốn boss.
- Lựa chọn ở Hồi 3 (S33-02, S34-01) là gốc của Hồi 4 và 5: cờ đặt sai thì phải sửa hai Hồi sau.

---

## 2. Trước S13: sửa nền, cổng M1 và M2

**01/01 – 14/02/2027**

Bạn chơi thử bản 0.2.0 ngày 01/01 và thấy năm chỗ phải làm lại trước khi dựng thêm nội dung: ngoại hình, màn tạo nhân vật, Linh Lực và chiêu thức, bản đồ bé và thiếu chỉ dẫn, thiếu Mở đầu (QĐ-048 đến QĐ-054 trong [quyet-dinh.md](quyet-dinh.md)). Vì vậy ba sprint S12A, S12B, S12C chen vào trước S13. Một phần việc của chúng kéo từ S13–S15 lên, nên M3 chỉ lùi một tuần và lịch từ S21 giữ nguyên.

| Tuần | Việc | Ai | Xong khi |
|---|---|---|---|
| 01/01 – 03/01 | S12A: sửa nền | Trợ lý, bạn thử | Bạn chơi lại, không còn chỗ nào "không biết làm gì" ở Gò Hoang |
| 04/01 – 10/01 | S12B: chiêu thức | Trợ lý; bạn duyệt tên trước | Có sách, có chiêu mới, ba vũ khí vung khác nhau |
| 11/01 – 17/01 | S12C: Mở đầu | Trợ lý, bạn duyệt kịch bản | Chơi mới là vào Mở đầu |
| 18/01 – 24/01 | Chơi thử M1 và M2 với 3–5 người ([playtest.md](playtest.md)); bạn chơi nốt các mục "Việc bạn cần thử" còn lại, có tay cầm thật | Bạn, khoảng 12 giờ | Có phiếu hỏi và sổ ghi của từng người |
| 25/01 – 31/01 | S6-03, S6-04: chỉnh số theo [can-bang.md](can-bang.md), mục 6.3; quyết hai cổng. Làm sớm S13-08 (Steamworks) và S13-09 (hỏi giá nhạc), vì hai việc này chỉ chờ người khác | Cả hai | Bạn ghi quyết định cổng M1, M2 vào nhật ký |
| 01/02 – 14/02 | Nghỉ Tết (QĐ-025) | | |

- **Chơi thử bằng bản nào** (QĐ-055): cả hai cổng dùng bản sau S12C, không dùng bản 0.1.0 đã đóng gói. S12B đổi cách đánh, nên số đo trên bản cũ sẽ không còn nói được gì về game đang làm.
- **M1 không đạt** (dưới 3/5 người muốn đánh tiếp): lùi S13 lại, chỉnh cảm giác đánh thêm một vòng. Mọi sprint sau đều dựng trên nhịp đánh này.
- **Không đủ người chơi thử trước Tết:** làm S13 trước, vì sprint này chỉ có kịch bản và khối xám; giữ S14 lại tới khi có kết quả M1.

---

## 3. Chi tiết từng sprint

Mỗi sprint gồm: mục tiêu, bản demo cuối sprint, bảng việc, ghi chú kỹ thuật, checklist, rủi ro. Cột **Loại**: Hạ tầng, Code, Art, Âm thanh, Thiết kế. Cột **Bạn**: số giờ cần bạn. Quy ước chung, định nghĩa "xong" và mẫu review vẫn theo [sprint-gd0-gd2.md](sprint-gd0-gd2.md), mục 3.

Tên riêng, hành vi quái và con số chưa có trong `docs/` thì trợ lý đề xuất đầu sprint, bạn duyệt rồi mới làm.

### Giai đoạn 3 · Demo: Mở đầu và Hồi 1

**Mục tiêu giai đoạn:** 1,5–2 giờ chơi từ Trảm Tiên Đài tới hết Thiên Kiếp I, đủ mọi hệ thống, đủ đẹp để mở trang Steam.

### S12A — Sửa nền sau buổi chơi thử

**01/01 – 03/01/2027 · GĐ3 · bạn 2 giờ**

**Mục tiêu:** bỏ những chỗ làm người mới khựng lại ngay trong mười phút đầu.

**Demo cuối sprint:** tạo nhân vật trên một trang, mỗi xuất thân một vẻ ngoài; vào Gò Hoang thấy bản đồ nhỏ và dấu chỉ đường.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S12A-01 | Linh Lực thêm 50 gốc, tự hồi 4 mỗi giây sau 2 giây (QĐ-050) | Code | 0 | — | Võ Phu dùng được năm Bí Kỹ liền, chờ nửa phút là đầy lại phần lớn |
| S12A-02 | Màn tạo nhân vật một trang (QĐ-048) | Code | 0,25 | S12A-03 | Vào màn, bấm Bắt đầu ngay là vào game |
| S12A-03 | Mười hai vẻ ngoài: sáu xuất thân, nam và nữ (QĐ-049) | Art | 0,5 | — | Nhìn bóng người là biết xuất thân nào |
| S12A-04 | Bản đồ nhỏ, dấu chỉ đường (QĐ-051) | Code | 0,25 | — | Nhận việc xong không phải hỏi đi đâu |
| S12A-05 | Cập nhật tài liệu, xếp lại kế hoạch | Thiết kế | 0,25 | — | Đặc tả khớp với game |
| S12A-06 | Chơi lại bản sửa | Thiết kế | 0,75 | S12A-04 | Bạn ghi chỗ nào còn vướng |

**Rủi ro:** mười hai vẻ ngoài dựng bằng khối có thể chưa vừa mắt bạn → nói bộ nào, chỗ nào; sửa một bộ không đụng tới mười một bộ kia.

---

### S12B — Chiêu thức: sách công pháp, đại đao, côn

**04/01 – 10/01/2027 · GĐ3 · bạn 6,75 giờ**

**Mục tiêu:** nhặt được một cuốn sách là cách đánh đổi khác, và ba loại vũ khí cầm lên thấy khác nhau ngay.

**Demo cuối sprint:** nhặt một cuốn sách, học chiêu mới, dùng hai chiêu trên một vũ khí, đổi tâm pháp.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S12B-01 | Danh sách sách công pháp: tên, loại, tác dụng, con số, nhặt ở đâu | Thiết kế | 1 | — | **Bạn duyệt từng tên trước khi viết code**; tên đã vào `thuat-ngu.md` |
| S12B-02 | Hệ sách: vật phẩm, đọc trong Túi Càn Khôn, học một lần là mãi, lưu vào ô | Code | 0,25 | S12B-01 | Đọc rồi, lưu, tải lại vẫn biết; nhặt trùng thì bán được |
| S12B-03 | Hai chiêu trên một vũ khí: bấm nút Bí Kỹ ra chiêu 1, giữ ra chiêu 2; ô HUD và màn lắp theo | Code | 0,5 | — | Không bấm nhầm; có cách thay cho người không giữ nút được |
| S12B-04 | Bí Kỹ mới cho kiếm, đại đao, côn | Code | 0,75 | S12B-01, S12B-07, S12B-08 | Mỗi chiêu một công dụng riêng, không phải cùng chiêu đổi số |
| S12B-05 | Phép mới | Code | 0,5 | S12B-01 | Như trên |
| S12B-06 | Tâm pháp: đổi lối đánh, mỗi lúc dùng một, đổi ở Linh Đài | Code | 0,5 | S12B-01 | Đổi tâm pháp là thấy khác ngay trong một trận |
| S12B-07 | Bộ đòn đại đao: 3 đòn, tụ lực, phản kích, Đoạt Mệnh (từ S14-05) | Code | 0,75 | — | Nặng và chậm hơn kiếm thấy rõ; `test_combo` đạt |
| S12B-08 | Bộ đòn côn (từ S14-06) | Code | 0,75 | — | Như trên |
| S12B-09 | Đặt sách ở Gò Hoang: rương, người bán, tinh anh, boss; icon và âm | Code | 0,25 | S12B-02 | Trong nửa giờ nhặt được ít nhất ba cuốn |
| S12B-10 | Bài thử; cân bằng bằng người chơi máy | Code | 0 | S12B-06 | Không chiêu nào hạ Hà Bá nhanh gấp đôi các chiêu khác |
| S12B-11 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 1,5 | S12B-09 | Chơi Võ Phu, Tăng Nhân, Kiếm Khách, mỗi người 10 phút |

**Ghi chú kỹ thuật**

- Cả 10 vũ khí hiện dùng chung `moveset` là `kiem` (`data/csv/weapons.csv`). Thêm bộ đòn là thêm một file trong `actors/player/movesets/`, các dòng trong `attacks.csv`, rồi đổi cột `moveset`.
- Bí Kỹ và phép đã có sẵn chỗ ghi "đã học" trong `GameState`. Tâm pháp là modifier của `StatsComponent` cộng hook như Thiên Phú, không phải hệ thống mới.
- Đổi cấu trúc ô Bí Kỹ (một thành hai) thì viết hàm chuyển đổi cho ô lưu cũ.

**Checklist cuối sprint**

- [ ] Không có tên nào bạn chưa duyệt.
- [ ] Ba vũ khí, mỗi loại một bộ đòn riêng; Võ Phu và Tăng Nhân dùng đúng bộ của vũ khí khởi đầu.
- [ ] Mọi chiêu mới có báo thiếu Linh Lực, né hủy được, có bài thử.

**Rủi ro:** quá nhiều việc trong một tuần → giữ đại đao, côn và sách; bớt số phép mới.

---

### S12C — Mở đầu chơi được

**11/01 – 17/01/2027 · GĐ3 · bạn 6,5 giờ**

**Mục tiêu:** người mở game lần đầu biết mình là ai, phải làm gì, và vừa chơi vừa học được nút.

**Demo cuối sprint:** từ phim mở đầu, tạo nhân vật, thoát Trảm Tiên Đài, thua hoặc thắng Đao Phủ, tới ngôi sao đầu tiên ở Linh Đài.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S12C-01 | Kịch bản Mở đầu, từng cảnh (phần đầu của S13-01) | Thiết kế | 0,5 | — | Bạn duyệt từng cảnh, từng tên mới |
| S12C-02 | Khung cảnh truyện: tranh, lời kể, thoại, chuyển cảnh; bỏ qua được (từ S13-06) | Code | 0,25 | — | Bỏ qua ở bất kỳ lúc nào cũng không kẹt |
| S12C-03 | Phim mở đầu 1–2 phút: 5–6 tranh pixel và lời kể, kết bằng "Ba nghìn năm sau, bia nứt." (từ S15-02) | Art | 0,75 | S12C-02 | Xem liền mạch, bỏ qua được |
| S12C-04 | Trảm Tiên Đài, khối bản đầu: học đi, đánh, né ngay trong lúc thoát lính canh; gợi ý nút theo thiết bị đang dùng (từ S15-03) | Code | 0,75 | S12C-01 | Người mới qua được mà không cần đọc hướng dẫn |
| S12C-05 | Boss Đao Phủ Thiên Lao: thua là truyện đi tiếp, thắng thì có thưởng hiếm (từ S15-04) | Code | 1 | S12C-04 | Cả hai kết quả dẫn tới cùng một cảnh; không có màn "đã chết" |
| S12C-06 | Tỉnh trong quan tài, gặp Đăng Nhi, Linh Đài đầu tiên: Phàm Thai lên Điểm Tinh, nhận Đoạn Kiếm (từ S15-05) | Code | 0,5 | S12C-05 | Lên được cấp đầu ngay tại đó |
| S12C-07 | Thoại Mở đầu, khoảng 2.000 chữ (làm xong khoảng 800 chữ, theo kịch bản đã duyệt); chân dung Đăng Nhi (từ S15-07) | Thiết kế | 0,75 | S12C-01 | Bạn đọc lại và sửa xong |
| S12C-08 | Thẻ tên khi sang Hồi; nhật ký ghi Hồi mấy, chủ tuyến đang ở bước mấy trên mấy; câu báo hết Hồi | Code | 0,25 | — | Lúc nào cũng trả lời được "đang ở đâu, còn bao xa" |
| S12C-09 | Chơi mới vào Mở đầu; xong thì sang Gò Hoang, ghi rõ là bản đồ thử | Code | 0,25 | S12C-06 | Không ai tưởng Gò Hoang là Hồi 1 |
| S12C-10 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 1,5 | S12C-09 | Chơi từ phim mở đầu bằng 2 xuất thân |

**Ghi chú kỹ thuật**

- `Level` đang bắt mọi cái chết: tạo Tàn Niệm, màn tối, về Linh Đài. Trận Đao Phủ cần một đường riêng, nếu không người chơi sẽ rơi Linh Thạch ở khu không quay lại được.
- `ControlHints` hiện là bảng ở mép trái. Trong Mở đầu, mỗi gợi ý gắn với một `AreaTrigger`, làm đúng thì tắt.
- Nhân vật mới hiện bắt đầu ở Điểm Tinh. Có Mở đầu rồi thì bắt đầu ở Phàm Thai; ô lưu cũ giữ nguyên cảnh giới.

**Checklist cuối sprint**

- [ ] Thua và thắng Đao Phủ đều đi tiếp, lưu và tải đúng.
- [ ] Đi hết Mở đầu bằng tay cầm.
- [ ] Mở đầu dài 10–20 phút.

**Rủi ro:** boss đầu tiên quá mạnh làm người mới bỏ game → cho thua trong vòng 60–90 giây, và không để người chơi phải đánh lại.

---

### S13 — Kịch bản Hồi 1 và khối xám cả Demo

**15/02 – 21/02/2027 · GĐ3 · bạn 9,25 giờ**

**Mục tiêu:** biết chắc Demo có những khu nào và đi hết mất bao lâu, trước khi làm đẹp bất cứ thứ gì.

**Demo cuối sprint:** đi bộ từ Trảm Tiên Đài tới Tàn Kỳ Nguyên bằng khối xám, có số phút của từng khu.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S13-01 | Kịch bản Hồi 1: từng cảnh, chủ tuyến 5–7 bước, 3 huynh đệ, 3–5 phụ tuyến; mọi tên mới gom vào một danh sách. Mở đầu đã có từ S12C-01 | Thiết kế | 2,5 | — | Bạn duyệt từng cảnh; tên mới đã vào `thuat-ngu.md` |
| S13-02 | Sơ đồ 8 khu: Trảm Tiên Đài, bãi tha ma, đầm ngoài, đầm trong có hang nước, chợ tán tu, Tụ Nghĩa Trại, thủy vực của Hà Bá, Tàn Kỳ Nguyên; đặt 4 Linh Đài, lối tắt, quái, rương. Khu chính rộng khoảng 120 × 100 m (QĐ-054) | Thiết kế | 1 | S13-01 | Mỗi khu có sơ đồ ô và bảng đặt vật; từ chỗ nào cũng thấy một vật mốc |
| S13-03 | Công cụ dựng khu: đọc sơ đồ chữ, đặt GridMap, chỗ quái, mốc, rồi nướng navmesh | Code | 0 | S13-02 | Đổi một ký tự trong sơ đồ, chạy lại thì khu đổi theo; `test_navigation` đi được mọi khu |
| S13-04 | Khối xám cả 8 khu, nối bằng biển chỉ đường | Code | 1,5 | S13-03 | Đi hết không lọt sàn; tổng thời gian so được với 1,5–2 giờ |
| S13-05 | Chụp ảnh theo điểm: bạn chạy một lệnh, game đi qua các góc đã đánh dấu và lưu PNG | Code | 0,5 | S13-04 | Một lệnh ra đủ ảnh của mọi khu; trợ lý mở ảnh ra soát được |
| S13-06 | Khung cảnh truyện: đã kéo lên S12C-02 | — | 0 | — | — |
| S13-07 | `StatusEffectComponent`: phá giáp, trúng độc, hàn băng, thiêu đốt, chấn động, chảy máu; thanh tích và kháng | Code | 0,75 | — | Mỗi hiệu ứng có bài thử; thanh tích thấy được trên địch và trên HUD |
| S13-08 | Mở tài khoản Steamworks, nộp phí 100 USD cho game, gửi xác minh | Hạ tầng | 1 | — | Tài khoản được duyệt |
| S13-09 | Hỏi giá nhạc Demo 4–5 bài: thuê, hoặc mua giấy phép; gửi moodboard | Âm thanh | 1 | — | Có ít nhất 2 phương án kèm giá (CQ-21) |
| S13-10 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 1 | S13-04 | Có danh sách chỗ dài, chỗ trống, chỗ lạc |

**Ghi chú kỹ thuật**

```gdscript
# Mỗi ký tự của sơ đồ ứng với một khối: x là ID trong MeshLibrary, y là tầng.
const BLOCKS: Dictionary[String, Vector2i] = {
	".": Vector2i(0, -1),  # đất
	"~": Vector2i(2, -1),  # nước
	"=": Vector2i(10, -1),  # đường đá
	"#": Vector2i(6, 0),  # tường đá, xếp trên nền
}


func lay_row(grid: GridMap, row: String, z: int) -> void:
	for x: int in row.length():
		if BLOCKS.has(row[x]):
			var block: Vector2i = BLOCKS[row[x]]
			grid.set_cell_item(Vector3i(x, block.y, z), block.x)
```

- Khu mới lấy gốc `Level` như `test_systems.tscn`. Khu nào cũng nên có chỗ cao chỗ thấp: S11 cho thấy sân phẳng giấu lỗi tên bay và đường đi.
- Khu rộng gấp năm Gò Hoang: đo lại thời gian vẽ nền bản đồ nhỏ (`MapImage`, 16–32 ms ở các khu hiện có), navmesh, số quái chạy AI cùng lúc. Vật nào người chơi cần tìm thì gắn `MapMark`.
- Đích nhiệm vụ ở khu khác hiện chưa chỉ gì; nối xong 8 khu thì cho dấu chỉ tới biển sang khu đó.
- S13-05 cần cửa sổ game, và 26/12 máy đã màn hình xanh lúc mở cửa sổ. Vì vậy lệnh này do bạn chạy, khi đã lưu hết việc khác.

**Checklist cuối sprint**

- [ ] Kịch bản đã duyệt; không còn tên nào trợ lý tự đặt mà bạn chưa xem.
- [ ] Đi hết 8 khu bằng khối xám, có bảng số phút.
- [ ] Ảnh chụp của mọi khu nằm trong một thư mục.
- [ ] Sáu hiệu ứng trạng thái có bài thử.

**Rủi ro:** đứt mạch sau Tết → phiên đầu chỉ đọc bàn giao và chơi lại bản cũ 1 giờ, rồi mới duyệt việc mới. Khu rộng mà trống thì chán hơn khu bé → mỗi 15–20 giây chạy phải gặp một thứ đáng dừng lại. Đi bằng khối xám đã quá 2 giờ → bỏ bớt khu ngay ở sprint này, đừng để tới lúc đã làm đẹp.

---

### S14 — Kẻ địch Hồi 1

**22/02 – 28/02/2027 · GĐ3 · bạn 5,75 giờ**

**Mục tiêu:** đủ 6 loài của Hồi 1, mỗi loài đọc ra được từ dáng.

**Demo cuối sprint:** Thí Luyện chạy bằng 6 loài mới, đánh bằng kiếm, đại đao, côn.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S14-01 | Khung mô hình thú: bốn chân, rắn, thân thấp; dáng đi bằng code | Code | 0,25 | — | Bàn chân không trượt ở mọi tốc độ |
| S14-02 | Lau Lang, Độc Thiềm | Code | 0,5 | S14-01, S13-07 | Đánh được, có báo đòn; Độc Thiềm gây độc |
| S14-03 | Thủy Mãng; Thủy Quỷ có mô hình và đòn riêng, thay bản tạm của S11 | Code | 0,5 | S14-01 | Không loài nào trùng dáng |
| S14-04 | Tinh anh của 6 loài: đổi màu, thêm một chiêu, thanh Thế | Code | 0,5 | S14-02, S14-03 | Nhìn từ xa phân biệt được với con thường |
| S14-05 | Bộ đòn đại đao: đã kéo lên S12B-07 | — | 0 | — | — |
| S14-06 | Bộ đòn côn: đã kéo lên S12B-08 | — | 0 | — | — |
| S14-07 | Số liệu 6 loài: chỉ số, bảng rơi, trang Vạn Thú Lục | Thiết kế | 0,5 | S14-04 | Người chơi máy hạ được ở cả ba tay nghề |
| S14-08 | Âm của loài mới; tiếng vung đại đao, côn | Âm thanh | 0,5 | S12B-07 | Nhắm mắt vẫn phân biệt được ba vũ khí |
| S14-09 | Chốt nguồn nhạc (CQ-21), đặt hàng cho Demo | Âm thanh | 1 | S13-09 | Có ngày giao trước S19 |
| S14-10 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S14-07 | Đánh qua 12 đợt bằng cả ba vũ khí |

**Ghi chú kỹ thuật**

- Thư viện `actors/enemies/enemy_animations.tres` khóa góc khớp người; thú cần thư viện riêng như Hà Bá.

**Checklist cuối sprint**

- [ ] 6 loài và 6 tinh anh đều có báo đòn, đều có trang Vạn Thú Lục.
- [ ] 12 quái cùng lúc vẫn giữ mức khung hình của QĐ-024.

**Rủi ro:** sáu loài mới trong một tuần → làm trọn từng loài một, loài thứ sáu dời được sang S16.

---

### S15 — Mở đầu bản đẹp

**01/03 – 07/03/2027 · GĐ3 · bạn 4,25 giờ**

**Mục tiêu:** 15 phút đầu tiên của game đủ đẹp và đủ gọn để người xem muốn chơi tiếp. Phần chơi đã có từ S12C.

**Demo cuối sprint:** Mở đầu của S12C với khối, đồ vật, âm thanh thật, cả năm xuất thân đi qua được.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S15-01 | Khối và đồ vật của Trảm Tiên Đài, bãi tha ma: đài đá, xiềng, quan tài, đèn lồng của Đăng Nhi; thay khối tạm của S12C | Art | 0,5 | S13-05 | Ảnh chụp "ra chất" ở cả hai khu |
| S15-02 | Tranh phim mở đầu bản cuối | Art | 0,5 | S12C-03 | Bạn chịu cho vào trailer |
| S15-03 | Sửa Mở đầu theo kết quả chơi thử M2 | Code | 0,5 | S12C-09 | Chỗ người chơi từng kẹt thì nay qua được |
| S15-04, S15-05, S15-07 | Đao Phủ, Đăng Nhi và Linh Đài đầu tiên, thoại: đã kéo lên S12C | — | 0 | — | — |
| S15-06 | Năm xuất thân của Demo (S12C đã cho sáu xuất thân đi hết Mở đầu bằng bài thử), mỗi xuất thân chơi đúng vũ khí và phép khởi đầu; Thợ Săn Yêu hiện nhưng khóa | Code | 0,5 | S12B-08 | Cả năm qua được Trảm Tiên Đài |
| S15-08 | Âm nền, SFX của hai khu | Âm thanh | 0,25 | S15-01 | Nghe khác hẳn nhau |
| S15-09 | Đo nhịp các sprint nội dung đầu tiên: giờ của bạn, giờ của trợ lý, số việc còn "Chờ test"; chốt CQ-12 | Thiết kế | 0,5 | — | Nhịp 1 tuần hay 2 tuần đã ghi vào `quyet-dinh.md` |
| S15-10 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 1,5 | S15-03 | Chơi từ phim mở đầu bằng 2 xuất thân |

**Checklist cuối sprint**

- [ ] Đi hết Mở đầu bằng tay cầm, bằng cả năm xuất thân.
- [ ] Mở đầu dài 15–20 phút.

**Rủi ro:** sprint này nhẹ, dễ sa vào làm đẹp thêm → còn giờ thì bắt đầu sớm S16, khu rộng nhất của Demo.

---

### S16 — Đầm Lạc Thủy và Tụ Nghĩa Trại

**08/03 – 14/03/2027 · GĐ3 · bạn 8,25 giờ**

**Mục tiêu:** vùng chơi chính của Hồi 1 chạy trọn vòng: đánh, nhặt, về trại, mạnh lên, đi tiếp.

**Demo cuối sprint:** từ bãi tha ma, được dân chài cứu, chiếm trại, mời đủ ba huynh đệ.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S16-01 | Bản đẹp của đầm ngoài, đầm trong, chợ tán tu; bộ khối đầm bản cuối | Art | 1 | S13-04 | Ba khu nhìn ra ba nơi khác nhau |
| S16-02 | Đặt quái, tinh anh, rương, điểm hái, lối tắt về Linh Đài | Code | 1 | S14-04, S16-01 | Từ Linh Đài tới cổng boss dưới 2 phút khi đã mở lối tắt |
| S16-03 | Tụ Nghĩa Trại: các trạm, ba mức diện mạo theo số huynh đệ | Code | 0,75 | S13-04 | Thêm một huynh đệ thì trại đổi thấy được |
| S16-04 | Chủ tuyến Hồi 1 từ lúc được cứu tới lúc chiếm trại | Thiết kế | 1 | S13-01 | Đi từ đầu tới cuối không phải hỏi "làm gì tiếp" |
| S16-05 | Thiết Tý, Bách Thảo Ông, Phi Ngư: chiêu mộ, nhiệm vụ riêng, dịch vụ (Lò Rèn, Đan Phòng, Bến Thuyền) | Thiết kế | 1 | S16-03 | Cả ba lên trại, dịch vụ dùng được |
| S16-06 | Đạp Thủy: chạy trên nước nông ở các lạch định sẵn | Code | 0,25 | S16-01 | Mở được một đường tắt ở khu đã qua |
| S16-07 | Bản đồ từng Hồi (bản đồ nhỏ đã có từ S12A): khu đã tới, Linh Đài; truyền tống chọn trên bản đồ (CQ-16) | Code | 0,5 | S16-01 | Dùng được bằng tay cầm |
| S16-08 | Thoại, khoảng 5.000 chữ | Thiết kế | 0,75 | S16-04 | Xưng hô nhất quán; `test_dialogue` đạt |
| S16-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S16-05 | Chơi liền từ Mở đầu tới khi có ba huynh đệ |

**Ghi chú kỹ thuật**

- Ba nhiệm vụ mẫu của S11 dùng lại lời và cấu trúc, nhưng chuyển sang khu thật. ID đã nằm trong save thì giữ nguyên, hoặc viết hàm chuyển đổi.
- Diện mạo trại đọc cờ `f_hd_<tên>` qua `WorldCondition`, không cần hệ thống mới.

**Checklist cuối sprint**

- [ ] Một vòng từ trại ra đầm rồi về mất 15–30 phút.
- [ ] Ba huynh đệ mời theo thứ tự nào cũng được.
- [ ] Truyền tống, lối tắt, Đạp Thủy không bỏ qua được bước chủ tuyến nào.

**Rủi ro:** ba khu đầm nhìn giống nhau → mỗi khu một vật mốc cao, thấy được từ xa.

---

### S17 — Lạc Sương, Hà Bá bản cuối, Thiên Kiếp I

**15/03 – 21/03/2027 · GĐ3 · bạn 7,5 giờ**

**Mục tiêu:** cao trào của Hồi 1, và lần đột phá đầu tiên là một trận đấu thật.

**Demo cuối sprint:** gặp Lạc Sương, hạ Hà Bá, vượt Thiên Kiếp I, chọn Thiên Phú.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S17-01 | Lạc Sương lần 1: bộ chiêu băng kiếm; sống sót 60 giây, hoặc ép xuống nửa máu | Code | 1 | S13-04 | Hai cách qua dẫn tới hai cảnh khác nhau |
| S17-02 | Hà Bá bản cuối: mô hình, đấu trường, cảnh vào trận; số đã chỉnh theo M1 | Code | 1 | S13-04 | Bạn thắng sau 3–6 lần thử ở mức Tu Sĩ |
| S17-03 | Thiên Kiếp I: trận vượt sét thay hộp xác nhận; thua đánh lại ngay, thắng mới tiêu Tinh Hạch | Code | 0,75 | S17-02 | Thua 3 lần rồi thắng: Tinh Hạch chỉ mất một |
| S17-04 | Thú vương: Hắc Lân Ngạc Vương, Lau Lang Vương | Code | 1 | S14-03 | Mỗi con thêm 2–3 chiêu so với loài gốc |
| S17-05 | Triệu hồi huynh đệ: Lệnh Bài Tụ Nghĩa trong vòng chọn, ba chiêu đầu, 1 lần mỗi lượt nghỉ | Code | 0,5 | S16-05 | Gọi được giữa trận boss, xong thì rời sân |
| S17-06 | Đoạn Kiếm lên Linh phẩm theo truyện, kiếm ý đầu tiên; viền sáng theo phẩm cho mọi vũ khí | Code | 0,5 | S12C-06 | Nhìn vũ khí biết phẩm |
| S17-07 | Cảnh kết Hồi 1; mở lối tới Tàn Kỳ Nguyên | Thiết kế | 0,25 | S17-03 | Thấy rõ còn chuyện phía sau |
| S17-08 | Âm, nhạc trận tạm của Đao Phủ, Lạc Sương, Thiên Kiếp | Âm thanh | 0,5 | S17-01 | Mỗi trận một màu riêng |
| S17-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S17-07 | Đánh đủ 5 trận, ghi số lần thử |

**Ghi chú kỹ thuật**

- Lạc Sương xuất hiện ba lần và cuối cùng thành huynh đệ. Làm một mô hình và một thư viện animation từ đầu; lần 2, lần 3 chỉ thêm dòng trong `attacks.csv` và ngưỡng phase.
- Mỗi boss mới có bài đo bằng người chơi máy như `test_duel`, chạy ở ba tay nghề 0,4, 0,6, 0,9 trước khi đưa bạn đánh.

**Checklist cuối sprint**

- [ ] Không chiêu nào không né được; không chuỗi nào đánh liên tục quá 4 giây.
- [ ] Đột phá bằng Thiên Kiếp chạy đúng cả khi thoát game giữa trận.
- [ ] Người chơi máy tay nghề 0,4 hạ được mọi boss của Hồi 1.

**Rủi ro:** năm trận trong một tuần quá sức chơi thử → thú vương thứ hai dời sang S18.

---

### S18 — Tàn Kỳ Nguyên, Lão Hòe và các chuỗi dài

**22/03 – 28/03/2027 · GĐ3 · bạn 7,5 giờ**

**Mục tiêu:** di tích đầu tiên, và bốn hệ sưu tầm chạy suốt năm Hồi: cổ vật, Hồi Ức, Tinh Phách, đạo lộ.

**Demo cuối sprint:** ban đêm ở Tàn Kỳ Nguyên, cắm cờ gọi chiến hồn, hạ Tàn Kỳ Tướng Quân, đem cổ vật cho Lão Hòe.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S18-01 | Khu Tàn Kỳ Nguyên, ngày và đêm; chiến hồn diễn lại trận đánh | Art | 0,75 | S13-04 | Ban đêm khác hẳn ban ngày |
| S18-02 | Cắm lại cờ rách để gọi chiến hồn giúp đánh | Code | 0,25 | S18-01 | Chiến hồn vào trận rồi tan, không kẹt |
| S18-03 | Boss phụ Tàn Kỳ Tướng Quân | Code | 1 | S18-02 | Thắng được cả khi không gọi chiến hồn |
| S18-04 | Cổ vật: dữ liệu, 8 món, dùng một lần (giám định, phục chế, bán); Cổ Vật Các ở trại | Code | 0,5 | S16-03 | Mỗi món chỉ dùng được một cách |
| S18-05 | Lão Hòe mức 1: giám định, kể về muông thú, chỉ đường | Code | 0,5 | S18-04 | Cả ba việc làm được trong một lần nói chuyện |
| S18-06 | Màn Hồi Ức và 3 tranh | Art | 0,75 | S12C-02 | Mỗi Hồi Ức 30–60 giây, xem lại được |
| S18-07 | 20 Tinh Phách, bảng Thiên Cương, mốc thưởng 9 và 18 | Code | 0,5 | S16-02 | Nhặt đủ thì nhận thưởng, tải lại không nhận lần hai |
| S18-08 | Bước đầu của Long Mạch (trứng rồng), Bách Gia (chợ tán tu); vết nứt trời đầu tiên | Thiết kế | 0,75 | S16-01 | Ba lối vào tìm được mà không cần chỉ |
| S18-09 | "Tiếng Sáo Trong Lau" bản đủ và 2–4 phụ tuyến; thoại khoảng 5.000 chữ | Thiết kế | 1 | S14-03 | Có lựa chọn đổi Đạo Tâm |
| S18-10 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 1,5 | S18-05 | Chơi trọn Tàn Kỳ Nguyên |

**Ghi chú kỹ thuật**

- Cổ vật và Tinh Phách là hai bảng CSV mới: class có `@tool`, một dòng trong `TABS` của `csv_importer.gd` và `sheet.py`, tiền tố ID ghi vào [du-lieu.md](du-lieu.md), mục 3.
- Lập dữ liệu đủ 108 Tinh Phách ngay từ đầu (tên sao, Hồi), dù mới đặt 20 mảnh. Bảng Thiên Cương nhờ vậy không phải sửa ở mỗi Hồi.

**Checklist cuối sprint**

- [ ] Đủ khoảng 18 nhiệm vụ của Demo.
- [ ] Bán một cổ vật rồi thì Lão Hòe không đòi nữa, và truyện không tắc.
- [ ] 20 Tinh Phách lấy được hết trong Demo.

**Rủi ro:** bốn hệ mới trong một tuần → giữ dữ liệu và một màn dùng được, phần trang trí của Cổ Vật Các dời sang S26.

---

### S19 — Giao diện, âm thanh, cân bằng Demo

**29/03 – 04/04/2027 · GĐ3 · bạn 8,25 giờ**

**Mục tiêu:** thay phần tạm mà người ngoài nhìn vào thấy ngay: icon, chân dung, nhạc, lời mô tả.

**Demo cuối sprint:** chơi trọn Demo lần đầu, bản đẹp, có nhạc thật.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S19-01 | UI bản cuối: HUD, menu, túi đồ; icon riêng cho từng món | Art | 1 | S18-04 | Đọc được ở 1080p và trên laptop |
| S19-02 | Khoảng 9 chân dung, mỗi người 2–3 biểu cảm | Art | 0,75 | S18-09 | Biểu cảm đổi theo câu thoại |
| S19-03 | Ghép 4–5 bài nhạc; thay những SFX nghe giả nhất | Âm thanh | 1 | S14-09 | Không còn bài tạm nào trong Demo |
| S19-04 | Cân bằng: năm xuất thân tới cấp khoảng 20 khi hết Hồi 1; ba mức độ khó | Thiết kế | 0,5 | S17-04 | Người chơi máy đi hết Hồi 1 với cả năm xuất thân |
| S19-05 | VFX của phép và Bí Kỹ | Art | 0,5 | S12B-05 | Mỗi chiêu nhận ra được mà không cần đọc tên |
| S19-06 | Soát trợ năng theo mục "Độ khó và trợ năng" của thiết kế | Code | 0,5 | — | Từng dòng của mục đó có câu trả lời |
| S19-07 | Soát chính tả, xưng hô, thuật ngữ; chú thích từ Hán – Việt | Thiết kế | 1 | S18-09 | Không còn từ lạ nào thiếu chú thích |
| S19-08 | Đủ 8 bộ giáp; lời mô tả cho vũ khí, giáp, ngọc bội, pháp khí còn trống | Thiết kế | 0,5 | — | Không món nào trống mô tả |
| S19-09 | Duyệt gom đầu sprint; chơi trọn Demo lần 1 | Thiết kế | 2,5 | S19-04 | Có số phút từng khu và danh sách lỗi |

**Ghi chú kỹ thuật**

- Nhạc trận nhiều lớp dùng `AudioStreamSynchronized` như trận Hà Bá. Đặt thuê thì yêu cầu người làm giao từng lớp riêng, cùng nhịp, cùng độ dài.
- Chỉnh số ở `data/csv/`, chạy importer, rồi `test_gear_layout`: tên dài dễ tràn khung.

**Checklist cuối sprint**

- [ ] Chơi trọn Demo trong 1,5–2 giờ.
- [ ] Hết Hồi 1 ở khoảng cấp 20, còn tiền để nâng một vũ khí lên hết phẩm.
- [ ] Mọi file âm thanh có dòng trong [CREDITS.md](../CREDITS.md).

**Rủi ro:** nhạc giao trễ → phát hành Demo với bản tổng hợp cho bài phụ, chỉ cần nhạc thật ở menu, khu đầm và trận Hà Bá.

---

### S20 — Đóng gói Demo và trang Steam

**05/04 – 11/04/2027 · GĐ3 · bạn 9 giờ**

**Mục tiêu:** một bản build người lạ tải về chơi được, và một trang để họ bấm wishlist.

**Demo cuối sprint:** bản `0.3.0` chạy trên máy khác; trang Steam đã gửi duyệt.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S20-01 | Tối ưu khu nặng nhất ở hai mức đồ họa | Code | 0,5 | S19-01 | Đạt QĐ-024 trên cả GTX 1650 và GPU tích hợp |
| S20-02 | Xuất Windows, Linux; macOS theo CQ-13 | Hạ tầng | 1 | S20-01 | Mỗi hệ điều hành có người mở và chơi 10 phút |
| S20-03 | Trang Steam: ảnh bìa, 5 ảnh chụp, mô tả, khảo sát nội dung | Thiết kế | 2 | S13-08 | Đã gửi duyệt |
| S20-04 | Trailer 60–90 giây, quay từ game | Thiết kế | 2 | S19-03 | Bạn chịu đăng |
| S20-05 | Trang itch.io | Thiết kế | 0,5 | S20-03 | Tải và chạy được từ trang |
| S20-06 | Chạy lại toàn bộ bài thử; tải save của bản `0.2.x` | Code | 0 | S20-01 | Không còn lỗi P0, P1 |
| S20-07 | Chuẩn bị chơi thử 8–10 người: kịch bản, phiếu hỏi, sổ ghi chạy trong cả Demo | Thiết kế | 1 | — | Đã hẹn được người |
| S20-08 | Duyệt gom đầu sprint; chơi trọn Demo lần 2 trên bản xuất | Thiết kế | 2 | S20-06 | Không gặp lỗi nào phải dừng |

**Ghi chú kỹ thuật**

- Valve duyệt trang trong 3–5 ngày làm việc và khuyên gửi trước ít nhất 7 ngày ([Release Process](https://partner.steamgames.com/doc/store/releasing)). Gửi trong tuần này thì trang kịp mở cùng Demo.
- Khảo sát nội dung của Steam hỏi về nội dung do AI tạo mà người chơi nhìn, nghe, đọc thấy; từ 01/2026 không hỏi công cụ hỗ trợ viết code ([PC Gamer](https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/)). Mô hình, tranh, âm, lời thoại do trợ lý dựng thuộc diện phải khai; đọc lại câu hỏi thật trong Steamworks trước khi điền.
- Bản Demo vẫn có F8 báo lỗi (QĐ-013). Sổ ghi buổi chơi (QĐ-036) hiện chỉ chạy trong hai cảnh thử, qua `levels/test/trial.gd`: đưa ra dùng cho cả Demo ở S20-07, và bỏ khỏi bản phát hành công khai.

**Checklist cuối sprint**

- [ ] Bản build chạy trên một máy chưa từng cài Godot.
- [ ] Trang Steam đã gửi duyệt, có đủ ảnh và trailer.
- [ ] Giấy phép font, addon, nhạc nằm trong bản build.

**Rủi ro:** trailer kéo dài → dùng 45 giây cảnh đánh, không lời, bổ sung sau.

---

### Đệm M3 — Chơi thử và phát hành Demo

**12/04 – 25/04/2027 · 2 tuần, tuần sau trùng với S21.** S21 là kịch bản và khối xám của Hồi 2, không đụng tới Demo, nên chạy song song được.

- Tuần 1: 8–10 người ngoài chơi. Bạn ngồi xem 3–4 người, số còn lại chơi từ xa và gửi sổ ghi. Xếp lỗi theo ba mức: phải sửa, nên sửa, để sau.
- Tuần 2: vá, chơi lại, phát hành trên itch.io và Steam, đăng devlog. Nghỉ hẳn 2–3 ngày.
- Tới 25/04 phải quyết có vào Steam Next Fest tháng 6 không (CQ-14).

**Checklist cổng M3**

- [ ] Chơi liền mạch 1,5–2 giờ, không lỗi treo trên mọi hệ điều hành phát hành.
- [ ] Ít nhất 7/10 người chơi thử đi hết Hồi 1.
- [ ] Đủ 5 xuất thân (trừ Thợ Săn Yêu), 3 huynh đệ, Tàn Kỳ Nguyên và Lão Hòe.
- [ ] Trang Steam đã mở và nhận wishlist.

**Không đạt 7/10:** tìm chỗ người chơi bỏ, sửa, thử lại với 5 người mới, rồi mới sang Hồi 2.

---

### Giai đoạn 4a · Hồi 2: Thương Lan Thành

**Mục tiêu giai đoạn:** Hồi nhiều nội dung phụ nhất: thành phố, Thương Minh, Trầm Thành, bốn đạo lộ mới, cướp pháp trường.

### S21 — Kịch bản Hồi 2, bộ khối thành, khối xám

**19/04 – 25/04/2027 · GĐ4a · bạn 8,25 giờ**

**Mục tiêu:** đi được khắp Thương Lan Thành bằng khối xám; save của Demo dùng tiếp được.

**Demo cuối sprint:** tải save cuối Demo, đi qua 7 khu của Hồi 2, xem cùng một góc phố lúc ngày, đêm, huyết nguyệt.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S21-01 | Kịch bản Hồi 2: chủ tuyến, 3 huynh đệ, tranh ngôi gia chủ Tạ gia, bước đầu của 4 đạo lộ, lựa chọn cứu tù nhân | Thiết kế | 3 | M3 | Bạn duyệt; mỗi lựa chọn ghi rõ cờ và hệ quả ở Hồi sau |
| S21-02 | Sơ đồ 7 khu (phố chợ, trụ sở Thương Minh, chợ đen, phủ Tạ gia, ngục tối, pháp trường, Trầm Thành) và 1 khu đạo lộ; 5 Linh Đài | Thiết kế | 1 | S21-01 | Có lối xuống Trầm Thành từ ngục tối |
| S21-03 | Bộ khối thành: gạch đen, mái ngói, đường đá, hào nước; bảng màu Hồi 2 (CQ-15) | Art | 1 | — | Ảnh thử đặt cạnh ảnh đầm thấy hai thế giới |
| S21-04 | Khối xám cả Hồi, nối khu | Code | 1 | S21-02 | Đi hết, có số phút từng khu |
| S21-05 | Người dân đứng tại chỗ: animation chờ, vài câu ngắn, tắt xử lý khi ở xa | Code | 0,25 | — | 30 người trong một khu mà vẫn đạt QĐ-024 |
| S21-06 | Ba bầu không khí trên cùng một khu: ngày, đêm, huyết nguyệt | Art | 0,5 | S21-03 | Đổi theo bước truyện, không phải dựng khu lần hai |
| S21-07 | Chuyển save của Demo: tăng `save_version`, bài thử với save thật của người chơi thử | Code | 0 | — | Mọi save `0.3.x` tải được |
| S21-08 | Quyết Steam Next Fest tháng 6 (CQ-14, hạn 25/04) | Thiết kế | 0,5 | M3 | Đã ghi vào `quyet-dinh.md` |
| S21-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 1 | S21-04 | Có danh sách chỗ dài, chỗ trống |

**Ghi chú kỹ thuật**

- `mesh_kit.gd`, `pixel_canvas.gd`, `art_palette.gd` trong `tools/art/` đã dùng chung được; phần riêng của đầm nằm ở `marsh_blocks.gd`, `marsh_textures.gd`. Bộ thành viết theo cùng cách, và chừa chỗ cho ba bộ nữa ở Hồi 3, 4, 5.
- `LevelLook` đang giữ không khí của khu: thêm một danh sách theo cờ, đừng nhân bản scene.

**Checklist cuối sprint**

- [ ] Đi hết Hồi 2 bằng khối xám.
- [ ] Save cuối Demo vào thẳng được Hồi 2.
- [ ] Khu đông dân nhất đạt mục tiêu khung hình.

**Rủi ro:** thành phố dễ phình → giữ 7 khu; nhà không vào được thì chỉ là mặt tiền.

---

### S22 — Kẻ địch Hồi 2, song đoản đao và thương

**26/04 – 02/05/2027 · GĐ4a · bạn 5,75 giờ · nghỉ lễ 30/04 – 01/05**

**Mục tiêu:** 5 loài mới, trong đó có quái bay đầu tiên; đủ 5 bộ đòn vũ khí của cả game.

**Demo cuối sprint:** Thí Luyện với quái Hồi 2, chơi bằng Thợ Săn Yêu.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S22-01 | Gia Binh Tạ gia, sát thủ hắc thị | Code | 0,5 | — | Hai loài người, hai nhịp đánh khác nhau |
| S22-02 | Ngục Khuyển, Hành Thi | Code | 0,5 | S14-01 | Có báo đòn, đọc được trong hành lang hẹp |
| S22-03 | Huyết Bức: quái bay | Code | 0,5 | — | Tự nhắm, khóa mục tiêu và đòn cận chiến đều trúng được |
| S22-04 | Tinh anh của 5 loài; ma thú hồi máu khi đánh trúng | Code | 0,5 | S22-03 | Người chơi thấy nó đang hồi máu |
| S22-05 | Bộ đòn song đoản đao; mở xuất thân Thợ Săn Yêu | Code | 0,75 | S13-07 | Chảy máu kích hoạt đều tay |
| S22-06 | Bộ đòn thương | Code | 0,5 | — | Tầm xa hơn kiếm, đánh gần thì thiệt |
| S22-07 | 10 vũ khí, 5 Bí Kỹ, 6 ngọc bội, 5 bộ giáp phẩm Linh, Huyền; số liệu 5 loài | Thiết kế | 0,75 | S22-06 | Nhập qua CSV; bảng cân bằng dựng lại được |
| S22-08 | Âm của loài mới và hai vũ khí | Âm thanh | 0,25 | S22-05 | Nghe phân biệt được |
| S22-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 1,5 | S22-07 | Đánh đủ 5 loài bằng 2 vũ khí mới |

**Ghi chú kỹ thuật**

- Quái đi theo navmesh ở mặt đất. Huyết Bức cần đường đi riêng: bám độ cao, né vách bằng tia dò, hạ thấp khi ra đòn để vũ khí với tới.

**Checklist cuối sprint**

- [ ] Quái bay không kẹt vách, không ra ngoài khu.
- [ ] 5 bộ đòn đều qua `test_combo`, `test_charge`, `test_perfect_dodge`.

**Rủi ro:** tuần có nghỉ lễ → bộ đòn thương dời sang S23 nếu thiếu giờ, vì không xuất thân nào cần nó.

---

### S23 — Thương Minh

**03/05 – 09/05/2027 · GĐ4a · bạn 6 giờ**

**Mục tiêu:** mọi thứ liên quan tới tiền và danh vọng: Tiền Trang, Đấu Giá Hội, Thương Lộ, truy nã.

**Demo cuối sprint:** gửi Linh Thạch, thắng một món đấu giá, hộ tống một chuyến buôn, lên Bạc Bài.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S23-01 | Tiền Trang: gửi, rút, phí 5% | Code | 0,25 | — | Chết không mất phần đã gửi; phí tính đúng một lần |
| S23-02 | Đấu Giá Hội: một phiên mỗi Hồi, đối thủ thế gia do máy điều khiển, món xoay vòng | Code | 0,75 | S23-01 | Đối thủ biết dừng; người chơi có lý do bỏ cuộc |
| S23-03 | Bảng Truy Nã: nhiệm vụ lặp sinh từ bảng mẫu | Code | 0,5 | — | 10 nhiệm vụ liền không trùng nhau y hệt |
| S23-04 | Thương Lộ: hộ tống đoàn buôn, lặp lại được | Code | 0,75 | S21-04 | Đoàn buôn không kẹt đường, không chết oan |
| S23-05 | Màn danh vọng 6 phe và 3 hội; giá và hàng đổi theo bậc | Code | 0,5 | — | Lên một bậc thấy ngay được gì |
| S23-06 | Bản đẹp của phố chợ, trụ sở Thương Minh | Art | 0,75 | S21-03 | Nhìn ra khu buôn bán sầm uất |
| S23-07 | Phú Linh tốn Hồn Thạch; nguồn Hồn Thạch của từng hệ | Code | 0,25 | — | Phú Linh đã gắn từ bản Demo vẫn giữ nguyên |
| S23-08 | Khai Khiếu Thạch (+1 Tâm Khiếu), Cẩm Nang Ngọc Bội (+1 ô), mua qua đấu giá | Code | 0,25 | S23-02 | Không vượt 8 khiếu và 4 ô |
| S23-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S23-05 | Đi hết một vòng kiếm tiền, tiêu tiền |

**Ghi chú kỹ thuật**

- Mỗi đối thủ đấu giá có một giá trần bí mật tính từ giá gốc và mức thích món đó. Họ trả thêm từng bước tới trần rồi thôi, nên không cần AI phức tạp mà người chơi vẫn đoán được tính cách từng nhà.
- Nhiệm vụ lặp dùng `kind = lap` có sẵn trong `QuestData`. Bản sinh ra lưu bằng ID mẫu và hạt giống ngẫu nhiên, không ghi file `.tres`.

**Checklist cuối sprint**

- [ ] Không có vòng mua đi bán lại nào sinh lời vô hạn.
- [ ] Tắt game giữa phiên đấu giá, giữa chuyến buôn: tải lại không mất đồ, không nhân đôi.

**Rủi ro:** hộ tống thường gây bực → đoàn buôn tự đi theo người chơi, chỉ dừng khi có địch.

---

### S24 — Thâm nhập Thương Lan Thành

**10/05 – 16/05/2027 · GĐ4a · bạn 8,25 giờ**

**Mục tiêu:** nửa đầu chủ tuyến Hồi 2, ba huynh đệ mới, chuyện tranh ngôi của Tạ gia.

**Demo cuối sprint:** nhận tin bộ đầu bị oan, vào thành, qua chợ đen, mời đủ ba người.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S24-01 | Chủ tuyến bước 1–3: tin báo về bộ đầu, vào thành, chợ đen | Thiết kế | 1 | S21-01 | Đi liền mạch từ cuối Hồi 1 |
| S24-02 | Bản đẹp của chợ đen, phủ Tạ gia | Art | 1 | S21-03 | Hai khu đối lập giàu nghèo |
| S24-03 | Câu Trảo: móc lên gờ cao, đu qua khe ở điểm định sẵn | Code | 0,25 | S21-04 | Mở được ít nhất một chỗ ở Hồi 1 |
| S24-04 | Thần Toán, Quỷ Thủ, Thiết Bổ Đầu: chiêu mộ, nhiệm vụ riêng, dịch vụ | Thiết kế | 1 | S23-03 | Chợ trại, rương khóa, Bảng Truy Nã dùng được ở trại |
| S24-05 | Ba chiêu triệu hồi mới | Code | 0,25 | S17-05 | Giảm phòng ngự, trộm đồ, trói chân đều thấy tác dụng |
| S24-06 | Gia Truyền bước 1: ủng hộ một người lên làm gia chủ | Thiết kế | 0,75 | S24-02 | Người kia thành kẻ thù; Bí Kỹ gia truyền khác nhau |
| S24-07 | Thoại, khoảng 12.000 chữ | Thiết kế | 1,5 | S24-04 | Bạn đọc và sửa xong |
| S24-08 | 7 chân dung mới | Art | 0,5 | S24-07 | Đủ biểu cảm |
| S24-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S24-06 | Chơi liền từ đầu Hồi 2 |

**Ghi chú kỹ thuật**

- Quái tránh được người dân không nằm trong navmesh là do đi lệch, không phải do biết trước. Ở phố đông thì đừng đặt trận đánh cạnh chỗ dân đứng.

**Checklist cuối sprint**

- [ ] Ba huynh đệ mời theo thứ tự nào cũng được.
- [ ] Chọn mỗi bên của Tạ gia một lần, cả hai đi tiếp được.

**Rủi ro:** 12.000 chữ trong một tuần → cho đọc theo từng nhân vật, mỗi lần khoảng 15 phút, thay vì đọc cả file.

---

### S25 — Ngục tối, hai boss và hai đạo lộ

**17/05 – 23/05/2027 · GĐ4a · bạn 7,25 giờ**

**Mục tiêu:** khu chiến đấu nặng nhất của Hồi 2, và lần đầu hai đạo lộ khóa nhau.

**Demo cuối sprint:** xuống ngục, hạ Ngục Chủ, đánh Lạc Sương thật, chọn Thiên Mệnh hay giữ Long Mạch.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S25-01 | Bản đẹp của ngục tối; lối xuống Trầm Thành | Art | 0,75 | S21-04 | Tối nhưng vẫn đọc được đòn |
| S25-02 | Boss giữa Hồi: Ngục Chủ Thiết Diện | Code | 1 | S25-01 | Bạn thắng sau 3–6 lần thử |
| S25-03 | Lạc Sương lần 2: boss thật, thêm đòn mới | Code | 1 | S17-01 | Nhận ra người cũ, nhưng không đánh theo bài cũ được |
| S25-04 | Thú vương: Huyết Bức Mẫu, Ngục Khuyển Song Đầu | Code | 1 | S22-03 | Mỗi con thêm 2–3 chiêu |
| S25-05 | Ma Công bước 1: Huyết Ấn trong ngục; 2 phép Ma Công | Thiết kế | 0,5 | S25-01 | Đạo Tâm nghiêng Ma, NPC đổi thái độ |
| S25-06 | Thiên Mệnh bước 1: Thiên Mệnh Lệnh; khóa chéo với Long Mạch | Thiết kế | 0,5 | S18-08 | Nhận cái này thì cái kia đóng, có báo trước |
| S25-07 | Âm, nhạc trận | Âm thanh | 0,5 | S25-02 | Mỗi boss một màu riêng |
| S25-08 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S25-04 | Đánh đủ 4 trận, ghi số lần thử |

**Ghi chú kỹ thuật**

- Khóa chéo làm bằng `flags_on_complete` và `blocked_by_flags` của `QuestData`, đã có từ S11. Viết một bài thử đọc mọi file nhiệm vụ và báo khi hai đạo lộ khóa nhau chỉ một chiều.

**Checklist cuối sprint**

- [ ] Khóa chéo đúng ở cả hai thứ tự nhận.
- [ ] Trong ngục, chớp báo đòn nhìn rõ ở cả hai mức đồ họa.

**Rủi ro:** bốn trận trong một tuần → Ngục Khuyển Song Đầu dời sang S26.

---

### S26 — Trầm Thành

**24/05 – 30/05/2027 · GĐ4a · bạn 7 giờ**

**Mục tiêu:** di tích thứ hai: thành cổ đứng yên giữa thời gian, chơi bằng câu đố nhiều hơn bằng đánh.

**Demo cuối sprint:** từ ngục xuống Trầm Thành, giải hai câu đố, gặp Cổ Thành Chủ, đọc chiếu chiêu an đầu tiên.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S26-01 | Bộ khối thành cổ; phố đóng băng, dân hóa đá | Art | 1 | S21-03 | Vào là thấy lạnh và im |
| S26-02 | Câu đố đèn đường | Code | 0,5 | S26-01 | Giải được trong 5 phút, sai thì làm lại tại chỗ |
| S26-03 | Câu đố cống ngầm | Code | 0,5 | S26-01 | Như trên |
| S26-04 | Boss phụ Cổ Thành Chủ | Code | 1 | S26-01 | Trận có một cơ chế riêng của thành cổ |
| S26-05 | Tàng Thư Lâu, chiếu chiêu an đầu tiên; thần binh Vấn Thiên Ấn | Thiết kế | 0,5 | S26-04 | Người chơi đoán được điều sắp tới ở Hồi 3 |
| S26-06 | 8 cổ vật, 4 tranh Hồi Ức; Lão Hòe mức 2 | Art | 1 | S18-06 | Mức 2 kể sâu hơn mức 1 |
| S26-07 | Vết nứt trời của Hồi 2; Dị Thuật bước 1 | Thiết kế | 0,5 | S18-08 | Dùng lần đầu là thấy Dị Hóa tăng |
| S26-08 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S26-05 | Chơi trọn Trầm Thành không xem gợi ý |

**Ghi chú kỹ thuật**

- Trạng thái câu đố lưu bằng `PersistentObject`, để thoát giữa chừng không phải giải lại.

**Checklist cuối sprint**

- [ ] Không thứ tự bấm nào làm câu đố kẹt hẳn.
- [ ] Bỏ qua Trầm Thành thì chủ tuyến vẫn đi tiếp được.

**Rủi ro:** câu đố dễ với người làm, khó với người chơi → đưa cho một người chưa thấy bao giờ thử trước khi đóng sprint.

---

### S27 — Cướp pháp trường

**31/05 – 06/06/2027 · GĐ4a · bạn 7,25 giờ**

**Mục tiêu:** cao trào của Hồi 2: trận đánh theo đợt lớn nhất tới lúc này, boss Tri Phủ, đột phá Ngưng Hà.

**Demo cuối sprint:** đêm huyết nguyệt, từ lúc xông vào pháp trường tới lúc chọn Thiên Phú thứ hai.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S27-01 | Pháp trường đêm huyết nguyệt | Art | 0,5 | S21-06 | Ảnh dùng được làm ảnh trang Steam |
| S27-02 | Trận cướp pháp trường: các đợt địch, huynh đệ vào giúp, sự kiện giữa trận | Code | 1 | S24-05 | Tối đa 12 quái cùng lúc mà vẫn thấy đông |
| S27-03 | Lựa chọn cứu tù nhân hay đuổi theo Tri Phủ | Thiết kế | 0,5 | S27-02 | Ai sống sót ghi thành cờ cho Hồi 3 |
| S27-04 | Boss Tri Phủ Huyết Nguyệt, 2 phase | Code | 1 | S27-01 | Bạn thắng sau 3–6 lần thử |
| S27-05 | Thiên Kiếp II, đột phá Ngưng Hà: Thiên Phú, +1 Tâm Khiếu, +1 ô ngọc bội, trần 50 | Code | 0,5 | S17-03 | Khó hơn Thiên Kiếp I bằng cơ chế, không chỉ bằng số |
| S27-06 | Đoạn Kiếm lên Huyền phẩm, kiếm ý thứ hai | Code | 0,25 | S17-06 | Kiếm ý mới đổi cách đánh |
| S27-07 | Thoại cao trào, khoảng 8.000 chữ | Thiết kế | 1 | S27-03 | Bạn đọc và sửa xong |
| S27-08 | Nhạc pháp trường và Tri Phủ | Âm thanh | 0,5 | S27-04 | Đổi lớp theo đợt và theo phase |
| S27-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S27-05 | Chơi cả hai lựa chọn |

**Ghi chú kỹ thuật**

- `WaveDirector` của Thí Luyện dùng lại được; thêm bước "chờ sự kiện" giữa hai đợt. Cảm giác đông người lấy từ dân chạy và lính đứng xa không có AI.

**Checklist cuối sprint**

- [ ] Chết ở đợt cuối không phải đánh lại từ đợt đầu.
- [ ] Hai lựa chọn đều lưu, đều có hậu quả nhìn thấy ngay.

**Rủi ro:** trận dài làm lộ tụt khung hình → đo ở mức Thấp ngay khi có đủ đợt, trước khi làm đẹp.

---

### S28 — Nội dung phụ và cân bằng Hồi 2

**07/06 – 13/06/2027 · GĐ4a · bạn 8 giờ**

**Mục tiêu:** lấp đầy Hồi 2 rồi chơi trọn từ Mở đầu.

**Demo cuối sprint:** một lượt chơi liền từ Mở đầu tới hết Hồi 2.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S28-01 | Thương Lộ có truyện; cả 4 đạo lộ mở ở Hồi 2 đi được bước đầu | Thiết kế | 0,75 | S25-06 | Mỗi đạo lộ có một phần thưởng dùng được ngay |
| S28-02 | 3–5 phụ tuyến; thoại khoảng 8.000 chữ | Thiết kế | 1,25 | S24-07 | Đủ khoảng 26 nhiệm vụ của Hồi 2 |
| S28-03 | 22 Tinh Phách, mốc 36 | Code | 0,5 | S18-07 | Lấy được hết |
| S28-04 | Vạn Thú Lục của Hồi 2; nhạc nền thành ngày, thành đêm, Trầm Thành | Âm thanh | 0,25 | S22-07 | Đủ trang, đủ bài |
| S28-05 | 6 phép còn lại của Hồi 2 | Code | 0,5 | S25-05 | Mỗi hệ trong sáu hệ có ít nhất một phép |
| S28-06 | Cân bằng tới cấp khoảng 32; kinh tế Hồi 2 | Thiết kế | 0,5 | S27-05 | Người chơi máy đi hết Hồi 2 với cả 6 xuất thân |
| S28-07 | Tối ưu khu đông người dân | Code | 0,25 | S24-02 | Đạt QĐ-024 |
| S28-08 | Chạy lại toàn bộ bài thử; save của Demo đi tới hết Hồi 2 | Code | 0 | S28-06 | Không còn lỗi P0, P1 |
| S28-09 | Duyệt gom đầu sprint; chơi trọn từ Mở đầu tới hết Hồi 2 | Thiết kế | 4 | S28-08 | Khoảng 3,5 giờ chính tuyến |

**Checklist cuối sprint**

- [ ] Bốn đạo lộ mới đều có bước đầu.
- [ ] Số trong `can-bang.md`, mục 5 đã tính lại bằng số quái thật của Hồi 2.

**Rủi ro:** lượt chơi trọn lộ nhiều lỗi nhỏ cùng lúc → chỉ sửa P0, P1; phần còn lại để chặng đệm.

---

### Đệm M4 — Phản hồi Hồi 2

**14/06 – 27/06/2027 · 2 tuần**

- 5–8 người chơi thử từ Mở đầu hoặc từ save cuối Demo. Vá, đăng devlog, nghỉ 2–3 ngày.
- Xem lại ba thứ trước khi sang Hồi 3: người chơi có dùng hệ nào không (đấu giá, truy nã, Phú Linh); nhịp giờ thật; câu CQ-17.

**Checklist cổng M4**

- [ ] Chơi liền mạch từ Mở đầu tới hết Hồi 2: khoảng 3,5 giờ chính tuyến, khoảng 6 giờ nếu làm hết nội dung ngoài.
- [ ] Cả 4 đạo lộ mở ở Hồi 2 đi được ít nhất bước đầu; khóa chéo Long Mạch và Thiên Mệnh đúng.
- [ ] Save của bản Demo chuyển sang được.
- [ ] Giữ mục tiêu khung hình ở khu đông người nhất.

---

### Giai đoạn 4b · Hồi 3: Vấn Kiếm Tông

**Mục tiêu giai đoạn:** Hồi của kiếm và của lựa chọn lớn nhất game. Hết Hồi này, save của người chơi đi theo một trong hai nhánh.

### S29 — Kịch bản Hồi 3, bộ khối núi mây, khối xám

**28/06 – 04/07/2027 · GĐ4b · bạn 8,75 giờ**

**Mục tiêu:** chốt trên giấy cả hai câu trả lời cho lời chiêu an, và mọi hệ quả tới tận Hồi 5.

**Demo cuối sprint:** đi hết Hồi 3 bằng khối xám, bay thử qua một vực giữa hai Kiếm Đài.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S29-01 | Kịch bản Hồi 3: chủ tuyến, 3 huynh đệ, tha hay giết Lạc Sương, nhận hay từ chối chiêu an | Thiết kế | 3 | M4 | Bạn duyệt |
| S29-02 | Bảng cờ rẽ nhánh từ Hồi 3 tới 4 kết cục; chốt CQ-19, CQ-20 | Thiết kế | 1 | S29-01 | Mỗi kết cục có ít nhất một đường đi tới được, viết ra từng bước |
| S29-03 | Sơ đồ 7 khu (đường lên núi, sơn môn, võ đài đại hội, Kiếm Đài trên mây, ngục yêu tộc, Kiếm Trủng, đại điện) và 2 khu đạo lộ; 4 Linh Đài | Thiết kế | 1 | S29-01 | Có chỗ cao, có vực, có đường tắt bằng Câu Trảo |
| S29-04 | Bộ khối núi mây: đá trắng, ngói lam ngọc, biển mây động dưới vực | Art | 1 | — | Đứng ở mép vực thấy cao |
| S29-05 | Khối xám cả Hồi | Code | 1 | S29-03 | Đi hết, có số phút từng khu |
| S29-06 | Ngự Kiếm: bay qua vực ở điểm định sẵn | Code | 0,5 | S29-05 | Không rơi, không kẹt; mở được một chỗ ở Hồi 1 hoặc 2 |
| S29-07 | Rơi xuống vực: mất máu rồi về mép, không chết ngay | Code | 0,25 | S29-05 | Quái rơi xuống thì chết và vẫn rơi đồ |
| S29-08 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 1 | S29-06 | Có danh sách chỗ dài, chỗ trống |

**Ghi chú kỹ thuật**

- S29-02 thành một file dữ liệu cho bài thử tự động: mỗi kết cục là một danh sách cờ. Bài thử bật cờ, chạy điều kiện, báo khi có kết cục không tới được.

**Checklist cuối sprint**

- [ ] Bốn kết cục đều có đường đi trên giấy và trong bài thử.
- [ ] Đi hết Hồi 3 bằng khối xám.

**Rủi ro:** viết Hồi 3 mà chưa biết Hồi 4, 5 cần gì → S29-02 làm trước khi viết thoại.

---

### S30 — Kẻ địch Hồi 3

**05/07 – 11/07/2027 · GĐ4b · bạn 6,25 giờ**

**Mục tiêu:** 5 loài mới, đặt vào khu thật; quái biết dùng địa hình cao.

**Demo cuối sprint:** từ sơn môn lên tới Kiếm Đài, đánh qua cả 5 loài.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S30-01 | Đệ tử Vấn Kiếm: đánh theo nhóm ba, có người giữ, có người vòng | Code | 0,5 | — | Nhóm ba khó hơn ba người lẻ |
| S30-02 | Khôi lỗi kiếm; Kiếm hồn lạc | Code | 0,5 | — | Khôi lỗi khó Phá Thế; kiếm hồn hiện rồi ẩn có dấu báo |
| S30-03 | Bạch Viên, Băng Hạc | Code | 0,5 | S22-03 | Bạch Viên nhảy giữa các bậc cao; Băng Hạc bay |
| S30-04 | Tinh anh của 5 loài; đặt quái, rương, lối tắt | Code | 0,75 | S30-03 | Mỗi khu có một cách đánh khác |
| S30-05 | Bản đẹp của đường lên núi, sơn môn, Kiếm Đài | Art | 1 | S29-04 | Đẹp hơn mức của Demo |
| S30-06 | 9 vũ khí, 6 Bí Kỹ, 6 ngọc bội, 5 bộ giáp; số liệu 5 loài | Thiết kế | 0,75 | S30-04 | Bảng cân bằng dựng lại được |
| S30-07 | Âm của loài mới, gió núi, chuông | Âm thanh | 0,25 | S30-05 | Nghe ra đang ở trên cao |
| S30-08 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S30-06 | Đi hết ba khu bằng 2 kiểu nhân vật |

**Ghi chú kỹ thuật**

- Đánh theo nhóm dùng lại luật chia lượt đánh của AI hiện có; chỉ thêm vai giữ và vai vòng, đừng viết bộ AI mới.
- Nhảy bậc cần liên kết điều hướng giữa hai mặt navmesh rời nhau. Tra `NavigationLink3D` bản 4.8 trước khi làm.

**Checklist cuối sprint**

- [ ] Không quái nào đứng yên vì không tìm được đường lên bậc.
- [ ] Không quái nào tự rơi xuống vực khi rượt.

**Rủi ro:** đánh sát mép vực gây chết oan → né không đưa người chơi rơi xuống, chỉ bị đánh văng mới rơi.

---

### S31 — Đại hội Vấn Kiếm

**12/07 – 18/07/2027 · GĐ4b · bạn 7,5 giờ**

**Mục tiêu:** chuỗi đấu loại một chọi một với những người dùng đúng bộ chiêu như người chơi.

**Demo cuối sprint:** đăng ký, thắng ba vòng đấu, qua một kỳ khảo hạch.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S31-01 | Võ đài đại hội, khán đài, luật đấu; thua thì đấu lại vòng đó | Code | 0,5 | S29-05 | Không mất Linh Thạch khi thua |
| S31-02 | Khảo hạch Đan Sư: luyện theo đề, có giới hạn nguyên liệu; Đan Đạo bước 1 | Thiết kế | 0,5 | — | Mở được Ngưng Thần Đan |
| S31-03 | Khảo hạch Khí Minh; Khí Đạo bước 1: minh oan cho Thiết Tý | Thiết kế | 0,5 | — | Mở được phần thưởng đầu của Khí Đạo |
| S31-04 | AI dùng bộ đòn của người chơi: kiếm, đại đao, côn, song đoản, thương | Code | 1 | S22-06 | Biết né, uống hồ lô, dùng một Bí Kỹ; ba mức tay nghề |
| S31-05 | 4–5 đối thủ, mỗi người một vũ khí và một tính cách | Code | 1 | S31-04 | Bạn kể được từng người khác nhau chỗ nào |
| S31-06 | Chủ tuyến bước 1–3; thoại khoảng 7.000 chữ | Thiết kế | 1 | S29-01 | Có người đáng ghét, có người đáng nể |
| S31-07 | Bản đẹp võ đài, hai hội trường khảo hạch; 6 chân dung mới | Art | 1 | S29-04 | Khán giả làm võ đài thấy đông |
| S31-08 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S31-06 | Thắng đại hội bằng 2 vũ khí khác nhau |

**Ghi chú kỹ thuật**

- Đối thủ dùng chung `AttackData` và moveset với người chơi, nhưng số sát thương nhân qua hệ số riêng. Nếu không, đối thủ cầm đại đao Địa phẩm sẽ hạ người chơi trong hai đòn.
- S31-04 là nền của Kiếm Trủng (S33-05) và Tâm Ma (S41-03): viết một AI nhận bộ trang bị từ ngoài vào, không viết riêng cho từng đối thủ.

**Checklist cuối sprint**

- [ ] AI không đọc phím của người chơi; phản ứng có độ trễ như người.
- [ ] Trượt khảo hạch vẫn thi lại được.

**Rủi ro:** đánh một chọi một lộ mọi chỗ yếu của hệ chiến đấu → S31-04 làm trước, thử một mình trước khi viết đối thủ.

---

### S32 — Ba huynh đệ và Phù Đường

**19/07 – 25/07/2027 · GĐ4b · bạn 6,5 giờ**

**Mục tiêu:** trại đủ mọi dịch vụ chính; kho phép gấp đôi.

**Demo cuối sprint:** mời ba người, học phép ở Phù Đường, học Bí Kỹ từ Kiếm Si, truyền tống giữa các Hồi.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S32-01 | Phù Lục Đạo Sĩ, Kiếm Si, Trận Pháp Sư: chiêu mộ, nhiệm vụ riêng | Thiết kế | 1 | S31-06 | Mời theo thứ tự nào cũng được |
| S32-02 | Phù Đường; truyền dạy Bí Kỹ | Code | 0,5 | S32-01 | Học bằng Linh Thạch hoặc bí tịch |
| S32-03 | Truyền Tống Trận giữa mọi Hồi (CQ-16) | Code | 0,25 | S32-01 | Bản đồ đổi được giữa các Hồi bằng tay cầm |
| S32-04 | 10 phép mới, gồm Ngự Kiếm Thuật và phép bậc cao có ngưỡng Đạo Tâm | Code | 0,75 | S32-02 | Dưới ngưỡng thì không dùng được và nói rõ vì sao |
| S32-05 | Pháp bảo đợt 2: Càn Khôn Võng, Phi Đao Hồ Lô, Bát Quái Kính | Code | 0,5 | — | Mỗi món giải một tình huống khác nhau |
| S32-06 | Ba chiêu triệu hồi mới | Code | 0,25 | S17-05 | Hỏa phù, kiếm trận, khốn trận đều thấy tác dụng |
| S32-07 | Thoại khoảng 7.000 chữ | Thiết kế | 1 | S32-01 | Bạn đọc và sửa xong |
| S32-08 | Phiên đấu giá, bảng truy nã, hàng chợ của Hồi 3 | Thiết kế | 0,25 | S23-02 | Chỉ thêm dữ liệu, không thêm code |
| S32-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S32-05 | Đi một vòng trại có 9 huynh đệ |

**Ghi chú kỹ thuật**

- Vòng chọn có 8 ô chung cho phép, pháp bảo, đan, lệnh bài. Tới đây người chơi có hơn 30 món dùng được, nên màn xếp vòng chọn cần lọc theo loại.

**Checklist cuối sprint**

- [ ] 9 huynh đệ cùng ở trại mà không chồng chỗ.
- [ ] Mỗi phép có tên, mô tả, âm và VFX nhận ra được.

**Rủi ro:** nhiều phép giống nhau → mỗi phép mới phải trả lời "dùng lúc nào mà phép cũ không làm được", không trả lời được thì bỏ.

---

### S33 — Ngục yêu tộc, Lạc Sương lần 3, Kiếm Trủng

**26/07 – 01/08/2027 · GĐ4b · bạn 8,5 giờ**

**Mục tiêu:** mặt tối của tông môn, và lựa chọn về Lạc Sương.

**Demo cuối sprint:** xuống ngục, hạ Lạc Sương, chọn tha hay giết, thách đấu các đời gia chủ ở Kiếm Trủng.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S33-01 | Bản đẹp ngục yêu tộc, Kiếm Trủng | Art | 1 | S29-04 | Hai khu một trầm một lạnh |
| S33-02 | Lạc Sương lần 3; cảnh tha hay giết | Code | 1 | S25-03 | Cờ ghi đúng; lựa chọn không bị bấm nhầm |
| S33-03 | Thú vương Tất Phương: thiết kế riêng, một chân, lửa, bay | Code | 1 | S22-03 | Không giống con nào trước đó |
| S33-04 | Thú vương Bạch Viên Lão Tổ | Code | 0,5 | S30-03 | Thêm 2–3 chiêu so với loài gốc |
| S33-05 | Kiếm Trủng: kiếm hồn các đời gia chủ thách đấu; hai boss phụ (một chưa có tên, CQ-18) | Code | 1 | S31-04 | Mỗi đời một lối kiếm |
| S33-06 | Gia Truyền: lời giải ở Kiếm Trủng, thức tỉnh huyết mạch | Thiết kế | 0,5 | S24-06 | Đúng với người đã ủng hộ ở Hồi 2 |
| S33-07 | 8 cổ vật, kiếm cổ phục chế được, 4 tranh Hồi Ức; Lão Hòe mức 3 | Art | 1 | S26-06 | Có một Hồi Ức chơi được |
| S33-08 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2,5 | S33-05 | Đánh đủ các trận, chọn cả tha lẫn giết |

**Ghi chú kỹ thuật**

- Hồi Ức chơi được dùng bộ chiêu có sẵn: khóa trang bị của người chơi trong một bản sao tạm, xong thì trả lại. Không được đụng `GameState` thật.

**Checklist cuối sprint**

- [ ] Thoát game giữa Hồi Ức chơi được, tải lại vẫn còn đủ đồ.
- [ ] Tha và giết đều có cảnh riêng, đều lưu.

**Rủi ro:** nhiều trận dồn vào một tuần → Bạch Viên Lão Tổ dời sang S35.

---

### S34 — Lời chiêu an, Tông Chủ, Khai Cực

**02/08 – 08/08/2027 · GĐ4b · bạn 8,75 giờ**

**Mục tiêu:** khoảnh khắc quan trọng nhất của cốt truyện, và boss hai phase khó nhất tới lúc này.

**Demo cuối sprint:** hai save, một nhận, một từ chối, đều đánh xong Tông Chủ và lên Khai Cực.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S34-01 | Cảnh lời chiêu an; nhận hoặc từ chối, có xác nhận | Thiết kế | 1 | S29-02 | Người chơi hiểu mình được gì, mất gì, mà không bị lộ hết |
| S34-02 | Nhánh từ chối: cả tông môn vây đánh | Code | 0,5 | S30-01 | Dùng lại `WaveDirector` |
| S34-03 | Nhánh nhận: được xá tội, huynh đệ được phong chức; vẫn phải đánh Tông Chủ | Thiết kế | 0,5 | S34-01 | Lý do đánh hợp lý trong truyện |
| S34-04 | Boss Vấn Kiếm Tông Chủ, phase 2 có Kiếm Linh | Code | 1,5 | S31-04 | Bạn thắng sau 4–7 lần thử |
| S34-05 | Bí pháp khai cực, Thiên Kiếp III: Thiên Phú, +1 Tâm Khiếu, trần 70 | Code | 0,5 | S27-05 | Nối nốt các Thiên Phú của bậc này |
| S34-06 | Đoạn Kiếm lên Địa phẩm, kiếm ý thứ ba | Code | 0,25 | S27-06 | Có lý do trong truyện |
| S34-07 | Bản đẹp đại điện; nhạc của trận | Âm thanh | 1 | S29-04 | Đổi lớp theo phase |
| S34-08 | Thoại hai nhánh, khoảng 6.000 chữ | Thiết kế | 1 | S34-03 | Bạn đọc cả hai nhánh |
| S34-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2,5 | S34-05 | Chơi trọn cả hai nhánh |

**Ghi chú kỹ thuật**

- Trước cảnh chiêu an, game tự lưu một bản riêng và nói cho người chơi biết. Đây là chỗ nhiều người muốn quay lại nhất.

**Checklist cuối sprint**

- [ ] Nhận chiêu an thì kết cục C khóa đúng.
- [ ] Hai nhánh dùng chung trận Tông Chủ, không có hai bản số liệu.

**Rủi ro:** lựa chọn lớn mà người chơi không nhận ra → lời xác nhận viết thẳng: "Không quay lại được."

---

### S35 — Nội dung phụ và cân bằng Hồi 3

**09/08 – 15/08/2027 · GĐ4b · bạn 8,5 giờ**

**Mục tiêu:** lấp đầy Hồi 3, giữ hai nhánh cùng chạy đúng.

**Demo cuối sprint:** chơi trọn Hồi 3 từ save cuối Hồi 2.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S35-01 | Bước tiếp của Long Mạch, Thiên Mệnh, Bách Gia, Ma Công, Thương Lộ | Thiết kế | 1 | S28-01 | Mỗi đạo lộ có một phần thưởng mới |
| S35-02 | Vết nứt trời Hồi 3, Dị Thuật bước 2 | Thiết kế | 0,25 | S26-07 | Thái độ NPC đổi theo Dị Hóa |
| S35-03 | 3–5 phụ tuyến, có chuyện của tù nhân cứu ở Hồi 2; thoại khoảng 5.000 chữ | Thiết kế | 1 | S27-03 | Ai không cứu thì không có, và không thấy lỗ hổng |
| S35-04 | 22 Tinh Phách, mốc 54 | Code | 0,5 | S28-03 | Lấy được hết |
| S35-05 | Nhạc nền Vấn Kiếm Tông, ngục, Kiếm Trủng | Âm thanh | 0,5 | S33-01 | Đủ 4 bài của Hồi |
| S35-06 | Cân bằng tới cấp khoảng 44; chuẩn bị số cho Hồi 4 (CQ-22) | Thiết kế | 1 | S34-04 | Người chơi máy đi hết Hồi 3; bảng kinh tế Hồi 4 không còn âm khi thêm mua sắm |
| S35-07 | Tối ưu cảnh nhìn xa từ Kiếm Đài | Code | 0,25 | S30-05 | Đạt QĐ-024 |
| S35-08 | Chạy lại toàn bộ bài thử trên cả hai nhánh | Code | 0 | S35-06 | Không còn lỗi P0, P1 |
| S35-09 | Duyệt gom đầu sprint; chơi trọn Hồi 3 | Thiết kế | 4 | S35-08 | Có số phút và danh sách lỗi |

**Checklist cuối sprint**

- [ ] Đủ 9 huynh đệ, 9 đạo lộ đều đã mở.
- [ ] `can-bang.md`, mục 5 có số mới cho Hồi 4.

**Rủi ro:** số đạo lộ mở cùng lúc lên tới 9 → nếu chơi thử thấy rối, áp dụng CQ-17 ngay tại chặng đệm M5.

---

### Đệm M5 — Hết Hồi 3

**16/08 – 29/08/2027 · 2 tuần**

- 5 người chơi thử từ save đầu Hồi 3, ít nhất 2 người mỗi nhánh. Vá, devlog, nghỉ 2–3 ngày.
- Đăng ký Steam Next Fest đợt tháng 10 nếu đã chọn đợt này (CQ-14); xem hạn thật trên Steamworks.

**Checklist cổng M5**

- [ ] Chơi liền từ Mở đầu tới hết Hồi 3 trên cả hai nhánh, không lỗi chặn.
- [ ] Người chơi thử nói lại được vì sao họ nhận hoặc từ chối chiêu an.
- [ ] Người chơi tới đây ở cấp 40–48 với một vũ khí theo kịp phẩm của Hồi.
- [ ] Save của bản M4 tải được.

---

### Giai đoạn 4c · Hồi 4: Tinh Lạc Uyên

**Mục tiêu giai đoạn:** một bản đồ, hai mục tiêu ngược nhau; lộ ra Vô Danh là ai.

### S36 — Kịch bản hai nhánh, bộ khối vực, khối xám

**30/08 – 05/09/2027 · GĐ4c · bạn 7,75 giờ · nghỉ lễ 02/09**

**Mục tiêu:** đi được hết vực bằng khối xám trên cả hai nhánh.

**Demo cuối sprint:** cùng một chỗ trong vực, hai save thấy hai cảnh khác nhau.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S36-01 | Kịch bản Hồi 4 cho hai nhánh; viết phần chung trước, phần khác sau | Thiết kế | 3 | M5 | Bạn duyệt; phần khác nhau không quá một phần tư |
| S36-02 | Sơ đồ 7 khu (miệng vực, làng Ma Vực, điện Ma Tôn, rừng tinh thạch, Long Cốt Nhai, hành lang bia, đáy vực) và 3 khu đạo lộ; 4 Linh Đài | Thiết kế | 1 | S36-01 | Mỗi khu ghi rõ khác gì theo nhánh |
| S36-03 | Bộ khối vực: đá tím than, tinh thạch đỏ phát sáng, xương rồng | Art | 1 | — | Tối mà vẫn đọc được đòn |
| S36-04 | Khối xám cả Hồi | Code | 1 | S36-02 | Đi hết, có số phút |
| S36-05 | Nội dung theo nhánh: NPC, quái, nhiệm vụ hiện hoặc ẩn theo cờ chiêu an | Code | 0,25 | S36-04 | Đổi cờ rồi tải lại khu là đổi hết |
| S36-06 | Bài thử chạy chủ tuyến Hồi 4 hai lượt, mỗi nhánh một lượt | Code | 0 | S36-05 | Cả hai đi tới cuối |
| S36-07 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 1,5 | S36-05 | Đi cả hai nhánh |

**Ghi chú kỹ thuật**

- Không nhân đôi scene. `WorldCondition` và `EnemySpawner` đã ẩn hiện được theo cờ; chỗ nào cần khác nhiều thì tách một scene con cho mỗi nhánh.

**Checklist cuối sprint**

- [ ] Hai nhánh cùng đi được tới đáy vực.
- [ ] Danh sách phần khác nhau nằm trong kịch bản, đếm được.

**Rủi ro:** hai nhánh phình thành hai Hồi → vượt một phần tư thì cắt, theo mục 6.1.

---

### S37 — Kẻ địch Hồi 4, Thần Thức Quét

**06/09 – 12/09/2027 · GĐ4c · bạn 6,5 giờ**

**Mục tiêu:** 5 loài mới, phần lớn là ma thú; một năng lực mới để tìm đường ẩn.

**Demo cuối sprint:** từ miệng vực qua rừng tinh thạch, phá ảo trận bằng Thần Thức Quét.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S37-01 | Tu sĩ Huyết Ảnh, Cổ Chiến Hồn | Code | 0,5 | S31-04 | Tu sĩ đổi máu lấy sức mạnh trông thấy được |
| S37-02 | Ma Lang, Thạch Tích | Code | 0,5 | S14-01 | Khác Lau Lang ở cách đánh, không chỉ ở màu |
| S37-03 | Thạch Ma: chậm, giáp dày, Phá Thế mới gây đau | Code | 0,25 | — | Có cách đánh dễ cho người biết |
| S37-04 | Tinh anh của 5 loài; đặt quái, rương, lối tắt | Code | 0,75 | S37-03 | Mỗi khu một cách đánh |
| S37-05 | Thần Thức Quét; ảo trận | Code | 0,5 | S36-04 | Mở được chỗ ẩn ở cả ba Hồi trước |
| S37-06 | Bản đẹp miệng vực, làng Ma Vực, rừng tinh thạch | Art | 1 | S36-03 | Ba khu nhìn ra ba nơi |
| S37-07 | 8 vũ khí, 4 Bí Kỹ, 6 ngọc bội, 4 bộ giáp, phép Ma Công và Long Ngôn đợt 1; số liệu 5 loài | Thiết kế | 0,75 | S37-04 | Bảng cân bằng dựng lại được |
| S37-08 | Âm của loài mới, tiếng vực | Âm thanh | 0,25 | S37-06 | Nghe sâu và rộng |
| S37-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S37-07 | Đánh đủ 5 loài |

**Ghi chú kỹ thuật**

- Kiểm mắt màu trong khu tối: chớp vàng, chớp đỏ, viền phẩm Địa (tím) phải tách khỏi nền tím than. Đo bằng ảnh chụp, không đoán.

**Checklist cuối sprint**

- [ ] Báo đòn đọc được ở mức đồ họa Thấp, ở chỗ tối nhất.
- [ ] Đường ẩn luôn có dấu hiệu để người chơi nghi ngờ mà quét.

**Rủi ro:** nền tối làm mất điểm mạnh của hình ảnh → tăng nguồn sáng tinh thạch, đừng tăng sáng chung.

---

### S38 — Huyết Ảnh Ma Tôn, hai nhánh

**13/09 – 19/09/2027 · GĐ4c · bạn 8,25 giờ**

**Mục tiêu:** một boss, hai kết thúc: thử sức hoặc diệt. Nhánh nhận chiêu an phải trả giá.

**Demo cuối sprint:** đánh Ma Tôn trên cả hai save, xem cảnh huynh đệ tử trận.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S38-01 | Boss Huyết Ảnh Ma Tôn; bản thử sức dừng khi chịu thua, bản diệt có thêm phase | Code | 1,5 | S37-01 | Hai bản cùng một bộ số, khác điều kiện dừng |
| S38-02 | Nhánh từ chối: liên minh với Ma Vực, được giúp ở trận sau | Thiết kế | 0,5 | S38-01 | Thấy được đồng minh ở đáy vực |
| S38-03 | Nhánh nhận: 2–3 huynh đệ tử trận (CQ-19) | Thiết kế | 1 | S29-02 | Mất hẳn; dịch vụ của họ có người thay để không kẹt lối chơi |
| S38-04 | Trại đổi theo: bàn thờ, chỗ trống, lời của người còn lại | Thiết kế | 0,5 | S38-03 | Về trại là thấy mất mát |
| S38-05 | Bản đẹp điện Ma Tôn; nhạc của trận | Âm thanh | 1 | S36-03 | Hai nhánh hai lớp nhạc cuối |
| S38-06 | Thoại hai nhánh, khoảng 9.000 chữ | Thiết kế | 1,25 | S36-01 | Bạn đọc cả hai |
| S38-07 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2,5 | S38-04 | Chơi trọn cả hai nhánh |

**Ghi chú kỹ thuật**

- Huynh đệ tử trận mà đang giữ Lò Rèn hoặc Đan Phòng thì trại mất chức năng chính. Dịch vụ phải tách khỏi người: người mất, trạm còn, người khác đứng thay.

**Checklist cuối sprint**

- [ ] Không save nào mất Lò Rèn, Đan Phòng, truyền tống.
- [ ] Triệu hồi không gọi được người đã mất.

**Rủi ro:** cảnh mất huynh đệ không chạm được ai vì người chơi ít gặp họ → xem lại số lần mỗi người nói chuyện ở Hồi 2, 3; thêm thoại ngắn ở trại nếu thiếu.

---

### S39 — Ba huynh đệ cuối, Long Đàn

**20/09 – 26/09/2027 · GĐ4c · bạn 7,25 giờ**

**Mục tiêu:** đủ 12 người, và luật khiến giữ đủ 12 người là một thử thách.

**Demo cuối sprint:** save giữ trung đạo có đủ 12 người ở trại; save cực đoan mất người.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S39-01 | Huyết Lang, Thanh Lân: chiêu mộ, nhiệm vụ riêng | Thiết kế | 0,75 | S38-02 | Thanh Lân nối với trứng rồng ở Hồi 1 |
| S39-02 | Cứu Lạc Sương khỏi hình phạt (nếu đã tha); gia nhập | Thiết kế | 0,75 | S33-02 | Ba lần đánh nhau trước đó được nhắc lại |
| S39-03 | Giới hạn trung thành: Thiết Bổ Đầu, Huyết Lang, Bách Thảo Ông | Code | 0,5 | S39-01 | Có lời cảnh báo trước khi ai đó bỏ đi |
| S39-04 | Long Đàn: đổi Long Tâm lấy Long Ngôn; các phép rồng | Code | 0,5 | S39-01 | Đổi xong không hoàn lại, có báo |
| S39-05 | Đấu trường luyện tập; đấu tay đôi với Lạc Sương | Code | 0,5 | S31-04 | Thua không mất gì |
| S39-06 | Ba chiêu triệu hồi cuối | Code | 0,25 | S17-05 | Đủ 12 chiêu |
| S39-07 | Trại ở diện mạo lớn nhất; 5 chân dung mới | Art | 1 | S16-03 | 12 người không chồng chỗ; đạt QĐ-024 |
| S39-08 | Thoại khoảng 8.000 chữ | Thiết kế | 1 | S39-02 | Bạn đọc và sửa xong |
| S39-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S39-07 | Thử một save trung đạo, một save cực đoan |

**Ghi chú kỹ thuật**

- Kiểm trung thành lúc về trại, không kiểm giữa trận. Người bỏ đi để lại một lá thư: đủ cho người chơi hiểu mà không cần dựng cảnh.

**Checklist cuối sprint**

- [ ] Đi được tới đủ 12 huynh đệ trên nhánh từ chối.
- [ ] Mọi người đều nói gì đó về lựa chọn chiêu an.

**Rủi ro:** không ai biết vì sao huynh đệ bỏ đi → cảnh báo hai lần, cách nhau ít nhất một chuyến ra ngoài.

---

### S40 — Long Cốt Nhai

**27/09 – 03/10/2027 · GĐ4c · bạn 8 giờ**

**Mục tiêu:** di tích thứ tư, và thú vương khó nhất.

**Demo cuối sprint:** đi dọc xương sống rồng, trả lời hồn rồng, hạ Long Hồn và Cửu Anh.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S40-01 | Bản đẹp Long Cốt Nhai: cầu xương, gió, vực | Art | 1 | S36-03 | Nhìn ra một con rồng khi đứng xa |
| S40-02 | Hồn rồng tàn hỏi chuyện: hỏi đáp dựa trên điều đã gặp ở các Hồi trước | Thiết kế | 0,5 | S40-01 | Trả lời sai vẫn đi được, chỉ mất thưởng |
| S40-03 | Hai boss phụ: Long Hồn, và một con chưa có tên (CQ-18) | Code | 1 | S40-01 | Long Hồn cho Long Tâm |
| S40-04 | Thú vương Cửu Anh: thiết kế riêng, chín đầu, hai hệ Thủy và Hỏa | Code | 1,5 | — | Chém đầu nào có tác dụng đầu đó |
| S40-05 | Thú vương Thạch Ma Cự Nhân | Code | 0,5 | S37-03 | Thêm 2–3 chiêu |
| S40-06 | 8 cổ vật, 4 tranh Hồi Ức; Hồi Ức chơi được thứ hai | Art | 1 | S33-07 | Đủ hai Hồi Ức chơi được của cả game |
| S40-07 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2,5 | S40-05 | Đánh đủ 4 trận |

**Ghi chú kỹ thuật**

- Cửu Anh có nhiều `Hurtbox` trên một máu chung. `Hitbox` đang nhớ kẻ đã trúng theo từng `Hurtbox`, nên một nhát quét qua ba đầu sẽ trừ máu ba lần: đổi sang nhớ theo chủ của hộp.

**Checklist cuối sprint**

- [ ] Một đòn quét trúng ba đầu không trừ máu ba lần.
- [ ] Bỏ qua Long Cốt Nhai thì chủ tuyến vẫn đi tiếp.

**Rủi ro:** Cửu Anh ngốn cả tuần → bản tối thiểu là 3 cụm đầu, mỗi cụm một nhịp, thay vì 9 đầu riêng.

---

### S41 — Trấn Tinh Bia, Tâm Ma

**04/10 – 10/10/2027 · GĐ4c · bạn 8,75 giờ**

**Mục tiêu:** cú lật của cốt truyện, rồi trận đánh với chính mình.

**Demo cuối sprint:** đọc 107 cái tên trên bia, hạ Bia Linh, thắng Tâm Ma, lên Tự Thiên.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S41-01 | Đáy vực và Trấn Tinh Bia: 107 tên, một chỗ bị đục | Art | 1 | S36-03 | Tên khớp với bảng Tinh Phách |
| S41-02 | Boss Bia Linh Trấn Tinh | Code | 1,5 | S41-01 | Cơ chế dính tới các vì sao, không chỉ đánh nhau |
| S41-03 | Tâm Ma: bản sao lấy đúng trang bị, phép, ngoại hình của người chơi | Code | 1 | S31-04 | Đúng với cả 6 xuất thân và mọi vũ khí |
| S41-04 | Đột phá Tự Thiên: Thiên Phú, +1 Tâm Khiếu, trần 99 | Code | 0,5 | S34-05 | Đủ 12 Thiên Phú đều có tác dụng |
| S41-05 | Cảnh lộ sự thật: Đạo Tâm, Phong Thiên Trận, Ngoại Vực | Thiết kế | 1 | S36-01 | Người chưa đọc lore vẫn hiểu |
| S41-06 | Thoại khoảng 5.000 chữ; nhạc hai trận | Âm thanh | 1 | S41-02 | Nhạc Tâm Ma lấy từ nhạc của người chơi |
| S41-07 | Đoạn Kiếm lên Thiên phẩm, kiếm ý thứ tư | Code | 0,25 | S34-06 | Có lý do trong truyện |
| S41-08 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2,5 | S41-04 | Đánh Tâm Ma bằng 3 kiểu nhân vật |

**Ghi chú kỹ thuật**

- Người chơi mạnh thì Tâm Ma cũng mạnh. Chặn hai cực: hệ số sát thương nhận vào theo cấp, và giới hạn số lần hồi máu của bản sao.

**Checklist cuối sprint**

- [ ] Người chơi máy thắng Tâm Ma với cả 6 xuất thân.
- [ ] Tháo hết đồ trước trận không biến Tâm Ma thành trận quá dễ.

**Rủi ro:** người chơi tìm ra mẹo tháo đồ → chụp bộ trang bị lúc bước vào đáy vực, không phải lúc vào trận.

---

### S42 — Kết các đạo lộ, cân bằng Hồi 4

**11/10 – 17/10/2027 · GĐ4c · bạn 9 giờ**

**Mục tiêu:** đóng bốn đạo lộ lớn; Hồi 4 chơi trọn được trên hai nhánh.

**Demo cuối sprint:** chơi trọn Hồi 4 hai lần.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S42-01 | Kết Long Mạch (đánh thức Long Hoàng) và Thiên Mệnh (giết một con rồng) | Thiết kế | 0,75 | S40-03 | Hai kết loại trừ nhau, đúng khóa chéo |
| S42-02 | Kết Ma Công; Thương Lộ qua Ma Vực buộc chọn phe | Thiết kế | 0,75 | S38-02 | Danh vọng đổi đúng |
| S42-03 | Vết nứt trời Hồi 4, Dị Thuật bước 3; 3–5 phụ tuyến; thoại khoảng 3.000 chữ | Thiết kế | 0,75 | S35-02 | Đủ khoảng 22 nhiệm vụ của Hồi 4 |
| S42-04 | 22 Tinh Phách, mốc 72 | Code | 0,5 | S35-04 | Lấy được hết |
| S42-05 | Nhạc nền của vực; Vạn Thú Lục của Hồi 4 | Âm thanh | 0,25 | S37-06 | Đủ 4 bài, đủ trang |
| S42-06 | Cân bằng tới cấp khoảng 54; kinh tế theo CQ-22 | Thiết kế | 0,75 | S35-06 | Mua sắm được mà vẫn lên cấp đúng nhịp |
| S42-07 | Tối ưu; chạy lại toàn bộ bài thử trên hai nhánh | Code | 0,25 | S42-06 | Không còn lỗi P0, P1; đạt QĐ-024 |
| S42-08 | Duyệt gom đầu sprint; chơi trọn Hồi 4 hai lần | Thiết kế | 5 | S42-07 | Có số phút của từng nhánh |

**Checklist cuối sprint**

- [ ] Mọi đạo lộ, trừ Dị Thuật, đã có kết hoặc còn đúng một bước ở Hồi 5.
- [ ] Hai nhánh chênh nhau không quá 20 phút.

**Rủi ro:** chơi trọn hai lần mất nhiều giờ nhất kế hoạch → chia hai buổi, hoặc nhờ một người chơi thử đi một nhánh.

---

### Đệm M6 — Hết Hồi 4

**18/10 – 31/10/2027 · 2 tuần**

- 4–5 người chơi thử, mỗi nhánh ít nhất 2 người. Vá, devlog, nghỉ 2–3 ngày.
- Đây là điểm quyết cuối cùng để cắt: từ đây còn 7 sprint, và phần kết không nên bị cắt.

**Checklist cổng M6**

- [ ] Cả hai nhánh đi từ Mở đầu tới hết Hồi 4, không lỗi chặn.
- [ ] Người chơi thử hiểu Vô Danh là ai sau cảnh ở Trấn Tinh Bia.
- [ ] Đủ 12 huynh đệ trên nhánh từ chối.
- [ ] Save của bản M5 tải được.

---

### Giai đoạn 4d · Hồi 5: Thiên Khuyết

**Mục tiêu giai đoạn:** bốn cổng trời, Đạo Tôn, bốn kết cục, Luân Hồi.

### S43 — Kịch bản Hồi 5 và bốn kết cục, khối xám

**01/11 – 07/11/2027 · GĐ4d · bạn 8 giờ**

**Mục tiêu:** viết xong phần kết trước khi dựng bất cứ thứ gì của Hồi 5.

**Demo cuối sprint:** đi qua bốn cổng theo thứ tự tùy ý, tới ngai của Đạo Tôn, bằng khối xám.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S43-01 | Kịch bản Hồi 5 cho hai nhánh và 4 kết cục | Thiết kế | 3 | M6 | Bạn duyệt; mỗi kết trả lời câu "ai mới là trời" theo một cách |
| S43-02 | Tên, tính cách, vũ khí của 4 Thiên tướng (CQ-18) | Thiết kế | 0,5 | S43-01 | Đã vào `thuat-ngu.md` |
| S43-03 | Sơ đồ 6 khu (4 cổng, Thiên Khuyết, Tinh Vẫn Khanh) và 2 khu đạo lộ; 3 Linh Đài | Thiết kế | 1 | S43-01 | Bốn cổng khác nhau về địa hình, không chỉ về màu |
| S43-04 | Bộ khối Thiên Khuyết: bạch ngọc, vàng kim, mây dưới chân | Art | 1 | — | Đẹp và lạnh, như nơi không có người ở |
| S43-05 | Khối xám cả Hồi | Code | 1 | S43-03 | Mọi thứ tự bốn cổng đều đi được |
| S43-06 | Bài thử chọn kết cục: đủ mọi tổ hợp nhánh, huynh đệ, Tinh Phách, Dị Hóa | Code | 0 | S29-02 | Đúng với bảng "Các lựa chọn lớn" của thiết kế |
| S43-07 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 1,5 | S43-05 | Có danh sách chỗ dài, chỗ trống |

**Checklist cuối sprint**

- [ ] Bạn đã đọc và chịu cả bốn kết cục.
- [ ] Bài thử chọn kết cục đạt mọi tổ hợp.

**Rủi ro:** kết cục viết vội vì sắp xong → S43-01 được quyền dài thêm một tuần, không sprint nào khác được.

---

### S44 — Kẻ địch Hồi 5, Dị Hóa

**08/11 – 14/11/2027 · GĐ4d · bạn 6,75 giờ**

**Mục tiêu:** 5 loài cuối cùng, và Dị Hóa thành thứ nhìn thấy được.

**Demo cuối sprint:** cổng trời đầu tiên có quái thật; save Dị Hóa cao nhìn khác hẳn.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S44-01 | Thiên binh, cận vệ Thiên tướng | Code | 0,5 | S30-01 | Đội hình kỷ luật, khác đệ tử Vấn Kiếm |
| S44-02 | Lôi Thú | Code | 0,25 | S14-01 | Sét có dấu báo dưới đất |
| S44-03 | Hư Nhãn, Tinh Tảo: dị thú, hình sai lệch, không theo ngũ hành | Code | 0,75 | S22-03 | Nhìn là thấy không thuộc thế giới này |
| S44-04 | Tinh anh của 5 loài; đặt quái, rương, lối tắt | Code | 0,75 | S44-03 | Mỗi cổng một cách đánh |
| S44-05 | Hiệu ứng Dị Hóa theo mức: trên người, trên HUD, trong lời NPC | Code | 0,5 | S35-02 | Tắt được phần gây khó chịu trong trợ năng |
| S44-06 | 8 vũ khí, 4 Bí Kỹ, 6 ngọc bội, 3 bộ giáp, 6 phép cuối; số liệu 5 loài | Thiết kế | 0,75 | S44-04 | Tiên phẩm chỉ có Đoạn Kiếm và thần binh |
| S44-07 | Bản đẹp bốn cổng | Art | 1 | S43-04 | Bốn ảnh chụp khác nhau |
| S44-08 | Âm của loài mới, gió cao | Âm thanh | 0,25 | S44-03 | Dị thú có tiếng không giống sinh vật nào |
| S44-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S44-07 | Đi cả bốn cổng |

**Ghi chú kỹ thuật**

- Nền sáng là bài toán ngược của Hồi 4: chớp vàng chìm trên nền vàng kim. Kiểm bằng ảnh chụp ngay khi có bộ khối.

**Checklist cuối sprint**

- [ ] Đủ 26 loài; Vạn Thú Lục đủ trang.
- [ ] Báo đòn đọc được trên nền trắng và vàng.

**Rủi ro:** hiệu ứng méo hình của Dị Hóa gây chóng mặt → mặc định nhẹ, có công tắc riêng.

---

### S45 — Bốn Thiên tướng

**15/11 – 21/11/2027 · GĐ4d · bạn 8,75 giờ**

**Mục tiêu:** bốn trận boss từ một thiết kế nền, đánh theo thứ tự tùy ý.

**Demo cuối sprint:** hạ cả bốn theo hai thứ tự khác nhau.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S45-01 | Bản đẹp bốn sân đấu | Art | 0,5 | S44-07 | Sân có một thứ ảnh hưởng cách đánh |
| S45-02 | Khung chung của Thiên tướng: thân hình, di chuyển, Thế, phase | Code | 0,5 | S31-04 | Đổi bộ dữ liệu là ra một tướng khác |
| S45-03 | Thiên tướng 1 và 2 | Code | 1,5 | S45-02 | Bạn thắng mỗi trận sau 3–5 lần thử |
| S45-04 | Thiên tướng 3 và 4 | Code | 1,5 | S45-02 | Như trên |
| S45-05 | Độ khó theo thứ tự: tướng gặp sau mạnh hơn, dù là ai | Code | 0,25 | S45-04 | Hai thứ tự ngược nhau khó ngang nhau |
| S45-06 | Hai nhánh: đánh lên trời, hoặc thử tài để lên làm Thiên tướng; thoại khoảng 6.000 chữ | Thiết kế | 1 | S43-01 | Cùng trận, khác lời mở và lời kết |
| S45-07 | Nhạc trận chung, mỗi tướng một lớp riêng | Âm thanh | 0,5 | S45-03 | Nhận ra từng tướng qua nhạc |
| S45-08 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 3 | S45-06 | Đánh đủ bốn trận |

**Checklist cuối sprint**

- [ ] Người chơi máy hạ cả bốn với cả 6 xuất thân.
- [ ] Bốn trận không trận nào thắng được bằng một mẹo giống nhau.

**Rủi ro:** bốn trận giống nhau vì chung khung → mỗi tướng một luật riêng trên sân; thiếu giờ thì tướng 3 và 4 lấn sang tuần đệm.

---

### S46 — Tinh Vẫn Khanh và Ngoại Vực

**22/11 – 28/11/2027 · GĐ4d · bạn 8 giờ**

**Mục tiêu:** di tích cuối, đường tới kết cục ẩn, và tên thật của Đạo Tôn.

**Demo cuối sprint:** xuống hố sao rơi, gặp Khách Ngoài Trời, mang cổ vật cuối cho Lão Hòe.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S46-01 | Bản đẹp Tinh Vẫn Khanh; đất nứt giẫm lên tăng Dị Hóa | Art | 1 | S43-04 | Người chơi thấy trước chỗ nào nguy hiểm |
| S46-02 | Khách Ngoài Trời; kết Dị Thuật; vũ khí ngoài trời | Thiết kế | 0,75 | S42-03 | Mở được đường tới kết D |
| S46-03 | Thú vương Lôi Thú Đầu Đàn, Hư Nhãn Mẫu Thể | Code | 1 | S44-03 | Mỗi con thêm 2–3 chiêu |
| S46-04 | Hai boss phụ của Hồi 5 (chưa có tên, CQ-18) | Code | 1 | S46-01 | Một trong Tinh Vẫn Khanh, một ở khu đạo lộ |
| S46-05 | 8 cổ vật cuối, 3 tranh Hồi Ức | Art | 0,75 | S40-06 | Đủ 40 cổ vật, 18 tranh |
| S46-06 | Lão Hòe mức 4: Hòe Mộc Trượng, tên thật của Đạo Tôn | Thiết kế | 0,5 | S46-05 | Cần đúng số cổ vật đã ghi, không cần đủ 40 |
| S46-07 | Thoại khoảng 4.000 chữ | Thiết kế | 0,5 | S46-02 | Khách Ngoài Trời nói mà không ai hiểu, nhưng người chơi đoán được |
| S46-08 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2,5 | S46-06 | Chơi trọn Tinh Vẫn Khanh |

**Ghi chú kỹ thuật**

- Người chơi đã bán bớt cổ vật từ Hồi 1 vẫn phải có đường tới mức 4. Đặt ngưỡng ở khoảng 24 trên 40 món (đề xuất), và cho Lão Hòe báo trước còn thiếu bao nhiêu.

**Checklist cuối sprint**

- [ ] Dị Hóa đi được từ 0 tới 70 trong một lượt chơi nếu người chơi muốn.
- [ ] Bỏ qua Tinh Vẫn Khanh vẫn tới được ba kết A, B, C.

**Rủi ro:** kết ẩn quá kín → Khách Ngoài Trời xuất hiện ở mỗi vết nứt từ Hồi 1, để ai chú ý sẽ lần ra.

---

### S47 — Đạo Tôn

**29/11 – 05/12/2027 · GĐ4d · bạn 8,75 giờ**

**Mục tiêu:** trận cuối, ba phase, và lựa chọn cuối cùng.

**Demo cuối sprint:** đánh Đạo Tôn từ đầu tới màn chọn, có và không có tên thật.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S47-01 | Thiên Khuyết và ngai; vết nứt trời mở giữa trận | Art | 1 | S43-04 | Mỗi phase một bầu trời |
| S47-02 | Đạo Tôn phase 1 và 2 | Code | 1,5 | S45-02 | Dùng lại vài chiêu của huynh đệ 108 sao: người chơi thấy quen |
| S47-03 | Đạo Tôn phase 3; gọi tên thật thì khựng lại | Code | 1 | S47-02 | Trận dễ hơn rõ rệt nhưng không bỏ qua được |
| S47-04 | Huynh đệ trong trận cuối: ai còn, ai mất, ai quay lưng | Thiết kế | 0,5 | S39-03 | Mỗi save một danh sách khác |
| S47-05 | Đoạn Kiếm lên Tiên phẩm, kiếm ý cuối | Code | 0,25 | S41-07 | Trở thành thanh kiếm của trận này |
| S47-06 | Màn lựa chọn cuối theo nhánh và điều kiện | Code | 0,5 | S43-06 | Lựa chọn chưa đủ điều kiện hiện mờ, kèm lý do |
| S47-07 | Nhạc ba phase; thoại khoảng 5.000 chữ | Âm thanh | 1 | S47-03 | Chủ đề phim mở đầu trở lại ở phase 3 |
| S47-08 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 3 | S47-06 | Bạn thắng sau 5–10 lần thử ở mức Tu Sĩ |

**Ghi chú kỹ thuật**

- Thua ở phase 3 thì đánh lại từ phase 1, nhưng cảnh và thoại đã xem được bỏ qua ngay. Trận dài 6–8 phút (đề xuất), tính theo tay nghề trung bình của người chơi máy.

**Checklist cuối sprint**

- [ ] Thoát game sau khi thắng mà chưa chọn: tải lại đứng đúng ở màn chọn.
- [ ] Người chơi máy tay nghề 0,6 thắng được ở mức Tu Sĩ với cả 6 xuất thân.

**Rủi ro:** boss cuối phải tốt nhất game → S47 được mượn cả tuần đệm đầu của M7 nếu chưa ưng.

---

### S48 — Bốn kết cục và Luân Hồi

**06/12 – 12/12/2027 · GĐ4d · bạn 7,75 giờ**

**Mục tiêu:** bốn kết thúc xem được, rồi chơi lại được.

**Demo cuối sprint:** bốn save, bốn kết, chung một cảnh sau chữ chạy.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S48-01 | Kết A Chiêu An và kết B Nghịch Thiên | Art | 1 | S47-06 | Tranh, lời kể, nhạc riêng |
| S48-02 | Kết C Quy Tinh, có thêm cảnh nếu đã gọi tên thật; đoạn chơi ngắn ở đầm Lạc Thủy | Art | 1 | S47-06 | Trở về đúng đầm của Hồi 1 |
| S48-03 | Kết D Dị Hóa | Art | 0,75 | S46-02 | Khác hẳn ba kết kia về hình và âm |
| S48-04 | Chữ chạy; cảnh con mắt sau các vì sao | Art | 0,5 | S48-01 | Hiện ở cả bốn kết; có ghi công từ `CREDITS.md` |
| S48-05 | Luân Hồi: giữ đồ và cấp, quái mạnh hơn, cảnh giới Vô Ngân | Code | 0,5 | S48-01 | Đạo lộ và lựa chọn về như mới |
| S48-06 | Hồi quy save: Luân Hồi không mang theo cờ truyện cũ | Code | 0 | S48-05 | Bài thử so từng nhóm dữ liệu |
| S48-07 | Thoại và lời kể khoảng 5.000 chữ; nhạc kết | Âm thanh | 1 | S48-03 | Bạn đọc cả bốn |
| S48-08 | Viết kế hoạch Giai đoạn 5 (mục 6.3) | Thiết kế | 1 | — | Có lịch tới ngày phát hành |
| S48-09 | Duyệt gom đầu sprint; chơi bản cuối sprint | Thiết kế | 2 | S48-05 | Xem đủ bốn kết; chơi 30 phút Luân Hồi |

**Checklist cuối sprint**

- [ ] Bốn kết tới được bằng cách chơi thật, không chỉ bằng phím debug.
- [ ] Luân Hồi đi lại được từ Trảm Tiên Đài.

**Rủi ro:** tranh kết cục dựng bằng code kém hơn phần còn lại → đây là chỗ đáng thuê họa sĩ nhất nếu có ngân sách; hỏi giá từ chặng đệm M6.

---

### S49 — Khép lại và chơi trọn

**13/12 – 19/12/2027 · GĐ4d · bạn 11 giờ**

**Mục tiêu:** mọi thứ đã mở đều đóng được; cả game chơi liền một mạch.

**Demo cuối sprint:** bản đủ nội dung, từ phim mở đầu tới chữ chạy.

| ID | Việc | Loại | Bạn | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S49-01 | Soát 9 đạo lộ, 12 huynh đệ, 110 nhiệm vụ: cái nào không kết thúc được | Thiết kế | 0,5 | S48-03 | Không nhiệm vụ nào treo mãi trong nhật ký |
| S49-02 | 22 Tinh Phách cuối, mốc 108 | Code | 0,5 | S42-04 | Đủ 108; kết C cần 72 vẫn rộng rãi |
| S49-03 | Phụ tuyến Hồi 5; nhạc nền còn thiếu | Âm thanh | 0,75 | S46-07 | Đủ khoảng 20 nhiệm vụ, 5 bài của Hồi |
| S49-04 | Cân bằng tới cấp khoảng 62; ba mức độ khó cho cả game | Thiết kế | 0,75 | S47-03 | Người chơi máy đi hết 5 Hồi ở ba mức |
| S49-05 | Tìm lối build phá game: dồn một thuộc tính, dồn một phép | Thiết kế | 0,5 | S49-04 | Có danh sách; sửa cái làm hỏng boss |
| S49-06 | Tối ưu và chạy lại toàn bộ bài thử | Code | 0 | S49-04 | Không còn lỗi P0, P1; đạt QĐ-024 ở mọi khu |
| S49-07 | Duyệt gom đầu sprint; chơi trọn cả game | Thiết kế | 8 | S49-06 | Khoảng 8 giờ chính tuyến |

**Checklist cuối sprint**

- [ ] Chơi liền từ đầu tới một kết cục mà không phải dùng phím debug.
- [ ] Bảng khối lượng ở mục 1.4 khớp với số đếm thật trong `data/`.

**Rủi ro:** lượt chơi trọn chiếm cả tuần → bạn đi chính tuyến, người chơi thử ở chặng đệm đi nội dung phụ.

---

### Đệm M7 — Đủ nội dung

**20/12/2027 – 09/01/2028 · 3 tuần**

- 5–8 người chơi trọn từ Mở đầu, mỗi kết cục ít nhất một người tới được. Vá lỗi chặn, nghỉ hẳn một tuần.
- Xét cổng rồi mở kế hoạch Giai đoạn 5.

**Checklist cổng M7**

- [ ] Chơi được từ đầu tới cả 4 kết cục.
- [ ] Chính tuyến khoảng 8 giờ; chơi trọn khoảng 14 giờ.
- [ ] Không còn lỗi mất save, kẹt nhiệm vụ, kẹt bản đồ.
- [ ] Mọi khu đạt mục tiêu khung hình.

---

## 4. Câu hỏi cần chốt

Số nối tiếp bảng ở [quyet-dinh.md](quyet-dinh.md), mục 2. Khi bạn chốt câu nào thì chuyển câu đó sang file ấy.

| Mã | Câu hỏi | Đề xuất | Hạn |
|---|---|---|---|
| CQ-07 | Bán hay làm portfolio (câu cũ, còn mở) | Có thể bán: quyết định này kéo theo phí Steam và giấy phép nhạc | Trước khi nộp phí Steamworks ([phat-hanh-demo.md](phat-hanh-demo.md), mục 1) |
| CQ-12 | 1 hay 2 tuần mỗi sprint | 1 tuần, xét lại sau ba sprint đầu | S15 |
| CQ-13 | Demo có bản macOS không | Không. Cần máy Mac để thử, cần tài khoản Apple để ký; thiết kế cũng xếp đây là thứ cắt đầu tiên | S19 |
| CQ-14 | Vào Steam Next Fest đợt nào; mỗi game chỉ được một lần | Bỏ đợt tháng 6/2027. Chọn đợt gần ngày phát hành, khi đã biết ngày | 25/04/2027 |
| CQ-15 | Bảng màu: một bảng chung 48 màu hiện đã nghiêng hẳn về tông đầm | Giữ khoảng 24 màu chung (da, kim loại, báo đòn, UI), mỗi Hồi thêm 24 màu riêng | S21 |
| CQ-16 | Truyền tống: thiết kế để tới Hồi 3 mới mở, nhưng S11 đã làm rồi | Trước Hồi 3 chỉ đi trong cùng một Hồi; có Trận Pháp Sư thì đi giữa mọi Hồi | S16 |
| CQ-17 | Giữ 9 đạo lộ hay giảm xuống 6 | Giữ 9 tới cổng M4, rồi xem người chơi thử đụng tới mấy đạo lộ | M4, chậm nhất M5 |
| CQ-18 | Tên và tính cách 4 Thiên tướng; tên 5 trong 8 boss phụ (Kiếm Trủng 2, Hồi 4 một, Hồi 5 hai) | Trợ lý đưa 3 phương án mỗi người, bạn chọn | Boss phụ: S33, S40, S46; Thiên tướng: S43 |
| CQ-19 | Nhánh nhận chiêu an: huynh đệ nào tử trận, 2 hay 3 người; Huyết Lang có gia nhập ở nhánh này không | Chọn người có nhiều thoại nhất, không giữ dịch vụ cốt lõi | S29 |
| CQ-20 | Kết C cần bao nhiêu huynh đệ; thiết kế chỉ ghi "tùy số huynh đệ" và ít nhất 72 Tinh Phách | 10 trên 12 người | S29 |
| CQ-21 | Nhạc: thuê viết riêng, mua giấy phép, hay giữ bản tổng hợp | Thuê hoặc mua cho 5 bài của Demo; quyết 17 bài còn lại sau M3. Bốn phương án kèm giá (S13-09): [nhac-demo.md](nhac-demo.md), mục 4, 5 | S14 |
| CQ-22 | Kinh tế Hồi 4 chỉ dư 640 Linh Thạch sau lên cấp và rèn ([can-bang.md](can-bang.md), mục 5) | Tăng nguồn thu Hồi 4 trước, giữ nguyên giá | S35 |

---

## 5. Rủi ro lớn

| Rủi ro | Mức | Dấu hiệu | Cách xử lý |
|---|---|---|---|
| Nợ chơi thử: code chạy trước, chưa người chơi nào chạm vào | Cao | Có việc nằm ở "Chờ test" quá một sprint | Dừng làm mới, dọn cho hết. Không sprint nào được mở khi sprint trước còn việc chờ quá nửa |
| Nhịp nội dung chưa được đo; lịch 1 tuần suy từ các sprint hệ thống | Cao | S13–S15 lố giờ | S15-09 xét lại; chuyển sang 2 tuần, giữ thứ tự |
| Nhiều mà nhạt: máy làm nhanh nên dễ thêm mãi | Cao | Người chơi thử không nhớ được 3 nhân vật, 3 loài quái | Mỗi loài, mỗi phép, mỗi nhiệm vụ phải khác cái trước ở một điểm nói được bằng một câu |
| Trợ lý không tự nhìn được game khi chạy không cửa sổ | Trung bình | Lỗi hình chỉ bạn thấy | Công cụ chụp ảnh S13-05, chạy cuối mỗi sprint có việc Art |
| Máy phát triển màn hình xanh khi mở cửa sổ game (26/12/2026) | Trung bình | Lặp lại khi chơi thử lâu | Trước S13: cập nhật trình điều khiển GPU, thử một máy khác; commit trước mỗi buổi chơi |
| Rẽ nhánh Hồi 4, 5 sinh lỗi không ai gặp khi chơi một đường | Trung bình | Lỗi chỉ có ở một nhánh | Bài thử chạy cả hai nhánh từ S34; mỗi cổng có người chơi cả hai |
| Đổi cấu trúc save giữa các Hồi làm hỏng save người chơi Demo | Trung bình | Báo lỗi sau khi cập nhật | Mỗi cổng giữ lại vài save thật; bài thử tải lại tất cả |
| Kiệt sức vì chạy theo tốc độ của máy | Trung bình | Bỏ hai buổi chơi thử liền | Mỗi chặng đệm có ngày nghỉ bắt buộc; nghỉ Tết trọn vẹn |

---

## 6. Phụ lục

### 6.1 Khi bị trễ: thứ tự cắt giảm

Trễ quá 2 tuần ở một cổng thì cắt theo bảng, đừng kéo dài cả kế hoạch. Hàng GĐ3 và GĐ4a lấy từ [thiet-ke.md](thiet-ke.md), mục "Khi bị trễ: thứ tự cắt giảm"; ba hàng sau là đề xuất.

| Giai đoạn | Cắt trước | Cắt sau |
|---|---|---|
| GĐ3 · Demo | Bản macOS; thú vương thứ hai; 2 tranh Hồi Ức | Xuất thân Tăng Nhân và Vô Căn |
| GĐ4a · Hồi 2 | Thương Lộ thành nhiệm vụ lặp; Đấu Giá Hội | Trầm Thành còn một khu và boss phụ |
| GĐ4b · Hồi 3 | Kỳ khảo hạch thành nhiệm vụ thường; đại hội còn 3 đối thủ | Kiếm Trủng còn một khu và một boss phụ |
| GĐ4c · Hồi 4 | Cửu Anh thành bản phóng to; Hồi Ức chơi được thứ hai | Bỏ nhánh: chiêu an chỉ đổi thoại và kết cục |
| GĐ4d · Hồi 5 | Hai boss phụ; khu đạo lộ | Luân Hồi dời sang GĐ5; bốn cổng dùng chung một bộ sân |

Nếu cả game trễ quá 3 tháng thì theo danh sách "Phương án cắt giảm" của thiết kế: 9 đạo lộ còn 6; bỏ nhánh Hồi 4; 4 xuất thân và 3 bộ chiêu; 8 huynh đệ; cuối cùng mới gộp còn 3 Hồi.

**Không cắt:** chỉnh cảm giác đánh, phụ đề và trợ năng, lưu game an toàn, bốn kết cục.

### 6.2 Việc phải chờ người khác

| Việc | Bắt đầu | Cần có trước | Ghi chú |
|---|---|---|---|
| Người chơi thử M1, M2 | 04/01/2027 | 17/01/2027 | 3–5 người, đừng dùng lại người đã chơi |
| Tài khoản Steamworks | S13 | S20 | Phí 100 USD mỗi game ([Steam Direct Fee](https://partner.steamgames.com/doc/gettingstarted/appfee)). Từng bước, mốc tính ngược, thuế: [phat-hanh-demo.md](phat-hanh-demo.md) |
| Nhạc Demo | S13 | S19 | Thư hỏi giá soạn sẵn: [nhac-demo.md](nhac-demo.md), mục 6. Mỗi Hồi sau đặt hàng ở sprint đầu của Hồi |
| Người chơi thử Demo | S20 | Đệm M3 | 8–10 người |
| Duyệt trang Steam | S20 | Đệm M3 | Thường 3–5 ngày làm việc; gửi trước ít nhất 7 ngày. Trang cần ở trạng thái "coming soon" ít nhất 2 tuần trước ngày phát hành game; hỏi lại trong Steamworks xem Demo có bị tính như vậy không. Nếu có, Demo lên itch.io trước, Steam sau khoảng một tuần |
| Steam Next Fest | Đăng ký trước 25/04/2027 | 14/06 – 21/06/2027 | Đợt tháng 2/2027 đã hủy. Đợt tháng 6 cần demo và trang cửa hàng khoảng 10/05. Đợt sau dự kiến tháng 10/2027, chưa có ngày ([đợt tháng 6](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027), [lịch sự kiện](https://partner.steamgames.com/doc/marketing/upcoming_events)) |
| Người đọc lại lời thoại | S16 | Mỗi Hồi | Một người ngoài đọc tốt hơn cả bạn lẫn trợ lý |

Ngày và phí của Steam đọc hôm 31/12/2026; xem lại trước mỗi hạn.

### 6.3 Sau Hồi 5

Ngoài phạm vi file này, viết thành kế hoạch riêng ở S48-08:

- Tháp Thí Luyện nhiều tầng; cân bằng Luân Hồi.
- Bản tiếng Anh, khoảng 110.000 chữ; thành tích Steam; lưu đám mây.
- Hoàn thiện hình và âm, tối ưu, một vòng chơi thử kín 20–30 người.
- Trailer phát hành, trang cửa hàng, ngày phát hành.
