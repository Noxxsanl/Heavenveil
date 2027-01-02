# Đặc tả: Các khu của Demo (Mở đầu và Hồi 1)

> **Mục đích:** tám khu của Demo: hình, chỗ nào có gì, đi hết bao lâu; cách viết sơ đồ chữ và công cụ dựng khu từ sơ đồ.
> **Dùng khi:** sửa bố cục một khu; dựng khu mới; đặt quái, rương, nhiệm vụ của Hồi 1 (S14 tới S18); đo một Hồi dài bao lâu.
> **Cập nhật:** 02/01/2027
> **Nguồn:** [sprint-gd3-gd4.md](../sprint-gd3-gd4.md), S13; QĐ-054, QĐ-058 trong [quyet-dinh.md](../quyet-dinh.md). Chuyện xảy ra ở từng chỗ: [hoi-1.md](hoi-1.md).

Hai khu của Mở đầu đã chơi được từ S12C. Sáu khu của Hồi 1 đang là **khối xám**: đúng cỡ, đúng chỗ, chưa có hình thật. Bố cục là đề xuất (S13).

## 1. Tám khu

```text
Trảm Tiên Đài ──► Phù Quan Trạch ──► Ngoại Trạch ──────► Tụ Nghĩa Trại ──────► Nội Trạch ──► Hắc Thủy Vực ──► Tàn Kỳ Nguyên
                                        │   ▲                 ▲                    │               │    (Cổng Cờ: hạ Hà Bá)
                                        ▼   └────── lối tắt ──┼────────────────────┘               │
                                     Thảo Thị                 └──────────── lối tắt ───────────────┘
```

| Khu | Sơ đồ | Đi được | Quái | Rương | Hái | Linh Đài |
|---|---|---|---|---|---|---|
| Trảm Tiên Đài | 78 × 52 m | | 8, Đao Phủ | — | — | — |
| Phù Quan Trạch | 84 × 50 m | | 0 | — | — | Linh Đài Phù Quan `ld_h0_01` |
| Ngoại Trạch | 120 × 100 m | 4.400 m² | 23 | 5 | 8 | Linh Đài Vạn Lau `ld_h1_01` |
| Thảo Thị | 72 × 60 m | 1.324 m² | 0 | 1 | — | — |
| Tụ Nghĩa Trại | 92 × 76 m | 2.836 m² | 7, chiếm xong thì hết | 1 | 2 | Linh Đài Tụ Nghĩa `ld_h1_02` |
| Nội Trạch | 120 × 100 m | 4.380 m² | 26 | 5 | 10 | — |
| Hắc Thủy Vực | 92 × 86 m | 1.768 m² | 4, Hà Bá | 1 | 2 | — |
| Tàn Kỳ Nguyên | 120 × 102 m | 6.108 m² | 14 | 4 | 7 | Linh Đài Gốc Hòe `ld_h1_03` |

- **Ba lối khóa.** Ngoại Trạch ↔ Nội Trạch và Tụ Nghĩa Trại ↔ Hắc Thủy Vực là lối tắt, cài then từ phía sâu hơn: lần đầu phải đi vòng. Cổng Cờ mở khi đã hạ Hà Bá.
- **Quay lại đánh Hà Bá**, từ Linh Đài Tụ Nghĩa: 126 m, 25 giây nếu đã mở lối tắt; 234 m, 47 giây nếu chưa.
- **Vào bằng cách nào (bản debug):** từ Phù Quan Trạch, đọc biển "Ngoại Trạch (khối xám)" cạnh bến đò; hoặc mở console, gõ `area ngoai_trach`. Bản release không có hai lối này, vì khối xám chưa phải để người khác chơi.

## 2. Viết sơ đồ và dựng khu

Mỗi khu có một sơ đồ chữ `levels/act1/<khu>.txt`. **Sửa sơ đồ rồi chạy công cụ; đừng sửa thẳng `<khu>.tscn`**, lần dựng sau ghi đè.

```text
<godot> --headless --path . --script tools/level/build_levels.gd                    dựng mọi khu (chừng nửa phút)
<godot> --headless --path . --script tools/level/build_levels.gd -- ngoai_trach     một khu
<godot> --headless --path . --script tools/level/build_levels.gd -- --check         chỉ soát và so, không ghi
<godot> --headless --path . --script tools/level/draw_maps.gd                       vẽ lại các hình ở mục 4
```

Công cụ ghi `<khu>.tscn`, `<khu>_nav.tres` (đường đi của quái) và `data/world_map.tres` (bảng đường giữa các khu). Nó soát trên bản nháp trước: một khu hỏng thì in dòng `LỖI` và không khu nào bị ghi. Hỏng là khi sơ đồ gõ sai (ký hiệu chưa khai hoặc khai hai lần, tùy chọn lạ, thiếu dòng); khi từ đầu khu không tới được một vật; khi có chỗ đứng mà không thấy vật mốc nào, kèm gợi ý đặt thêm ở ô nào.

Khu nào đã được dựng đẹp bằng tay (từ S15) thì bỏ sơ đồ của nó ra khỏi thư mục, và từ đó sửa bằng editor.

Muốn xem khu trông ra sao mà không đi bộ: lệnh chụp ảnh ở [kiem-thu.md](../kiem-thu.md), mục 4.

### 2.1 Ba phần của file

`[level]` là thông tin chung, `[map]` là hình, `[places]` giải nghĩa từng ký tự của riêng khu đó. Dòng bắt đầu bằng `;` là chú thích.

```text
[level]
scene = ThaoThi              tên node gốc
title = Thảo Thị
area_id = h1_thao_thi
mood = chieu                 sang, chieu, toi, co_chien: trời, nắng, sương tạm
edge = nuoc                  quanh khu là nước (nuoc) hay vách đá (da)
start = A                    vào khu thì đứng ở đâu
route = A N Q P              đường chính, qua các ký hiệu này; bài thử chạy đúng đường đó

[map]
~~~..====..~~~               mỗi ký tự là một ô 2 × 2 m

[places]
N prop nguoi "Mụ Cân"        ký hiệu, loại, tham số, tùy chọn khóa=giá trị
```

### 2.2 Nền

| Ký tự | Là gì | Ký tự | Là gì |
|---|---|---|---|
| `.` | Đất cỏ | `^` | Gò đất cao 1 m |
| `,` | Bùn | `%` | Nền đá cao 1 m |
| `:` | Bãi lau | `/` | Dốc hoặc bậc; tự quay về phía ô cao bên cạnh |
| `=` | Đường đá | `#` | Vách đá cao 2 m; nằm giữa camera và lối đi thì tự hạ còn 1 m |
| `_` | Sàn ván trên nước | `\|` | Rào cọc |
| `~` | Nước | `-` | Lạch nông: nay là nước, để dành cho Đạp Thủy (S16-06) |

Bờ thoải, cỏ, lau, ván quay ngang hay dọc, góc rào đều do công cụ tự ghép.

### 2.3 Ký hiệu dùng chung cho mọi khu

`t` Thủy tặc · `c` Lính Chấp Pháp · `l` Lau Lang · `d` Độc Thiềm · `m` Thủy Mãng · `q` Thủy quỷ · `h` Chiến Hồn · `s` mỏ sắt · `i` linh chi · `u` huyết sâm · `o` đèn lồng · `w` liễu · `b` bụi lau · `v` thuyền

Chỉ còn Chiến Hồn chưa có mô hình: Ngục Tốt đứng thay. Làm xong (S18) thì sửa dòng của nó ở `ENEMY_SCENES` trong `tools/level/level_builder.gd` rồi dựng lại; sơ đồ không phải đổi.

### 2.4 Các loại vật trong `[places]`

| Loại | Viết | Tùy chọn |
|---|---|---|
| `start` | `A start Start` | `face` |
| `exit` | `1 exit "Thảo Thị" res://levels/act1/thao_thi.tscn` | `spawn`: đứng ở mốc nào bên kia; `mark`: tên mốc để bên kia đi sang đây; `lock`: cờ của lối tắt hoặc cổng chắn lối này |
| `linh_dai` | `L linh_dai ld_h1_01 "Linh Đài Vạn Lau"` | |
| `chest` | `C chest 01 items=con_hoi_xuan_dan:1,mat_linh_chi:2 stones=150` | |
| `shortcut` | `B shortcut 01 turn=180` | Cửa cài then ở phía dưới của sơ đồ; `turn=180` thì then ở phía trên |
| `gate`, `banner` | `G gate boss_ha_ba` | Cổng mở theo cờ; cột để dựng cờ |
| `station` | `E station lo_ren` | `vendor` |
| `enemy` | `Z enemy enm_thuy_tac_tinh_anh` | `unless`: cờ này bật thì không có nữa; `name` |
| `gather`, `decor` | `i gather linh_chi`, `w decor lieu_01` | |
| `landmark`, `prop` | `K landmark cot_luoi "Cột lưới Vạn Lau"` | `landmark` được tính là vật mốc, `prop` thì không |
| `boss` | `O boss res://levels/arenas/arena_ha_ba.tscn` | |

Mọi loại đều nhận `ground` (nền dưới vật; bỏ trống thì theo ô bên cạnh) và `y`. Mọi loại trừ `start`, `exit` nhận `turn` (độ); quái, cây, chỗ hái không ghi `turn` thì mỗi ô tự có một góc cố định, để chúng không nhìn cùng một phía.

### 2.5 Hình của khối xám

`GreyboxProp` (`objects/greybox/`) là vật thay chỗ, đúng cỡ của vật thật, có tên treo bên trên. Ba mươi sáu hình, khai ở `SHAPES`:

`nha` `sanh` `nha_chay` `sap` `cong` `cong_da` `choi_canh` `thap_den` `cot_luoi` `thuyen_lon` `cot_buom` `be` `gieng` `coi_da` `chum` `bep` `bu_nhin_rom` `can` `hon_da` `bia` `tuong` `dau_rong` `den_da` `coc_te` `mo` `xuong` `trung` `duoc` `cay_kho` `hoe` `chien_xa` `dai_kich` `linh_da` `co_rach` `ho_sao` `nguoi`

## 3. Luật dàn khu

1. **Đâu cũng thấy một vật mốc** trong khung hình 20 × 17,5 m. Công cụ soát từng ô.
2. **Mỗi 15–20 giây chạy gặp một thứ đáng dừng.** Trên đường chính, quãng dài nhất không có gì là 35 m, 7 giây.
3. **Vách không che người chơi.** Camera nhìn từ góc dưới bên phải của sơ đồ. Bài thử hỏi từng ô xem ngực nhân vật có lộ ra không; công trình được che nhiều nhất 5% số ô.
4. **Khu nào cũng có chỗ cao chỗ thấp**, để lộ sớm lỗi tên bay và đường đi.
5. **Có ít nhất một chỗ không ai chỉ tới**: rương khó, tinh anh, đường cụt có chuyện để đọc.

Trong các hình dưới đây, **góc trên bên trái của hình là phía trên màn hình** lúc chơi. Nét đứt vàng là đường chính; chấm đỏ là quái, xanh lá là chỗ hái, vuông vàng là rương, vạch cam là cửa hoặc lối tắt, thoi xanh là Linh Đài, tam giác là lối sang khu khác.

## 4. Từng khu

### Trảm Tiên Đài

![Trảm Tiên Đài](../anh/khu-hoi-1/tram_tien_dai.svg)

Một đường thẳng, đã làm xong ở S12C: [mo-dau.md](mo-dau.md). Đầu khu là bệ chém.

### Phù Quan Trạch

![Phù Quan Trạch](../anh/khu-hoi-1/phu_quan_trach.svg)

Bãi tha ma nổi trong bản kế hoạch. Đò sang Gò Hoang đổi thành sang Ngoại Trạch khi Hồi 1 chơi được (S16).

### Ngoại Trạch

![Ngoại Trạch](../anh/khu-hoi-1/ngoai_trach.svg)

| Chỗ | Có gì | Dùng cho |
|---|---|---|
| Bến Lau (đầu khu, tây nam) | 3 Thủy tặc, cây mắc thuyền | Cảnh 1 |
| Bãi Vạn Lau | Linh Đài, Lão Ngư, cột lưới, bếp | Cảnh 2 |
| Làng Cháy | Ba nền nhà, cối đá, 3 Thủy tặc, 2 Lính Chấp Pháp, Dân Chài; rương 05: Đấu Ngư Phủ | Cảnh 3; "Thuế cá" |
| Chòi canh khăn đỏ, trên gò | Tinh anh, 3 Thủy tặc; rương 01 | Chỗ khó tự chọn |
| Hòn Vọng (Bãi Sáo) | Bãi lau kín, Thủy quỷ, 2 Lau Lang; rương 02: sách Phi Tiêu Phù | "Tiếng sáo trong lau", "Chuyến đò rằm" |
| Bãi Xương Sói | 4 Lau Lang, gò cao; rương 03 | "Chúa bãi lau"; "Áo giáp dưới bùn" |
| Đò chìm | Đường cụt, 2 Độc Thiềm; rương 04 | Không ai chỉ tới |
| Trạm gác ngoài trại | 2 Thủy tặc | Lối sang Tụ Nghĩa Trại |

### Thảo Thị

![Thảo Thị](../anh/khu-hoi-1/thao_thi.svg)

| Chỗ | Có gì | Dùng cho |
|---|---|---|
| Cái cân giữa chợ | Mụ Cân | "Chợ không tên" |
| Dãy sạp | Năm sạp, người bán hàng | Mua bán |
| Cuối dãy tây | Bách Thảo Ông, nồi thuốc | "Thuốc không lấy tiền" |
| Góc đông bắc | Người bán nước thánh | "Nước thánh" |
| Bục tây bắc | Chủ hàng Bách Gia; rương 01 khuất sau bục | Hàng lậu |
| Bến thuyền | Phi Ngư | "Thuyền bị giữ" |

### Tụ Nghĩa Trại

![Tụ Nghĩa Trại](../anh/khu-hoi-1/tu_nghia_trai.svg)

| Chỗ | Có gì | Dùng cho |
|---|---|---|
| Cổng tây | 2 Thủy tặc | Cảnh 4 |
| Sườn gò, cột cờ | Sẹo Cả, 2 Thủy tặc; lên gò bằng dốc phía nam hoặc phía đông nam | Cảnh 4, 5 |
| Tụ Nghĩa Sảnh | Sảnh, bia kết nghĩa; rương 01: sách Bát Phương Côn | Cảnh 11 |
| Linh Đài Tụ Nghĩa | Giữa sân | Cảnh 5, 10 |
| Lò rèn, đan phòng, sạp | Mở dần theo huynh đệ | Thiết Tý, Bách Thảo Ông |
| Thủy môn, phía đông nam | Cửa nước, lối tắt sang Hắc Thủy Vực | Quay lại đánh Hà Bá |
| Cổng bắc | Lối sang Nội Trạch | Chủ tuyến |

### Nội Trạch

![Nội Trạch](../anh/khu-hoi-1/noi_trach.svg)

| Chỗ | Có gì | Dùng cho |
|---|---|---|
| Đê Gãy | Đường đá qua nước, 2 Lính Chấp Pháp | Cảnh 6, Lạc Sương |
| Miếu Hà Bá | Nền đá cao, Thủy quỷ; rương 01 | Cảnh 7, Chìa Đá Cổ |
| Rừng Đước | 4 Độc Thiềm, Thủy Mãng | "Lá đơn thứ mười" |
| Long Tức Động | Hang ba buồng: cột đá thở, Trứng rồng, Nhũ đá rồng; 2 Độc Thiềm, Thủy Mãng; rương 02, 05 | "Hơi thở trong đá" |
| Đầm Vảy Đen | 2 Thủy Mãng | "Vảy đen dưới cầu" |
| Trạm Tuần Hà | Rào quanh, 4 Lính Chấp Pháp; rương 03 | "Khuôn còng" |
| Bãi Bè | Tinh anh, 4 Thủy tặc; rương 04 | "Thuyền bị giữ" |
| Mũi nam | Lối tắt ra Ngoại Trạch, mộ không tên | |
| Hàng cọc lễ, phía bắc | Thủy Mãng, Thủy quỷ | Lối sang Hắc Thủy Vực |

"Đèn gọi thuyền" dùng bốn cọc đèn có sẵn: đông, bắc, tây và Cọc đèn cầu.

### Hắc Thủy Vực

![Hắc Thủy Vực](../anh/khu-hoi-1/hac_thuy.svg)

| Chỗ | Có gì | Dùng cho |
|---|---|---|
| Cửa vực, phía nam | Bến từ Nội Trạch | |
| Sân lễ | Thuyền lễ, bia lễ, 2 Thủy quỷ, 2 Thủy Mãng; rương 01 trên bục | Cảnh 8 |
| Hàng cọc hiến tế | Đường thẳng vào đấu trường | Cảnh 8 |
| Đấu trường | `arena_ha_ba.tscn`, dùng chung với `test_boss_ha_ba` | Cảnh 9 |
| Gò vải áo, phía tây | Lối tắt về trại | Mở trước khi đánh boss |
| Cổng Cờ, phía đông bắc | Cổng đợi cờ `boss_ha_ba` | Sang Tàn Kỳ Nguyên |

### Tàn Kỳ Nguyên

![Tàn Kỳ Nguyên](../anh/khu-hoi-1/tan_ky_nguyen.svg)

| Chỗ | Có gì | Dùng cho |
|---|---|---|
| Ải phía nam | Đầu khu | |
| Đại kích cắm đất | Chiến hào bùn, 4 Chiến Hồn | Nhìn là biết đã sang chỗ khác |
| Gốc hòe | Lão Hòe, Linh Đài, lính hóa đá | Cảnh 12 |
| Đồi Cờ Rách, phía bắc | Gò cao; rương 01; 2 Chiến Hồn | "Cờ không gió" |
| Đài Tàn Kỳ, đông bắc | Sân đá; 2 Chiến Hồn; rương 02 | Tàn Kỳ Tướng Quân (S18) |
| Mộ trận vong, phía tây | Gò; rương 03 | |
| Cờ tướng, phía đông | Gò; rương 04: sách Lạc Nhạn Côn | |
| Hố tây bắc | Vết nứt trời | S18-08, không ai chỉ tới |

## 5. Bao nhiêu phút

**Đo** bằng nhân vật chạy thật theo đường đi của game, không đánh, không dừng (`test_act1_walk`, 02/01/2027):

| Khu | Đường chính | Ghé thêm mọi chỗ còn lại |
|---|---|---|
| Ngoại Trạch | 125 m, 23 giây | 80 chỗ, 883 m, 159 giây |
| Thảo Thị | 74 m, 14 giây | 20 chỗ, 191 m, 35 giây |
| Tụ Nghĩa Trại | 119 m, 22 giây | 38 chỗ, 600 m, 109 giây |
| Nội Trạch | 200 m, 38 giây | 85 chỗ, 809 m, 148 giây |
| Hắc Thủy Vực | 57 m, 11 giây | 30 chỗ, 295 m, 54 giây |
| Tàn Kỳ Nguyên | 128 m, 25 giây | 70 chỗ, 839 m, 149 giây |
| **Cả sáu khu** | **703 m, 2,2 phút** | **3.617 m, 10,9 phút** |

**Ước** thời gian chơi thật, tính bằng phút. Chưa ai chơi để kiểm lại:

| Khu | Chỉ chủ tuyến và ba huynh đệ | Làm hết mọi thứ |
|---|---|---|
| Mở đầu, hai khu | 12 | 15 |
| Ngoại Trạch | 12 | 28 |
| Thảo Thị | 6 | 12 |
| Tụ Nghĩa Trại | 21 | 28 |
| Nội Trạch | 16 | 29 |
| Hắc Thủy Vực | 16 | 17 |
| Tàn Kỳ Nguyên | sau khi hết Hồi | 20 |
| **Cả Demo** | **83 phút, 1,4 giờ** | **149 phút, 2,5 giờ** |

- Cách ước: số đo đường đi × 1,6 (lạc, quay lại, ngó nghiêng) ở cột "làm hết"; cột kia tính đường chính và một phần ba chỗ phụ. Mỗi con quái 12 giây: người chơi máy mất 4,5 tới 6 giây trong Thí Luyện ([can-bang.md](../can-bang.md), mục 6), người thật lấy gấp đôi; cột "làm hết" tính hai lượt quái. Hà Bá ba lượt, mỗi lượt 2,5 phút. Thoại theo số cảnh và nhiệm vụ của [hoi-1.md](hoi-1.md).
- Mục tiêu 1,5–2 giờ của kế hoạch nằm giữa hai cột, nên **chưa phải bỏ khu nào**. Nếu chơi thật mà cột đầu đã quá 2 giờ thì bỏ theo thứ tự: hai chỗ cụt của Ngoại Trạch, nửa bắc Nội Trạch, rồi mới tới Tàn Kỳ Nguyên.
- **Đo lại khi chơi:** chơi bản debug rồi gõ `area` trong console, game in ra số phút, số mét, số con đã hạ của từng khu. Ghi vào cột cạnh bên khi có.
- **Cho S16:** sáu khu có 74 con. Kinh tế Hồi 1 cần khoảng 250 con ([can-bang.md](../can-bang.md)), tức là mỗi khu phải đi hơn ba lượt. Hoặc thêm quái, hoặc nâng Linh Thạch mỗi con, hoặc dồn vào thưởng nhiệm vụ.

## 6. Hiệu năng

Đo 02/01/2027, máy của bạn, không dựng hình:

| | Gò Hoang | Khu lớn nhất của Hồi 1 |
|---|---|---|
| Nạp khu, kể cả màn tối | | 1,0–1,2 giây |
| Nền bản đồ nhỏ (`MapImage`), vẽ lúc màn còn tối | 16–32 ms | 60–90 ms |
| Mỗi khung hình, quái đứng yên | 4,9 ms, 6 con | 2,4 ms, 26 con |
| Mỗi khung hình, 5 con cùng đánh | 5,5 ms | 4,4–4,6 ms |

Quái ở xa không chạy AI, nên khu 26 con không nặng hơn Gò Hoang 6 con. FPS khi có dựng hình thì phải đo bằng F10 trên cửa sổ thật.

## 7. Chỉ tiêu chấp nhận

- [x] Đổi một ký tự trong sơ đồ rồi dựng lại thì đúng ô đó đổi (`test_act1`).
- [x] Từ đầu khu đi được tới mọi vật; quái đi được mọi khu, không quẹt vật cản (`test_act1`, `test_navigation`).
- [x] Chạy thật qua cả sáu khu, không lần nào lọt sàn (`test_act1_walk`).
- [x] Đứng đâu cũng thấy một vật mốc; vách không che người chơi (`test_act1`).
- [x] Đích nhiệm vụ ở khu khác thì dấu chỉ tới đúng biển sang khu đó (`test_act1`).
- [ ] Bạn đi bằng tay hết tám khu, ghi chỗ dài, chỗ trống, chỗ lạc.
- [ ] Ảnh chụp của mọi khu nằm trong một thư mục (S13-05).

## 8. Còn để sprint sau

| Việc | Sprint |
|---|---|
| Mô hình Lau Lang, Độc Thiềm, Thủy Mãng; đổi `ENEMY_SCENES` | Xong ở S14 |
| Đặt tinh anh của Hồi 1 vào sơ đồ (mới chỉ có trong Thí Luyện) | S16 |
| Dựng đẹp Trảm Tiên Đài, Phù Quan Trạch; cách làm mờ công trình che người chơi | S15 |
| Thoại, nhiệm vụ, NPC thật thay `nguoi`; đò Phù Quan Trạch sang Ngoại Trạch; Đạp Thủy qua lạch `-` | S16 |
| Hà Bá bản cuối, Thiên Kiếp, hai Thú vương | S17 |
| Chiến Hồn, Tàn Kỳ Tướng Quân, Vết nứt trời | S18 |
