# Phong cách art

> **Mục đích:** quy tắc chung để nhân vật 3D, khối, UI và hiệu ứng ăn khớp nhau. Đây là "tài liệu phong cách 1 trang" của việc S1-12; các con số ở mục 1 đã chốt ngày 25/12/2026.
> **Dùng khi:** dựng mô hình nhân vật; vẽ hoặc mua asset; nhập asset vào Godot; dặn người vẽ thuê.
> **Nguồn:** [thiet-ke.md](thiet-ke.md), mục "Hướng nghệ thuật & cách làm 2.5D"; [sprint-gd0-gd2.md](sprint-gd0-gd2.md), S1–S2; [quyet-dinh.md](quyet-dinh.md), QĐ-019 (nhân vật 3D toon, thay phần sprite của thiết kế) và QĐ-020 đến QĐ-024.
> **Cập nhật:** 02/01/2027

![Góc đầm ở cổng M0](anh/ra-chat-m0.png)

## 1. Thông số chính

| Hạng mục | Giá trị | Trạng thái |
|---|---|---|
| Dựng hình | Cảnh 3D dựng ở ảnh cao 540 px (rộng theo tỉ lệ cửa sổ, 960 px ở 16:9) rồi phóng lên màn hình: ×2 ở 1080p, cách phóng giữ pixel sắc ở tỉ lệ lẻ. UI vẽ ở độ phân giải gốc. Node `PixelView` trong `CameraRig` ([kien-truc.md](kien-truc.md), mục 2) | Đã chốt (QĐ-021) |
| Mật độ pixel | 48 px = 1 m (khung nhìn 11,25 m × 48 = 540 px); mỗi ô GridMap 1 m, mỗi mặt khối texture 48×48 | Đã chốt (QĐ-021) |
| Nhân vật | Mô hình 3D tô toon, cao khoảng 1,65 m (khoảng 80 px trên ảnh dựng), ghép từ khối cơ bản | QĐ-019 |
| Hướng | Mô hình xoay mượt theo hướng chạy, không chia bộ hướng | QĐ-019 |
| Boss | Thiết kế ghi khung sprite 128–256 px (4–8 m ở 32 px = 1 m); quy ra kích thước mô hình khi làm boss đầu tiên (S5) | Thiết kế; quy đổi ở S5 |
| Viền | Viền tối 1 px ở mép vật do hậu kỳ vẽ (`shaders/pixel_edges.gdshader`), không vẽ tay | QĐ-019 |
| Bảng màu | 48 màu trong `art/palette/main.gpl`, dùng chung cho ảnh khối, đồ vật, UI, hạt; màu vật liệu nhân vật chọn gần bảng màu | Đã chốt (QĐ-020) |
| Camera | Orthographic; khung nhìn cao 11,25 m (`view_height`); nghiêng 40° (`pitch_deg`); xoay ngang 45° (`yaw_deg`) nên thấy hai mặt bên của khối. F7 đổi sang perspective FOV 30° (`fov_deg`) để so. `far` 45 m: Godot trải bản đồ bóng của camera orthographic hết tầm `far`, để mặc định 4.000 m thì bóng đổ biến mất | Đã chốt (QĐ-021) |

## 2. Bảng màu

- Một bảng màu chung `art/palette/main.gpl`; GIMP, Aseprite và Pixelorama đều mở được file `.gpl`. Cần màu mới thì thêm vào bảng trước rồi mới dùng. Script và tài liệu gọi màu bằng tên, số càng lớn càng sáng:

| Nhóm | Dùng cho | Nhóm | Dùng cho |
|---|---|---|---|
| `reu_1`–`reu_6` | Cỏ, lá, liễu | `nguoi_1`–`nguoi_3` | Da |
| `dat_1`–`dat_5` | Đất, vách bờ | `vai_1`–`vai_4` | Vải, giấy, chữ |
| `bun_1`–`bun_3` | Bùn, đáy nước | `toc_1`, `toc_2` | Tóc, nền bảng UI |
| `nuoc_1`–`nuoc_5` | Nước, bọt | `son_1`, `son_2` | Sơn đỏ: đèn, dây, nút đang bấm |
| `go_1`–`go_5` | Ván, cọc, thuyền | `den_1`, `den_2` | Ánh đèn, viền nút được chọn |
| `da_1`–`da_5` | Đá | `sen_1`, `sen_2` | Hoa sen, hoa dại |
| `lau_1`–`lau_4` | Lau, cỏ khô, cót | | |

- **Ba bảng màu thử của S1-08** nằm cạnh `main.gpl`, cùng tên màu nên thay cho nhau được. Đang dùng A:

| Bảng | File | Cảm giác |
|---|---|---|
| A · Rêu nắng | `thu_a_reu_nang.gpl` | Trời sáng, rêu ấm, nước xanh cổ vịt, lau vàng nhạt |
| B · Sương xám | `thu_b_suong_xam.gpl` | Rêu ngả xám, ít bão hòa, mát; gần tông Hồi 1 trong thiết kế nhất |
| C · Lau chín | `thu_c_lau_chin.gpl` | Cuối thu, cỏ và lau ngả vàng, nước lam tím |

![Từ trên xuống: A, B, C](anh/bang-mau-thu.jpg)

- **Đổi bảng màu:** chép file muốn dùng đè lên `main.gpl`, rồi chạy ba lệnh ở mục 5. Màu vật liệu của nhân vật (mục 3) và màu trong Theme viết tay theo bảng màu nên không tự đổi theo.
- **Tông chủ đạo theo Hồi** (thiết kế): Hồi 1 rêu – sương xám; Hồi 2 đỏ huyết nguyệt – gạch đen; Hồi 3 trắng mây – lam ngọc; Hồi 4 tím than – đỏ tinh thạch; Hồi 5 vàng kim – bạch ngọc. Cảnh đầm hiện dựng trời sáng (bạn chọn 24/12/2026, mục 6).
- **Màu dành riêng:**
  - Trắng sáng và đỏ sáng của báo đòn ([dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 13): không dùng ở độ sáng đó cho thứ khác.
  - Màu phẩm vũ khí (thiết kế): Phàm xám, Linh xanh lá, Huyền xanh lam, Địa tím, Thiên vàng kim, Tiên đỏ có hào quang.
- **Tách nền:** nhân vật và kẻ địch sáng hơn hoặc ấm hơn nền đầm. Kiểm tra bằng cách chuyển ảnh chụp màn hình sang ảnh xám: vẫn phải thấy rõ nhân vật.

## 3. Nhân vật và kẻ địch

- **Mô hình** ghép từ khối cơ bản (hộp, trụ, cầu, mặt dựng bằng `SurfaceTool`) gắn vào các khớp `Node3D`; chưa cần rig xương. Mặt trước là −Z, gốc ở lòng bàn chân. Mô hình người dùng chung: `actors/human_model/human_model.tscn` (`HumanModel`).
- **Vật liệu** `shaders/toon.gdshader`: 3 bậc sáng (sáng, giữa, tối), bóng đổ cắt gọn, viền sáng ở mép quay về phía đèn. Nhân vật đặt `rim_strength` 0,5 và `band_high` 0,45 (phần sáng rộng hơn khối). Màu lấy từ `albedo`, không texture; sáng tối do đèn của cảnh lo, không tô vào màu.
- **Viền ngoài** 1 px do hậu kỳ vẽ ở chỗ chênh độ sâu. Vật không muốn viền (lá mỏng, hạt) thì đặt `outline = false` hoặc dùng vật liệu có `ROUGHNESS` dưới 0,5.
- Mỗi nhân vật khoảng 8–10 màu vật liệu. Vùng đổi màu được (tóc, da, áo) là vật liệu riêng ([dac-ta/nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 2).
- **Kẻ địch nhận ra bằng dáng trước, màu sau:** hai loại quái cùng Hồi không trùng dáng. Quái đánh xa có điểm nhấn dễ thấy từ xa (mũ, cung).
- Quái tinh anh: cùng mô hình, to hơn 14–22%, đổi màu (thiết kế ghi đổi màu bằng shader), thêm một món đọc được từ xa: sừng, gai, cờ, cây sáo. Đổi màu bằng `ActorModel.tints`: tên vật liệu gốc → màu (S14). Thủy tặc tinh anh của S4 vẫn dùng `materials`: tên → vật liệu thay hẳn.

**Người chơi** (S12A, QĐ-049): mỗi xuất thân một vẻ ngoài, bản nam và bản nữ; bảng tả từng người ở [dac-ta/nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 2.

- Nhận ra bằng bóng trước, màu sau, như kẻ địch: mỗi người một nét đọc được từ góc camera của game (áo choàng rách, giáp vai, đĩa bát quái, cà sa, mũ có tai, gông cổ). Chi tiết ở lưng và trên đầu quan trọng hơn ở mặt, vì camera nhìn từ trên xuống.
- Mười hai cảnh dựng bằng `tools/art/build_outfits.gd`, dùng bộ khối của `outfit_kit.gd` (vạt áo, tóc, còng, chuỗi hạt…). Dựng lại: `<godot> --headless --path . --script tools/art/build_outfits.gd`. Lệnh ghi đè cả mười hai; đã sửa tay cảnh nào trong editor thì bỏ dòng của nó trong `_initialize()` trước.
- Mỗi node con trùng tên một khớp của `HumanModel`. Không thêm khớp mới: vạt dài, áo choàng, bím tóc gắn vào khớp có sẵn để đung đưa theo.
- Vật liệu muốn đổi theo bộ màu thì đặt đúng tên trong bảng dưới (`robe`, `robe_dark`, `pants`, `rope`, `hair`, `skin`, `tie`, `straw`); tên khác thì giữ màu.

**Mô hình gốc** của `HumanModel`, cũng là nền cho NPC và quái: tử tù mặc Áo Tử Tù ([dac-ta/nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 1): áo gai thô trắng ngà, gấu sờn, thắt dây thừng, tóc dài buộc lỏng, dép rơm, đốm sao sáng ở ngực (`shaders/star_glow.gdshader`, nhịp chậm). Dáng trung tính (bạn chọn 24/12/2026). Màu vật liệu đề xuất (24/12/2026), viết theo sRGB:

| Vật liệu | Màu | Vật liệu | Màu |
|---|---|---|---|
| Da | (0,87; 0,68; 0,53) | Quần | (0,46; 0,42; 0,37) |
| Tóc | (0,16; 0,12; 0,12) | Dây thừng | (0,72; 0,60; 0,38) |
| Áo | (0,78; 0,73; 0,61) | Dép rơm | (0,67; 0,56; 0,34) |
| Áo, chỗ tối | (0,50; 0,45; 0,37) | Dây buộc tóc | (0,56; 0,24; 0,20) |
| Mắt | (0,10; 0,07; 0,07) | Đốm sao | (0,78; 0,90; 1,00), sáng ×2,5 |

**Bộ màu lúc tạo nhân vật** (S8, đề xuất 27/12/2026): sáu `PaletteData` trong `data/palettes/`, mỗi bộ đổi cả áo, quần, thắt lưng, dây buộc tóc, tóc, da, dép. Mắt và đốm sao giữ nguyên. Chỉnh màu ngay trong Inspector; ba màu dễ nhận nhất:

| Bộ màu | Áo | Áo, chỗ tối | Dây buộc tóc |
|---|---|---|---|
| Màu gốc (`pal_vai_tho`) | Giữ màu của từng bộ đồ | | |
| Khói Lam | (0,64; 0,74; 0,82) | (0,39; 0,47; 0,57) | (0,27; 0,43; 0,60) |
| Nghệ Vàng | (0,88; 0,68; 0,34) | (0,60; 0,41; 0,20) | (0,60; 0,22; 0,17) |
| Ngọc Bích | (0,58; 0,79; 0,69) | (0,29; 0,50; 0,47) | (0,85; 0,66; 0,30) |
| Sen Hồng | (0,89; 0,65; 0,66) | (0,60; 0,36; 0,42) | (0,74; 0,32; 0,42) |
| Sương Bạc | (0,85; 0,86; 0,85) | (0,56; 0,60; 0,67) | (0,34; 0,50; 0,62) |

**Kẻ địch của S4** (đề xuất 26/12/2026), đều dùng mô hình người chung:

- **Thủy tặc:** khăn đỏ quấn đầu, đuôi khăn thả sau gáy, râu, áo cộc hở tay, đai đỏ, đao bản rộng ở tay phải. Nhìn từ xa thấy khăn và đai đỏ trước.
- **Thủy tặc tinh anh:** cùng mô hình, to hơn khoảng một phần mười, áo tím sẫm, khăn và đai màu hổ phách.
- **Lính Chấp Pháp:** mũ sắt chóp nhọn có chòm lông trắng, giáp ngực và giáp vai, ống tên sau lưng, cung ở tay trái. Nhìn từ xa thấy mũ và cây cung trước.

| Vật liệu | Thủy tặc | Thủy tặc tinh anh | Vật liệu | Lính Chấp Pháp |
|---|---|---|---|---|
| Áo | (0,45; 0,35; 0,26) | (0,33; 0,23; 0,31) | Áo | (0,17; 0,32; 0,40) |
| Áo, chỗ tối | (0,29; 0,22; 0,19) | (0,20; 0,15; 0,18) | Áo, chỗ tối | (0,10; 0,20; 0,27) |
| Khăn, đai | (0,53; 0,19; 0,17) | (0,80; 0,50; 0,22) | Mũ, giáp | (0,50; 0,54; 0,55) |
| Da | (0,76; 0,54; 0,41) | (0,70; 0,47; 0,35) | Viền giáp, đai | (0,76; 0,58; 0,33) |
| Quần | (0,24; 0,35; 0,37) | (0,27; 0,27; 0,33) | Quần; giày | (0,20; 0,21; 0,25); (0,20; 0,16; 0,17) |

**Bốn loài của S14** (đề xuất 02/01/2027). Ảnh so cả sáu loài và sáu tinh anh: [ke-dich-hoi-1.png](anh/ke-dich-hoi-1.png), vẽ bằng bộ xử lý nên màu và viền chỉ gần giống trong game.

- **Lau Lang:** sói gầy, bờm và lưng cắm cọng lau khô, mõm dài, mắt hổ phách. Nhìn từ xa thấy lưng tua tủa và đuôi rậm trước.
- **Độc Thiềm:** cóc bè, to ngang, họng phồng lên trước khi phun, lưng đầy nốt sần, vài nốt phát sáng xanh vàng. Đi bằng cách nhảy.
- **Thủy Mãng:** cổ ngóc lên, thân dài uốn theo quãng đã trườn, vây đỏ gạch dọc cổ. Nhìn từ xa thấy cái thân dài trước.
- **Thủy quỷ:** dáng người còng, tay dài thõng trước gối, tóc đen che mặt, áo rách màu rêu nhạt, rong bám vai. Đi như trôi, hơi dập dềnh.

| Loài | Màu chính | Tinh anh đổi thành | Món thêm |
|---|---|---|---|
| Lau Lang | Lông (0,50; 0,44; 0,33), bờm (0,27; 0,24; 0,21), cọng lau (0,80; 0,68; 0,38) | Lông bạc (0,66; 0,68; 0,70), bờm (0,30; 0,33; 0,40), mắt đỏ cam | Ba gai xương trên lưng, to ×1,18 |
| Độc Thiềm | Da (0,35; 0,40; 0,22), bụng (0,76; 0,70; 0,46), nốt (0,62; 0,36; 0,50) | Da tím (0,33; 0,20; 0,36), nốt vàng (0,72; 0,50; 0,18) | Sừng và gai, ×1,22 |
| Thủy Mãng | Vảy (0,16; 0,34; 0,37), bụng (0,72; 0,74; 0,58), vây (0,72; 0,36; 0,25) | Vảy đen (0,13; 0,13; 0,17), vây vàng (0,86; 0,63; 0,20) | Một sừng, ×1,2 |
| Thủy quỷ | Áo (0,50; 0,60; 0,57), da (0,55; 0,70; 0,62), tóc (0,07; 0,10; 0,11) | Áo đỏ sẫm (0,50; 0,13; 0,16), da nhợt (0,72; 0,78; 0,76) | Cây sáo xương trong tay, ×1,14 |
| Lính Chấp Pháp | Bảng trên | Áo xanh đậm (0,13; 0,15; 0,34), giáp vàng (0,76; 0,60; 0,28), chòm lông đỏ | Lá cờ lệnh đỏ sau lưng, ×1,15 |

- Mô hình dựng bằng `tools/art/build_beasts.gd`, động tác bằng `tools/art/build_beast_moves.gd`; chạy lại thì ghi đè, nên sửa tay trong editor rồi thì đừng chạy nữa. Màu tinh anh sửa trong scene tinh anh.
- **Soát dáng không cần mở game:** `tools/art/pose_sheet.gd` vẽ dáng ra PNG bằng bộ xử lý. Mỗi ô ghi scene, dáng (`idle`, `walk`, `run` hoặc tên động tác), khung, góc nhìn:

```text
<godot> --headless --path . --script tools/art/pose_sheet.gd -- --out=dang.png --columns=3 "res://actors/enemies/lau_lang/lau_lang.tscn|run|40"
```

**Boss Hà Bá** (S5-08, đề xuất 26/12/2026), mô hình riêng `actors/enemies/ha_ba/ha_ba_model.tscn` (`HaBaModel`):

- **Dáng:** thân người lưng gù, đầu cá sấu hàm mở được, hai râu dài, vây lưng, tay có vuốt, từ hông trở xuống là đuôi rắn bảy khúc. Cao khoảng 2,6 m, gấp rưỡi người chơi. Nhìn từ xa thấy đuôi và hàm trước.
- **Chuyển động bằng code:** thở, đầu lắc, đuôi uốn sóng theo quãng trườn và văng ra ngoài khi quay người. Chiêu thì khóa góc khớp như người.
- **Phase 2:** vằn trên ngực và dọc đuôi sáng lên (nhóm `ha_ba_marks`).
- Nước của chiêu dùng dải màu nước của bảng màu, không dùng trắng sáng hay đỏ sáng; vòng báo trên đất thì đỏ, vì hai chiêu có vòng đều là đòn đỏ.

| Vật liệu | Màu | Vật liệu | Màu |
|---|---|---|---|
| Da (`skin`) | (0,20; 0,38; 0,40) | Vuốt, răng, sừng (`bone`) | (0,84; 0,80; 0,66) |
| Vảy lưng (`scale_dark`) | (0,115; 0,225; 0,28) | Trong miệng (`maw`) | (0,40; 0,16; 0,18) |
| Bụng (`belly`) | (0,68; 0,69; 0,52) | Rong bám (`weed`) | (0,33; 0,45; 0,22) |
| Vây (`fin`) | (0,62; 0,42; 0,24) | Mắt, vằn sáng (`eye`, `mark`) | Phát sáng, dùng `star_glow` |

**Đạo cụ của S5:** hồ lô (`art/props/ho_lo.tscn`) và linh phù (`linh_phu.tscn`) nằm sẵn trong tay trái người chơi, animation bật tắt; Linh Đài (`objects/linh_dai/`) là trụ đá có bốn bia nhỏ và một ngọn lửa xanh ngọc, chưa thắp thì không có lửa; Tàn Niệm (`objects/tan_niem/`) là đốm lửa bay bồng bềnh trên một vòng sáng; cửa sương (`objects/fog_gate/`) là hai lớp màn sương, đóng thì dày lên.

**Đạo cụ của S10** (đề xuất): Lò Rèn (lò đá có ống khói và than hồng, đe trên gốc cây), Đan Phòng (đỉnh ba chân trên bếp lửa, bàn bày hũ thuốc), sạp hàng có mái, đèn và người bán; điểm hái Linh Chi, Huyết Sâm, Tẩy Tủy Thảo và mỏ sắt, hái rồi thì phần cây hoặc quặng biến mất, gốc còn lại; đồ rơi là một đốm sáng, có vật phẩm truyện thì thêm cột sáng vàng. Đều dựng bằng khối trong scene của nó.

## 4. Animation

| Animation | Cách làm | Ghi chú |
|---|---|---|
| `idle` | Code trong `HumanModel`: thở, đầu nhìn quanh nhẹ | |
| `run` (chậm thì thành đi bộ) | Code trong `HumanModel`: bàn chân đi theo đường của một bước, góc đùi và gối tính ngược lại cho chân với tới đất; đổ người, vung tay | Một chu kỳ 2,4 m khi chạy (`stride_length`), 1,3 m khi đi chậm (`walk_stride`). Bàn chân chạm đất đứng yên: đo được trượt 2,0–2,5% quãng đường ở 1–5 m/giây |
| `attack1`, `attack2`, `attack3`, `charge`, `charge_attack`, `counter_attack`, `execution`, `dodge`, `dodge_back`, `hurt`, `dead` | AnimationPlayer khóa góc khớp trong Godot (QĐ-026); thư viện `actors/player/player_animations.tres` | Bản tạm của S3-09 và S4, đủ để thử nhịp. Thời lượng theo bảng thông số đòn. `charge` chỉ khóa nửa người trên nên chân vẫn bước |
| Kẻ địch: `hurt`, `stagger`, `executed`, `dead` | Như trên; thư viện chung `actors/enemies/enemy_animations.tres` | `executed` khớp từng khung với `execution` của người chơi |
| Kẻ địch: `slash`, `stab` của Thủy tặc; `shoot`, `kick` của Lính Chấp Pháp | Như trên; mỗi loài một thư viện trong thư mục của nó | Tư thế chuẩn bị giữ tới lúc chớp báo rồi mới ra đòn |
| Lau Lang, Độc Thiềm, Thủy Mãng: `idle`, `run` | Code trong `BeastModel`, `SerpentModel`: bàn chân khóa vào mặt đất rồi tính ngược góc khớp; thân rắn đi đúng vệt của đốt trước | S14. Bàn chân chạm đất dời 0 mm ở mọi tốc độ, cả lúc rẽ, lùi, bị đẩy; thân rắn lệch ngang 9–13% quãng trườn (`test_beasts`) |
| Lau Lang, Độc Thiềm, Thủy Mãng: các đòn, `hurt`, `stagger`, `executed`, `dead` | AnimationPlayer khóa góc khớp; mỗi loài một thư viện riêng | S14. Bản tạm. Thủy quỷ dùng thư viện chung cho bốn động tác sau |
| `drink`, `nhat_thiem`, `cast`, `rest` | Như trên, trong thư viện của người chơi | S5. Bí Kỹ mỗi chiêu một animation, tên theo Bí Kỹ. `drink` chỉ khóa nửa người trên nên vẫn bước được |
| Hà Bá: `quat_duoi`, `vo`, `phun`, `lan`, `song`, `quat_duoi_nhanh`, `vo_nhanh`, `xoay`, `roar`, `stagger`, `executed`, `dead` | Như trên; thư viện `actors/enemies/ha_ba/ha_ba_animations.tres`, không dùng thư viện chung vì khác khớp | Bản tạm của S5. Hai cái có đuôi `_nhanh` là của combo |

- Thông số dáng (góc vung, độ nghiêng, độ cứng lò xo…) là biến `@export` của `HumanModel`, `HaBaModel`, chỉnh trong Inspector; không phải số cân bằng. Tóc, đuôi dây thừng, hai vạt áo chạy theo lò xo nên có quán tính khi đổi hướng và dừng.
- Animation không chia hướng: mô hình xoay về hướng đánh rồi chạy một animation duy nhất. Tên animation theo [quy-uoc.md](quy-uoc.md), mục 1.
- **Đòn đánh:** AnimationPlayer quyết định mỗi tư thế giữ bao lâu theo bảng ở [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 4. Tư thế vung rõ nhất trùng khung hiệu lực.
- **Đòn của quái:** tư thế chuẩn bị phải đọc được từ xa, kéo dài ít nhất 0,4 giây ([dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 13).

## 5. Khối môi trường

- Mỗi mặt khối 48×48, lặp liền theo cả hai chiều.
- Mặt trên và mặt bên vẽ riêng; mặt bên tối hơn mặt trên một bậc, để khối vẫn dễ đọc dù đèn thay đổi.
- Không vẽ bóng đổ cứng vào texture khối; bóng do đèn của cảnh tạo.
- **Không đặt mảng lớn hay chi tiết tương phản mạnh trong một ô:** lặp ô sẽ lộ thành lưới. Thử bằng cách lát mặt trên thành lưới 8×8. Khối phủ diện rộng bật `macro_variation` của shader toon (đất và cỏ 0,24; bùn, lau, đường đá 0,06–0,1): mảng sáng ngả vàng, mảng tối ngả xanh, vài mét một mảng.
- Khối dùng `shaders/toon.gdshader` qua `ShaderMaterial` (ảnh ở `albedo_texture`). `ground_uv` bật cho khối nền: mặt trên lấy ảnh theo vị trí trên mặt đất, nên hoa văn vẫn liền khi khối bị xoay. Nước dùng `shaders/water.gdshader`, cỏ và lá dùng `shaders/foliage.gdshader`.
- Tên khối trong MeshLibrary: `<chất liệu>_<số>`.
- **Ảnh khối và mesh của đầm do script vẽ** (QĐ-023), trong `tools/art/`. Mỗi khối một ảnh PNG 48×96 cùng tên trong `art/environment/marsh/`: nửa trên là mặt trên, nửa dưới là mặt bên. Dựng lại sau khi sửa bảng màu hay script, từ thư mục gốc dự án, ba lệnh theo thứ tự (`<godot>`: [kiem-thu.md](kiem-thu.md), mục 7):

```text
<godot> --headless --path . --script tools/art/build_marsh.gd -- anh
<godot> --headless --path . --import
<godot> --headless --path . --script tools/art/build_marsh.gd -- khoi
```

  Dựng lại sẽ ghi đè ảnh PNG, `marsh_blocks.tres` và các mesh `.tres`, kể cả chỗ đã sửa tay. Muốn vẽ tay một ảnh thì xóa dòng của ảnh đó trong `build_all()` của `marsh_textures.gd` trước (giữ nguyên danh sách `NAMES`), rồi vẽ đè lên file PNG, giữ kích thước 48×96. Scene của đồ vật (`den_long_01.tscn`…) viết tay, không bị ghi đè.
- MeshLibrary của đầm là `art/environment/marsh/marsh_blocks.tres`, có 21 khối (S1-09, S2-07). ID là số GridMap ghi vào cảnh, nên không đổi ID của khối đã dùng. "Nền" là tầng y = −1, mặt trên khối là mặt đất (y = 0); "trên nền" là tầng y = 0. Hướng ghi cho khối chưa xoay:

| ID | Khối | Là gì | Tầng | Hướng, ghi chú |
|---|---|---|---|---|
| 0 | `dat_01` | Đất cỏ | Nền | |
| 1 | `bun_01` | Bùn | Nền | |
| 2 | `nuoc_01` | Nước | Nền | Mặt nước thấp hơn đất 0,35 m, đáy sâu 0,9 m. Chặn người đi bằng khối vô hình cao 1 m trên mặt đất, nên đừng đặt gò sát nước. Tên bay ở độ cao 1,2 m nên qua được; đạn nào bay thấp hơn 1 m thì bị chặn |
| 3 | `mep_nuoc_01` | Bờ thẳng | Nền | Nước ở phía +z. Đứng được trên phần đất, phần nước bị chặn (cả ID 8, 9) |
| 4 | `lau_01` | Đất phủ lau khô | Nền | |
| 5 | `van_go_01` | Cầu ván trên nước | Nền | Ván dài theo trục x |
| 6 | `da_01` | Đá: tường, viền cảnh | Trên nền | Xếp chồng được |
| 7 | `dat_doc_01` | Dốc đất 45°, cao 1 ô trên 1 ô | Trên nền | Phía cao là −z; dùng chung ảnh với `dat_01` |
| 8 | `mep_nuoc_02` | Góc bờ lồi | Nền | Nước ở phía +x và +z |
| 9 | `mep_nuoc_03` | Góc bờ lõm | Nền | Nước chỉ ở góc +x +z |
| 10 | `da_lat_01` | Đường đá lát | Nền | |
| 11 | `da_bac_01` | Bốn bậc đá lên 1 ô | Trên nền | Đi lên về phía −z; va chạm là mặt dốc |
| 12 | `van_go_02` | Như ID 5, thêm cọc | Nền | Cọc ở đầu +x |
| 13 | `coc_go_01` | Hàng rào cọc gỗ | Trên nền | Dài theo trục x |
| 14 | `co_01` | Cỏ thấp | Trên nền | Đặt trên ô đất; không va chạm |
| 15 | `co_02` | Cỏ cao, hoa dại | Trên nền | Như trên |
| 16 | `sen_01` | Lá sen | Trên nền | Đặt trên ô nước |
| 17 | `sen_02` | Lá sen và hoa | Trên nền | Như trên |
| 18 | `co_vien_01` | Viền cỏ phủ một cạnh | Trên nền | Đặt trên ô đường, bùn, lau; cỏ ở phía +z |
| 19 | `co_vien_02` | Viền cỏ phủ hai cạnh kề | Trên nền | Cỏ ở phía +x và +z |
| 20 | `co_vien_03` | Viền cỏ ở một góc | Trên nền | Cỏ ở góc +x +z |

- **Sàn đấu trường Hà Bá** (`san_ha_ba.tres`, va chạm `san_ha_ba_va_cham.tres`): một mesh tròn xoay bán kính 12 m, đảo đá lát ở giữa, vòng ngoài trũng thành lòng nước. Dựng bằng `tools/art/build_arena_floor.gd` theo `ArenaFloor.PROFILE`; ghi đè cả hai file. Mép sàn phải lên gần bằng mặt đất trước bán kính 11,7 m: thấp hơn 0,1 m là nền đất quanh đó chặn người chơi lại, đánh xong không đi ra được (đã vấp, sửa ở S13). `test_boss_flow` kiểm:

```text
<godot> --headless --path . --script tools/art/build_arena_floor.gd
```

- **Vật trang trí** (`art/environment/marsh/`, trừ hai scene cuối):
  - Bụi lau `bui_lau_01.tscn` (cao), `bui_lau_02.tscn` (thấp): lá mỏng và thân có bông, lay theo gió, không viền. Lá luôn quay mặt về camera nên xoay bụi thế nào cũng được.
  - Đèn lồng `den_long_01.tscn`: cột gỗ, đèn treo đung đưa (`Sway`), một `OmniLight3D` trong nhóm `lamp_lights` tầm 4,5 m.
  - Thuyền `thuyen_01.tscn`: gốc ở mặt nước (y = −0,35), mũi hướng +x, bập bềnh.
  - Cây liễu `lieu_01.tscn`: cao khoảng 4,5 m, chỉ thân cây có va chạm.
  - Bông lau bay `vfx/bong_lau.tscn`: `GPUParticles3D` phủ khu 36×36 m quanh node, trong nhóm `ambient_particles`.
  - Sương mặt nước `vfx/suong_nuoc.tscn`: đặt `size` vừa vùng nước; trùm lên cỏ thì cỏ bạc màu.

- **Vật của Mở đầu** (S12C, đề xuất; `art/environment/prologue/`): cổng sắt, lan can đá, cột lửa, bệ chém, giá tang vật, bàn rượu, cáo thị, sổ trảm, hòm gỗ, quan tài và nắp. Dựng bằng `tools/art/build_prologue.gd`. Hai khu dùng lại khối của đầm; khối và đồ vật bản cuối làm ở S15-01.

## 6. Ánh sáng và hậu kỳ

Cảm giác cần đạt: trời sáng trên đầm (bạn chọn 24/12/2026, thay "sương sớm" của S2-01). Giá trị dưới đây là đề xuất, đang dùng trong `levels/test/test_marsh.tscn` ở mức đồ họa Chuẩn; mức Thấp bớt những gì: [kien-truc.md](kien-truc.md), mục 16.

| Thành phần | Giá trị đề xuất (25/12/2026) | Ghi chú |
|---|---|---|
| Tonemap | Linear; chỉnh màu: tương phản 1,06, bão hòa 1,12 | Giữ màu ảnh khối gần như lúc vẽ |
| Glow | Bật, `glow_intensity` 0,5, ngưỡng HDR 1,0 | Chỉ chỗ sáng hơn 1 mới tỏa: đốm sao ở ngực, giấy đèn lồng, đốm nắng trên nước |
| Sương | Exponential, mật độ 0,001, màu (0,76; 0,83; 0,88); sương sát đất dưới 0,3 m (`fog_height_density` 0,15); không phủ bầu trời | Có ở cả hai mức đồ họa |
| Sương mặt nước | Sương thể tích, `volumetric_fog_density` 0, chỉ có trong khối `suong_nuoc.tscn` (`shaders/mist.gdshader`): dải mỏng nằm ngang màn hình, phủ khoảng 40% mặt nước, trôi chậm | Chỉ mức Chuẩn |
| Tilt-shift | Nét trong khoảng 4 m trước và sau nhân vật, mờ dần trong 4,5 m tiếp theo, độ mờ 0,045 (nhóm Tilt-shift của `CameraRig`) | Chỉ mức Chuẩn; `CameraAttributesPractical` |
| Đèn chính | `DirectionalLight3D` màu (1; 0,92; 0,76), năng lượng 1,5, chiếu từ phía nam lệch tây, cao khoảng 52°: trên – trái – trước màn hình. Bóng Orthogonal | Mặt trên khối ở bậc sáng, mặt nam (trái màn hình) bậc giữa, mặt đông (phải) bậc tối |
| Ánh sáng môi trường | Màu (0,60; 0,72; 0,92), năng lượng 0,65 | Vùng tối chỉ nhận ánh trời nên ngả lam |
| Bầu trời | `ProceduralSkyMaterial`: đỉnh (0,52; 0,66; 0,85), chân trời (0,78; 0,84; 0,88), mặt đất (0,45; 0,50; 0,40) | Chỉ thấy khi camera perspective |
| Bóng mây | `cloud_shadow` 0,35 của `LevelLook`: mảng tối lớn trôi chậm trên mặt đất và mặt nước | Trong nhà đặt 0 |
| Đèn lồng | `OmniLight3D` màu (1; 0,72; 0,40), năng lượng 1,2, tầm 4,5 m, chia bậc như đèn chính | |
| Dựng hình pixel | Ảnh cao 540 px; viền tối 0,55 và ánh mép 0,3 (`pixel_edges`); dither Bayer 4×4, 24 mức, độ mạnh 0,4; vignette 0,22; hạt nhiễu 0,018 (`pixel_screen`) | `camera/pixel_view.tscn`; F12 bật tắt để so ([kiem-thu.md](kiem-thu.md), mục 4) |

## 7. UI

- Phong cách giấy cuộn, lụa, viền mực tàu; tiêu đề thư pháp Hán – Việt (thiết kế).
- **Font pixel đủ dấu tiếng Việt** (S2-05, QĐ-022): **Galmuri11**, giấy phép SIL OFL 1.1 ([CREDITS.md](../CREDITS.md)). Thử bằng `levels/test/test_font.tscn`: không thiếu glyph.
  - Chữ thân 24 px (cỡ mặc định của Theme) · đề mục 36 px (`HeadingLabel`) · tiêu đề 48 px (`TitleLabel`).
- Font pixel chỉ dùng ở cỡ gốc nhân số nguyên: với Galmuri11 là bội số của 12. Cỡ khác làm nét chữ to nhỏ không đều. Khi nhập font: Antialiasing None, Hinting None, Subpixel Positioning Disabled.
- Thiết kế cho 1080p; thử đọc trên màn laptop thật.
- So sánh chỉ số: tăng màu xanh kèm ↑, giảm màu đỏ kèm ↓.
- Nút đang được chọn bằng tay cầm có viền sáng rõ.
- **Khung giấy cuộn** (S7-07, đề xuất): bức trướng treo, trục gỗ trên dưới bịt đầu sơn đỏ, nẹp lụa chàm, mặt giấy ngà có đường viền mực; chữ mực tàu, đề mục và dòng cần để ý màu son. Nút là miếng giấy sẫm: đang chọn thì nền son viền cam, đang nhấn thì nền mực, tắt thì nhạt. Chú thích nền mực, chữ sáng.
  - Chín ảnh 9-slice trong `art/ui/` (`khung_cuon`, `khung_chu_thich`, `nut_giay*`, `con_truot*`), vẽ bằng script theo bảng màu chính; dựng lại: `<godot> --headless --path . --script tools/art/build_ui.gd`. Sửa thẳng PNG cũng được, nhưng chạy lại script là mất.
  - Mọi cặp chữ và nền có độ tương phản từ 4,5 trở lên (`test_menus` đo).
- **Tinh Đồ** (S8-07, đề xuất): nền trời đêm có dải sông sao, tinh bàn đồng có vạch chia, tám icon thuộc tính xếp vòng tròn theo thứ tự chuẩn, bắt đầu từ đỉnh. Ngôi đang chọn có vòng sáng; điểm vừa thêm màu cam. Bảng chỉ số bên phải vẫn là khung giấy cuộn.
  - Icon 16×16 (`icon_<thuộc tính>.png`), nền 960×540 và tinh bàn, mọi màu lấy từ bảng màu; dựng lại: `<godot> --headless --path . --script tools/art/build_star_chart.gd`.
  - Hình của tám icon: khúc xương (Căn Cốt), mắt mở (Thần Thức), ngọn núi (Nại Lực), nắm đấm (Lực Đạo), lông vũ (Thân Pháp), sách mở (Ngộ Tính), hoa sen (Tín Niệm), đồng tiền (Cơ Duyên).
- **Icon món đồ** (S9, đề xuất): 36 icon 16×16 vẽ bằng `tools/art/build_items.gd`, màu lấy từ bảng màu. Phép, Bí Kỹ, pháp bảo, đan mỗi món một hình; vũ khí theo loại, giáp theo ô, ngọc bội và pháp khí dùng chung một hình. Vẽ riêng từng món ở Giai đoạn 3.
  - S10 thêm 17 icon: nguyên liệu, các đan mới, dược dẫn, vật phẩm nâng cấp hồ lô, bốn loài quái cho Vạn Thú Lục; nguyên liệu cùng loại khác phẩm dùng chung một hình.
  - S11 thêm 4 icon: ba loại nhiệm vụ (chủ tuyến, huynh đệ, phụ tuyến) và thủy quỷ.
  - S13 thêm 6 icon hiệu ứng trạng thái, mỗi cái một hình và một màu: khiên nứt đôi (phá giáp), đầu lâu xanh (trúng độc), bông tuyết (hàn băng), ngọn lửa (thiêu đốt), tảng đá nảy trên đất nứt (chấn động), giọt máu (chảy máu).
- **Chân dung** (S11-09, đề xuất): sáu ảnh 48×48 trong `art/portraits/` (S12C thêm Đăng Nhi, Lão Tù), vẽ bằng `tools/art/build_portraits.gd`, màu lấy từ bảng màu; khung thoại phóng 4 lần. Bản tạm, chỉ để phân biệt người nói.
- **Vũ khí trên tay** (S9, đề xuất): năm mô hình theo loại (kiếm, đại đao, côn, thương, song đoản đao) trong `art/weapons/`; tay không thì không cầm gì. Bản tạm bằng khối đơn giản.
- **HUD** (S5, S9, S12A, đề xuất): ba thanh ở góc trái trên, biểu tượng kiểu né cạnh thanh Thể Lực, hàng buff ngay dưới, rồi thanh tích hiệu ứng trạng thái mỗi hiệu ứng một dòng (S13); bảng gợi ý phím ở mép trái; ô hồ lô và ô Pháp ở góc trái dưới, vũ khí và Bí Kỹ ở góc phải dưới, mỗi ô có tên phím và con số; bản đồ nhỏ ở góc phải trên, rồi tới Linh Thạch, nhiệm vụ đang theo dõi, đồ vừa nhặt; thanh boss ở giữa đáy; vòng chọn hiện giữa màn hình khi giữ Pháp. Icon là PNG 16×16 trong `art/ui/`, bản tạm; sửa thẳng file PNG.
- **Bản đồ nhỏ và dấu chỉ đường** (S12A, đề xuất): hình học đơn giản viền mực, vẽ bằng code. Vàng là việc phải làm, xanh ngọc là Linh Đài, cam là trạm, xanh da trời là lối đi, tím là Tàn Niệm; mỗi loại còn khác nhau ở hình, để không chỉ dựa vào màu. Nền lấy màu từ vật liệu của khối.

- **Tranh truyện** (S12C, đề xuất): chín tranh 528×298 trong `art/story/` (sáu của phim mở đầu, ba của cảnh sao rơi), vẽ bằng `tools/art/build_story.gd`, màu lấy từ bảng màu, rộng hơn khung hình một chút để lia chậm. Bản tạm, thay bằng tranh vẽ ở S15-02.

## 8. Hiệu ứng

- Chớp trắng khi trúng đòn 0,08 giây; báo đòn (`Telegraph`) là tia sáng bốn cánh ở vũ khí, luôn vẽ đè lên thân địch: trắng 0,25 giây, đỏ 0,4 giây và dài hơn, kèm vòng tròn trên đất cho đòn diện rộng ([dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 12–13). Trên mô hình 3D, chớp là tham số `flash` riêng từng vật của `toon.gdshader`, đổi qua component `HitFlash`; vật liệu khác không chớp.
- Vệt chém (`SlashTrail`): dải lưỡi liềm mép cứng, lõi `nuoc_5`, rìa `nuoc_4`, dài rộng đúng bằng vùng chém. Đòn bổ dọc vẫn nghiêng 68°, vì dựng đứng 90° thì nhìn từ sau lưng hoặc từ trước mặt không thấy gì.
- Chỗ trúng (`HitImpact`): ngôi sao tám tia `den_2`, 0,05 giây; hạt văng màu theo chất liệu.
- Tụ lực đầy: nhân vật lóe xanh ngọc một lần.
- Né Chuẩn: người lóe xanh lam và một vệt sáng xanh quét quanh chỗ vừa né (`DodgeRing`), cùng kiểu vẽ với vệt chém; tan hết đúng lúc thời gian hết chậm.
- Địch đang choáng: người nhấp nháy màu hổ phách `den_1` chừng nào còn Đoạt Mệnh được.
- Chiêu nước của Hà Bá: tia nước, sóng, xoáy là mesh có shader riêng (`water_jet`, `wave`, `whirl`), mép cắt gọn theo bậc như các hiệu ứng khác; vòng báo (`WarningRing`) ôm theo mặt đất và mặt nước, đầy dần tới lúc đánh rồi chớp.
- Vệt chém của quái màu đất, để không lẫn với vệt xanh ngọc của người chơi. Mũi tên có vệt sáng vàng nhạt phía sau và to hơn thật 1,7 lần, vì đúng tỉ lệ thì mỏng hơn 1 pixel.
- Hạt (tia lửa, bụi, nước, bông lau): quad nhỏ 0,03–0,06 m, thành 1–3 pixel trên ảnh dựng; không làm mờ, màu lấy từ bảng màu. Dùng lại `GPUParticles3D`.
- Phẩm vũ khí: shader viền sáng theo màu phẩm (Giai đoạn 3).

## 9. File và nhập vào Godot

- Mô hình dựng trong Godot nằm cùng scene của nó (`actors/human_model/`, sau này `actors/enemies/<loài>/`). Sau này dùng Blender (QĐ-026) thì file glTF nằm trong `art/characters/` hoặc `art/enemies/` ([kien-truc.md](kien-truc.md), mục 2).
- Đạo cụ cầm tay nằm trong `art/props/`, gốc ở chỗ tay nắm.
- Vũ khí là một scene trong `art/weapons/`: gốc ở chỗ tay nắm, lưỡi dọc theo −Z. Gắn làm con của khớp `WristR`.
- Ảnh khối của đầm có gốc là script trong `tools/art/` (mục 5). Ảnh vẽ tay (icon, UI): file gốc `.aseprite` hoặc `.pxo` và PNG xuất ra nằm cùng thư mục trong `art/`. Tên file `snake_case`, không dấu.
- Thiết lập nhập ảnh: Lossless, không mipmap, filter Nearest ([SETUP.md](SETUP.md), mục 10.5).
- Asset mua hoặc thuê: kiểm tra đúng mật độ pixel và hợp bảng màu; ghi vào [CREDITS.md](../CREDITS.md) ngay lúc thêm; lưu giấy phép.

## 10. Kiểm tra trước khi đưa asset vào game

- [ ] Ảnh khối đúng kích thước (48×96) và mật độ pixel (48 px = 1 m); lát 8×8 không lộ lưới.
- [ ] Ảnh khối, UI, hạt chỉ dùng màu có trong bảng màu.
- [ ] Mô hình: mặt trước −Z, gốc ở lòng bàn chân, đúng tỉ lệ (người cao khoảng 1,65 m).
- [ ] Đã xem trong game ở góc camera thật, bật dựng hình pixel (F12), không chỉ trong trình vẽ.
- [ ] Chuyển ảnh xám vẫn tách được nhân vật khỏi nền.

## 11. Ảnh "ra chất" của cổng M0 (S2-08)

- Ảnh đầu tài liệu, `docs/anh/ra-chat-m0.png`: chụp ngày 25/12/2026 ở 1920×1080, mức đồ họa Chuẩn, cảnh `test_marsh`, nhân vật đứng trên cầu ván (−3,6; 0; 4,5). Camera và môi trường đúng như mục 1 và mục 6. Cảnh này chạy khoảng 140 FPS trên GTX 1650 ([nhat-ky/sprint-S02.md](nhat-ky/sprint-S02.md), mục 4).
- Đã chuyển ảnh xám để thử (mục 2): thân áo sáng 0,68–0,79, nền quanh nhân vật 0,46–0,59, vẫn thấy rõ nhân vật ở cầu ván, đường đá và bãi cỏ.
- Cùng góc nhìn, trước và sau khi làm S1-09, S2-01 đến S2-08:

![Trái: 24/12, khối tạm. Phải: 25/12](anh/truoc-sau.jpg)
