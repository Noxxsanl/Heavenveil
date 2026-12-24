# Bảng cân bằng (khung)

> **Mục đích:** khung bảng cân bằng của S1-11, viết bằng markdown thay cho Google Sheets ([quyet-dinh.md](quyet-dinh.md), QĐ-018): thuộc tính và chỉ số dẫn xuất, giá lên cấp C(L), Linh Thạch theo Hồi.
> **Dùng khi:** tra nhanh một con số lúc chơi thử hoặc chỉnh cân bằng; viết test cho công thức (S7); lập Google Sheets (S7).
> **Nguồn:** công thức và số gốc ở [du-lieu.md](du-lieu.md), mục 5 và 7; tên thuộc tính ở [thuat-ngu.md](thuat-ngu.md), mục 3; thuộc tính khởi đầu của xuất thân ở [thiet-ke.md](thiet-ke.md), mục "Xây dựng nhân vật kiểu Elden Ring".
> **Cập nhật:** 24/12/2026

File này không đặt số mới: mọi bảng đều tính ra từ công thức của [du-lieu.md](du-lieu.md). Đổi công thức hoặc số gốc thì sửa du-lieu.md trước, rồi tính lại bảng ở đây. Số ghi "v0" là bản đề xuất, sẽ chỉnh qua playtest.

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
| Linh Lực (theo Thần Thức) | 100 | 125 | 150 | 165 | 180 | 210 | 215 | 220 | 230 | 240 | 269 |
| Thể Lực (theo Nại Lực) | 100 | 115 | 130 | 137,5 | 145 | 160 | 162,5 | 165 | 170 | 175 | 189,5 |
| Tải trọng tối đa (theo Nại Lực) | 50 | 60 | 70 | 76 | 82 | 94 | 96 | 98 | 102 | 106 | 117,6 |

Thể Lực ở 99 điểm: công thức cho 189,5 nhưng [du-lieu.md](du-lieu.md), mục 5.3 ghi 189. Chưa chốt Thể Lực có làm tròn hay không; Tải trọng thì đang giữ số lẻ (117,6).

Chỉ số phụ (tốc độ niệm phép theo Thân Pháp, tỉ lệ rơi đồ theo Cơ Duyên): [du-lieu.md](du-lieu.md), mục 5.3.

### 1.3 Xuất thân

Cấp = tổng 8 thuộc tính − 79 ([du-lieu.md](du-lieu.md), mục 5.1). Cấp tính theo cách này khớp với cột "Cấp" của bảng xuất thân trong thiết kế ở cả 6 xuất thân.

| Xuất thân | Căn Cốt | Thần Thức | Nại Lực | Lực Đạo | Thân Pháp | Ngộ Tính | Tín Niệm | Cơ Duyên | Tổng | Cấp | Khí Huyết | Linh Lực | Thể Lực | Tải trọng |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Kiếm Khách | 12 | 10 | 12 | 11 | 16 | 9 | 8 | 9 | 87 | 8 | 510 | 100 | 106 | 54 |
| Võ Phu | 15 | 8 | 13 | 16 | 11 | 7 | 8 | 10 | 88 | 9 | 600 | 90 | 109 | 56 |
| Đạo Sĩ | 9 | 15 | 9 | 8 | 11 | 16 | 7 | 10 | 85 | 6 | 420 | 125 | 97 | 48 |
| Tăng Nhân | 13 | 13 | 11 | 12 | 9 | 7 | 15 | 6 | 86 | 7 | 540 | 115 | 103 | 52 |
| Thợ Săn Yêu | 10 | 10 | 10 | 9 | 13 | 9 | 8 | 15 | 84 | 5 | 450 | 100 | 100 | 50 |
| Vô Căn | 10 | 10 | 10 | 10 | 10 | 10 | 10 | 10 | 80 | 1 | 450 | 100 | 100 | 50 |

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

## 4. Khi lập Google Sheets (S7)

- Tab, cột và locale của bảng tính: [du-lieu.md](du-lieu.md), mục 1, 4 và 8.
- Các bảng ở mục 1–3 là kết quả mong đợi: công thức trong bảng tính phải cho ra đúng các số này. Test tự động cũng dùng các số đó ([kiem-thu.md](kiem-thu.md), mục 2).
- Từ lúc có bảng tính, số trong bảng tính là đúng ([du-lieu.md](du-lieu.md), đoạn đầu). Đổi số trong bảng tính thì tính lại các bảng ở đây.
