# Bảng cân bằng

> **Mục đích:** khung bảng cân bằng của S1-11, viết bằng markdown thay cho Google Sheets ([quyet-dinh.md](quyet-dinh.md), QĐ-018): thuộc tính và chỉ số dẫn xuất, giá lên cấp C(L), Linh Thạch theo Hồi. Từ S5 thêm nhịp chiêu và thời lượng trận của boss mẫu Hà Bá, từ S6 thêm Thí Luyện và cách chỉnh số theo lời người chơi thử.
> **Dùng khi:** tra nhanh một con số lúc chơi thử hoặc chỉnh cân bằng; viết test cho công thức (S7); tra kết quả mong đợi của bảng tính.
> **Nguồn:** công thức và số gốc ở [du-lieu.md](du-lieu.md), mục 5 và 7; tên thuộc tính ở [thuat-ngu.md](thuat-ngu.md), mục 3; thuộc tính khởi đầu của xuất thân ở [thiet-ke.md](thiet-ke.md), mục "Xây dựng nhân vật kiểu Elden Ring".
> **Cập nhật:** 02/01/2027

File này không đặt số mới: bảng ở mục 1–3 tính ra từ công thức của [du-lieu.md](du-lieu.md), bảng ở mục 4 và 6 tính và đo từ dữ liệu của game. Đổi công thức hoặc số gốc thì sửa ở nguồn trước, rồi tính lại bảng ở đây. Số ghi "v0" là bản đề xuất, sẽ chỉnh qua playtest.

## 1. Thuộc tính

### 1.1 Tám thuộc tính

| Thuộc tính | Trong code | Tác dụng chính | Mốc giảm hiệu quả |
|---|---|---|---|
| Căn Cốt | `can_cot` | Khí Huyết; kháng độc, bỏng | 25 và 45 |
| Thần Thức | `than_thuc` | Linh Lực | 20 và 40 |
| Nại Lực | `nai_luc` | Thể Lực, Tải trọng | 20 và 40 |
| Lực Đạo | `luc_dao` | Đại đao, côn, thương | 20 và 40 |
| Thân Pháp | `than_phap` | Kiếm, song đoản; niệm phép nhanh | 20 và 40 |
| Ngộ Tính | `ngo_tinh` | Đạo Thuật, Dị Thuật; kháng phép | 20 và 40 |
| Tín Niệm | `tin_niem` | Phật Ấn, Long Ngôn; kháng ma khí | 20 và 40 |
| Cơ Duyên | `co_duyen` | Rơi đồ; chảy máu, độc; Ma Công, Long Ngôn | 20 và 40 |

- Các dòng xếp theo thứ tự chuẩn, dùng cho cột bảng tính, UI và file lưu.
- Mốc giảm hiệu quả là key `can_cot_soft_caps` và `attr_soft_caps` của `BalanceConfig` ([du-lieu.md](du-lieu.md), mục 7).
- Trần thuộc tính theo cảnh giới (30, 40, 50, 70, 99): bảng cảnh giới Tinh Đồ trong [thiet-ke.md](thiet-ke.md), mục "Xây dựng nhân vật kiểu Elden Ring".

### 1.2 Chỉ số dẫn xuất (v0)

Công thức và hệ số: [du-lieu.md](du-lieu.md), mục 5.3. Qua mỗi mốc, một điểm cộng thêm cho ít chỉ số hơn.

| Điểm thuộc tính | 10 | 15 | 20 | 25 | 30 | 40 | 45 | 50 | 60 | 70 | 99 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Khí Huyết (theo Căn Cốt) | 450 | 600 | 750 | 900 | 1.000 | 1.200 | 1.300 | 1.325 | 1.375 | 1.425 | 1.570 |
| Linh Lực (theo Thần Thức) | 150 | 175 | 200 | 215 | 230 | 260 | 265 | 270 | 280 | 290 | 319 |
| Thể Lực (theo Nại Lực) | 100 | 115 | 130 | 137,5 | 145 | 160 | 162,5 | 165 | 170 | 175 | 189,5 |
| Tải trọng tối đa (theo Nại Lực) | 50 | 60 | 70 | 76 | 82 | 94 | 96 | 98 | 102 | 106 | 117,6 |

Các chỉ số giữ số lẻ, chỉ làm tròn khi hiện lên màn hình (QĐ-041).

Chỉ số phụ (tốc độ niệm phép theo Thân Pháp, tỉ lệ rơi đồ theo Cơ Duyên): [du-lieu.md](du-lieu.md), mục 5.3.

### 1.3 Xuất thân

Cấp = tổng 8 thuộc tính − 79 ([du-lieu.md](du-lieu.md), mục 5.1). Cấp tính theo cách này khớp với cột "Cấp" của bảng xuất thân trong thiết kế ở cả 6 xuất thân.

| Xuất thân | Căn Cốt | Thần Thức | Nại Lực | Lực Đạo | Thân Pháp | Ngộ Tính | Tín Niệm | Cơ Duyên | Tổng | Cấp | Khí Huyết | Linh Lực | Thể Lực | Tải trọng |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Kiếm Khách | 12 | 10 | 12 | 11 | 16 | 9 | 8 | 9 | 87 | 8 | 510 | 150 | 106 | 54 |
| Võ Phu | 15 | 8 | 13 | 16 | 11 | 7 | 8 | 10 | 88 | 9 | 600 | 140 | 109 | 56 |
| Đạo Sĩ | 9 | 15 | 9 | 8 | 11 | 16 | 7 | 10 | 85 | 6 | 420 | 175 | 97 | 48 |
| Tăng Nhân | 13 | 13 | 11 | 12 | 9 | 7 | 15 | 6 | 86 | 7 | 540 | 165 | 103 | 52 |
| Thợ Săn Yêu | 10 | 10 | 10 | 9 | 13 | 9 | 8 | 15 | 84 | 5 | 450 | 150 | 100 | 50 |
| Vô Căn | 10 | 10 | 10 | 10 | 10 | 10 | 10 | 10 | 80 | 1 | 450 | 150 | 100 | 50 |

## 2. Giá lên cấp

**C(L) = 2L² + 30L + 270** Linh Thạch là giá để lên từ cấp L lên cấp L + 1 ([du-lieu.md](du-lieu.md), mục 5.2).

- Cột "Tổng" là C(1) + … + C(L): số Linh Thạch để đi từ cấp 1 lên cấp L + 1.
- Từ cấp a lên cấp b cần Tổng(b − 1) − Tổng(a − 1).

**Kiểm tra (chỉ tiêu của S1-11):** C(1) = 302, C(30) = 2.970, C(60) = 9.270. Ba số này khớp với [du-lieu.md](du-lieu.md), mục 5.2 và với thiết kế.

| L | C(L) | Tổng | L | C(L) | Tổng | L | C(L) | Tổng |
|---|---|---|---|---|---|---|---|---|
| 1 | 302 | 302 | 26 | 2.402 | 29.952 | 51 | 7.002 | 144.602 |
| 2 | 338 | 640 | 27 | 2.538 | 32.490 | 52 | 7.238 | 151.840 |
| 3 | 378 | 1.018 | 28 | 2.678 | 35.168 | 53 | 7.478 | 159.318 |
| 4 | 422 | 1.440 | 29 | 2.822 | 37.990 | 54 | 7.722 | 167.040 |
| 5 | 470 | 1.910 | 30 | 2.970 | 40.960 | 55 | 7.970 | 175.010 |
| 6 | 522 | 2.432 | 31 | 3.122 | 44.082 | 56 | 8.222 | 183.232 |
| 7 | 578 | 3.010 | 32 | 3.278 | 47.360 | 57 | 8.478 | 191.710 |
| 8 | 638 | 3.648 | 33 | 3.438 | 50.798 | 58 | 8.738 | 200.448 |
| 9 | 702 | 4.350 | 34 | 3.602 | 54.400 | 59 | 9.002 | 209.450 |
| 10 | 770 | 5.120 | 35 | 3.770 | 58.170 | 60 | 9.270 | 218.720 |
| 11 | 842 | 5.962 | 36 | 3.942 | 62.112 | 61 | 9.542 | 228.262 |
| 12 | 918 | 6.880 | 37 | 4.118 | 66.230 | 62 | 9.818 | 238.080 |
| 13 | 998 | 7.878 | 38 | 4.298 | 70.528 | 63 | 10.098 | 248.178 |
| 14 | 1.082 | 8.960 | 39 | 4.482 | 75.010 | 64 | 10.382 | 258.560 |
| 15 | 1.170 | 10.130 | 40 | 4.670 | 79.680 | 65 | 10.670 | 269.230 |
| 16 | 1.262 | 11.392 | 41 | 4.862 | 84.542 | 66 | 10.962 | 280.192 |
| 17 | 1.358 | 12.750 | 42 | 5.058 | 89.600 | 67 | 11.258 | 291.450 |
| 18 | 1.458 | 14.208 | 43 | 5.258 | 94.858 | 68 | 11.558 | 303.008 |
| 19 | 1.562 | 15.770 | 44 | 5.462 | 100.320 | 69 | 11.862 | 314.870 |
| 20 | 1.670 | 17.440 | 45 | 5.670 | 105.990 | 70 | 12.170 | 327.040 |
| 21 | 1.782 | 19.222 | 46 | 5.882 | 111.872 | 71 | 12.482 | 339.522 |
| 22 | 1.898 | 21.120 | 47 | 6.098 | 117.970 | 72 | 12.798 | 352.320 |
| 23 | 2.018 | 23.138 | 48 | 6.318 | 124.288 | 73 | 13.118 | 365.438 |
| 24 | 2.142 | 25.280 | 49 | 6.542 | 130.830 | 74 | 13.442 | 378.880 |
| 25 | 2.270 | 27.550 | 50 | 6.770 | 137.600 | 75 | 13.770 | 392.650 |

Tổng theo khoảng cấp cuối mỗi Hồi; cả năm số khớp [du-lieu.md](du-lieu.md), mục 5.2:

| Khoảng cấp (cuối Hồi theo thiết kế) | Cách tính | Tổng Linh Thạch |
|---|---|---|
| 8 → 20 (hết Hồi 1) | Tổng(19) − Tổng(7) | 12.760 |
| 20 → 32 (hết Hồi 2) | Tổng(31) − Tổng(19) | 28.312 |
| 32 → 44 (hết Hồi 3) | Tổng(43) − Tổng(31) | 50.776 |
| 44 → 54 (hết Hồi 4) | Tổng(53) − Tổng(43) | 64.460 |
| 54 → 62 (hết Hồi 5) | Tổng(61) − Tổng(53) | 68.944 |

## 3. Linh Thạch theo Hồi

Linh Thạch rơi = mức của Hồi × hệ số vai × modifier `linh_thach_drop_mult` ([du-lieu.md](du-lieu.md), mục 5.9). Mức của Hồi là key `linh_thach_by_act`, hệ số vai là key `role_mult` ([du-lieu.md](du-lieu.md), mục 7). Bảng dưới tính với modifier ×1; cột "Thường" chính là mức của Hồi.

| Hồi | Thường ×1 | Tinh anh ×5 | Thú vương ×15 | Boss chính ×40 |
|---|---|---|---|---|
| Mở đầu (Hồi 0, mức v0) | 40 | 200 | 600 | 1.600 |
| Hồi 1 | 40 | 200 | 600 | 1.600 |
| Hồi 2 | 90 | 450 | 1.350 | 3.600 |
| Hồi 3 | 170 | 850 | 2.550 | 6.800 |
| Hồi 4 | 210 | 1.050 | 3.150 | 8.400 |
| Hồi 5 | 230 | 1.150 | 3.450 | 9.200 |

**Kiểm tra kinh tế Hồi 1** (ước tính ở [du-lieu.md](du-lieu.md), mục 5.9):

- Thu khoảng 20.000 Linh Thạch: 16.000 từ quái và boss (250 quái thường, khoảng 8 tinh anh, 2 thú vương, 2 boss), thêm 25% từ rương và nhiệm vụ.
- Lên cấp 8 → 20 tốn 12.760, khoảng 64% số thu. Phần còn lại để cường hóa, thăng phẩm, mua đồ và luyện đan.

## 4. Hà Bá (S5-10)

Số gốc nằm ở `data/enemies/boss_ha_ba.tres` và `data/attacks/atk_ha_ba_*.tres`; luật chọn chiêu và cách né ở [ke-dich-va-boss.md](dac-ta/ke-dich-va-boss.md), mục 5 và 6. Người chơi là Kiếm Khách cấp 8: Khí Huyết 510, phòng ngự 34; một lượt hồ lô hồi 178 và uống mất 0,9 giây.

### 4.1 Nhịp chiêu

Thời gian tính bằng giây. "Đánh liên tục" là từ khung hiệu lực đầu tới khung hiệu lực cuối, luật cho tối đa 4 giây. "Hở ít nhất" là phần hồi của chiêu cộng khoảng thở ngắn nhất: 1,2 giây ở phase 1, 0,8 giây ở phase 2.

| Chiêu | Phase | Báo đòn | Đánh liên tục | Hở ít nhất, phase 1 | Hở ít nhất, phase 2 | Sát thương | Trúng mấy nhát thì gục |
|---|---|---|---|---|---|---|---|
| Quật đuôi | 1, 2 | 0,7 | 0,25 | 2,0 | 1,6 | 132 | 4 |
| Vồ cắn | 1, 2 | 0,6 | 0,2 | 2,2 | 1,8 | 163 | 4 |
| Phun tia nước | 1, 2 | 0,9 | 1,2 | 2,2 | 1,8 | 28 mỗi nhát, đứng yên trúng 2, đứng sát trúng tối đa 6 | 19 |
| Lặn rồi trồi | 1, 2 | 2,2 | 0,3 | 2,7 | 2,3 | 194 | 3 |
| Sóng | 2 | 1,0 | 3,0 | | 2,0 | 101 | 6 |
| Combo quật rồi vồ | 2 | 0,6 rồi 0,5 | 0,95 | | 2,0 | 132 rồi 163 | 4, hoặc 2 lượt trúng cả hai |
| Xoáy nước | 2 | 3,0 | 0,3 | | 2,6 | 226 | 3 |

- Sau chiêu nào cũng đủ chỗ cho một lượt hồ lô, kể cả ở phase 2.
- Đo trong trận thật, mỗi phase 45 giây: khoảng thở 1,20–1,93 giây ở phase 1 và 0,80–1,48 giây ở phase 2; đánh liên tục lâu nhất 1,4 giây và 3,2 giây; không chiêu nào ra quá hai lần liền (`test_boss_flow`).
- Người chơi áp sát suốt phase 1: khoảng thở vẫn 1,25–1,92 giây. Lúc vồ cắn còn đòi cách ít nhất 3 m thì boss đứng không 3,0 giây mỗi lượt, có lúc 4,3 giây.
- Thế của Hà Bá là 300, mỗi lần choáng xong tăng 15%: 300, 345, 397. Một nhát Đoạt Mệnh gây 454.

### 4.2 Thời lượng trận

Mục tiêu 2,5–4 phút ở mức Tu Sĩ. Đo ngày 26/12/2026 bằng người chơi máy của bài `test_duel`, mỗi hàng 6 trận với số ngẫu nhiên khác nhau, có dùng Nhất Thiểm và Hỏa Phù. Máy không gục hẳn: sắp gục mà hết hồ lô thì tính một lần gục, hồi đầy rồi đánh tiếp.

| Tay nghề của máy | Đọc đúng chiêu | Đánh mỗi lượt hở | Hạ boss trong | Ngắn nhất – dài nhất | Số lần gục | Số lượt hồ lô |
|---|---|---|---|---|---|---|
| 0,4: mới chơi | 59% | 1–2 nhát | **3,0 phút** | 167–191 giây | 2–4 | 8–13 |
| 0,6: vừa | 71% | 2–3 nhát | **2,0 phút** | 107–136 giây | 1–3 | 3–9 |
| 0,9: giỏi | 89% | 4 nhát | **1,3 phút** | 69–99 giây | 0–1 | 0–4 |

Đo lại ngày 01/01/2027, sau khi thêm Linh Lực (S12A) và bộ đòn mới (S12B), mỗi hàng 3 trận: 2,8 phút, 2,0 phút và 1,1 phút; gục 3–4, 2–3 và 0–1 lần. Gần như cũ, riêng người giỏi nhanh hơn một chút. Từ S12B lượt hở tính bằng thời gian thay cho số nhát.

Đo lại ngày 02/01/2027, sau khi có hiệu ứng trạng thái (S13), mỗi hàng 3 trận: 2,5 phút, 2,1 phút và 1,3 phút; gục 3, 1–2 và 0–1 lần. Kiếm khởi đầu không mang hệ nên trận này không đổi, chênh lệch là do số ngẫu nhiên.

Vồ cắn và lặn lấy nhiều máu nhất: ở hai hàng đầu, vồ cắn chiếm 29–38% số máu mất, lặn 25–28%.

Chạy lại một trận: `<godot> --headless --path . --fixed-fps 60 --script tests/scenarios/run_scenario.gd -- test_duel 0.6 2.5 5`. Ba số cuối là tay nghề, số nhát trung bình mỗi lượt hở, số ngẫu nhiên.

**Ba kiểu né** (S9, 27/12/2026; tay nghề 0,6, mỗi kiểu 3 trận): cả ba đều hạ được Hà Bá. Mỗi trận lệch nhau nhiều hơn mỗi kiểu, nên số này chưa nói được kiểu nào khó hơn; máy canh giờ theo né thường và không dùng tới quãng né dài.

| Kiểu né | Hạ boss trong | Trúng mấy nhát | Số lần gục |
|---|---|---|---|
| Nhanh | 117–125 giây | 26–27 | 1–3 |
| Thường | 121–141 giây | 21–23 | 2 |
| Nặng | 98–153 giây | 19–27 | 1–2 |

### 4.3 Đề xuất

- Giữ Khí Huyết 5.000 tới khi có người chơi thật: máy không ngập ngừng, không học chiêu dần, nên chỉ cho biết cỡ của con số.
- Chơi thử ở S6 mà thấy ngắn thì nâng Khí Huyết lên 6.500. Tính theo tỉ lệ thì ba hàng trên thành khoảng 3,9, 2,6 và 1,7 phút.

### 4.4 So các chiêu (S12B, 01/01/2027)

Người chơi máy tay nghề 0,6, mỗi lượt hở đánh lâu bằng 2,5 nhát kiếm, chỉ dùng đúng một chiêu và cứ đủ Linh Lực là ra. Đồ và chỉ số khởi đầu của xuất thân. Mỗi chiêu 2–3 trận, mỗi trận lệch nhau tới một phần tư, nên chỉ đọc được chênh lệch lớn. Đơn vị là giây, càng nhỏ càng mạnh.

| Kiếm Khách | | Võ Phu | | Tăng Nhân | | Đạo Sĩ | |
|---|---|---|---|---|---|---|---|
| Chỉ đánh thường | 123 | Chỉ đánh thường | 134 | Chỉ đánh thường | 130 | Chỉ đánh thường | 205 |
| Nhất Thiểm | 95 | Bá Đao Trảm | 86 | Lạc Nham Côn | 108 | Ngự Kiếm Thuật | 94 |
| Lưu Vân Kiếm Ý | 103 | Liệt Địa Trảm | 103 | Kim Cang Quyền | 130 | Phục Địa Phù | 134 |
| Nghịch Triều Kiếm | 113 | Quyển Lãng Đao | 152 | Bát Phương Côn | 192 | Chưởng Tâm Lôi | 158 |
| Xuất Phong | 137 | | | | | Hỏa Phù | 177 |
| Huyết Ảnh | 139 | | | | | | |

- Ba bộ đòn ngang nhau khi chỉ đánh thường: 123, 134, 130 giây.
- Trong mỗi loại vũ khí và trong các phép, chiêu nhanh nhất không nhanh gấp đôi chiêu khác, trừ **Bát Phương Côn**: 192 giây, chậm hơn cả đánh thường. Chiêu này để gạt tên và đẩy đám đông; đánh một con boss thì năm nhát 0,35 quá nhẹ so với gần hai giây múa.
- Kim Cang Quyền, Quyển Lãng Đao, Xuất Phong, Huyết Ảnh cũng không lợi khi đánh một mục tiêu. Ba chiêu đầu làm ra cho đám đông; máy đo không thấy được phần đó.
- Đề xuất, chờ bạn chơi thử: Bát Phương Côn từ 0,35 lên 0,5 mỗi nhát.
- **Sau khi có hiệu ứng trạng thái** (S13, đo 02/01/2027, mỗi chiêu 3 trận): Huyết Ảnh còn 109 giây nhờ chảy máu, từ chỗ kém đánh thường thành ngang Lưu Vân Kiếm Ý. Bốn chiêu kia đổi ít hơn mức lệch giữa các trận: Kim Cang Quyền 134, Hỏa Phù 182, Chưởng Tâm Lôi 143, Phục Địa Phù 159. Chưa chiêu nào hơn Nhất Thiểm.
- Đo lại một chiêu: thêm ID chiêu và xuất thân vào cuối lệnh, `-- test_duel 0.6 2.5 1 0.5 spl_ngu_kiem_thuat org_dao_si`. Chỉ đánh thường thì ghi `khong`.

### 4.5 Đao Phủ Thiên Lao (S12C, 02/01/2027)

Mục tiêu đã duyệt: người mới thua trong 60–90 giây, người giỏi vẫn thắng được. Số gốc ở `data/csv/enemies.csv` và `attacks.csv`; cách né ở [mo-dau.md](dac-ta/mo-dau.md), mục 4.

Khí Huyết 4.000, phòng ngự 60, Thế 300 giữ đúng số đã duyệt. Công 200 thì người mới gục sau 20–50 giây, nên hạ xuống **160**, bớt hệ số ba chiêu nặng *(đề xuất)*: Bổ Đầu 1,4 → 1,15, Xoay Đao 1,5 → 1,3, Nhảy Chém 1,3 → 1,1.

Đo bằng `test_duel_headsman`, đồ và chỉ số lúc mới vào game, ba trận mỗi ô. "Gục" là lần gục đầu tiên: lúc đó trận thật đã kết thúc.

| Xuất thân | Tay nghề 0,4 (mới chơi): gục sau | Đao Phủ còn | Tay nghề 0,9 (giỏi) |
|---|---|---|---|
| Kiếm Khách | 57–89 giây | 49–65% | Không gục, hạ trong 36–54 giây |
| Võ Phu | 66–81 giây | 23–54% | Không gục, hạ trong 29–53 giây |
| Tăng Nhân | 58–83 giây | 54–68% | Không gục, hạ trong 29–49 giây |
| Đạo Sĩ | 21–45 giây | 81–93% | Thắng một trận; hai trận gục ở 84 và 92 giây, Đao Phủ còn 21–31% |
| Vô Căn | 37–73 giây | 78–94% | Thắng một trận mất 313 giây; hai trận gục ở 63 và 65 giây |

- Máy chỉ chém, không dùng phép. Đạo Sĩ thật đứng xa ném Hỏa Phù sẽ sống lâu hơn số này.
- Vô Căn là xuất thân khó nhất, cấp 1, thắng được trận này là chuyện hiếm: giữ vậy.
- Người chơi thật thắng quá dễ thì nâng Khí Huyết trước, đừng nâng công: công cao làm người mới gục trước khi kịp thấy đủ bốn chiêu.

## 5. Bảng tính (S7-08)

- File [bang-can-bang.xlsx](bang-can-bang.xlsx); cách sửa số rồi đưa vào game: [du-lieu.md](du-lieu.md), mục 1. Các tab phụ: mục 8 của file đó.
- Các bảng ở mục 1–3 là kết quả mong đợi với bộ số hiện tại. `test_stats` giữ các số đó bằng bộ số ghi riêng trong bài, nên đổi `balance.csv` không làm bài hỏng.
- Đổi số trong `data/csv/` thì tính lại các bảng ở đây; tab `duong_cong`, `cong_vu_khi` cho kết quả mới.

**Tab `kiem_tra_kinh_te` cho thấy (26/12/2026).** Giả định Hồi 2 đến 5 có số quái như Hồi 1, và mỗi Hồi nâng một vũ khí lên hết phẩm của Hồi đó:

| Hồi | Thu | Lên cấp | Lên cấp chiếm | Cường hóa và thăng phẩm một vũ khí | Còn lại |
|---|---|---|---|---|---|
| 1 | 20.000 | 12.760 | 64% | 4.500 | 2.740 |
| 2 | 45.000 | 28.312 | 63% | 8.900 | 7.788 |
| 3 | 85.000 | 50.776 | 60% | 18.100 | 16.124 |
| 4 | 105.000 | 64.460 | 61% | 39.900 | **640** |
| 5 | 115.000 | 68.944 | 60% | 31.600 | 14.456 |

- Lên cấp chiếm 60–64% ở cả năm Hồi, đúng ý thiết kế.
- Hồi 4 gần như hết tiền: thăng Thiên phẩm 20.000 trùng lúc cường hóa tới +12 tốn 19.900. Chưa cần sửa, xem lại khi làm bảng chi phí ở S10.

## 6. Thí Luyện (S6-04)

Đấu trường 10 phút của cổng M1, cảnh `test_thi_luyen`. Bảng đợt ở `data/waves/thi_luyen.tres`; sửa trong Inspector là có hiệu lực.

### 6.1 Bảng đợt

Viết lại ở S14 để đủ sáu loài và sáu tinh anh của Hồi 1 (đề xuất). Hết đợt 12 thì quay lại đợt 7. Có 10 giây trước đợt đầu, 6 giây nghỉ giữa hai đợt. *Nghiêng* là tinh anh.

| Đợt | Quái | Số con | Đợt này dạy gì |
|---|---|---|---|
| 1 | Thủy tặc | 1 | Đánh một con |
| 2 | 2 Lau Lang | 2 | Con nhanh, lao vào từ xa |
| 3 | Thủy tặc, lính Chấp Pháp | 2 | Có tên bay |
| 4 | Độc Thiềm, Thủy tặc | 2 | Thanh độc |
| 5 | Thủy Mãng, Thủy tặc | 2 | Con lì, quét cả hai bên hông |
| 6 | *Thủy tặc tinh anh*, Thủy tặc | 2 | Thanh Thế |
| 7 | 2 Thủy quỷ, lính Chấp Pháp | 3 | Con tự hồi máu |
| 8 | *Lau Lang đầu đàn*, 2 Lau Lang | 3 | Chiêu hai nhát |
| 9 | *Lão Độc Thiềm*, *Chấp Pháp Sứ* | 2 | Hai tinh anh đánh xa cùng lúc |
| 10 | Thủy tặc, Lau Lang, Độc Thiềm, Thủy Mãng, Thủy quỷ, 2 lính Chấp Pháp | 7 | Chọn con nào hạ trước |
| 11 | *Thủy Mãng vảy đen*, *Thủy quỷ thổi sáo*, Lau Lang | 3 | Hàn băng, vòng đỏ 4 m |
| 12 | Mỗi loài một cặp | 12 | Đông nhất, bằng giới hạn hiệu năng của một khu |

### 6.2 Đo bằng người chơi máy

Ngày 02/01/2027, bài `test_waves`: ba tay nghề × ba vũ khí (kiếm, đại đao, côn) × hai hạt ngẫu nhiên, cả thảy 18 lượt. **Lượt nào cũng qua đủ 12 đợt.** Mỗi ô là trung bình của sáu lượt: số giây đánh, số nhát trúng, và cả sáu lượt chết mấy lần.

| Đợt | Mới chơi (0,4) | Vừa (0,6) | Giỏi (0,9) |
|---|---|---|---|
| 1–7 | 6–14 giây, 1–3 nhát | 5–14 giây, 1–5 nhát | 4–14 giây, 1–3 nhát |
| 8 | 16 giây, 7 nhát, chết 1 | 10 giây, 3 nhát | 8 giây, 2 nhát |
| 9 | 25 giây, 6 nhát | 28 giây, 7 nhát | 21 giây, 4 nhát |
| 10 | 34 giây, 11 nhát, chết 1 | 38 giây, 12 nhát | 31 giây, 7 nhát |
| 11 | 22 giây, 7 nhát, chết 2 | 18 giây, 7 nhát | 14 giây, 4 nhát |
| 12 | 56 giây, 21 nhát, chết 3 | 62 giây, 26 nhát, chết 4 | 56 giây, 19 nhát, chết 2 |
| **Cả 12 đợt** | **3,7 phút, chết 7 lần trong 6 lượt** | **3,7 phút, chết 4 lần** | **3,2 phút, chết 2 lần** |

| Vũ khí | Cả 12 đợt | Chết trong 6 lượt |
|---|---|---|
| Kiếm (Kiếm Khách) | 3,4 phút | 2 |
| Côn (Tăng Nhân) | 4,0 phút | 8 |
| Đại đao (Võ Phu) | 3,2 phút | 3 |

- Cả ba vũ khí đều qua được. Côn chậm hơn đại đao khoảng một phần tư và chết nhiều nhất; lượt đo trước đó một giờ thì côn chết 3, kiếm chết 5, nên sáu lượt chưa đủ để nói côn yếu. Để ý khi bạn chơi thử.
- **Tay nghề làm số đo khác đi ít hơn mong đợi:** số lần chết giảm dần 7, 4, 2, nhưng thời gian và số nhát trúng gần nhau. Mỗi lượt có khoảng 55–65 lần máy cần né mà đang né dở hoặc hết Thể Lực, ở tay nghề nào cũng vậy: đánh với đám đông thì nghẽn ở đó, không phải ở chỗ bấm đúng lúc. Đừng dùng bảng này để đoán người mới thấy khó hay dễ; nó chỉ cho biết mọi đợt đều qua được.
- Chênh giữa hai hạt ngẫu nhiên lớn hơn chênh giữa hai tay nghề: đọc như cỡ của con số.
- Bảng đo ngày 26/12/2026 (S6) là của bộ đợt cũ, chỉ có hai loài, nên đã thay. Ai đã chạy `test_waves` trong khoảng S9 tới S13 thì bỏ số đó đi: từ S9 bài thử đọc nhầm "đánh tới đợt mấy" thành phần tải trọng, người chơi máy bị quá tải và không né được lần nào. Đã sửa ở S14.

### 6.3 Người chơi thử nói gì thì chỉnh số nào

Mỗi lần chỉnh một số, chỉnh khoảng 10–20%, chạy lại bài thử ghi ở cột cuối, rồi mới chỉnh số kế tiếp.

Từ S7, sửa ở `data/csv/` rồi chạy importer ([du-lieu.md](du-lieu.md), mục 1): `balance.csv`, `attacks.csv`, `enemies.csv`. Sửa thẳng `.tres` thì lần nhập sau mất. Riêng `data/waves/thi_luyen.tres` không có trong bảng tính, sửa trong Inspector.

| Nghe hoặc thấy | Chỉnh | Ở đâu | Đang là | Kiểm lại bằng |
|---|---|---|---|---|
| "Chém nhẹ hều, không thấy trúng" | `hitstop`, `shake` của từng đòn | `attacks.csv` | Khựng 0,05 giây; nhát 3 là 0,07; tụ lực 0,08 | `test_rules` |
| "Chém chậm, bấm không ăn" | Khung lấy đà, khung hồi, cửa sổ nối đòn | `attacks.csv` | [chien-dau.md](dac-ta/chien-dau.md), mục 4 | `test_rules`, `test_combo`; animation phải khớp số khung |
| "Né rồi mà vẫn trúng" | `iframes_start` nhỏ hơn, `iframes_end` lớn hơn | `balance.csv` | 0,10 và 0,40 giây | `test_dodge`, `test_perfect_dodge` |
| Không ai ra được Né Chuẩn, hoặc ra mà không biết | `perfect_window`, `perfect_slow_duration` | `balance.csv` | 0,15 và 0,5 giây | `test_perfect_dodge` |
| "Bị đánh hội đồng" | Số vé ra đòn cùng lúc `melee_tickets`, `ranged_tickets`; hồi chiêu của từng đòn | `balance.csv`; `attacks.csv` | 2 cận chiến, 1 đánh xa | `test_enemies` |
| "Đứng chờ địch lâu quá" | Như trên, theo chiều ngược lại | Như trên | | `test_enemies` |
| Thí Luyện quá dễ, quá khó ở một đợt | Số quái của đợt đó, `rest_time` | `data/waves/thi_luyen.tres` | Mục 6.1 | `test_waves` |
| Hạ Hà Bá trong dưới 3 lần thử, hoặc trận dưới 2,5 phút | Khí Huyết 5.000 lên 6.500 | `enemies.csv` | 5.000 | `test_duel`, `test_boss_flow` |
| Quá 6 lần chưa thắng, chết vì hết máu | Giảm sát thương chiêu làm chết nhiều nhất (sổ ghi có tên chiêu) | `attacks.csv` | Mục 4.1 | `test_duel`, `test_boss_attacks` |
| Quá 6 lần chưa thắng, "không kịp thấy đòn" | Thời gian báo đòn dài hơn, đừng giảm sát thương | `attacks.csv` | Mục 4.1 | `test_boss_attacks`; animation phải khớp số khung |
| "Boss không cho thở" | Khoảng thở sau chiêu: `boss_rest_min`, `boss_rest_max` | `balance.csv` | Mục 4.1 | `test_boss_flow` |
