# Nhật ký sprint S14 — Sáu loài Hồi 1

> **Thời gian:** 02/01/2027, làm sớm hơn kế hoạch (22/02 – 28/02/2027) · GĐ3 · bạn 5,75 giờ
> **Mục đích:** theo dõi trạng thái từng việc, số đo, việc bạn cần thử và bàn giao.
> **Kế hoạch:** [sprint-gd3-gd4.md](../sprint-gd3-gd4.md), mục S14. Loài và đòn: [ke-dich-va-boss.md](../dac-ta/ke-dich-va-boss.md), mục 3 và 4. Quyết định: QĐ-061 đến QĐ-063 trong [quyet-dinh.md](../quyet-dinh.md).
> **Demo cuối sprint:** Thí Luyện chạy bằng sáu loài mới, đánh bằng kiếm, đại đao, côn.
> **Cập nhật:** 02/01/2027

![Sáu loài Hồi 1, mỗi loài con thường rồi tới tinh anh](../anh/ke-dich-hoi-1.png)

Thứ tự trong ảnh, trái sang phải: Thủy tặc, tinh anh; lính Chấp Pháp, Chấp Pháp Sứ; Lau Lang, đầu đàn; Độc Thiềm, Lão Độc Thiềm; Thủy Mãng, vảy đen; Thủy quỷ, thổi sáo. Ảnh vẽ bằng bộ xử lý, không mở game: dáng đúng, màu và viền chỉ gần giống.

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S14-01 | Khung mô hình thú | 0,25 | | Chờ test | `actors/beast_model/`: bốn chân và thân rắn. Bàn chân đang chạm đất dời 0 mm ở mọi tốc độ, lúc rẽ, lùi, bị đẩy (`test_beasts`) |
| S14-02 | Lau Lang, Độc Thiềm | 0,5 | | Chờ test | Đòn nào cũng chớp báo đúng mốc; ba bãi nọc thì người chơi trúng độc (`test_act1_enemies`) |
| S14-03 | Thủy Mãng; Thủy quỷ có mô hình và đòn riêng | 0,5 | | Chờ test | Thủy quỷ tách làm con thường và tinh anh thổi sáo (QĐ-063) |
| S14-04 | Tinh anh sáu loài | 0,5 | | Chờ test | Mỗi con một chiêu dạy một cách né mới, đủ thanh Thế, choáng và Đoạt Mệnh được |
| S14-05, S14-06 | Bộ đòn đại đao, côn | 0 | | Xong | Đã làm ở S12B |
| S14-07 | Số liệu sáu loài, bảng rơi, Vạn Thú Lục | 0,5 | | Chờ test | Người chơi máy qua đủ 12 đợt ở ba tay nghề, ba vũ khí, 18 trên 18 lượt ([can-bang.md](../can-bang.md), mục 6.2) |
| S14-08 | Âm loài mới; tiếng vung đại đao, côn | 0,5 | | Chờ test | Đo phổ thấy ba vũ khí khác nhau rõ; bạn nhắm mắt nghe lại |
| S14-09 | Chốt nguồn nhạc, đặt hàng | 1 | | Chưa làm | Việc của bạn: mục 3, phần D |
| S14-10 | Duyệt gom, chơi bản cuối sprint | 2 | | Chưa làm | Việc của bạn: mục 3, phần A, B, E |

Cột "Giờ dự kiến" là giờ của bạn.

## 2. Thứ tự làm

Bạn đã duyệt cả sprint một lượt (02/01): làm hết theo đề xuất, xong thì báo cáo.

1. S14-01: khung mô hình thú và công cụ soát dáng không cần mở cửa sổ.
2. S14-02, S14-03: từng loài trọn vẹn một (mô hình, động tác, scene, số liệu, tiếng).
3. S14-04: chiêu riêng của sáu tinh anh.
4. S14-07, S14-08: số liệu, Vạn Thú Lục, âm; cho máy đánh thử ở ba tay nghề, ba vũ khí.

## 3. Việc bạn cần thử

Khoảng hai tiếng mười lăm phút cho cả mục, chia nhiều buổi được. Bản chơi: `build/s14/windows/Heavenveil.exe`, bản debug nên có console (phím `` ` ``).

**A. Thí Luyện bằng ba vũ khí** (khoảng 45 phút). Màn hình chính → Thí Luyện. Lượt đầu cầm kiếm có sẵn. Muốn đổi vũ khí thì mở console ngay lúc đếm ngược 10 giây và gõ:

| Vũ khí | Gõ trong console |
|---|---|
| Đại đao | `equip weapon_1 wpn_khai_son_dao` rồi `attr luc_dao 16` |
| Côn | `equip weapon_1 wpn_thien_truong`, `attr luc_dao 12`, rồi `attr tin_niem 10` |

| Để ý | Đúng thì thấy |
|---|---|
| Từng loài lúc mới gặp (đợt 2, 4, 5, 7) | Nhìn bóng là biết con gì, không cần nhìn màu. Chân sói, cóc không trượt trên đất |
| Lúc nó sắp đánh | Có chớp, có tiếng, kịp né. Đòn nào không kịp hiểu vì sao trúng thì ghi lại tên |
| Tinh anh (đợt 6, 8, 9, 11, 12) | Từ xa đã biết là con khác thường. Hai nhát liền thì phải né hai lần; vòng đỏ trên đất thì phải chạy ra |
| Thủy quỷ cào trúng bạn | Nó ánh lên một màu, thanh máu nhích lại |
| Đợt 12 | Mười hai con cùng lúc: vui hay loạn? |

**B. Khung hình** (5 phút). Ở đợt 12 bấm F10, chép cho mình FPS trung bình và 1% khung chậm nhất. Mức cần: GTX 1650 mức Chuẩn 60 FPS; GPU tích hợp mức Thấp trung bình từ 45, 1% chậm nhất từ 30 (QĐ-024).

**C. Nghe** (5 phút). Nhắm mắt, nhờ ai đó vung ba vũ khí, hoặc tự vung rồi nghe: kiếm gọn và cao, côn hai tiếng vù sát nhau, đại đao trầm và kéo dài. Ghi lại tiếng nào nghe giả.

**D. Nhạc** (khoảng 1 giờ, CQ-21 đã tới hạn). Đề xuất giữ như [nhac-demo.md](../nhac-demo.md), mục 5: nghe hai gói theo bảng ở mục 4.3; hợp ít nhất ba trong năm chỗ thì mua gói 17 USD; gửi thư hỏi giá cho ba người ở mục 6; quyết thuê viết hay không sau cổng M3. Nếu muốn thuê ngay thì phải chốt người sớm để kịp S19.

**E. Duyệt** (khoảng 20 phút): QĐ-061 đến QĐ-063, và các dòng "(S14)" ở [quyet-dinh.md](../quyet-dinh.md), mục 4. Bốn dòng đáng xem nhất: Lau Lang chạy nhanh hơn người chơi; ma thú hồi 6% máu mỗi lần đánh trúng; tên năm tinh anh mới; bảng mười hai đợt.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 02/01/2027 | | S14-01 đến S14-04, S14-07, S14-08 | Chỉ chạy `--headless`. Không tải, không cài gì |
| | | | |

## 5. Số đo và kiểm tra

- **Bài thử:** 64 bài, 3.991 mục, 0 hỏng, chạy lại đủ sau khi sửa theo rà soát. Không chạy `test_shake_pixels` (phải mở cửa sổ). `test_waves`, `test_duel`, `test_duel_headsman` chỉ để đo nên không tính vào số này.
- **`check-project`:** 374 script, 603 scene và resource, 0 lỗi, 0 cảnh báo.
- **Importer:** 308 file khớp CSV, 0 lỗi, 9 cảnh báo cũ (cảnh giới sau Liên Tú chưa có dữ liệu). Bảng tính dựng lại đủ 32 tab.
- **Chân thú** (S14-01): bàn chân sói, cóc đang chạm đất dời 0 mm từ 0,3 m/giây tới gấp rưỡi tốc độ chạy, cả lúc rẽ, đi ngang, lùi, bị đẩy. Thân trăn lệch ngang 9–13% quãng trườn.
- **Báo đòn** (S14-02 đến S14-04): mọi đòn của sáu loài và sáu tinh anh chớp trước khi trúng ít nhất 15 khung, giơ tay ít nhất 24 khung (0,4 giây); trúng đúng khung trong bảng số.
- **Thí Luyện** (S14-07): người chơi máy qua đủ 12 đợt trong cả 18 lượt (ba tay nghề × ba vũ khí × hai hạt ngẫu nhiên), mỗi lượt đánh 2,6–5,0 phút. Cả sáu lượt của mỗi tay nghề chết 7, 4 và 2 lần. Côn chậm nhất và chết nhiều nhất, nhưng chưa đủ lượt để kết luận. Bảng đủ ở [can-bang.md](../can-bang.md), mục 6.2.
- **Tiếng vung** (S14-08): trọng tâm phổ kiếm 5,0 kHz, côn 2,0, đại đao 1,5; dài 0,13, 0,24, 0,30 giây. Bảng ở [am-thanh.md](../am-thanh.md), mục 13.
- **12 quái cùng lúc** (không dựng hình, bản debug, trên máy bạn): 12 Thủy tặc tốn 6,6 ms mỗi khung, sáu loài mỗi loài một cặp 7,0 ms, sáu tinh anh 7,3 ms; sân trống 1,1 ms. Khung 60 FPS có 16,6 ms. Loài mới ít lưới hơn Thủy tặc (26–45 so với 50), nên phần vẽ không nặng thêm. **FPS thật chưa đo**, phải bạn bật F10.
- **Vạn Thú Lục:** 15 trang, mở đủ ba mốc, không trang nào tràn khung ở 1600×1080 và 1920×1080.
- **Rà soát độc lập:** agent `code-reviewer` đọc toàn bộ code của sprint. Không có lỗi nặng (P0); ba lỗi vừa (P1) và vài lỗi nhẹ, đã sửa hết; năm lỗi trong code có ca thử riêng (mục 6).
- **Bản xuất:** `build/s14/windows/Heavenveil.exe`, 112 MB, bản debug, không commit. Chạy `--headless` tới màn hình chính không lỗi; `test_act1_enemies`, `test_beasts`, `test_thi_luyen` chạy ngay trên dữ liệu đã đóng gói: 239 mục đều đạt. Chưa ai mở nó bằng cửa sổ.

## 6. Lỗi

Tự tìm ra và đã sửa:

| Lỗi | Cách sửa |
|---|---|
| **Vòng đỏ báo lệch chỗ đánh:** tinh anh đang chạy mà ra Tiếng Sáo Gọi Hồn thì trượt theo đà gần 0,4 m, đứng ngoài vòng vẫn trúng | Đứng hẳn lại lúc bắt đầu giơ tay |
| Thủy quỷ vẫn hồi máu khi đòn bị Nghịch Triều Kiếm đỡ | `DamageInfo.parried`; bị đỡ thì không hồi |
| Áp sát Chấp Pháp Sứ thì trúng cả ba mũi tên, mất gấp ba máu | Cả loạt dùng chung danh sách kẻ đã trúng |
| Né được cú vồ thì sói, thủy quỷ lao xuyên qua người | Dừng khi còn cách 1,1 m (`lunge_stop`) |
| Vòng báo cạnh nước sâu dựng lên cao 1 m, vì dò trúng khối chặn đường vô hình | Hỏi bản đồ đường đi trước khi coi là mặt đất |
| Sói vồ từ đúng mép tầm 5,5 m thì hụt | Quãng lao 3,6 lên 3,9 m |
| Cổ trăn rời khỏi thân khi mổ; sói trượt chân 8 mm ở tốc độ vừa; tinh anh Thủy quỷ không to lên | Sửa trong `SerpentModel`, `BeastModel`, `GhoulModel` |
| `test_waves` từ S9 cho người chơi máy mang quá tải nên không né được, báo không qua nổi đợt 12 | Giữ tải trọng ở mức né thường |
| `test_gear_layout` chỉ đo bốn trang Vạn Thú Lục, các trang khác còn là "???" | Mở đủ mọi trang rồi mới đo |

Chưa làm, đã biết:

- Tinh anh của S14 chưa đặt vào sáu khu Hồi 1; là việc của S16.
- Chiến Hồn vẫn là Ngục Tốt đứng thay (S18). Ngục Tốt, Đao Phủ vẫn dùng tiếng vung cũ.
- Đạn của ma thú chưa nối vào phần hồi máu; hiện chưa ma thú nào bắn đạn.
- Mọi âm của S14 là tổng hợp, chưa có bản thu thật.

## 7. Checklist cuối sprint

- [x] 6 loài và 6 tinh anh đều có báo đòn, đều có trang Vạn Thú Lục: `test_act1_enemies`, `test_crafting_menus`.
- [ ] 12 quái cùng lúc vẫn giữ mức khung hình của QĐ-024: phần bộ xử lý đạt, FPS thật chờ bạn đo (mục 3, phần B).

## 8. Review S14 (bản nháp)

- **Đã xong:** phần code, số liệu và âm của cả sprint; mọi việc code đều "Chờ test". Còn S14-09 (nhạc) và S14-10 (chơi, duyệt) là việc của bạn.
- **Khác với kế hoạch:** làm trước cổng M1, M2 theo ý bạn. Nếu M1 cho thấy phải đổi nhịp đánh thì số đòn của sáu loài phải chỉnh theo; mô hình, âm và khung thì không.
- **Điều học được:** khóa bàn chân vào đất rồi tính ngược góc khớp thì một mô hình chạy được ở mọi tốc độ, kể cả lúc bị hàn băng. Vẽ dáng ra ảnh bằng bộ xử lý cho phép soát hình mà không phải mở cửa sổ game. Một bài đo có thể sai lâu mà không ai biết: số lạ thì nghi bài đo trước.
- **Rủi ro còn lại:** chưa ai thấy bốn loài mới trong cửa sổ game thật, chưa ai nghe âm mới. Số liệu mới chỉ có máy đánh thử.
- **Tiếp theo:** bạn chơi thử S12C, S13, S14, mời người ngoài chơi cho M1, M2, rồi mới mở S15, vì S15-03 sửa Mở đầu theo kết quả M2.

## 9. Bàn giao

- Ngày 02/01/2027: S14-01 đến S14-04, S14-07, S14-08 xong, đều "Chờ test". Đã commit vào `main`. Bối cảnh cho phiên sau: [context.md](../context.md).
- Việc kế tiếp của bạn: mục 3 ở trên, cùng mục 3 của nhật ký [S13](sprint-S13.md), [S12C](sprint-S12C.md) nếu chưa thử.
- Phiên sau của trợ lý: sửa theo lời bạn sau khi chơi; viết lại hướng dẫn và đóng gói bản chơi thử cho M1, M2 ([playtest.md](../playtest.md)). S15 mở sau khi có kết quả M2.
