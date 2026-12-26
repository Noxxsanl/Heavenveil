# Đặc tả: Nhân vật và tiến triển

> **Phạm vi:** S5 (Linh Đài, chết và Tàn Niệm), S8 (tạo nhân vật, đổi bảng màu, lên cấp ở Tinh Đồ, cảnh giới Điểm Tinh → Liên Tú, Thiên Phú, Tẩy Tủy Đan).
> **Nguồn:** [thiet-ke.md](../thiet-ke.md), mục "Xây dựng nhân vật kiểu Elden Ring" và "Bí kỹ, pháp thuật & thiên phú"; [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), S5 và S8.
> **Số liệu:** công thức và chỉ số dẫn xuất ở [du-lieu.md](../du-lieu.md), mục 5. Tên Thiên Phú, tên NPC trong tài liệu này là tên tạm.
> **Cập nhật:** 26/12/2026

## 1. Tạo nhân vật (S8-01)

**Luồng:** Xuất thân → Tín vật → Ngoại hình (bảng màu) → Tên → Xác nhận. Bước nào cũng quay lại được bước trước; nút Hủy ở bước đầu về menu chính.

**Màn chọn xuất thân** hiện 8 thuộc tính, cấp và chỉ số dẫn xuất lúc bắt đầu (Khí Huyết, Linh Lực, Thể Lực, Tải trọng, Phòng ngự), cùng đồ khởi đầu.

| Xuất thân | ID | Cấp | Vũ khí | Pháp khí | Bí Kỹ hoặc phép | Phòng ngự |
|---|---|---|---|---|---|---|
| Kiếm Khách | `org_kiem_khach` | 8 | `wpn_thanh_phong_kiem` | — | `art_nhat_thiem` (lắp trên kiếm) | 34 |
| Võ Phu | `org_vo_phu` | 9 | `wpn_khai_son_dao` | — | `art_ba_dao_tram` | 35 |
| Đạo Sĩ | `org_dao_si` | 6 | `wpn_kiem_ngan` | `cat_phat_tran` | `spl_hoa_phu` | 32 |
| Tăng Nhân | `org_tang_nhan` | 7 | `wpn_thien_truong` | `cat_trang_hat` | `spl_kim_quang_ho_the` | 33 |
| Thợ Săn Yêu | `org_tho_san_yeu` | 5 | `wpn_song_doan_dao` | — | `art_huyet_anh` | 31 |
| Vô Căn | `org_vo_can` | 1 | `wpn_gay_go` | — | — | 27 |

- Thuộc tính khởi đầu: bảng CSV trong tài liệu thiết kế. Khí Huyết, Linh Lực, Thể Lực, Tải trọng: [du-lieu.md](../du-lieu.md), mục 5.3.
- Mọi xuất thân mặc **Áo Tử Tù** (`arm_tu_tu_than`, phòng ngự 6, nặng 4), vì Vô Danh mở đầu là tử tù. Giáp không đổi ngoại hình (thiết kế), nên không phải vẽ thêm. Phòng ngự ở bảng trên = 20 + cấp + 6.
- Tới hết Giai đoạn 2 chỉ có bộ chiêu `kiem`: đại đao, côn, song đoản tạm dùng animation kiếm với số liệu riêng ([du-lieu.md](../du-lieu.md), mục 4.3). Bá Đao Trảm, Huyết Ảnh tạm dùng lại animation có sẵn.
- Chưa có Mở đầu (Giai đoạn 3), nên nhân vật mới bắt đầu ở cảnh giới **Điểm Tinh**, đứng ở Linh Đài đầu tiên của bản đồ thử.

**Tín vật** (chọn 1):

| Tín vật | ID | Tác dụng | Có hiệu lực từ |
|---|---|---|---|
| Linh Quả Tử | `key_linh_qua_tu` | +1 lượt hồ lô, dùng ngay khi tạo nhân vật | S8 |
| Huyết Ngọc Bội | `tsm_huyet_ngoc` | Ngọc bội +5% Khí Huyết, tự đeo vào ô ngọc bội | S9 (khi có ô trang bị) |
| Túi 2.000 Linh Thạch | `con_tui_linh_thach` | Dùng thì nhận 2.000 Linh Thạch | S10 (khi có đồ tiêu hao) |
| Lệnh Bài Tán Tu | `key_lenh_bai_tan_tu` | Gọi một tán tu giúp đánh 3 lần | Giai đoạn 3; tới đó chỉ là vật phẩm truyện |
| Chìa Đá Cổ | `key_chia_da_co` | Mở sớm một cửa bí cảnh | Giai đoạn 3; tới đó chỉ là vật phẩm truyện |

S8 lưu lựa chọn vào `GameState.keepsake` và áp những gì đã có hệ thống. Lưu game có từ S12, nên không phải lo save cũ thiếu vật phẩm.

**Tên**

- `LineEdit` tối đa 16 ký tự, gõ được tiếng Việt có dấu; bỏ khoảng trắng đầu và cuối; để trống thì dùng "Vô Danh".
- Nếu bộ gõ tiếng Việt lỗi trong game (rủi ro của S8): cho đặt tên không dấu và có nút chọn từ danh sách tên gợi ý.

## 2. Đổi bảng màu (S8-02)

- Nhân vật là mô hình 3D toon (QĐ-019 trong [quyet-dinh.md](../quyet-dinh.md)); mỗi vùng đổi màu (tóc, da, áo) là một vật liệu riêng. Một bộ màu là một hàng màu cho các vật liệu đó; chọn bộ nào thì gán `albedo` của các vật liệu tương ứng.
- Đề xuất 6 bộ màu; màn tạo nhân vật xem trước bằng chính mô hình trong game.
- **Lưu ý:** vật liệu nằm trong scene `HumanModel`, dùng chung cho mọi bản thể; đổi màu thì `duplicate()` vật liệu trước khi gán. Shader thay màu và phương án xuất sẵn sprite cho từng bộ màu (ghi chú S8) không còn cần.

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
| Đột phá | S8 | Có vật phẩm `required_item` của cảnh giới kế tiếp |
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

Mức Phàm Nhân không rơi Linh Thạch: bỏ qua bước 2–3, Linh Thạch vẫn ở trên người. Phần này làm cùng độ khó.

Code: `Level` (`levels/level.gd`) lo các bước này, trạng thái Tàn Niệm nằm trong `GameState` ([kien-truc.md](../kien-truc.md), mục 3).

## 5. Lên cấp — màn Tinh Đồ (S8-03)

- 8 chòm sao ứng với 8 thuộc tính, theo thứ tự chuẩn ở [thuat-ngu.md](../thuat-ngu.md), mục 3. Bản Giai đoạn 2 là bản đơn giản: 8 biểu tượng xếp vòng tròn kèm số điểm; sao và hiệu ứng làm ở Giai đoạn 3.
- Chọn thuộc tính rồi bấm +/− để dồn nhiều điểm trước khi xác nhận. Mỗi điểm thêm là một cấp; giá cấp L → L+1 là C(L) = 2L² + 30L + 270.
- Cột xem trước: cấp mới, tổng giá, Linh Thạch còn lại, các chỉ số dẫn xuất thay đổi (tăng màu xanh kèm ↑, giảm màu đỏ kèm ↓). Bậc ăn theo của vũ khí đang cầm cũng đổi theo.
- Không cho bấm + khi: thiếu Linh Thạch cho cấp kế tiếp (hiện số còn thiếu), hoặc thuộc tính đã chạm trần của cảnh giới.
- Xác nhận → `GameState.spend_linh_thach(tổng)` → cập nhật thuộc tính → `StatsComponent` tính lại → phát `level_up(new_level)`. Thoát mà không xác nhận thì không đổi gì.
- Xem trước bằng một bản sao thuộc tính tạm, không sửa thuộc tính thật trước khi xác nhận.

**Ví dụ để kiểm tra:** Kiếm Khách cấp 8 lên 9 tốn C(8) = 638; lên 10 tốn thêm C(9) = 702, tổng 1.340. Từ 8 lên 20 tốn 12.760 ([du-lieu.md](../du-lieu.md), mục 5.2).

## 6. Cảnh giới (S8-04)

| ID | Cảnh giới | `order` | Trần thuộc tính | Tâm Khiếu | Ô ngọc bội | Thiên Phú | Cần để đột phá |
|---|---|---|---|---|---|---|---|
| `rlm_pham_thai` | Phàm Thai | 0 | — (chưa lên cấp được) | 2 | 1 | — | — |
| `rlm_diem_tinh` | Điểm Tinh | 1 | 30 | 2 | 1 | — | Cuối Mở đầu (theo truyện) |
| `rlm_lien_tu` | Liên Tú | 2 | 40 | +1 → 3 | 1 | Chọn 1 trong 3 | `key_tinh_hach_ha_ba` + Thiên Kiếp I |

Các cảnh giới sau (thiết kế): Ngưng Hà trần 50, +1 Tâm Khiếu, +1 ô ngọc bội; Khai Cực trần 70; Tự Thiên trần 99; Vô Ngân dành cho Luân Hồi.

**Đột phá ở Giai đoạn 2** là bản thử:

1. Menu Linh Đài hiện "Đột phá" khi trong túi có `key_tinh_hach_ha_ba`. Túi đồ có từ S9, Tinh Hạch rơi từ Hà Bá từ S10; ở S8 thử bằng lệnh console `breakthrough`, bỏ qua điều kiện vật phẩm.
2. Chưa có trận Thiên Kiếp (làm ở Giai đoạn 3): hiện hộp xác nhận thay cho trận đấu.
3. Tiêu Tinh Hạch → đổi cảnh giới → nâng trần thuộc tính, thêm Tâm Khiếu, ô ngọc bội theo bảng → mở màn chọn Thiên Phú → phát `realm_advanced(realm_id)`.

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
- Năm ví dụ trong tài liệu thiết kế đều có trong bảng (hồ lô, Né Chuẩn, Bí Kỹ, hồi máu khi Phá Thế, Linh Thạch).

## 8. Tẩy Tủy Đan (S8-06)

- Vật phẩm `con_tay_tuy_dan`. S8 dùng tạm class `ItemData`; S10 chuyển sang `ConsumableData`, **giữ nguyên ID**.
- Dùng ở Linh Đài (mục "Tẩy tủy"): mọi điểm đã cộng thêm so với xuất thân trả về thành điểm tự do, rồi chia lại tùy ý. Cấp giữ nguyên, không tốn Linh Thạch.
- Không hạ thuộc tính dưới mức của xuất thân; vẫn tôn trọng trần của cảnh giới.
- Xác nhận xong mới tiêu viên đan; hủy giữa chừng thì không mất gì.
- Nguồn trong game: Đan Minh luyện từ Hồi 2, cần Tẩy Tủy Thảo (thiết kế). Ở Giai đoạn 2 lấy bằng lệnh console hoặc công thức thử ở [trang-bi-va-che-tao.md](trang-bi-va-che-tao.md), mục 13.

## 9. Chỉ tiêu chấp nhận

Ngoài checklist cuối S8 trong [kế hoạch sprint](../sprint-gd0-gd2.md):

- [ ] Tạo đủ 6 xuất thân; cấp, thuộc tính, chỉ số dẫn xuất khớp bảng ở [du-lieu.md](../du-lieu.md), mục 5.3.
- [ ] Kiếm Khách cấp 8 → 10 trừ đúng 1.340 Linh Thạch.
- [ ] Không cộng được thuộc tính quá 30 ở Điểm Tinh; sau khi đột phá Liên Tú thì lên được tới 40.
- [ ] Chọn Ngộ Đạo Né: cửa sổ Né Chuẩn đo được là 0,195 giây (0,15 × 1,3).
- [ ] Tẩy tủy rồi chia lại: tổng điểm và cấp không đổi; không thuộc tính nào thấp hơn mức xuất thân.
- [ ] Chết hai lần liền không nhặt: Tàn Niệm thứ nhất biến mất, chỉ còn cái thứ hai (`test_linh_dai`).
- [ ] Nghỉ ở Linh Đài: hồi đầy, quái thường hồi sinh, Tàn Niệm vẫn nằm đó (`test_linh_dai`).

## 10. Câu hỏi mở

- Thiên Phú: 3 cái cố định cho mỗi cảnh giới (đề xuất) hay bốc ngẫu nhiên từ một nhóm lớn hơn?
- Tẩy Tủy Đan có giới hạn số lần dùng không? Đề xuất: không, vì đan đã hiếm.
- Hồi sinh ở Linh Đài nghỉ gần nhất hay Linh Đài gần chỗ chết nhất? Đề xuất: nghỉ gần nhất, như các game cùng thể loại.
