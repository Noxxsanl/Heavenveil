# Đặc tả: Nhân vật và tiến triển

> **Phạm vi:** S5 (Linh Đài, chết và Tàn Niệm), S8 (tạo nhân vật, đổi bảng màu, lên cấp ở Tinh Đồ, cảnh giới Điểm Tinh → Liên Tú, Thiên Phú, Tẩy Tủy Đan), S12A (màn tạo nhân vật một trang, vẻ ngoài theo xuất thân).
> **Nguồn:** [thiet-ke.md](../thiet-ke.md), mục "Xây dựng nhân vật kiểu Elden Ring" và "Bí kỹ, pháp thuật & thiên phú"; [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), S5 và S8.
> **Số liệu:** công thức và chỉ số dẫn xuất ở [du-lieu.md](../du-lieu.md), mục 5. Tên Thiên Phú, tên NPC trong tài liệu này là tên tạm.
> **Cập nhật:** 02/01/2027

## 1. Tạo nhân vật (S8-01)

Tất cả nằm trên **một trang** (QĐ-048 trong [quyet-dinh.md](../quyet-dinh.md)). Mọi thứ đã chọn sẵn, nên người vội chỉ cần bấm Bắt đầu.

| Cột | Có gì |
|---|---|
| Trái | Sáu xuất thân xếp dọc. Con trỏ tới người nào là chọn người đó; bấm Enter, A hoặc phím sang phải thì tới nút Bắt đầu |
| Giữa | Nhân vật đứng quay chậm, đúng mô hình trong game, chưa cầm vũ khí; ô tên và nút "Tên khác"; Quay lại, Bắt đầu |
| Phải | Lời giới thiệu, 8 thuộc tính, chỉ số lúc bắt đầu (Khí Huyết, Linh Lực, Thể Lực, Tải trọng, Phòng ngự), đồ khởi đầu; rồi bốn lựa chọn: Dáng (Nam, Nữ), Màu, Tín vật, Độ khó |

- Chọn sẵn: xuất thân đầu danh sách, dáng nam, Màu gốc, Linh Quả Tử, Tu Sĩ.
- Bấm Bắt đầu mới ghi vào `GameState`; Quay lại thì chưa mất gì.

| Xuất thân | ID | Cấp | Vũ khí | Pháp khí | Bí Kỹ hoặc phép | Phòng ngự |
|---|---|---|---|---|---|---|
| Kiếm Khách | `org_kiem_khach` | 8 | `wpn_thanh_phong_kiem` | — | `art_nhat_thiem` (lắp trên kiếm) | 34 |
| Võ Phu | `org_vo_phu` | 9 | `wpn_khai_son_dao` | — | `art_ba_dao_tram` | 35 |
| Đạo Sĩ | `org_dao_si` | 6 | `wpn_kiem_ngan` | `cat_phat_tran` | `spl_hoa_phu` | 32 |
| Tăng Nhân | `org_tang_nhan` | 7 | `wpn_thien_truong` | `cat_trang_hat` | `spl_kim_quang_ho_the` | 33 |
| Thợ Săn Yêu | `org_tho_san_yeu` | 5 | `wpn_song_doan_dao` | — | `art_huyet_anh` | 31 |
| Vô Căn | `org_vo_can` | 1 | `wpn_gay_go` | — | — | 27 |

- Thuộc tính khởi đầu: bảng CSV trong tài liệu thiết kế. Khí Huyết, Linh Lực, Thể Lực, Tải trọng: [du-lieu.md](../du-lieu.md), mục 5.3.
- Mọi xuất thân mặc **Áo Tử Tù** (`arm_tu_tu_than`, phòng ngự 6, nặng 4), vì Vô Danh mở đầu là tử tù. Giáp không đổi ngoại hình (thiết kế): người chơi trông thế nào là theo xuất thân, mục 2. Phòng ngự ở bảng trên = 20 + cấp + 6.
- Tới hết Giai đoạn 2 chỉ có bộ chiêu `kiem`: đại đao, côn, song đoản tạm dùng animation kiếm với số liệu riêng ([du-lieu.md](../du-lieu.md), mục 4.3). Đại đao và côn có bộ đòn riêng từ S12B (QĐ-052). Sáu Bí Kỹ mỗi cái một animation (S9).
- Nhân vật mới bắt đầu ở **Phàm Thai**, trong Mở đầu, tay không: vũ khí và pháp khí khởi đầu lấy lại ở giá tang vật, hồ lô nhặt dọc đường ([mo-dau.md](mo-dau.md), mục 3). Thắp ngôi sao đầu tiên thì lên Điểm Tinh (S12C).
- Chọn đi thẳng tới Gò Hoang, mở Thí Luyện hay "Đánh Hà Bá" thì bắt đầu ở **Điểm Tinh** với đủ đồ khởi đầu, như trước S12C.
- Vào game thì đồ khởi đầu mặc sẵn, phép khởi đầu lắp sẵn vào Tâm Khiếu và vòng chọn, Bí Kỹ theo vũ khí (S9).

**Tín vật** (chọn 1):

| Tín vật | ID | Tác dụng | Có hiệu lực từ |
|---|---|---|---|
| Linh Quả Tử | `key_linh_qua_tu` | +1 lượt hồ lô, dùng ngay khi tạo nhân vật | S8 |
| Huyết Ngọc Bội | `tsm_huyet_ngoc` | Ngọc bội +5% Khí Huyết, tự đeo vào ô ngọc bội | S8 (đeo sẵn; tháo, đổi được từ S9) |
| Túi 2.000 Linh Thạch | `con_tui_linh_thach` | Dùng thì nhận 2.000 Linh Thạch | S10 (khi có đồ tiêu hao) |
| Lệnh Bài Tán Tu | `key_lenh_bai_tan_tu` | Gọi một tán tu giúp đánh 3 lần | Giai đoạn 3; tới đó chỉ là vật phẩm truyện |
| Chìa Đá Cổ | `key_chia_da_co` | Mở sớm một cửa bí cảnh | Giai đoạn 3; tới đó chỉ là vật phẩm truyện |

S8 lưu lựa chọn vào `GameState.keepsake` và áp những gì đã có hệ thống; Túi Linh Thạch dùng được từ S10. Hai món còn lại, Lệnh Bài Tán Tu và Chìa Đá Cổ, chưa đưa ra chọn (QĐ-048); nhân vật cũ lỡ chọn thì vẫn giữ món đó trong túi.

**Tên**

- `LineEdit` tối đa 16 ký tự, gõ được tiếng Việt có dấu; bỏ khoảng trắng đầu và cuối; để trống thì dùng "Vô Danh".
- Nút "Tên khác" lần lượt đưa ra các tên gợi ý, riêng cho nam và nữ; dành cho tay cầm và khi bộ gõ tiếng Việt trục trặc. Hết vòng thì trở lại tên đã gõ, nên lỡ bấm vẫn lấy lại được.
- Đang gõ thì chuột rê qua nút khác không làm mất ô tên.

**Giữ nhân vật:** từ S12 mỗi nhân vật nằm trong một ô lưu ([luu-game-va-cai-dat.md](luu-game-va-cai-dat.md), mục 1). "Thí Luyện" và "Đánh Hà Bá" ở màn hình chính luôn dùng Kiếm Khách mặc định, và mỗi trận mới nhân vật này về lại cấp 8, để kết quả chơi thử của cổng M1 so được với nhau. Trong một trận thì vẫn thắp sao được; sổ ghi buổi chơi ghi lại từng lần lên cấp.

## 2. Vẻ ngoài và bộ màu (S8-02, S12A-03)

**Vẻ ngoài** đi theo xuất thân, mỗi xuất thân một bản nam, một bản nữ (QĐ-049). Nhìn bóng người là biết ai, chưa cần tới màu:

| Xuất thân | Dáng và đồ | Nam, nữ khác nhau |
|---|---|---|
| Kiếm Khách | Cao, thon; trường sam trắng lam, đuôi ngựa buộc cao, nửa tấm áo choàng rách, vỏ kiếm không | Vóc người, tóc mai |
| Võ Phu | To ngang; để trần một vai và hai tay, giáp vai sắt, bao tay da | Nam râu quai nón; nữ tóc tết bím, băng ngực |
| Đạo Sĩ | Gầy; đạo bào vàng nghệ, tay áo rộng, đĩa bát quái sau lưng | Nam râu dài, đạo quan; nữ hai búi tóc |
| Tăng Nhân | Đậm người; áo nâu, cà sa đỏ hở vai phải, chuỗi hạt lớn | Nam đầu trọc; nữ đội mũ ni |
| Thợ Săn Yêu | Mũ trùm lông thú có tai, khăn che nửa mặt, áo choàng ngắn, đai đeo túi | Nữ hai bím tóc trước ngực |
| Vô Căn | Vẫn bộ áo tử tù rách nhất, tóc xõa rối, gông sắt đứt xích còn trên cổ | Vóc người, tóc |

- Ai cũng sờn rách và còn đeo còng, vì Mở đầu họ đều là tử tù.
- Mười hai cảnh trong `actors/human_model/outfits/`, class `Outfit`; `HumanModel.wear()` thay hết mảnh của mô hình gốc bằng các mảnh này. Khớp và động tác vẫn là của `HumanModel`, nên mọi đòn đánh dùng chung được.
- Cách dựng và sửa: [phong-cach-art.md](../phong-cach-art.md), mục 3.
- Giới tính lưu ở `GameState.gender` (`nam`, `nu`), chỉ đổi vẻ ngoài và tên gợi ý, không đổi chỉ số hay lời thoại. Ô lưu từ trước S12A chưa có thì tính là `nam`.

**Bộ màu** là lựa chọn thêm, áp lên trên vẻ ngoài:

- Sáu `PaletteData` trong `data/palettes/`: Màu gốc (giữ nguyên màu của bộ đồ), Khói Lam, Nghệ Vàng, Ngọc Bích, Sen Hồng, Sương Bạc. Màu cụ thể: [phong-cach-art.md](../phong-cach-art.md), mục 3.
- Đổi màu bằng `ActorModel.recolor(colors)`: khóa là tên vật liệu gốc; vật liệu không có trong bộ màu thì giữ màu của nó. Nhờ vậy giáp vai, chuỗi hạt, còng tay không bị nhuộm theo.
- **Lưu ý:** vật liệu dùng chung cho mọi bản thể, nên `recolor()` nhân bản vật liệu trước khi gán.

## 3. Linh Đài (S5)

**Tương tác** với Linh Đài là nghỉ ngay, rồi mở menu. Lúc menu mở, người chơi ngồi xuống (trạng thái `Rest`): không nhận đòn, không nhận phím điều khiển, game không dừng. Chọn "Rời đi", hoặc bấm Esc hay B, thì đứng dậy. Lần đầu tương tác thì Linh Đài được thắp: phát `linh_dai_discovered`, lưu tên và đường dẫn level để truyền tống ([nhiem-vu-va-hoi-thoai.md](nhiem-vu-va-hoi-thoai.md), mục 9).

**Nghỉ làm gì:**

- Hồi đầy Khí Huyết, Linh Lực, Thể Lực; nạp đầy hồ lô.
- Phát `linh_dai_rested`: quái thường và tinh anh hồi sinh, kể cả con còn sống cũng về chỗ cũ và đầy máu; điểm thu thập thường hồi lại (S10); hàng của người bán có `restock = rest` được bổ sung (S10); tự lưu (S12).
- Ghi Linh Đài này là nơi hồi sinh.
- **Không** đặt lại: boss đã hạ, rương, lối tắt, Tinh Phách, Tàn Niệm đang nằm trên đất.

**Menu Linh Đài:**

| Mục | Từ sprint | Hiện khi |
|---|---|---|
| Thắp sao (lên cấp) | S8 | Luôn hiện |
| Đột phá | S9; ở S8 gọi bằng lệnh console `breakthrough` | Có vật phẩm `required_item` của cảnh giới kế tiếp |
| Tâm Khiếu (đổi phép) | S9 | Luôn hiện |
| Bí Kỹ (lắp Bí Kỹ) | S9 | Luôn hiện |
| Hồ lô (dược dẫn) | S10 | Có ít nhất một dược dẫn |
| Tẩy tủy | S9 | Có Tẩy Tủy Đan; ở S8 gọi bằng lệnh console `respec` |
| Truyền tống | S11 | Đã thắp ít nhất 2 Linh Đài |
| Rời đi | S5 | Luôn hiện |

## 4. Chết và Tàn Niệm (S5)

1. Khí Huyết về 0 → trạng thái Dead (animation 1,5 giây, `death_time`) → phát `player_died` → màn tối dần 1 giây (`death_fade_time`).
2. Toàn bộ Linh Thạch đang mang thành một **Tàn Niệm** tại vị trí an toàn cuối cùng: vị trí người chơi được ghi mỗi 0,5 giây (`safe_spot_interval`) khi đang đứng trên mặt đất. Chết trong đấu trường boss thì Tàn Niệm đặt ở điểm đánh dấu trước cửa sương ([ke-dich-va-boss.md](ke-dich-va-boss.md), mục 5).
3. Tàn Niệm cũ chưa nhặt **mất hẳn**. Chết khi đang mang 0 Linh Thạch thì không tạo Tàn Niệm mới, nhưng Tàn Niệm cũ vẫn mất.
4. Hồi sinh ở Linh Đài nghỉ gần nhất, tính như một lần nghỉ (mục 3). Chưa nghỉ ở đâu thì đứng dậy ở chỗ vào khu, quái vẫn hồi sinh.
5. Chạm vào Tàn Niệm là nhặt: cộng lại Linh Thạch, phát `tan_niem_recovered(amount)`.

Mức Phàm Nhân không rơi Linh Thạch: bỏ qua bước 2–3, Linh Thạch vẫn ở trên người, Tàn Niệm cũ (rơi từ lúc chơi mức khó hơn) cũng còn. Làm ở S12, khóa `difficulty_death_loss`.

Tắt game giữa lúc đang ngã thì bước 2–3 chạy luôn trước khi ghi file lưu ([luu-game-va-cai-dat.md](luu-game-va-cai-dat.md), mục 1).

Code: `Level` (`levels/level.gd`) lo các bước này, trạng thái Tàn Niệm nằm trong `GameState` ([kien-truc.md](../kien-truc.md), mục 3).

## 5. Lên cấp — màn Tinh Đồ (S8-03)

- 8 chòm sao ứng với 8 thuộc tính, theo thứ tự chuẩn ở [thuat-ngu.md](../thuat-ngu.md), mục 3. Bản Giai đoạn 2 là bản đơn giản: 8 biểu tượng xếp vòng tròn kèm số điểm; sao và hiệu ứng làm ở Giai đoạn 3.
- Vòng sao để nhìn và bấm chuột. Bên cạnh là danh sách tám dòng, để bàn phím và tay cầm chỉ cần đi lên xuống: trái, phải là bớt, thêm điểm (S8, đề xuất).
- Chọn thuộc tính rồi bấm ◄ ► để dồn nhiều điểm trước khi xác nhận. Mỗi điểm thêm là một cấp; giá cấp L → L+1 là C(L) = 2L² + 30L + 270.
- Cột xem trước: cấp mới, tổng giá, Linh Thạch còn lại, các chỉ số dẫn xuất thay đổi (tăng màu xanh kèm ↑, giảm màu đỏ kèm ↓). Bậc ăn theo của vũ khí đang cầm cũng đổi theo.
- Không cho thêm khi: thiếu Linh Thạch cho cấp kế tiếp (hiện số còn thiếu), hoặc thuộc tính đã chạm trần của cảnh giới.
- Xác nhận → `GameState.raise_attributes(bản nháp)`: xét trần, trừ Linh Thạch, đổi thuộc tính, phát `character_changed` (người chơi tính lại chỉ số, hồi đầy vì đang ngồi ở Linh Đài) rồi `level_up(new_level)`. Thoát mà không xác nhận thì không đổi gì.
- Xem trước bằng một bản sao thuộc tính và modifier (`StatsComponent.copy_from()`), không sửa thuộc tính thật trước khi xác nhận.
- Xác nhận xong thì ở lại màn này, để thắp tiếp được ngay.

**Ví dụ để kiểm tra:** Kiếm Khách cấp 8 lên 9 tốn C(8) = 638; lên 10 tốn thêm C(9) = 702, tổng 1.340. Từ 8 lên 20 tốn 12.760 ([du-lieu.md](../du-lieu.md), mục 5.2).

## 6. Cảnh giới (S8-04)

| ID | Cảnh giới | `order` | Trần thuộc tính | Tâm Khiếu | Ô ngọc bội | Thiên Phú | Cần để đột phá |
|---|---|---|---|---|---|---|---|
| `rlm_pham_thai` | Phàm Thai | 0 | — (chưa lên cấp được) | 2 | 1 | — | — |
| `rlm_diem_tinh` | Điểm Tinh | 1 | 30 | 2 | 1 | — | Cuối Mở đầu (theo truyện) |
| `rlm_lien_tu` | Liên Tú | 2 | 40 | +1 → 3 | 1 | Chọn 1 trong 3 | `key_tinh_hach_ha_ba` + Thiên Kiếp I |

Các cảnh giới sau (thiết kế): Ngưng Hà trần 50, +1 Tâm Khiếu, +1 ô ngọc bội; Khai Cực trần 70; Tự Thiên trần 99; Vô Ngân dành cho Luân Hồi.

**Đột phá ở Giai đoạn 2** là bản thử:

1. Menu Linh Đài hiện "Đột phá" khi trong túi có `key_tinh_hach_ha_ba`. Tinh Hạch rơi từ Hà Bá từ S10; trước đó thử bằng console: `give key_tinh_hach_ha_ba`, hoặc `breakthrough` để bỏ qua điều kiện vật phẩm.
2. Chưa có trận Thiên Kiếp (làm ở Giai đoạn 3): hiện hộp xác nhận thay cho trận đấu.
3. Đồng ý → màn chọn Thiên Phú → chọn xong thì `GameState.advance_realm(talent_id)` đổi một lượt: cảnh giới, trần thuộc tính, Tâm Khiếu, ô ngọc bội, Thiên Phú; rồi phát `realm_advanced(realm_id)`. Tinh Hạch tiêu ngay sau đó, khi màn hình báo `advanced` (nối ở S9–S10).

Chọn Thiên Phú **trước** rồi mới đổi cảnh giới (S8, đề xuất): lùi lại giữa chừng thì chưa mất gì, và không có lúc nào đã đột phá mà chưa có Thiên Phú, nên file lưu không phải ghi trạng thái dở dang.

Vừa bấm đồng ý thì ba Thiên Phú khóa 0,4 giây, để bấm liền tay không chọn nhầm cái đầu.

Khi có Thiên Kiếp: thua thì đánh lại ngay, Tinh Hạch không mất (thiết kế); chỉ tiêu Tinh Hạch khi thắng.

## 7. Thiên Phú (S8-04, S8-05, S8-08)

- Mỗi lần đột phá, màn chọn hiện 3 Thiên Phú có `realm_min` đúng bằng cảnh giới mới; chọn 1. Hai cái còn lại không quay lại ở lần đột phá sau.
- Với 4 lần đột phá có Thiên Phú, danh sách v1 gồm đúng 12 Thiên Phú, mỗi cảnh giới 3 cái.
- Thiên Phú có hiệu lực ngay khi chọn: modifier đăng ký với nguồn `talent:<id>` ([kien-truc.md](../kien-truc.md), mục 11); hook thì bật một đoạn code nghe signal trên `EventBus`.

| ID | Tên (tạm) | Cảnh giới | Hiệu ứng | Cách cài |
|---|---|---|---|---|
| `tln_ho_lo_du_tuu` | Hồ Lô Dư Tửu | Liên Tú | `flask_max:+1` | Modifier |
| `tln_ngo_dao_ne` | Ngộ Đạo Né | Liên Tú | `perfect_window_mult:+30%` | Modifier |
| `tln_tiet_linh` | Tiết Linh | Liên Tú | `art_mana_cost_mult:-20%` | Modifier |
| `tln_pha_the_hoi_nguyen` | Phá Thế Hồi Nguyên | Ngưng Hà | Hồi 5% Khí Huyết tối đa mỗi lần địch bị Phá Thế | Hook `heal_on_stagger`, nghe `enemy_staggered` |
| `tln_tai_tinh` | Tài Tinh | Ngưng Hà | `linh_thach_drop_mult:+15%` | Modifier |
| `tln_bo_phap_nhe` | Bộ Pháp Nhẹ | Ngưng Hà | `dodge_stamina_mult:-20%` | Modifier |
| `tln_phan_thu` | Phản Thủ | Khai Cực | `counter_damage_mult:+20%` | Modifier |
| `tln_khi_tuc_mien_truong` | Khí Tức Miên Trường | Khai Cực | `stamina_regen_mult:+25%` | Modifier |
| `tln_huyet_khi_sung_man` | Huyết Khí Sung Mãn | Khai Cực | `max_health:+8%` | Modifier |
| `tln_tu_luc_nhu_y` | Tụ Lực Như Ý | Tự Thiên | `charge_time_mult:-25%` | Modifier |
| `tln_hap_linh` | Hấp Linh | Tự Thiên | `mana_on_hit_mult:+50%` | Modifier |
| `tln_tan_niem_quy_nguyen` | Tàn Niệm Quy Nguyên | Tự Thiên | Nhặt Tàn Niệm thì hồi 30% Khí Huyết tối đa | Hook `heal_on_tan_niem`, nghe `tan_niem_recovered` |

- **S8-05 cài 6 Thiên Phú đầu** (Liên Tú và Ngưng Hà). Ở Giai đoạn 2 chỉ đột phá được tới Liên Tú; 3 Thiên Phú của Ngưng Hà thử bằng lệnh console `talent <id>`.
- Từng chỗ một: `Player.perfect_window()`, `art_cost()` (làm tròn tới 1 Linh Lực, để số trên HUD đúng bằng số bị trừ), `dodge_cost()`; Linh Thạch rơi nhân ở `EnemyBase`; lượt hồ lô qua `GameState.set_flask_bonus()`, đột phá xong thì rót đầy. Hook nằm ở `TalentsComponent`.
- Sáu cái sau (Khai Cực, Tự Thiên) đã có dữ liệu nhưng chưa nối vào trận, làm ở Giai đoạn 3 cùng hai cảnh giới đó. Riêng Huyết Khí Sung Mãn đã chạy, vì `max_health` nối sẵn từ S7.
- Năm ví dụ trong tài liệu thiết kế đều có trong bảng (hồ lô, Né Chuẩn, Bí Kỹ, hồi máu khi Phá Thế, Linh Thạch).

## 8. Tẩy Tủy Đan (S8-06)

- Vật phẩm `con_tay_tuy_dan`. S8 dùng tạm class `ItemData`; S10 chuyển sang `ConsumableData`, **giữ nguyên ID**.
- Dùng ở Linh Đài (mục "Tẩy tủy"): mọi điểm đã cộng thêm so với xuất thân trả về thành điểm tự do, rồi chia lại tùy ý. Cấp giữ nguyên, không tốn Linh Thạch.
- Không hạ thuộc tính dưới mức của xuất thân; vẫn tôn trọng trần của cảnh giới.
- Xác nhận xong mới tiêu viên đan; hủy giữa chừng thì không mất gì. Phải chia hết điểm và khác lúc đầu thì nút Xác nhận mới sáng.
- Màn hình là Tinh Đồ ở chế độ tẩy tủy (`StarChart.Mode.RESPEC`); xong thì phát `respec_done` để nơi mở nó tiêu viên đan.
- Nguồn trong game: Đan Minh luyện từ Hồi 2, cần Tẩy Tủy Thảo (thiết kế). Ở Giai đoạn 2 lấy bằng lệnh console hoặc công thức thử ở [trang-bi-va-che-tao.md](trang-bi-va-che-tao.md), mục 13.

## 9. Chỉ tiêu chấp nhận

Ngoài checklist cuối S8 trong [kế hoạch sprint](../sprint-gd0-gd2.md):

- [ ] Vào màn tạo nhân vật, bấm Bắt đầu ngay là vào game được; đi hết màn bằng tay cầm không kẹt (`test_character`, `test_title`).
- [ ] Mười hai vẻ ngoài: đủ mảnh ở mọi khớp, không hai bộ nào trùng nhau, đánh và chạy như mô hình gốc (`test_character`).
- [ ] Tạo đủ 6 xuất thân; cấp, thuộc tính, chỉ số dẫn xuất khớp bảng ở [du-lieu.md](../du-lieu.md), mục 5.3 (`test_character`).
- [ ] Kiếm Khách cấp 8 → 10 trừ đúng 1.340 Linh Thạch (`test_progress`).
- [ ] Không cộng được thuộc tính quá 30 ở Điểm Tinh; sau khi đột phá Liên Tú thì lên được tới 40 (`test_progress`).
- [ ] Chọn Ngộ Đạo Né: cửa sổ Né Chuẩn đo được là 0,195 giây (0,15 × 1,3) (`test_progress`).
- [ ] Tẩy tủy rồi chia lại: tổng điểm và cấp không đổi; không thuộc tính nào thấp hơn mức xuất thân (`test_progress`).
- [ ] Chết hai lần liền không nhặt: Tàn Niệm thứ nhất biến mất, chỉ còn cái thứ hai (`test_linh_dai`).
- [ ] Nghỉ ở Linh Đài: hồi đầy, quái thường hồi sinh, Tàn Niệm vẫn nằm đó (`test_linh_dai`).

## 10. Câu hỏi mở

- Thiên Phú: 3 cái cố định cho mỗi cảnh giới (đề xuất) hay bốc ngẫu nhiên từ một nhóm lớn hơn?
- Tẩy Tủy Đan có giới hạn số lần dùng không? Đề xuất: không, vì đan đã hiếm.
- Hồi sinh ở Linh Đài nghỉ gần nhất hay Linh Đài gần chỗ chết nhất? Đề xuất: nghỉ gần nhất, như các game cùng thể loại.
